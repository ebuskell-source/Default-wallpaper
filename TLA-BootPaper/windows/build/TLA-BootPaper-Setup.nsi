; TLA BootPaper for Windows - installer (NSIS 3, Unicode).
; Rebuilt for 7.7.0: the earlier .nsi wasn't kept anywhere. The installer is only a wrapper: it unpacks the scripts and
; pictures into its temporary folder and runs install-video.ps1 (64-bit PowerShell, as the admin/SYSTEM running it),
; which does the real installing into C:\ProgramData\WelcomeVideo. Then it adds "Uninstall TLA BootPaper" and its
; "Installed apps" entry (uninstall-video.ps1 removes both). Silent with /S (update.ps1 and Intune run it that way).
; Build: makensis -DVERSION=7.7.0 TLA-BootPaper-Setup.nsi   (src\ next to this file: the contents of the package)

Unicode true
!ifndef VERSION
  !error "Build with -DVERSION=x.y.z"
!endif
!define APP      "TLA BootPaper"
!define COMPANY  "Traditional Learning Academy"
!define UNINSTKEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\TLA BootPaper"

!include "MUI2.nsh"
!include "x64.nsh"
!include "LogicLib.nsh"

Name "${APP}"
Caption "${APP} Setup"
OutFile "TLA-BootPaper-Setup-${VERSION}.exe"
RequestExecutionLevel admin
ShowInstDetails nevershow
ShowUninstDetails nevershow
SetCompressor /SOLID lzma
BrandingText "${COMPANY}"

VIProductVersion "${VERSION}.0"
VIAddVersionKey "CompanyName"     "${COMPANY}"
VIAddVersionKey "FileDescription" "${APP} Setup"
VIAddVersionKey "FileVersion"     "${VERSION}"
VIAddVersionKey "LegalCopyright"  "${COMPANY}"
VIAddVersionKey "ProductName"     "${APP}"
VIAddVersionKey "ProductVersion"  "${VERSION}"

!define MUI_ICON   "app.ico"
!define MUI_UNICON "app.ico"
!define MUI_WELCOMEFINISHPAGE_BITMAP   "modern-wizard.bmp"
!define MUI_UNWELCOMEFINISHPAGE_BITMAP "modern-wizard.bmp"
!define MUI_WELCOMEPAGE_TITLE "Welcome to ${APP}"
!define MUI_WELCOMEPAGE_TEXT "This installs ${APP} ${VERSION}: the TLA intro video when you sign in, the TLA backgrounds, TLA Care and the ${APP} app.$\r$\n$\r$\nClick Install to continue."
!define MUI_ABORTWARNING

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"

; 64-bit PowerShell on 64-bit Windows (this installer is 32-bit: $SYSDIR would be SysWOW64 and its registry the 32-bit view).
Var PS
!macro FindPowerShell
  ${If} ${RunningX64}
    ${DisableX64FSRedirection}
    StrCpy $PS "$WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe"
  ${Else}
    StrCpy $PS "$SYSDIR\WindowsPowerShell\v1.0\powershell.exe"
  ${EndIf}
!macroend

Function .onInit
  ${If} ${RunningX64}
    SetRegView 64
  ${EndIf}
  SetShellVarContext all
  StrCpy $INSTDIR "$APPDATA\WelcomeVideo"   ; (all users: C:\ProgramData\WelcomeVideo)
FunctionEnd

Section "Install"
  InitPluginsDir
  SetOutPath "$PLUGINSDIR\src"
  File /r "src\*.*"
  SetOutPath "$PLUGINSDIR"
  DetailPrint "Installing ${APP} ${VERSION}..."
  !insertmacro FindPowerShell
  nsExec::ExecToLog '"$PS" -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "$PLUGINSDIR\src\install-video.ps1"'
  Pop $0
  ${If} ${RunningX64}
    ${EnableX64FSRedirection}
  ${EndIf}
  ${If} $0 != 0
    DetailPrint "install-video.ps1 failed ($0)."
    SetErrorLevel 1
    IfSilent +2
    MessageBox MB_OK|MB_ICONSTOP "${APP} couldn't be installed (error $0). Please contact helpdesk@schoolathome.ca."
    Abort
  ${EndIf}

  CreateDirectory "$INSTDIR"
  WriteUninstaller "$INSTDIR\Uninstall ${APP}.exe"
  WriteRegStr   HKLM "${UNINSTKEY}" "DisplayName"          "${APP}"
  WriteRegStr   HKLM "${UNINSTKEY}" "DisplayVersion"       "${VERSION}"
  WriteRegStr   HKLM "${UNINSTKEY}" "Publisher"            "${COMPANY}"
  WriteRegStr   HKLM "${UNINSTKEY}" "InstallLocation"      "$INSTDIR"
  WriteRegStr   HKLM "${UNINSTKEY}" "DisplayIcon"          "$INSTDIR\Uninstall ${APP}.exe"
  WriteRegStr   HKLM "${UNINSTKEY}" "UninstallString"      '"$INSTDIR\Uninstall ${APP}.exe"'
  WriteRegStr   HKLM "${UNINSTKEY}" "QuietUninstallString" '"$INSTDIR\Uninstall ${APP}.exe" /S'
  WriteRegDWORD HKLM "${UNINSTKEY}" "NoModify" 1
  WriteRegDWORD HKLM "${UNINSTKEY}" "NoRepair" 1
SectionEnd

Function un.onInit
  ${If} ${RunningX64}
    SetRegView 64
  ${EndIf}
  SetShellVarContext all
FunctionEnd

Section "Uninstall"
  ; The uninstaller runs from a temporary copy, so uninstall-video.ps1 can remove the whole folder, this file included.
  ; Copied out first too, since it deletes the folder it's in.
  InitPluginsDir
  CopyFiles /SILENT "$INSTDIR\uninstall-video.ps1" "$PLUGINSDIR\uninstall-video.ps1"
  !insertmacro FindPowerShell
  nsExec::ExecToLog '"$PS" -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "$PLUGINSDIR\uninstall-video.ps1"'
  Pop $0
  ${If} ${RunningX64}
    ${EnableX64FSRedirection}
  ${EndIf}
  DeleteRegKey HKLM "${UNINSTKEY}"
  Delete "$INSTDIR\Uninstall ${APP}.exe"
  RMDir "$INSTDIR"
SectionEnd
