#Requires AutoHotkey v2.0
#SingleInstance Force

Persistent()

global childPids := []
global startupShortcut := A_Startup "\WinMove.ahk.lnk"
global configPath := A_ScriptDir "\winmove.ini"
global iconPath := A_ScriptDir "\assets\winmove.ico"
global logoPath := A_ScriptDir "\assets\winmove.png"
global wmSetAlt := DllCall("RegisterWindowMessageW", "WStr", "WinMove_SetAltEnabled", "UInt")
global altHotkeysEnabled := Integer(IniRead(configPath, "Hotkeys", "AltEnabled", 1)) != 0
global altMenuLabel := "Raccourcis Alt (fenêtres / bureaux)"
global appGui := 0
global startupCheckbox := 0
global altCheckbox := 0
global altStatusBadge := 0

OnExit(StopChildren)

if FileExist(iconPath)
    TraySetIcon(iconPath)

; Menu de la zone de notification : fenêtre de présentation en premier
A_TrayMenu.Delete()
A_TrayMenu.Add("Ouvrir WinMove", ShowAppWindow)
if FileExist(iconPath)
    A_TrayMenu.SetIcon("Ouvrir WinMove", iconPath)
A_TrayMenu.Default := "Ouvrir WinMove"
A_TrayMenu.ClickCount := 1
A_TrayMenu.Add()
A_TrayMenu.Add(altMenuLabel, ToggleAltFromTray)
A_TrayMenu.Add()
A_TrayMenu.Add("Redémarrer", ReloadApp)
A_TrayMenu.Add("Quitter", QuitApp)

SyncAltUi()

for scriptName in ["winMove.ahk", "winResize.ahk", "control_keys.ahk"] {
    scriptPath := A_ScriptDir "\" scriptName
    if !FileExist(scriptPath)
        throw Error("Script introuvable : " scriptPath)

    Run('"' A_AhkPath '" "' scriptPath '"', A_ScriptDir, "Hide", &childPid)
    childPids.Push(childPid)
}

if (A_Args.Length > 0 && A_Args[1] == "--show")
    ShowAppWindow()

ShowAppWindow(*) {
    global appGui, startupCheckbox, startupShortcut

    if !IsObject(appGui)
        CreateAppWindow()

    startupCheckbox.Value := FileExist(startupShortcut) ? 1 : 0
    SyncAltUi()
    appGui.Show("w796 h576")
    WinActivate("ahk_id " appGui.Hwnd)
}

