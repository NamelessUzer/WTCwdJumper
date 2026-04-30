# WTCwdJumper

**WTCwdJumper** 是一个基于 AutoHotkey 的轻量级工具，用于在 **Windows Terminal** 中，
将当前 shell 的工作目录（CWD）快速对齐到 **当前活动的文件管理器（File Manager）** 所指向的路径。

在最常见的使用场景中，该文件管理器可以是：

- Total Commander
- Directory Opus
- Windows Explorer
- 其他具备“当前活动路径”语义的文件管理器

项目的核心体验是一个 Listary 风格的快捷键行为（默认 `Ctrl + G`）：

> **在 Windows Terminal 内按下 `Ctrl+G`，  
> 当前 shell 立即跳转到你*此刻正在使用*的文件管理器路径。**

---

## 背景与动机

在日常工作中，文件管理器往往是“路径状态的事实来源（source of truth）”，
而终端则是执行操作的上下文。

然而在 Windows 平台上，二者是天然割裂的：

- Windows Terminal 无法感知外部文件管理器的当前路径
- 大多数现有方案只能通过：
  - 新建终端会话
  - 或手动复制 / 粘贴路径
- 这些方式都会破坏当前的交互上下文

**WTCwdJumper** 的目标是打通这条断层：
在不新开 tab、不重置 shell 状态的前提下，
让 Windows Terminal 中的当前工作目录，
始终可以“一键对齐”到当前活动的文件管理器路径。

---

## 灵感来源：Listary 的 Ctrl+G

WTCwdJumper 的核心交互灵感，来源于 **Listary** 中广受键盘效率用户认可的 `Ctrl + G` 行为。

在 Listary 中，`Ctrl + G` 的核心价值并不只是“跳转目录”，而是这一点：

> **在当前工作上下文中，  
> 立刻对齐到“你正在使用的那个文件管理器路径”。**

这是一种“上下文保持”的跳转体验，而不是简单的导航操作。

WTCwdJumper 尝试将这一交互理念引入 **Windows Terminal**：

- 将 *Total Commander* 视为“路径真理源（source of truth）”
- 将 *Windows Terminal* 中的当前 shell 视为“执行上下文”
- 通过一个单一的快捷键（默认 `Ctrl + G`），
  在不创建新会话、不破坏当前状态的前提下，
  让终端的工作目录立即与文件管理器对齐

需要强调的是：  
**WTCwdJumper 并不尝试复刻 Listary 的具体实现**，  
而是借鉴其 *交互哲学*，并将其应用到 terminal / shell 场景中。

这也是本项目坚持以下设计原则的原因：

- 始终作用于 **当前** Windows Terminal tab / pane
- 不引入隐式的全局状态（例如长期占用剪贴板）
- 不强制用户改变已有的 Total Commander 使用习惯

---

## 核心设计思路

WTCwdJumper 明确区分各组件职责：

- **Total Commander**
  - 唯一职责：提供 *当前活动面板路径*
  - 通过用户自定义命令 / 快捷键导出路径
- **AutoHotkey**
  - 唯一职责：在 TC 与 WT 之间进行可靠的“状态桥接”
  - 负责窗口切换、输入注入、状态恢复
- **Windows Terminal**
  - 唯一职责：执行注入的 `Set-Location -LiteralPath` 命令

该项目刻意避免：

- 直接解析 TC 窗口内容
- 依赖不稳定的 COM / UI 自动化
- 使用 `wt -d` 创建新会话代替路径切换

---

## 工作流程（高层）

1. 用户在 **Windows Terminal** 中按下 `Ctrl + G`
2. AutoHotkey 热键被触发（仅在 WT 激活时）
3. AHK 临时切换到 Total Commander
4. 触发 TC 中用户定义的“复制当前活动面板路径”命令
5. AHK 捕获路径（临时使用剪贴板或等效中介）
6. 自动恢复剪贴板原始内容
7. AHK 切回 Windows Terminal
8. 向当前 shell 注入并执行：

```powershell
Set-Location -LiteralPath "<TC 当前路径>"