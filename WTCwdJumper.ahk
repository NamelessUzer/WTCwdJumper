#Requires AutoHotkey v2.0

; 只在 Windows Terminal 激活时生效：在 WT 里按 Ctrl+G
#HotIf WinActive("ahk_exe WindowsTerminal.exe")
^g::
{
    ; 1) 备份剪贴板并清空，避免污染用户数据
    clipSaved := ClipboardAll()
    A_Clipboard := ""

    ; 2) 记住当前 Windows Terminal 窗口句柄，便于稍后精确切回
    wtHwnd := WinExist("A")

    ; 3) 查找 Total Commander 窗口（兼容 64 位和 32 位）
    tcHwnd := WinExist("ahk_exe TOTALCMD64.EXE")
    if !tcHwnd
        tcHwnd := WinExist("ahk_exe TOTALCMD.EXE")
    if !tcHwnd {
        A_Clipboard := clipSaved
        return
    }

    ; 4) 临时切换到 Total Commander 窗口
    WinActivate(tcHwnd)
    if !WinWaitActive(tcHwnd,, 2) {
        A_Clipboard := clipSaved
        return
    }

    ; 5) 向 TC 发送内部命令 cm_CopySrcPathToClip (2029)
    ;    无需用户在 TC 中配置任何快捷键，开箱即用
    ;    WM_USER + 51 = 0x433, wParam = 命令编号
    PostMessage(0x433, 2029, 0, , tcHwnd)
    Sleep(100)

    ; 6) 等待剪贴板中出现路径数据
    if !ClipWait(1) {
        A_Clipboard := clipSaved
        WinActivate(wtHwnd)
        return
    }
    tcPath := Trim(A_Clipboard, " `t`r`n")

    ; 7) 恢复剪贴板原始内容（不污染用户剪贴板）
    A_Clipboard := clipSaved

    ; 8) 切回 Windows Terminal
    WinActivate(wtHwnd)
    if !WinWaitActive(wtHwnd,, 2)
        return

    ; 9) 向当前 shell 注入并执行 Set-Location 命令
    ;    处理路径中可能存在的双引号（PowerShell 双引号转义）
    tcPath := StrReplace(tcPath, '"', '""')
    SendText('Set-Location -LiteralPath "' tcPath '"')
    Send("{Enter}")
}
#HotIf