CreateAppWindow() {
    global appGui, startupCheckbox, altCheckbox, altStatusBadge, iconPath, logoPath

    winW := 796
    headerH := 116
    bodyTop := headerH + 3
    footerTop := 508
    footerH := 68

    appGui := Gui("-Resize +MinimizeBox -MaximizeBox", "WinMove")
    appGui.MarginX := 0
    appGui.MarginY := 0
    ; Fond du hero pour que la transparence du logo PNG se fonde proprement
    appGui.BackColor := "0F172A"

    ; --- EN-TÊTE DE PRÉSENTATION ---
    if FileExist(logoPath)
        appGui.Add("Pic", "x28 y25 w66 h66 BackgroundTrans", logoPath)

    appGui.SetFont("s20 Bold", "Segoe UI")
    appGui.Add("Text", "x110 y20 w140 h34 cF8FAFC Background0F172A", "WinMove")

    appGui.SetFont("s8.5 Bold", "Segoe UI")
    appGui.Add("Text", "x242 y28 w76 h22 c86EFAC Background14532D +0x200 Center", "●  Actif")
    altStatusBadge := appGui.Add("Text", "x326 y28 w112 h22 cFDE68A Background78350F +0x200 Center", "Alt désactivé")

    appGui.SetFont("s10 Norm", "Segoe UI")
    appGui.Add("Text", "x110 y56 w656 h22 cCBD5E1 Background0F172A",
        "Pilotez vos fenêtres et vos bureaux virtuels Windows avec fluidité, au clavier comme à la souris.")

    appGui.SetFont("s8.5 Norm", "Segoe UI")
    appGui.Add("Text", "x110 y81 w656 h20 c94A3B8 Background0F172A",
        "Déplacement libre   •   Redimensionnement rapide   •   Multi-écrans intelligent   •   Raccourcis CapsLock")

    ; Bandeau d'accentuation
    appGui.Add("Text", "x0 y" headerH " w" winW " h3 Background4F46E5 Disabled")

    ; --- CORPS PRINCIPAL (SURFACE CLAIRE + CARTES) ---
    appGui.Add("Text", "x0 y" bodyTop " w" winW " h" (footerTop - bodyTop) " BackgroundF1F5F9 Disabled")

    ; Colonne gauche (x = 22, w = 368)
    AddCard(appGui, 22, 137, 368, 158, "4F46E5", "Gestion des fenêtres",
        "Déplacez ou redimensionnez sans viser la barre de titre.", [
        ["Alt + Clic gauche", "Déplacer la fenêtre sous le curseur"],
        ["Alt + Clic droit", "Redimensionner la fenêtre"],
        ["Échap (en glissant)", "Annuler et replacer la fenêtre"]
    ])

    AddCard(appGui, 22, 311, 368, 180, "7C3AED", "Navigation & édition (CapsLock)",
        "Gardez les mains au centre du clavier.", [
        ["CapsLock + H / N / J / K", "Flèches ↑ / ↓ / ← / →"],
        ["CapsLock + U / I", "Entrée / Retour arrière"],
        ["CapsLock + W / Q", "Onglet suivant / Fermer l'onglet"],
        ["CapsLock + S", "Enregistrer (Ctrl + S)"]
    ])

    ; Colonne droite (x = 406, w = 368)
    AddCard(appGui, 406, 137, 368, 232, "0284C7", "Bureaux virtuels",
        "Naviguez instantanément entre vos espaces de travail.", [
        ["CapsLock + 1 à 9", "Aller au bureau correspondant"],
        ["CapsLock + Alt + 1 à 9", "Envoyer la fenêtre active"],
        ["CapsLock + = / -", "Bureau suivant / précédent"],
        ["Bord gauche / droit", "Pousser la souris (bords extérieurs)"],
        ["CapsLock + Clic droit", "Menu bureaux (barre de titre)"]
    ])

    AddInfoCard(appGui, 406, 385, 368, 106, "0D9488", "Fonctionnement discret",
        "WinMove reste actif dans la zone de notification. Fermer cette fenêtre la masque sans interrompre vos raccourcis. Le changement de bureau à la souris s'adapte automatiquement à vos écrans.")

    ; --- PIED DE PAGE ---
    appGui.Add("Text", "x0 y" footerTop " w" winW " h1 BackgroundCBD5E1 Disabled")
    appGui.Add("Text", "x0 y" (footerTop + 1) " w" winW " h" (footerH - 1) " BackgroundFFFFFF Disabled")

    appGui.SetFont("s9.5 Norm", "Segoe UI")
    altCheckbox := appGui.Add("Checkbox", "x24 y" (footerTop + 12) " w450 h22 c1E293B BackgroundFFFFFF",
        "Activer les raccourcis basés sur Alt (Alt + clic, Alt + 1 à 9)")
    altCheckbox.OnEvent("Click", ToggleAltFromWindow)

    startupCheckbox := appGui.Add("Checkbox", "x24 y" (footerTop + 37) " w450 h22 c1E293B BackgroundFFFFFF",
        "Lancer automatiquement au démarrage de Windows")
    startupCheckbox.OnEvent("Click", ToggleStartup)

    appGui.SetFont("s9 Norm", "Segoe UI")
    reloadBtn := appGui.Add("Button", "x492 y" (footerTop + 19) " w94 h30", "Redémarrer")
    reloadBtn.OnEvent("Click", ReloadApp)

    hideBtn := appGui.Add("Button", "x594 y" (footerTop + 19) " w86 h30", "Masquer")
    hideBtn.OnEvent("Click", (*) => HideAppWindow(appGui))

    quitBtn := appGui.Add("Button", "x688 y" (footerTop + 19) " w84 h30", "Quitter")
    quitBtn.OnEvent("Click", QuitApp)

    appGui.OnEvent("Close", HideAppWindow)
    appGui.OnEvent("Escape", HideAppWindow)

    ApplyWindowIcon(appGui.Hwnd, iconPath)
    ApplyWindowChrome(appGui.Hwnd)
    SyncAltUi()
}

