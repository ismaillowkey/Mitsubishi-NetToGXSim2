; ==============================================================================
; NSIS Script: NetToGXSim2 Installer
; Version: 0.7.0
; Developed by: Ismail Lowkey
; ==============================================================================

!include "MUI2.nsh"
!include "FileFunc.nsh"

; --------------------------------------------------
; General Definitions
; --------------------------------------------------
!define PRODUCT_NAME "NetToGXSim2 by Ismail Lowkey"
!define PRODUCT_SHORT_NAME "NetToGXSim2"
!define PRODUCT_VERSION "0.7.0"
!define PRODUCT_PUBLISHER "Ismail Lowkey"
!define MAIN_EXE "NetToGXSim2.Wpf.exe"
!define REG_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\NetToGXSim2"
!define OLD_REG_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\GX2Bridge"
!define OPC_PROGID "NetToGXSim2.OPCServer.DA"
!define OPC_CLSID "{D593E2B8-8E3A-4F66-9E4B-8E62C8894DA1}"
!define OPC_DESC "NetToGXSim2 Mitsubishi GX Simulator 2 OPC DA Server"

Name "${PRODUCT_NAME}"
OutFile "Setup_NetToGXSim2_v${PRODUCT_VERSION}.exe"
InstallDir "$PROGRAMFILES32\MELSOFT\NetToGXSim2"
InstallDirRegKey HKLM "${REG_KEY}" "InstallLocation"
RequestExecutionLevel admin
Unicode True
SetCompressor /SOLID lzma

; --------------------------------------------------
; Interface Settings & Branding
; --------------------------------------------------
!define MUI_ABORTWARNING
!define MUI_ICON "src\NetToGXSim2.Wpf\Resources\app_icon.ico"
!define MUI_UNICON "src\NetToGXSim2.Wpf\Resources\app_icon.ico"
BrandingText "${PRODUCT_NAME} v${PRODUCT_VERSION}"

; --------------------------------------------------
; Installer Pages
; --------------------------------------------------
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_RUN "$INSTDIR\${MAIN_EXE}"
!define MUI_FINISHPAGE_RUN_TEXT "Launch ${PRODUCT_SHORT_NAME} now"
!insertmacro MUI_PAGE_FINISH

; --------------------------------------------------
; Uninstaller Pages
; --------------------------------------------------
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_UNPAGE_FINISH

; --------------------------------------------------
; Languages
; --------------------------------------------------
!insertmacro MUI_LANGUAGE "English"

