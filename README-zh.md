# 续费管家 1.6.1

本目录（`renewal-steward-release/`）中的成品：

- `续费管家.apk` 与 `renewal-steward-arm64.apk`：同一个 **arm64** Android 安装包（两个文件名，任选其一）。体积约十几 MB，请不要使用旧的全 ABI（约 66MB）安装包作为附件。
- `renewal-steward-web.zip`：网页版（PWA）完整静态站点
- `renewal-steward-sync.zip`：自托管同步服务部署包（也可在源码包的 `sync-server/` 目录找到）
- `README-zh.md`：本说明
- `renewal-steward-src.zip`：源码包（含签名用的 `android/app/renewal-steward.keystore` 与 `android/key.properties`，请自行妥善保管，不要公开发布）
- `screenshots/`：界面截图（总览页）

本地优先的资产、续费与记账工具。专为需要同时管理 **Claude Team 账号、域名、静态 IP、服务器和收支** 的数字游民设计。

默认情况下，数据只保存在你正在使用的这台手机或浏览器里，没有云账号。完整卡号如需填写，也仅存在本机，列表默认掩码，详情页可点击查看。若你在「我的」里配置了自托管同步，数据才会发到**你自己的服务器**，不会发到公共云。

## 安装

### Android（推荐）

1. 把 `续费管家.apk`（或 `renewal-steward-arm64.apk`）传到支持 64 位 ARM 的手机（近年常见机型都可以）。
2. 打开文件，允许「安装未知应用」后直接安装。
3. 首次打开如提示通知权限，建议允许，以便在到期前收到本机提醒。

本 APK 使用应用专用的本地侧载签名（不是 Google Play 签名）。以后更新时请继续使用同一签名的安装包，否则需要先卸载再安装（卸载会清空本机数据，请先导出备份）。

从 1.0.0 升级到 1.1.0：直接覆盖安装即可，本地数据会自动迁移（为每条记录补上同步用的 guid，原有席位数量保留）。

从 1.5.0 升级到 1.6.0：直接覆盖安装即可，签名证书与上一版相同。电脑或宽屏浏览器上的总览和帐盘改为卡片布局；静态 IP 支持按 30 天周期计算到期日。

从 1.6.0 升级到 1.6.1：直接覆盖安装即可，签名证书与上一版相同。统一了电脑端和手机端的视觉与布局，次级页面保留导航，紧凑布局更易使用。

### iPhone / 任意电脑（网页版 PWA）

本项目在 Linux 上构建，**无法产出可安装的 iOS IPA**。请改用网页版：

1. 解压 `renewal-steward-web.zip`，把里面的文件放到任意静态网站；或在该目录执行 `python3 -m http.server 8080`，再用手机浏览器打开。
2. 在 Safari 中打开页面，点「分享」→「添加到主屏幕」，即可像 App 一样使用。
3. 网页版数据保存在**当前浏览器的本地存储**中。换浏览器、清缓存或卸载 Safari 网站数据都会丢失，请定期导出 JSON 备份。
4. 网页版一般无法稳定推送系统通知，到期请以「总览」页的清单为准。
5. 若要在网页版使用同步，请让同步服务允许跨域（默认已开启 CORS），并优先走 HTTPS。

## 推荐用法

最常见的一套 Claude Team，就是 **一个域名 + 一张信用卡 + 一个静态 IP**。

- 总览按 Claude Team、服务器、域名、静态 IP、已部署应用分类查看到期日和费用；右上角「添加」可开通一套 Team（也可选用已经记过的域名 / 卡 / IP），一次建立关联。
- 服务器单独管理，详情里可以登记部署在上面的应用；应用的证书或授权到期也能提醒。
- 其他按月或按年付费的服务（ChatGPT、Grok、Cursor、GitHub Copilot 等）记在通用「订阅」里：可从常见名称里选，也可以自己填写。首页总览会单独列出「订阅」分类，费用计入支出预估（已停用或没有费用/到期日的不计入预估）。
- 还没绑定的资源也可以先单独记下来，以后再关联。
- 续费时在详情页点「记录本次续费」：会更新到期日，并可自动记一笔续费开支。
- 记账支持美元 / 日元 / 人民币 / 加元。每条流水仍按原币种保存；首页预估和流水的收入、支出、盈亏按「展示币种」换算后合计（默认人民币），汇率可在「我的」里修改。不会把未换算的不同币种直接相加。
- 「我的」里可打开演示数据（默认关闭），先熟悉界面；关闭后只删除演示记录，你自己的数据不受影响。

