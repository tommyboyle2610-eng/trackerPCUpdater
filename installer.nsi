; Second Life UK Tracker installer. build.js runs this and passes in VERSION.
; Rebuilt around the patched 1.0.1 Tauri program, following Tauri's default
; per-user NSIS layout so it upgrades an existing 1.0.1 install in place.
Unicode true
SetCompressor /SOLID lzma
!include "MUI2.nsh"
!include "FileFunc.nsh"
!include "WordFunc.nsh"

!define PRODUCTNAME "Second Life UK Tracker"
!define MANUFACTURER "secondlifeuk"
!define MAINBINARY "second-life-uk-tracker.exe"
!define UNINSTKEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\${PRODUCTNAME}"
!define MANUPRODUCTKEY "Software\${MANUFACTURER}\${PRODUCTNAME}"

Name "${PRODUCTNAME}"
OutFile "dist\Second.Life.UK.Tracker.Setup.v${VERSION}.exe"
InstallDir "$LOCALAPPDATA\Programs\${PRODUCTNAME}"
InstallDirRegKey HKCU "${MANUPRODUCTKEY}" ""
RequestExecutionLevel user
ShowInstDetails nevershow
ShowUninstDetails nevershow

VIProductVersion "${VERSION}.0"
VIAddVersionKey "ProductName" "${PRODUCTNAME}"
VIAddVersionKey "FileDescription" "${PRODUCTNAME}"
VIAddVersionKey "FileVersion" "${VERSION}"
VIAddVersionKey "ProductVersion" "${VERSION}"
VIAddVersionKey "LegalCopyright" ""

!define MUI_ICON "assets\app.ico"
!define MUI_UNICON "assets\app.ico"
!define MUI_WELCOMEFINISHPAGE_BITMAP "assets\modern-wizard.bmp"
!define MUI_UNWELCOMEFINISHPAGE_BITMAP "assets\modern-wizard.bmp"
!define MUI_HEADERIMAGE
!define MUI_HEADERIMAGE_BITMAP "assets\modern-header.bmp"
!define MUI_ABORTWARNING
!define MUI_FINISHPAGE_RUN "$INSTDIR\${MAINBINARY}"
!define MUI_FINISHPAGE_RUN_TEXT "Open ${PRODUCTNAME}"

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"

; $0 in: a path read from the registry. $0 out: the same path with any quotes taken off,
; or "" unless it is a full path such as C:\Users\... (a broken entry must never become $INSTDIR,
; or NSIS strips the bad characters and installs to a relative folder like C\Users\...).
Function CleanInstallPath
  ${WordReplace} $0 '"' '' "+" $0
  StrCpy $1 $0 2 1
  StrCmp $1 ":\" +2 0
  StrCpy $0 ""
FunctionEnd

Function .onInit
  ; Reuse the folder an earlier version was installed to, but only if it is a real full path.
  ; Tauri's 1.0.1 installer saved these values wrapped in quotes, and reusing one as-is broke the path.
  ReadRegStr $0 HKCU "${UNINSTKEY}" "InstallLocation"
  Call CleanInstallPath
  StrCmp $0 "" 0 use
  ReadRegStr $0 HKCU "${UNINSTKEY}" "UninstallString"
  ${WordReplace} $0 '"' '' "+" $0
  StrCmp $0 "" done 0
  ${GetParent} $0 $0
  Call CleanInstallPath
  StrCmp $0 "" done 0
  use:
  StrCpy $INSTDIR $0
  done:
FunctionEnd

Section "Install"
  ; Close the app if it is still open so its file can be replaced
  nsExec::Exec 'taskkill /F /IM "${MAINBINARY}"'
  Sleep 800
  SetOutPath "$INSTDIR"
  File "dist\${MAINBINARY}"
  WriteUninstaller "$INSTDIR\uninstall.exe"

  CreateShortcut "$SMPROGRAMS\${PRODUCTNAME}.lnk" "$INSTDIR\${MAINBINARY}"
  IfSilent +2 0
  CreateShortcut "$DESKTOP\${PRODUCTNAME}.lnk" "$INSTDIR\${MAINBINARY}"
  IfFileExists "$DESKTOP\${PRODUCTNAME}.lnk" 0 +2
  CreateShortcut "$DESKTOP\${PRODUCTNAME}.lnk" "$INSTDIR\${MAINBINARY}"

  WriteRegStr HKCU "${MANUPRODUCTKEY}" "" "$INSTDIR"
  WriteRegStr HKCU "${UNINSTKEY}" "DisplayName" "${PRODUCTNAME}"
  WriteRegStr HKCU "${UNINSTKEY}" "DisplayIcon" "$\"$INSTDIR\${MAINBINARY}$\""
  WriteRegStr HKCU "${UNINSTKEY}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${UNINSTKEY}" "Publisher" "${MANUFACTURER}"
  WriteRegStr HKCU "${UNINSTKEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UNINSTKEY}" "UninstallString" "$\"$INSTDIR\uninstall.exe$\""
  WriteRegStr HKCU "${UNINSTKEY}" "QuietUninstallString" "$\"$INSTDIR\uninstall.exe$\" /S"
  WriteRegDWORD HKCU "${UNINSTKEY}" "NoModify" 1
  WriteRegDWORD HKCU "${UNINSTKEY}" "NoRepair" 1
  ${GetSize} "$INSTDIR" "/S=0K" $0 $1 $2
  IntFmt $0 "0x%08X" $0
  WriteRegDWORD HKCU "${UNINSTKEY}" "EstimatedSize" "$0"
SectionEnd

Section "Uninstall"
  nsExec::Exec 'taskkill /F /IM "${MAINBINARY}"'
  Sleep 500
  Delete "$INSTDIR\${MAINBINARY}"
  Delete "$INSTDIR\uninstall.exe"
  RMDir "$INSTDIR"
  Delete "$SMPROGRAMS\${PRODUCTNAME}.lnk"
  Delete "$DESKTOP\${PRODUCTNAME}.lnk"
  DeleteRegKey HKCU "${UNINSTKEY}"
  DeleteRegKey HKCU "${MANUPRODUCTKEY}"
  ; App data (jobs, settings) in $LOCALAPPDATA\com.secondlifeuk.tracker is kept
SectionEnd
