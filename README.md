# worktree-lanes

面向多端口 Java 微服务项目的**本地多 Worktree 泳道管理工具**（Docker 网络隔离 + 宿主机 Caddy 按客户端 IP 热分流）。

## 特性
- **前端零改动**：客户端继续访问原有的 `内网IP:原端口`，由宿主机 Caddy 按来源 IP 分流到对应泳道，并在响应头返回 `X-Lane` 方便自查。
- **保留本机 IDEA 调试**：未命中 IP 映射表的请求默认兜底转发到 `127.0.0.1:原端口`（本机 IDEA），只需在 IDEA VM 参数加上 `-Dserver.address=127.0.0.1`。
- **端口与 RPC 彻底隔离**：每个 worktree 跑在独立 Docker 网络内，服务间端口和内部注册中心不暴露到宿主机。
- **按需增量编译**：支持 `lane build` / `lane up -Build`，在宿主机用 `mvn -pl <模块> -am package -DskipTests -T 1C` 按需打包。
- **配置与代码分离**：所有本机 IP、服务清单、路径与运行态文件均在 `.gitignore` 中，仓库本身只保留通用模板。

## 目录结构
```text
worktree-lanes/
├─ bin/       # CLI 入口（将 bin/ 加入 PATH 即可直接使用 lane 命令）
├─ docker/    # 通用容器启动脚本与 Compose 示例
├─ config/    # *.example.* 模板（本地实际配置 gitignore）
├─ state/     # 自动生成的 Caddyfile、lanes.json 与 .env.*（gitignore）
└─ docs/      # 架构与设计说明
```

## 快速开始
1. 复制 `config/local.example.json`、`config/services.example.json`、`config/ip-routes.example.txt` 与 `docker/docker-compose.example.yml` 为对应的本地文件（去掉 `.example`），填入本机 IP 与服务清单。
2. 将 `bin/` 加入用户 `PATH`。
3. 启动宿主机 Caddy：`lane caddy start`
4. 启动泳道：`lane up lane1 <worktree路径> -Services core -Build`
5. 分配同事 IP 并热加载：`lane route 192.0.2.101 lane1 "张三"`
6. 查看状态与内存：`lane ps`
7. 停止/清理泳道：`lane down lane1` / `lane rm lane1`