# Architecture — worktree-lanes

## Core Positioning
`worktree-lanes` is a lightweight **local multi-lane dev & preview environment** tool (not a heavy CI server):
- **Default branch**: stays native in IDEA (`-Dserver.address=127.0.0.1`) for full breakpoint debugging and hot reload.
- **Parallel git worktrees (lanes)**: each runs in an isolated Docker Compose bridge network (`lane-<name>`) with its own private service-discovery / RPC address server (never exposed to host), eliminating both port conflicts and RPC cross-talk.
- **Traffic routing**: host-native Caddy listens on `<hostIp>:<originalPort>` and routes by client source IP (`config/ip-routes.txt`), injecting an `X-Lane` response header for instant DevTools verification. Unmatched IPs fall back to `127.0.0.1:<originalPort>` (local IDEA).

## Why Host-Native Caddy + Host-Side Maven Build?
1. **Real client IPs**: running Caddy natively on Windows preserves the real LAN source IP (`remote_ip`), avoiding Docker/WSL2 NAT masquerading.
2. **Fast I/O & minimal disk footprint**: `lane build` runs `mvn -pl <module> -am package -DskipTests -T 1C` on the host, and containers mount only the built fat jar (`:ro`), static frontend dir (`:ro`), and a per-lane export directory. No `docker build` cache bloat and no `mvn install` repo bloat.
3. **Shared test-env guardrails**: scheduled jobs and executors default to disabled in lanes (`ENABLE_JOBS=false`), and `lane rm` tears down Compose + cleans IP routes before removing a worktree.