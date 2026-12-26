[Setup]
AppId=Bloodmark.Native
AppName=Bloodmark
AppVersion=0.1.0
DefaultDirName={localappdata}\Programs\Bloodmark
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\build
OutputBaseFilename=Bloodmark-setup-x64
Compression=lzma2
SolidCompression=yes
SetupIconFile=..\assets\bloodmark.ico
UninstallDisplayIcon={app}\assets\bloodmark.ico
[Files]
Source: "..\build\windows-x86_64\*"; DestDir: "{app}"; Flags: recursesubdirs
[Icons]
Name: "{autoprograms}\Bloodmark"; Filename: "{app}\bloodmark.exe"; IconFilename: "{app}\assets\bloodmark.ico"
