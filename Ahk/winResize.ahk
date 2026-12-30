#Requires AutoHotkey v2.0
#NoTrayIcon
#SingleInstance Force

global resizeState := 0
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
        SetTimer(ResizeWindow, 0)
    Suspend(!altEnabled)
}

~Alt & RButton::
{
    CoordMode("Mouse", "Screen")
    MouseGetPos(&startX, &startY, &hwnd)

    if (!hwnd || WinGetClass("ahk_id " hwnd) == "WorkerW")
        return
    if (WinGetMinMax("ahk_id " hwnd) != 0)
        return

    WinGetPos(&winX, &winY, &winW, &winH, "ahk_id " hwnd)
    global resizeState
    resizeState := {
        hwnd: hwnd,
        x: winX,
        y: winY,
        width: winW,
        height: winH,
        startX: startX,
        startY: startY
    }
    SetTimer(ResizeWindow, 10)
}

ResizeWindow() {
    global resizeState

    if (!GetKeyState("RButton", "P") || !WinExist("ahk_id " resizeState.hwnd)) {
        SetTimer(ResizeWindow, 0)
        return
    }

    CoordMode("Mouse", "Screen")
    MouseGetPos(&mouseX, &mouseY)
    width := Max(100, resizeState.width + mouseX - resizeState.startX)
    height := Max(60, resizeState.height + mouseY - resizeState.startY)
    WinMove(resizeState.x, resizeState.y, width, height, "ahk_id " resizeState.hwnd)
}
