; Instalador de Windows. Uso: makensis -DVERSAO=0.21 -DORIGEM=<pasta Marco Zero> -DSAIDA=<arquivo.exe> windows.nsi
; Instala só para o usuário atual, sem pedir senha de administrador. Desinstalar não apaga as cidades salvas.
Unicode true
!include MUI2.nsh
!include FileFunc.nsh
Name "Marco Zero"
OutFile "${SAIDA}"
InstallDir "$LOCALAPPDATA\Programs\Marco Zero"
InstallDirRegKey HKCU "Software\Marco Zero" "Pasta"
RequestExecutionLevel user
SetCompressor /SOLID lzma
SetCompressorDictSize 32
BrandingText "Marco Zero ${VERSAO}"
VIProductVersion "${VERSAO}.0.0"
VIAddVersionKey /LANG=1046 "ProductName" "Marco Zero"
VIAddVersionKey /LANG=1046 "FileDescription" "Instalador do Marco Zero"
VIAddVersionKey /LANG=1046 "FileVersion" "${VERSAO}"
VIAddVersionKey /LANG=1046 "LegalCopyright" ""
!define MUI_ICON "icone.ico"
!define MUI_UNICON "icone.ico"
!define MUI_WELCOMEFINISHPAGE_BITMAP "lateral.bmp"
!define MUI_HEADERIMAGE
!define MUI_HEADERIMAGE_BITMAP "topo.bmp"
!define MUI_HEADERIMAGE_RIGHT
!define MUI_WELCOMEPAGE_TITLE "Marco Zero ${VERSAO}"
!define MUI_WELCOMEPAGE_TEXT "Este programa instala o Marco Zero neste computador.$\r$\n$\r$\nSe já houver uma versão instalada, ela será atualizada. Suas cidades salvas ficam onde estão.$\r$\n$\r$\nFeche o jogo antes de continuar."
!define MUI_FINISHPAGE_RUN "$INSTDIR\MarcoZero.exe"
!define MUI_FINISHPAGE_RUN_TEXT "Abrir o Marco Zero agora"
!define MUI_ABORTWARNING
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "PortugueseBR"
!define REG "Software\Microsoft\Windows\CurrentVersion\Uninstall\Marco Zero"
Section "Marco Zero"
  SetOutPath "$INSTDIR"
  File "${ORIGEM}\*.*"
  File "icone.ico"
  WriteUninstaller "$INSTDIR\Desinstalar.exe"
  CreateShortcut "$SMPROGRAMS\Marco Zero.lnk" "$INSTDIR\MarcoZero.exe" "" "$INSTDIR\icone.ico"
  CreateShortcut "$DESKTOP\Marco Zero.lnk" "$INSTDIR\MarcoZero.exe" "" "$INSTDIR\icone.ico"
  WriteRegStr HKCU "Software\Marco Zero" "Pasta" "$INSTDIR"
  WriteRegStr HKCU "${REG}" "DisplayName" "Marco Zero"
  WriteRegStr HKCU "${REG}" "DisplayVersion" "${VERSAO}"
  WriteRegStr HKCU "${REG}" "DisplayIcon" "$INSTDIR\icone.ico"
  WriteRegStr HKCU "${REG}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${REG}" "UninstallString" '"$INSTDIR\Desinstalar.exe"'
  WriteRegDWORD HKCU "${REG}" "NoModify" 1
  WriteRegDWORD HKCU "${REG}" "NoRepair" 1
  WriteRegStr HKCU "Software\Classes\.mzu" "" "MarcoZero.Atualizacao"
  WriteRegStr HKCU "Software\Classes\MarcoZero.Atualizacao" "" "Atualização do Marco Zero"
  WriteRegStr HKCU "Software\Classes\MarcoZero.Atualizacao\DefaultIcon" "" "$INSTDIR\icone.ico"
  WriteRegStr HKCU "Software\Classes\MarcoZero.Atualizacao\shell\open\command" "" '"$INSTDIR\MarcoZero.exe" -- "%1"'
  ${GetSize} "$INSTDIR" "/S=0K" $0 $1 $2
  IntFmt $0 "0x%08X" $0
  WriteRegDWORD HKCU "${REG}" "EstimatedSize" "$0"
SectionEnd
Section "Uninstall"
  Delete "$INSTDIR\MarcoZero.exe"
  Delete "$INSTDIR\MarcoZero.pck"
  Delete "$INSTDIR\regras.exe"
  Delete "$INSTDIR\icone.ico"
  Delete "$INSTDIR\Desinstalar.exe"
  RMDir "$INSTDIR"
  Delete "$SMPROGRAMS\Marco Zero.lnk"
  Delete "$DESKTOP\Marco Zero.lnk"
  DeleteRegKey HKCU "Software\Classes\.mzu"
  DeleteRegKey HKCU "Software\Classes\MarcoZero.Atualizacao"
  DeleteRegKey HKCU "${REG}"
  DeleteRegKey HKCU "Software\Marco Zero"
SectionEnd