## 展示币种与汇率

首页支出预估和记账页的合计、收入、支出、盈亏，都会换算成同一种「展示币种」再显示（默认人民币 CNY，也可在「我的」里改为美元、日元或加元）。

默认汇率采用中国外汇交易中心 2026-12-01 人民币汇率中间价：1 美元 = 6.7069 人民币，1 加元 = 4.6788 人民币，100 日元 = 4.1921 人民币。可在「我的」中自行修改，汇率只保存在本机，不会改同步库里已有金额。

## 席位与邮箱怎么用


每条 Claude Team 仍然有「席位数量」。现在还可以为每个席位选填一个邮箱：

- 全部非必填；已填的邮箱可以少于席位数，中间某个席位也可以留空。
- 在编辑页或「开通一套 Team」向导里，改席位数会自动补空位。如果减少席位会丢掉已经填写的邮箱，会先询问你。
- 列表能看到席位数和已填邮箱个数；详情页能看到每个已填邮箱。
- 备份导入导出和演示数据都包含这个结构。

## 静态 IP 登录信息与域名邮箱

- 静态 IP 可登记端口、登录用户名和密码。列表只显示地址、地区、带宽、费用和到期时间，不会在列表露出密码。详情页默认遮罩，点按后再显示，并可复制。
- 域名可登记名称服务器、注册状态、收信入口、收信说明，以及若干「已知邮箱」及分配对象。各域若为 catch-all，这里列出的不是完整清单。
- 静态 IP 还可以关联一个域名和一封邮箱，方便以后和 Claude Team 对应。信用卡请由你自己填写，应用不会代编卡号。

## 自托管同步怎么配

应用仍是本地优先：未填写同步地址时不会发起网络请求。配好之后，数据只会发到**你填写的那个地址**（你自己的 Docker 服务，或你自己的 Cloudflare Worker），应用不会另传到别的账号。

当前已在你的 Cloudflare 账户上部署了与 Docker 版相同接口的同步服务：

- 地址：`https://renewal-steward-sync.dannauy99.workers.dev`
- 鉴权：与 Docker 版相同，所有 `/v1/*` 请求需要 `Authorization: Bearer <API_TOKEN>` 或 `X-API-Token`
- `/health` 不需要密钥，可用于确认服务是否在线
- API 密钥以 Worker 密钥 `API_TOKEN` 保存，不要写进源码、截图或聊天记录

在应用里这样配置：

1. 打开「我的」→「自托管同步」。
2. 服务器地址填写上面的 `https://renewal-steward-sync.dannauy99.workers.dev`（不要末尾斜杠也可以）。
3. 密钥填写与 Worker `API_TOKEN` 相同的值，先「测试连接」，再「立即同步」或打开「开启同步」。
4. **首次同步会把本机已有数据上传**（演示数据不会上传）。之后进入应用（若已开启）或手动点同步，都会双向对账。

也可以继续用 Docker Compose 自建一份同样的 API（见 `renewal-steward-sync.zip` 或源码包 `sync-server/README-zh.md`）。公网 Docker 请用 Caddy / Nginx 做 HTTPS 反代；局域网可以先用 `http://IP:8787`。Cloudflare 版的 Worker 源码在 `sync-server/cloudflare/`。

### 冲突策略

按每条记录的 `updatedAt`（UTC）做 **last-write-wins**：谁的更新时间更晚谁赢。时间完全相同则保留服务器上的值，保证反复同步结果确定。删除也会参与比较（墓碑时间更晚则两边都删除）。请尽量让手机和服务器时钟大致准确。

