# Rex 快捷键速查

配置：`~/.config/rex/init.lua`
数字键按 Rex App 已连接的 Session 顺序编号；本机映射文件会随 Session 变化刷新。

> 应用内 Settings → Shortcuts 的录制结果优先级最高，其次才是 init.lua。

## 高频操作

| 快捷键 | 功能 |
|---|---|
| `cmd+1…9` | 跳到 Mac → server → pod 的第 1…9 个 Session |
| `alt+cmd+1…9` | 跳到当前 Session 中第 1…9 个 Tab |
| `shift+cmd+p` | 命令面板 |
| `shift+cmd+k` | Session 选择器 |
| `cmd+k` | 清空当前终端（不是切换 Session） |
| `cmd+n` | 新 Session |
| `cmd+t` | 新 Tab |
| `cmd+d` | 向右分屏 |
| `shift+cmd+d` | 向下分屏 |
| `ctrl+方向键` / `ctrl+h/j/k/l` | 按方向切换 Pane / 向左、下、上、右切换 Pane |
| `alt+方向键` | 按方向调整 Pane 大小，每次 5 |
| `alt+cmd+方向键` | 按方向切换 Pane |
| `cmd+[` / `cmd+]` | 上一个 / 下一个 Pane |
| `shift+cmd+enter` | 当前 Pane 缩放 / 还原 |
| `cmd+w` | 关闭 Pane → Tab → Window |
| `shift+cmd+t` | 恢复最近关闭的 Pane |
| `ctrl+tab` / `ctrl+shift+tab` | 下一个 / 上一个 Tab |
| `cmd+f` | 搜索终端 |
| `cmd+up` / `cmd+down` | 上一条 / 下一条 Prompt |
| `shift+cmd+c` | Copy Mode |
| `cmd+p` | Go to Anything |
| `cmd+,` | 设置 |
| `cmd+/` | 侧栏 |
| `cmd+.` | Activity |

每个主机内按 Rex 的 Session 列表顺序编号。新建、关闭或重排 Session 后，数字会按新顺序计算。没有对应位置时不切换；某台主机查询失败时不会跳到其他主机充数。

当前映射可查看 `~/.cache/rex-session-shortcuts/sessions.json`。只新建当前 Session 内的 Tab 时，用 `⌥⌘数字` 或反引号前缀的数字键。

## 反引号前缀

先按一次反引号，再按表里的键。连按两次反引号可输入一个普通反引号。直接按 `Ctrl+方向键` 或 `Ctrl+H/J/K/L` 可切换 Pane，即使终端正在运行 Agent。清屏使用 `⌘K`；裸 `Ctrl+A` 和 `Ctrl+B` 仍交给终端。`⌘数字` / `⌥⌘数字` 独立于前缀。

| 前缀后按 | Pane 与布局 |
|---|---|
| `-` 或 `"` | 向下分屏 |
| `_`、`%` 或 `\` | 向右分屏 |
| `Alt+-` / `Alt+_` | 向上 / 向左分屏 |
| `h/j/k/l` | 按方向聚焦 Pane |
| `o` / `;` / `q` | 下一个 Pane / 上一个 Pane / Pane 选择器 |
| 方向键 | 按方向调整 Pane 大小，每次 1 |
| `Shift+方向键` | 向对应方向移动 Pane |
| `<` / `>`（也可 `{` / `}`） | 向上 / 下移动 Pane；Rex 按布局方向移动 |
| `z` 或 `+` | 切换 Pane 缩放 |
| `Space` | 平衡当前布局 |
| `!` / `@` | 把 Pane 移到新 Tab / 选择已有 Tab |
| `T` | 重命名 Pane |
| `R` | 进入连续切换模式：`h/j/k/l` 或方向键聚焦，`Ctrl+h/l` 切 Tab；`Enter` / `Esc` 退出 |

| 前缀后按 | Tab 与 Session |
|---|---|
| `c` / `,` | 新建 / 重命名 Tab |
| `1…9` / `0` | 跳到第 1…9 / 第 10 个 Tab |
| `Ctrl+h/l` 或 `Alt+p/n` | 上一个 / 下一个 Tab |
| `Ctrl+Shift+h/l` | 向前 / 后移动当前 Tab |
| `Ctrl+c` | 新建 Session |
| `Ctrl+f`、`s` 或 `w` | Session 选择器 |
| `Shift+Tab` / `$` | 上一个 Session / 重命名 Session |
| `e` / `r` | 打开 Rex 设置 / 重载键位配置 |
| `Alt+Shift+h/l` | 把 Tab 移到上一个 / 下一个 Session |
| `Alt+w` / `Alt+u` | 把 Tab 移到新 App 窗口 / 恢复刚关闭的 Session |

| 前缀后按 | 确认后关闭 |
|---|---|
| `x` | 当前 Pane；最后一个 Pane 也可关闭，空 Tab 移除，Session 保留 |
| `&` 或 `X` | 当前 Tab |
| `Alt+x` / `Alt+X` | 其他 Pane / 其他 Tab |
| `D` | 当前 Session（Rex 扩展） |

这些关闭快捷键先进入确认模式；按 `y` 执行，`n`、`Esc` 或 `Enter` 取消。

| 前缀后按 | 复制、浮动与显示 |
|---|---|
| `Enter` 或 `[` | 进入 Rex Copy Mode |
| `]` | 粘贴 Mac 剪贴板 |
| `Ctrl+a` / `Ctrl+b` | 把该按键原样发给终端，例如内层的 tmux |
| `Alt+f` / `Alt+F` | 浮动当前 Pane / 新建浮动 Pane |
| `Alt+z` / `Alt+Z` | 收起当前 / 全部浮动 Pane |
| `b` | 显示 / 隐藏侧栏 |

tmux 的 `Space` 会轮换布局，Rex 在这里平衡已有分屏。tmux 的 `Tab` 回到最后使用的窗口，Rex 没有同范围的等价动作，保留 `Ctrl+h/l` 前后切换。

## 主题

当前深色主题：Everforest Dark Soft（从本机 Ghostty 主题导入）。
Rex 设置路径：Settings → Themes → Dark Mode。
Rex 可直接导入 Ghostty theme 或 iTerm color 文件。
