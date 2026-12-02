# 续费管家 · 自托管同步服务

把资料放在**你自己的服务器**上，手机 / 网页版可以双向同步，也可以用 curl 或脚本代为增改。镜像和数据库都只保存在你指定的目录，不会上传到公共云。

本目录即可单独拷贝部署，也包含在源码包 `renewal-steward-src.zip` 的 `sync-server/` 里。

## 快速部署（Docker Compose）

在一台你自己的机器上：

```bash
cd sync-server
cp .env.example .env
# 生成密钥并写入 .env，例如：
# API_TOKEN=$(openssl rand -hex 32)
# SYNC_PORT=8787
docker compose up -d --build
```

- 服务默认监听 `http://服务器:8787`。
- 数据文件在 Docker volume `sync-data` 中（`/data/renewal_steward.db`），不要把真实资料放到开发用的机器人盒子上长期存放。
- 未设置 `API_TOKEN`、或仍是示例值时，进程会拒绝启动。

修改密钥或端口后执行 `docker compose up -d`。查看日志：`docker compose logs -f`。

## HTTPS 反代（建议公网使用）

局域网可以先用明文 HTTP（应用已允许明文访问）。一旦暴露到公网，请务必加 HTTPS，并把密钥当成密码保管。

### Caddy

```caddy
renewal.example.com {
    reverse_proxy 127.0.0.1:8787
}
```

### Nginx

```nginx
server {
    listen 443 ssl;
    server_name renewal.example.com;
    # ssl_certificate     /path/to/fullchain.pem;
    # ssl_certificate_key /path/to/privkey.pem;

    location / {
        proxy_pass http://127.0.0.1:8787;
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

应用「我的」里填写的地址应是反代后的 `https://renewal.example.com`（不要带末尾斜杠也可以，应用会整理）。

## 在应用里开启同步

1. 打开「我的」→「自托管同步」。
2. 填写服务器地址和 API 密钥。
3. 先点「测试连接」，再点「立即同步」或打开「开启同步」。
4. **首次同步会把本机已有数据上传**（演示数据不会上传）。之后每次进入应用（若已开启）或手动点同步，都会双向对账。

未填写服务器时，应用行为与 1.0 完全一致：纯本地，不会发起网络请求。

## 冲突策略（last-write-wins）

- 每条记录有一个稳定的 `guid`，以及 `updatedAt`（UTC）。
- 同步时比较 `updatedAt`，**较新的一方获胜**。
- 时间戳完全相同（含两侧都更新到同一时刻）时，**服务器已有值获胜**，保证反复同步结果确定。
- 删除也会参与比较：墓碑的时间更晚，则两边都会删掉；若另一边在删除之后又做了更新，更新会复活该记录。
- 请尽量保证手机和服务器时钟大致准确。

本地「覆盖导入」备份只影响本机。若已开启同步，下次对账时服务器上仍存在且更新的记录可能被拉回来。若要两边一起替换，请先对服务器调用备份导入（`mode=replace`），或清空后再同步。

## API 摘要（给脚本 / 机器人代填）

- Base path：`https://你的域名`（或 `http://内网:8787`）
- 鉴权（所有 `/v1/*`，含读接口）：
  - `Authorization: Bearer <API_TOKEN>`
  - 或 `X-API-Token: <API_TOKEN>`
- 交互式文档：打开 `/docs`（Swagger）或 `/openapi.json`。`/health` 不需要密钥。

主要端点：

| 方法 | 路径 | 说明 |
| --- | --- | --- |
| GET | `/v1/status` | 测试连接，返回服务器时间与记录数 |
| GET/POST | `/v1/credit-cards` | 列出 / 创建信用卡 |
| GET/PUT/DELETE | `/v1/credit-cards/{id}` | 读取 / 更新 / 删除（删除为墓碑） |
| | `/v1/static-ips`、`/v1/servers`、`/v1/deployed-apps`、`/v1/domains`、`/v1/claude-teams`、`/v1/ledger-entries` | 同上 |
| GET | `/v1/upcoming?days=30` | 按到期日筛选即将到期或已过期的资源 |
| GET | `/v1/backup` | 导出与应用兼容的 JSON 备份 |
| POST | `/v1/backup/import?mode=replace\|merge` | 导入备份（默认覆盖） |
| POST | `/v1/sync` | 双向同步（应用使用的对账接口） |

创建或更新 Claude Team 时，使用 `seatCount` 与 `seatEmails`（字符串数组，可少于席位数，元素可为空字符串）。关联推荐用 `*Guid` 字段（如 `creditCardGuid`、`domainGuid`）；若记录已在本服务器上，也可以传对应的整数 `*Id`。

示例：

```bash
TOKEN=你的密钥
BASE=https://renewal.example.com

curl -s -H "Authorization: Bearer $TOKEN" $BASE/v1/status

curl -s -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"account":"team@example.com","seatCount":5,"seatEmails":["a@example.com","b@example.com"],"expiryDate":"2027-01-01","fee":150,"currency":"USD"}' \
  $BASE/v1/claude-teams

curl -s -H "Authorization: Bearer $TOKEN" $BASE/v1/upcoming?days=30
```

资源身份以 `guid` 为准（跨设备稳定）。服务器上的整数 `id` 仅便于本机 API 调用，可能与手机本地 id 不同。


## Cloudflare Workers + D1（已部署的另一种方式）

与本目录 Docker 服务使用同一套 `/v1` 接口。当前部署：

- 地址：`https://renewal-steward-sync.dannauy99.workers.dev`
- D1 数据库名：`renewal-steward`（不要改到用于 7 日邮箱的 `temp-email-db`）
- Worker 名：`renewal-steward-sync`（不要改到 `cloudflare_temp_email`）
- 鉴权：`Authorization: Bearer <API_TOKEN>` 或 `X-API-Token`。密钥保存在 Worker 的 `API_TOKEN` 密钥中，不要写进仓库。
- 源码与 Wrangler 配置：`sync-server/cloudflare/`
- Worker 版没有 `/docs`，`/health` 无需密钥。

在应用「我的」→「自托管同步」里填写上述地址和同一枚密钥即可。未配置时应用保持完全本地。