; --------------------------------------------------
; Installer Section
; --------------------------------------------------
Section "MainSection" SEC01
    ; Clean up old legacy shortcuts and registry keys if upgrading
    Delete "$SMPROGRAMS\MELSOFT NetToGXSim\NetToGXSim2\GX2 Bridge.lnk"
    Delete "$SMPROGRAMS\MELSOFT NetToGXSim\NetToGXSim2\GX2Bridge.lnk"
    Delete "$SMPROGRAMS\MELSOFT NetToGXSim\GX2 Bridge.lnk"
    Delete "$SMPROGRAMS\MELSOFT NetToGXSim\GX2Bridge.lnk"
    Delete "$DESKTOP\GX2 Bridge.lnk"
    Delete "$DESKTOP\GX2Bridge.lnk"
    DeleteRegKey HKLM "${OLD_REG_KEY}"

    SetOutPath "$INSTDIR"
    SetOverwrite on

    ; Copy application files from publish directory
    File /r "publish\*.*"

    ; Also copy application icon
    CreateDirectory "$INSTDIR\Resources"
    File /oname=Resources\app_icon.ico "src\NetToGXSim2.Wpf\Resources\app_icon.ico"

    ; Create Uninstaller
    WriteUninstaller "$INSTDIR\Uninstall.exe"

    ; ----------------------------------------------
    ; Start Menu Shortcuts
    ; ----------------------------------------------
    CreateDirectory "$SMPROGRAMS\MELSOFT NetToGXSim\NetToGXSim2"
    CreateShortcut "$SMPROGRAMS\MELSOFT NetToGXSim\NetToGXSim2\NetToGXSim2.lnk" "$INSTDIR\${MAIN_EXE}" "" "$INSTDIR\Resources\app_icon.ico" 0
    CreateShortcut "$SMPROGRAMS\MELSOFT NetToGXSim\NetToGXSim2\Uninstall.lnk" "$INSTDIR\Uninstall.exe" "" "$INSTDIR\Uninstall.exe" 0

    ; Desktop Shortcut
    CreateShortcut "$DESKTOP\NetToGXSim2.lnk" "$INSTDIR\${MAIN_EXE}" "" "$INSTDIR\Resources\app_icon.ico" 0

    ; ----------------------------------------------
    ; Registry Entries for Add/Remove Programs
    ; ----------------------------------------------
    WriteRegStr HKLM "${REG_KEY}" "DisplayName" "${PRODUCT_NAME}"
    WriteRegStr HKLM "${REG_KEY}" "DisplayVersion" "${PRODUCT_VERSION}"
    WriteRegStr HKLM "${REG_KEY}" "Publisher" "${PRODUCT_PUBLISHER}"
    WriteRegStr HKLM "${REG_KEY}" "DisplayIcon" "$INSTDIR\Resources\app_icon.ico,0"
    WriteRegStr HKLM "${REG_KEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
    WriteRegStr HKLM "${REG_KEY}" "QuietUninstallString" '"$INSTDIR\Uninstall.exe" /S'
    WriteRegStr HKLM "${REG_KEY}" "InstallLocation" "$INSTDIR"
    WriteRegDWORD HKLM "${REG_KEY}" "NoModify" 1
    WriteRegDWORD HKLM "${REG_KEY}" "NoRepair" 1

    ; Estimate install size in KB
    ${GetSize} "$INSTDIR" "/S=0K" $0 $1 $2
    IntFmt $0 "0x%08X" $0
    WriteRegDWORD HKLM "${REG_KEY}" "EstimatedSize" "$0"

    ; ----------------------------------------------
    ; Register OPC DA Server in 32-bit and 64-bit Registry
    ; ----------------------------------------------
    SetRegView 32
    WriteRegStr HKLM "Software\Classes\${OPC_PROGID}" "" "${OPC_DESC}"
    WriteRegStr HKLM "Software\Classes\${OPC_PROGID}\CLSID" "" "${OPC_CLSID}"
    WriteRegStr HKLM "Software\Classes\${OPC_PROGID}\OPC" "" ""
    WriteRegStr HKLM "Software\Classes\CLSID\${OPC_CLSID}" "" "${OPC_DESC}"
    WriteRegStr HKLM "Software\Classes\CLSID\${OPC_CLSID}" "AppID" "${OPC_CLSID}"
    WriteRegStr HKLM "Software\Classes\CLSID\${OPC_CLSID}\ProgID" "" "${OPC_PROGID}"
    WriteRegStr HKLM "Software\Classes\CLSID\${OPC_CLSID}\LocalServer32" "" '"$INSTDIR\${MAIN_EXE}"'
    WriteRegStr HKLM "Software\Classes\CLSID\${OPC_CLSID}\Implemented Categories\{63D5F432-CFE4-11d1-B2C8-0060083BA1FB}" "" ""
    WriteRegStr HKLM "Software\Classes\CLSID\${OPC_CLSID}\Implemented Categories\{63D5F430-CFE4-11d1-B2C8-0060083BA1FB}" "" ""
    WriteRegStr HKLM "Software\Classes\CLSID\${OPC_CLSID}\Implemented Categories\{CC54E38A-DB8C-11d2-AB76-00805F77D1E1}" "" ""
    WriteRegStr HKLM "Software\Classes\CLSID\${OPC_CLSID}\Implemented Categories\{63AE88B3-2331-11d1-B3E6-0060975CE62B}" "" ""
    WriteRegStr HKLM "Software\Classes\CLSID\${OPC_CLSID}\Implemented Categories\{63AE88B2-2331-11d1-B3E6-0060975CE62B}" "" ""
    WriteRegStr HKLM "Software\Classes\CLSID\${OPC_CLSID}\Implemented Categories\{CC603642-66D7-48f1-B69A-B625E73652D7}" "" ""
    WriteRegStr HKLM "Software\Classes\AppID\${OPC_CLSID}" "" "${OPC_DESC}"
    WriteRegDWORD HKLM "Software\Classes\AppID\${OPC_CLSID}" "AuthenticationLevel" 1
    WriteRegStr HKLM "Software\Classes\AppID\${OPC_CLSID}" "RunAs" "Interactive User"

    SetRegView 64
    WriteRegStr HKLM "Software\Classes\${OPC_PROGID}" "" "${OPC_DESC}"
    WriteRegStr HKLM "Software\Classes\${OPC_PROGID}\CLSID" "" "${OPC_CLSID}"
    WriteRegStr HKLM "Software\Classes\${OPC_PROGID}\OPC" "" ""
    WriteRegStr HKLM "Software\Classes\CLSID\${OPC_CLSID}" "" "${OPC_DESC}"
    WriteRegStr HKLM "Software\Classes\CLSID\${OPC_CLSID}" "AppID" "${OPC_CLSID}"
    WriteRegStr HKLM "Software\Classes\CLSID\${OPC_CLSID}\ProgID" "" "${OPC_PROGID}"
    WriteRegStr HKLM "Software\Classes\CLSID\${OPC_CLSID}\LocalServer32" "" '"$INSTDIR\${MAIN_EXE}"'
    WriteRegStr HKLM "Software\Classes\CLSID\${OPC_CLSID}\Implemented Categories\{63D5F432-CFE4-11d1-B2C8-0060083BA1FB}" "" ""
    WriteRegStr HKLM "Software\Classes\CLSID\${OPC_CLSID}\Implemented Categories\{63D5F430-CFE4-11d1-B2C8-0060083BA1FB}" "" ""
    WriteRegStr HKLM "Software\Classes\CLSID\${OPC_CLSID}\Implemented Categories\{CC54E38A-DB8C-11d2-AB76-00805F77D1E1}" "" ""
    WriteRegStr HKLM "Software\Classes\CLSID\${OPC_CLSID}\Implemented Categories\{63AE88B3-2331-11d1-B3E6-0060975CE62B}" "" ""
    WriteRegStr HKLM "Software\Classes\CLSID\${OPC_CLSID}\Implemented Categories\{63AE88B2-2331-11d1-B3E6-0060975CE62B}" "" ""
    WriteRegStr HKLM "Software\Classes\CLSID\${OPC_CLSID}\Implemented Categories\{CC603642-66D7-48f1-B69A-B625E73652D7}" "" ""
    WriteRegStr HKLM "Software\Classes\AppID\${OPC_CLSID}" "" "${OPC_DESC}"
    WriteRegDWORD HKLM "Software\Classes\AppID\${OPC_CLSID}" "AuthenticationLevel" 1
    WriteRegStr HKLM "Software\Classes\AppID\${OPC_CLSID}" "RunAs" "Interactive User"

    ; Notify Windows Explorer to refresh icon cache immediately
    System::Call 'shell32.dll::SHChangeNotify(i, i, i, i) v (0x08000000, 0, 0, 0)'
