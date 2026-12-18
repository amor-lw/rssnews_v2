# RSS v2 主机部署

本仓库负责应用和 `ansible/roles/rss`；同级主机仓库负责 Ubuntu 基线、流量保护和总部署入口。目录仍安装到 /opt/rssnews，不因源码仓库名 rssnews_v2 改变服务器路径。

首次部署从主机仓库运行完整入口。已有主机基线可执行 `bash deploy-host.sh` 增量更新 RSS。默认 rss_install=true、rss_enabled=false：源码和环境就绪，但服务/构建定时器 masked。新机不需要 RSS 可设置 rss_install=false；本次不碰 RSS 可 --skip-tags rss。这些选项不会自动卸载或停止被跳过的既有服务。

Ansible 创建 rssnews 非登录用户、Python .venv、依赖和受限 .env，源码由 root 管理；运行只可写 state/dist/public，保护条件会阻止流量额度耗尽时启动。默认绑定 127.0.0.1:8081，没有公网 Python 入口。使用 SSH 隧道访问；公开只读 RSS 需要独立入口设计。

rss_enabled=true 时执行首次构建，之后每日 UTC 06:00 构建并同步输出。手工触发：`sudo systemctl start rssnews-build.service`。状态：`systemctl status rssnews-static rssnews-build.timer`；日志：`journalctl -u rssnews-build -n 50`。

变量 rss_base_url、rss_newsapi_key、rss_admin_token 从主机配置传入。API key/token 使用 Vault 或被忽略的本地文件，禁止提交生产 .env。未配置 NewsAPI 可继续使用其他来源；未配置管理 token 的管理接口不能授权。旧 systemd/ 模板属于手工模式，可能使用 root 或公开监听；自动部署使用 ansible/roles/rss/templates，不混用。

代码更新不会复制本地 .env、.git、.venv 或 state/dist/public，不删除现有运行数据。新机器允许新建空 state；若未来想保留历史，应另做一致性 SQLite 备份和恢复。旧现网代码与 v2 并不默认一致，安装 v2 是应用版本切换，实际 apply 前应审查。

部署前先通过应用单元测试。依赖部署使用 requirements-deploy.txt 固定版本；requirements.txt 仍是开发兼容范围。暂未进行空白主机演练，本轮没有部署到现网。更多完整步骤、版本内容锁和回退流程见主机仓库 docs/DEPLOYMENT.md。