AddCard(guiObj, x, y, w, h, accentHex, title, subtitle, rows) {
    ; Bordure subtile + fond blanc
    guiObj.Add("Text", "x" (x - 1) " y" (y - 1) " w" (w + 2) " h" (h + 2) " BackgroundCBD5E1 Disabled")
    guiObj.Add("Text", "x" x " y" y " w" w " h" h " BackgroundFFFFFF Disabled")
    guiObj.Add("Text", "x" x " y" y " w" w " h3 Background" accentHex " Disabled")

    guiObj.SetFont("s10.5 Bold", "Segoe UI")
    guiObj.Add("Text", "x" (x + 16) " y" (y + 13) " w" (w - 32) " h20 c0F172A BackgroundFFFFFF +0x80", title)

    guiObj.SetFont("s8.5 Norm", "Segoe UI")
    guiObj.Add("Text", "x" (x + 16) " y" (y + 34) " w" (w - 32) " h18 c64748B BackgroundFFFFFF +0x80", subtitle)

    rowY := y + 60
    badgeW := 142
    descX := x + 16 + badgeW + 10
    descW := w - 32 - badgeW - 10

    for row in rows {
        guiObj.SetFont("s8.5 Bold", "Segoe UI")
        guiObj.Add("Text", "x" (x + 16) " y" rowY " w" badgeW " h22 c3730A3 BackgroundEEF2FF +0x200 +0x80 Center", row[1])

        guiObj.SetFont("s9 Norm", "Segoe UI")
        guiObj.Add("Text", "x" descX " y" rowY " w" descW " h22 c334155 BackgroundFFFFFF +0x200 +0x80", row[2])
        rowY += 30
    }
}

AddInfoCard(guiObj, x, y, w, h, accentHex, title, bodyText) {
    guiObj.Add("Text", "x" (x - 1) " y" (y - 1) " w" (w + 2) " h" (h + 2) " BackgroundCBD5E1 Disabled")
    guiObj.Add("Text", "x" x " y" y " w" w " h" h " BackgroundFFFFFF Disabled")
    guiObj.Add("Text", "x" x " y" y " w" w " h3 Background" accentHex " Disabled")

    guiObj.SetFont("s10 Bold", "Segoe UI")
    guiObj.Add("Text", "x" (x + 16) " y" (y + 12) " w" (w - 32) " h20 c0F172A BackgroundFFFFFF +0x80", title)

    guiObj.SetFont("s8.5 Norm", "Segoe UI")
    guiObj.Add("Text", "x" (x + 16) " y" (y + 36) " w" (w - 32) " h" (h - 46) " c475569 BackgroundFFFFFF +0x80", bodyText)
}

ApplyWindowIcon(hwnd, icoFile) {
    if !FileExist(icoFile)
        return
    hIconSmall := DllCall("LoadImageW", "Ptr", 0, "WStr", icoFile, "UInt", 1, "Int", 16, "Int", 16, "UInt", 0x10, "Ptr")
    hIconBig := DllCall("LoadImageW", "Ptr", 0, "WStr", icoFile, "UInt", 1, "Int", 48, "Int", 48, "UInt", 0x10, "Ptr")
    if hIconSmall
        SendMessage(0x0080, 0, hIconSmall, hwnd)
    if hIconBig
        SendMessage(0x0080, 1, hIconBig, hwnd)
}