SectionEnd

; --------------------------------------------------
; Uninstaller Section
; --------------------------------------------------
Section "Uninstall"
    ; Terminate running instance if open
    ExecWait 'taskkill /F /IM ${MAIN_EXE}'

    ; Remove Shortcuts
    Delete "$DESKTOP\NetToGXSim2.lnk"
    Delete "$DESKTOP\GX2 Bridge.lnk"
    Delete "$SMPROGRAMS\MELSOFT NetToGXSim\NetToGXSim2\NetToGXSim2.lnk"
    Delete "$SMPROGRAMS\MELSOFT NetToGXSim\NetToGXSim2\GX2 Bridge.lnk"
    Delete "$SMPROGRAMS\MELSOFT NetToGXSim\NetToGXSim2\Uninstall.lnk"
    RMDir "$SMPROGRAMS\MELSOFT NetToGXSim\NetToGXSim2"
    RMDir "$SMPROGRAMS\MELSOFT NetToGXSim"

    ; Remove Installed Files
    Delete "$INSTDIR\Resources\app_icon.ico"
    RMDir "$INSTDIR\Resources"
    Delete "$INSTDIR\*.*"
    RMDir "$INSTDIR"

    ; Remove Registry Keys
    DeleteRegKey HKLM "${REG_KEY}"
    DeleteRegKey HKLM "${OLD_REG_KEY}"

    ; Remove OPC DA Server Registry Keys
    SetRegView 32
    DeleteRegKey HKLM "Software\Classes\${OPC_PROGID}"
    DeleteRegKey HKLM "Software\Classes\CLSID\${OPC_CLSID}"
    DeleteRegKey HKLM "Software\Classes\AppID\${OPC_CLSID}"
    DeleteRegKey HKLM "Software\Classes\AppID\${MAIN_EXE}"

    SetRegView 64
    DeleteRegKey HKLM "Software\Classes\${OPC_PROGID}"
    DeleteRegKey HKLM "Software\Classes\CLSID\${OPC_CLSID}"
    DeleteRegKey HKLM "Software\Classes\AppID\${OPC_CLSID}"
    DeleteRegKey HKLM "Software\Classes\AppID\${MAIN_EXE}"

    ; Refresh icon cache on uninstall
    System::Call 'shell32.dll::SHChangeNotify(i, i, i, i) v (0x08000000, 0, 0, 0)'
SectionEnd
