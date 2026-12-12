# Rex 编排：架构与关键实现路径

从 Mac、x64 server 或 pod 发起编排，都可以接手同一个任务。Rex 控制集中在 pod；项目、Git worktree 和共享产物放在独立的 SSH 主机 `mydocker`。x64 server 是编排入口之一，和 `mydocker` 是两台机器。

```mermaid
flowchart LR
    M["Mac 上的编排者"] -->|"Rex 目标 pod"| R
    X["x64 server 上的编排者"] -->|"Rex 目标 pod"| R
    subgraph P["pod"]
        L["pod 上的编排者"] -->|"本地 Rex socket"| R["Rex · orch 会话"]
        R --> C["orchestrate-control · 控制命令"]
        R --> W["orch-任务名 · Worker / Reviewer"]
    end
    C -->|"SSH · 共享文件与 Git worktree"| D["mydocker · 项目与产物"]
    W -->|"SSH MCP · 文件与 shell"| D
```

## 各环境负责什么

| 环境 | 职责 |
| --- | --- |
| Mac / x64 server | 运行 `interop.py` 的客户端，默认通过 Rex 的 `pod` 主机标签操作 pod；替换端点时用 `ORCH_POD_REX_SERVER` 并确认仍是同一个 pod。 |
| pod | 运行 Rex、控制命令和 agent 终端。任务 profile、写锁、调度与恢复状态集中保存在这里。 |
| `mydocker` | 提供 SSH 访问、项目目录、任务 worktree 和共享产物。Mac、x64 server 和 pod 都可以通过 SSH 读写共享目录。这里无需运行 Rex。 |

`orch` 是统一的 Rex Session。`orchestrate-control` Tab 里的 `orchestrate-anchor` 是常驻 Pane；每次 `launch` 从它分出一个临时命令 Pane。每个任务在同一 Session 下有自己的 `orch-<profile>` Tab，按角色分 Worker / Reviewer Pane。

控制命令退出时会将退出码和最后 128 KiB 的合并输出保存到 pod 的 `~/.local/state/orchestrate/control-receipts/`，随后关闭自己的命令 Pane。控制 Tab、锚点和任务 Pane 保留。生成新回执时会清理超过七天的旧回执，长期结果放在共享工作区。

## 从启动到交接

1. **确认目标。** 在编排者所在的机器运行 `python3 ~/.agents/skills/orchestrate/scripts/interop.py doctor`。它返回 Rex 端点的 `host_id`，检查 `orch` 会话、控制 Tab 和锚点；用 `ssh -o BatchMode=yes mydocker true` 单独确认当前机器到共享主机的 SSH 路径。遇到 Rex 连接错误，先修复指向 pod 的端点。常规任务统一走 pod Rex。
2. **建任务。** 在同一个 `--profile` 下依次运行 `init`、`doctor` 和 `workspace`。`launch` 返回精确的 `block_id`；用 `inspect --block … --wait 10` 等到本步骤成功再继续。若要改代码，先在 `mydocker` 创建并验证任务的 linked worktree，Worker 在该 worktree 中修改。
3. **启动并派发。** 用 `launch --tool bootstrap` 在 pod 的任务 Tab 准备角色 Pane；`probe` 确认角色和工作目录，再用 `send` 或 `dag` 派发。Worker / Reviewer 的 agent 进程在 pod，通过 SSH runner 在 `mydocker` 访问文件和执行命令。
4. **监控与交接。** 用原 `block_id` 执行 `inspect`，或在同一 profile 上用 `observe` 查看任务产物和标记。完成以输出文件和内容恰为 `DONE` 的 `<out-file>.done` 为准。换机器时交接 pod 目标、profile、角色、控制 `block_id` 和 pod 工作区绝对路径；沿用同一个写锁和角色 Pane。遇到 `partial_submit`，先检查原 prompt 是否已启动，再决定如何继续。

```sh
orch_ctl="$HOME/.agents/skills/orchestrate/scripts/interop.py"
python3 "$orch_ctl" doctor
python3 "$orch_ctl" launch --profile demo -- init
python3 "$orch_ctl" inspect --block "$control_block" --wait 10
python3 "$orch_ctl" launch --profile demo -- doctor
# 每次 launch 后，用返回的 block_id 执行 inspect 并确认退出码。
python3 "$orch_ctl" launch --profile demo -- workspace --workdir "$remote_repo" --task demo
```

示例中的 `control_block` 取自上一步返回的 `block_id`，`remote_repo` 是 `mydocker` 上的项目绝对路径。对每条 `launch` 都用各自返回的 ID 查看状态；`inspect` 到达等待上限时，原命令会继续运行。

| 路径或参数 | 指向哪里 |
| --- | --- |
| `--workdir` / `worktree create --repo` | `mydocker` 上的绝对路径。代码写入任务在 bootstrap 时把任务 worktree 路径传给 `--workdir`。 |
| `--workspace` / `--task-workspace` | `workspace` 返回的 pod 侧控制工作区。 |
| `shared_artifacts.workspace` | `workspace` 同时返回的 `mydocker` 侧共享目录。跨机器交接 prompt、结果和 `.done` 标记时使用此路径。 |

可以通过 SSH 直接把 prompt 放到共享目录，也可以经 `artifact put` 从 pod 上传，或用 `artifact get` 将共享副本取回 pod。两份内容冲突时，先确认哪份为准，再显式同步。

## 关键代码入口

以下路径相对于 `orchestrate` 仓库。默认安装在 `~/.agents/skills/orchestrate`。

| 职责 | 入口与实现 |
| --- | --- |
| 路由约定 | `SKILL.md`、`scripts/route_contract.py`：声明和校验 `rex-pod` 路由。 |
| Mac 到 pod 的 Rex 接入 | `integrations/rex-mac/supervisor.py` 的 `--bridge-only` 模式管理 `pod.sock`；`rex-cloudcli-unix-bridge.cjs` 和 `rex-cloudcli-ws-proxy.cjs` 在同一目录实现到 pod 的连接。 |
| 客户端与 pod 控制入口 | `scripts/interop.py`：`doctor` 定位 pod；`launch` 定位 Session / Tab 并启动命令 Pane；`authority` 在 pod 校验身份、profile 和写锁；`inspect` 读取 Pane 或回执。 |
| 角色 Pane | `scripts/bootstrap.py`：`cmd_bootstrap`、`create_panes`、`validate_task_workdir`，负责启动和绑定角色、验证工作目录，并可按任务的 `recovery.json` 恢复。 |
| 派发与完成判定 | `scripts/orchestrator.py`：`cmd_shared_workspace` 绑定两侧目录；`cmd_send` / `_send_locked` 发送并监控任务；`cmd_observe` 只读检查现有任务。 |
| SSH 文件与 worktree | `scripts/shared_workspace.py`、`scripts/worktree_runtime.py`：实现共享产物的读写和任务 worktree 的创建、校验。 |
| pod 上的 SSH runner | `integrations/install-pod.sh` 安装入口；`integrations/ssh-runner/` 下的 `ssh-runner`、`ssh-codex-runner` 启动 agent，`ssh-mcp-launcher.js` 和 `ssh-mcp-bridge.js` 为相应进程绑定 SSH 工具。 |
| DAG | `scripts/patterns.py`、`scripts/dag.py`、`scripts/graph_engine.py`：任务模板、依赖与角色分配、调度；`dag run --resume` 复用已验证的轮次。 |
| 回执与清理 | `scripts/control_receipts.py`：归档控制命令结果，仅关闭该命令自己的 Pane。 |
