#Requires AutoHotkey v2.0
#NoTrayIcon
#SingleInstance Force

global moveState := 0
global configPath := A_ScriptDir "\winmove.ini"
global wmSetAlt := DllCall("RegisterWindowMessageW", "WStr", "WinMove_SetAltEnabled", "UInt")
global altEnabled := Integer(IniRead(configPath, "Hotkeys", "AltEnabled", 1)) != 0

OnMessage(wmSetAlt, HandleSetAlt)
ApplyAltState(altEnabled)

HandleSetAlt(wParam, lParam, msg, hwnd) {
    ApplyAltState(wParam != 0)
    return 1
}

ApplyAltState(enabled) {
    global altEnabled
    altEnabled := enabled ? 1 : 0
    if !altEnabled
        SetTimer(MoveWindow, 0)
    Suspend(!altEnabled)
}

~!LButton::
{
    CoordMode("Mouse", "Screen")
    MouseGetPos(&startX, &startY, &hwnd)

    if (!hwnd || WinGetClass("ahk_id " hwnd) == "WorkerW")
        return
    if (WinGetMinMax("ahk_id " hwnd) != 0)
        return

    WinGetPos(&winX, &winY,,, "ahk_id " hwnd)
    global moveState
    moveState := {
        hwnd: hwnd,
        x: winX,
        y: winY,
        startX: startX,
        startY: startY
    }
    SetTimer(MoveWindow, 2)
}

MoveWindow() {
    global moveState

    if (!GetKeyState("LButton", "P") || !WinExist("ahk_id " moveState.hwnd)) {
        SetTimer(MoveWindow, 0)
        return
    }

    if GetKeyState("Escape", "P") {
        SetTimer(MoveWindow, 0)
        WinMove(moveState.x, moveState.y,,, "ahk_id " moveState.hwnd)
        return
    }

    CoordMode("Mouse", "Screen")
    MouseGetPos(&mouseX, &mouseY)
    x := moveState.x + mouseX - moveState.startX
    y := moveState.y + mouseY - moveState.startY
    SetWinDelay(-1)
    WinMove(x, y,,, "ahk_id " moveState.hwnd)
}