注意：本机「覆盖导入」备份只影响本机。若已开启同步，下次对账时服务器上仍在且更新的记录可能被拉回。若要两边一起替换，请先对服务器调用备份导入（`mode=replace`）。

更完整的部署说明、反代示例和 API 列表见同步服务包内的 `README-zh.md`。

## 机器人代写时的 API 摘要

- Base path：你的同步服务地址，例如 `https://renewal-steward-sync.dannauy99.workers.dev` 或 Docker 的 `http://内网:8787`
- 鉴权（所有 `/v1/*`，读、写都要）：`Authorization: Bearer <API_TOKEN>`，或 `X-API-Token: <API_TOKEN>`
- Docker 版交互文档：`/docs`（Swagger）与 `/openapi.json`。Cloudflare Worker 版无 `/docs`，接口形状相同。`/health` 不需要密钥。

常用端点：

- `GET /v1/status`：测试连接
- `GET/POST /v1/credit-cards`、`/v1/static-ips`、`/v1/servers`、`/v1/deployed-apps`、`/v1/domains`、`/v1/claude-teams`、`/v1/ledger-entries`
- `GET/PUT/DELETE /v1/{资源}/{id}`
- `GET /v1/upcoming?days=30`：即将到期或已过期
- `GET /v1/backup`，`POST /v1/backup/import?mode=replace|merge`
- `POST /v1/sync`：应用使用的双向对账

创建或更新 Team 时带 `seatCount` 和 `seatEmails`（字符串数组）。关联推荐使用 `creditCardGuid`、`domainGuid`、`staticIpGuid` 等；记录已在本服务器上时也可以用整数 `id`。跨设备身份以 `guid` 为准，服务器整数 `id` 可能与手机本地 id 不同。

## 备份与恢复

1. 打开「我的」→「导出 JSON 备份」，会生成一个普通的本地文件，请自行保存到网盘或电脑。
2. 「从 JSON 导入」时可选：
   - **覆盖**：先清空当前全部记录再导入。
   - **合并**：把备份追加为新记录，并尽量保留关联（合并时会生成新的 guid，以免和已有记录冲突）。
3. 备份文件里包含你登记的完整卡号（如填过）以及席位邮箱。请当作敏感文件保管，不要发到公开地方。
4. 1.0 的备份仍可导入（会自动补 guid，没有席位邮箱就保持为空）。

## 应用锁与提醒

- 可在「我的」里启用 4–6 位数字 PIN。离开应用再回来需要解锁。PIN 只存在本机，忘记只能清除应用数据（请先备份）。
- Android 会在到期前于本机发送通知（默认提前 7 天、3 天和当天上午）。不经过任何云服务。

## 签名与更新（给自己留档）

- 签名证书：项目内 `android/app/renewal-steward.keystore`
- 别名：`renewal_steward`
- 口令：见项目内 `android/key.properties`（构建用）。若你要把应用长期作为自己的安装包维护，请妥善保管这个文件和 keystore，不要随手发给别人。
- SHA-256 指纹：`55:94:43:78:00:AA:9A:A1:4F:84:72:9C:59:7E:83:64:AC:AF:96:92:21:AB:78:81:02:A9:0F:30:8E:D3:85:7E`

## 隐私说明

- 不注册公共云账号，也不把资料发到我们这边。
- 信用卡完整卡号为可选项，默认不显示。
- 只有你主动配置了自托管同步，资料才会传到你填写的地址（自建 Docker 或你自己的 Cloudflare Worker）。密钥请妥善保管。
- 备份文件在你自己的设备之间传递；未开启同步时，应用不会自动上传。

## 重新构建（可选）

在已安装 Flutter 3.50+ 与 Android SDK 的环境中：

```bash
. tool/env.sh          # 若在本项目的构建环境
flutter pub get
dart run build_runner build
flutter test
flutter build apk --release --target-platform android-arm64
flutter build web --release --base-href /
```

请保持 `android/app/build.gradle.kts` 中 `packaging.jniLibs.useLegacyPackaging = true`。主交付 APK 请使用 arm64，以便控制在附件上限 25MB 以内。