ApplyWindowChrome(hwnd) {
    try {
        darkMode := Buffer(4, 0)
        NumPut("Int", 1, darkMode, 0)
        DllCall("dwmapi\DwmSetWindowAttribute", "Ptr", hwnd, "UInt", 20, "Ptr", darkMode, "UInt", 4)

        captionColor := Buffer(4, 0)
        NumPut("UInt", 0x002A170F, captionColor, 0)
        DllCall("dwmapi\DwmSetWindowAttribute", "Ptr", hwnd, "UInt", 35, "Ptr", captionColor, "UInt", 4)

        textColor := Buffer(4, 0)
        NumPut("UInt", 0x00FCFAF8, textColor, 0)
        DllCall("dwmapi\DwmSetWindowAttribute", "Ptr", hwnd, "UInt", 36, "Ptr", textColor, "UInt", 4)
    }
}

HideAppWindow(guiObj, *) {
    guiObj.Hide()
}

ToggleAltFromTray(*) {
    global altHotkeysEnabled
    SetAltHotkeysEnabled(!altHotkeysEnabled, true)
}

ToggleAltFromWindow(control, *) {
    SetAltHotkeysEnabled(control.Value != 0, false)
}

SetAltHotkeysEnabled(enabled, showTooltip := false) {
    global altHotkeysEnabled, configPath

    altHotkeysEnabled := enabled ? true : false
    try IniWrite(altHotkeysEnabled ? 1 : 0, configPath, "Hotkeys", "AltEnabled")
    BroadcastAltState(altHotkeysEnabled)
    SyncAltUi()

    if showTooltip {
        ToolTip(altHotkeysEnabled ? "WinMove : raccourcis Alt activés" : "WinMove : raccourcis Alt désactivés")
        SetTimer(() => ToolTip(), -1200)
    }
}

BroadcastAltState(enabled) {
    global childPids, wmSetAlt

    prevHidden := DetectHiddenWindows(true)
    for childPid in childPids {
        if (hwnd := WinExist("ahk_pid " childPid " ahk_class AutoHotkey"))
            PostMessage(wmSetAlt, enabled ? 1 : 0, 0, , "ahk_id " hwnd)
    }
    DetectHiddenWindows(prevHidden)
}

SyncAltUi() {
    global altHotkeysEnabled, altMenuLabel, altCheckbox, altStatusBadge

    if altHotkeysEnabled
        A_TrayMenu.Check(altMenuLabel)
    else
        A_TrayMenu.Uncheck(altMenuLabel)

    A_IconTip := altHotkeysEnabled
        ? "WinMove — Fenêtres & Bureaux virtuels"
        : "WinMove — Raccourcis Alt désactivés"

    if IsObject(altCheckbox)
        altCheckbox.Value := altHotkeysEnabled ? 1 : 0
    if IsObject(altStatusBadge)
        altStatusBadge.Visible := !altHotkeysEnabled
}

ToggleStartup(control, *) {
    global startupShortcut, startupCheckbox, iconPath

    try {
        if (control.Value) {
            if !FileExist(startupShortcut) {
                FileCreateShortcut(
                    A_AhkPath,
                    startupShortcut,
                    A_ScriptDir,
                    '"' A_ScriptFullPath '"',
                    "WinMove — Fenêtres & Bureaux virtuels",
                    FileExist(iconPath) ? iconPath : ""
                )
            }
        } else if FileExist(startupShortcut) {
            FileDelete(startupShortcut)
        }
    } catch as err {
        MsgBox("Impossible de modifier le lancement au démarrage :`n" err.Message, "WinMove", "Iconx")
    }

    startupCheckbox.Value := FileExist(startupShortcut) ? 1 : 0
}

ReloadApp(*) {
    Reload()
}

QuitApp(*) {
    ExitApp()
}

StopChildren(*) {
    global childPids

    for childPid in childPids {
        if ProcessExist(childPid)
            ProcessClose(childPid)
    }
}
