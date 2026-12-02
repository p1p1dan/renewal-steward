# 续费管家 · Cloudflare 同步服务

Worker `renewal-steward-sync` + D1 `renewal-steward`，接口与上级目录的 Docker 版 `app.py` 对齐。

- 已部署地址：`https://renewal-steward-sync.dannauy99.workers.dev`
- 绑定：D1 `DB`、密钥 `API_TOKEN`
- 不要改动同账户下已有的邮箱 Worker `cloudflare_temp_email` 和 D1 `temp-email-db`

本地若要用 Wrangler 再发布，请先确认 `wrangler.jsonc` 里的 `database_id`，并用 `wrangler secret put API_TOKEN` 写入密钥，不要把密钥写进配置文件。重新上传 Worker 时需保留已有 `secret_text` 绑定。
