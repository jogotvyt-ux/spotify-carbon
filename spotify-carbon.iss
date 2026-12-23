; Spotify Carbon - instalador (Inno Setup)
; Instala: icone vermelho, atalhos e o limpador de RAM/cache do Spotify
; (roda a cada 15s em segundo plano). Nao inclui o Spotify.

[Setup]
AppId={{5p0t1fy-C4rb0n-2026-N4t41}}
AppName=Spotify Carbon
AppVersion=0.2
AppVerName=Spotify Carbon - otimizador do Spotify
AppPublisher=@estais_bem_morto
DefaultDirName={localappdata}\Programs\Spotify Carbon
DefaultGroupName=Spotify Carbon
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
OutputDir=.
OutputBaseFilename=Setup-SpotifyCarbon
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
SetupIconFile=assets\Spotify-Carbon-v3.ico

[Languages]
Name: "brazilianportuguese"; MessagesFile: "compiler:Languages\BrazilianPortuguese.isl"

[Files]
Source: "assets\Spotify-Carbon-v3.ico"; DestDir: "{app}"; Flags: ignoreversion
Source: "limpa-spotify-tray.ps1"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
; atalho visivel: abre o Spotify Carbon (inicia o limpador + Spotify)
Name: "{group}\Spotify Carbon"; Filename: "{app}\Spotify Carbon.cmd"; IconFilename: "{app}\Spotify-Carbon-v3.ico"
Name: "{autodesktop}\Spotify Carbon"; Filename: "{app}\Spotify Carbon.cmd"; IconFilename: "{app}\Spotify-Carbon-v3.ico"; Tasks: desktopicon
; iniciar o limpador junto com o Windows


Name: "{group}\Desinstalar Spotify Carbon"; Filename: "{uninstallexe}";
[Registry]
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "Spotify Carbon"; ValueData: "wscript.exe ""{app}\limpador-oculto.vbs"""; Tasks: autostart

[Tasks]
Name: "desktopicon"; Description: "Criar atalho na Área de Trabalho"; GroupDescription: "Atalhos:"
Name: "autostart"; Description: "Iniciar o limpador junto com o Windows"; GroupDescription: "Execucao:"

[Code]
procedure CurStepChanged(CurStep: TSetupStep);
var
  L: TArrayOfString;
begin
  if CurStep = ssPostInstall then
  begin
    SetArrayLength(L, 2);
    L[0] := '@echo off';
    L[1] := 'start "" "' + ExpandConstant('{app}\limpador-oculto.vbs') + '"';
    SaveStringsToFile(ExpandConstant('{app}\Spotify Carbon.cmd'), L, False);

    SetArrayLength(L, 3);
    L[0] := 'Set WshShell = CreateObject("WScript.Shell")';
    L[1] := 'WshShell.Run "powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File """ & Replace(WScript.ScriptFullName, "limpador-oculto.vbs", "limpa-spotify-tray.ps1") & """", 0, False';
    L[2] := '';
    SaveStringsToFile(ExpandConstant('{app}\limpador-oculto.vbs'), L, False);
  end;
end;

[Run]
Filename: "wscript.exe"; Parameters: """{app}\limpador-oculto.vbs"""; Description: "Iniciar o limpador agora"; Flags: nowait postinstall skipifsilent
