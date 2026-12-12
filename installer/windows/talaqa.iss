; مثبّت طلاقة لويندوز — يُبنى بـ Inno Setup 6 (مجاني: jrsoftware.org).
; 1) flutter build windows --release
; 2) افتح هذا الملف في Inno Setup واضغط Compile (أو: iscc installer\windows\talaqa.iss)
; الناتج: build\installer\talaqa-setup-<الإصدار>.exe
;
; بيانات المتعلم (القاعدة والتسجيلات) في مجلد AppData منفصل عن مجلد البرنامج،
; فلا يمسّها التحديث ولا إلغاء التثبيت.

#define AppVersion "0.1.0"

[Setup]
AppId={{8C1B9E6A-3F2D-4C55-9A31-7E1D2B6F4A10}
AppName=طلاقة
AppVersion={#AppVersion}
AppPublisher=Talaqa
DefaultDirName={autopf}\Talaqa
DisableProgramGroupPage=yes
OutputDir=..\..\build\installer
OutputBaseFilename=talaqa-setup-{#AppVersion}
Compression=lzma2
SolidCompression=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
; التثبيت لهذا المستخدم دون صلاحيات المدير
PrivilegesRequired=lowest
UninstallDisplayIcon={app}\talaqa.exe

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "..\..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\طلاقة"; Filename: "{app}\talaqa.exe"
Name: "{autodesktop}\طلاقة"; Filename: "{app}\talaqa.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\talaqa.exe"; Description: "{cm:LaunchProgram,طلاقة}"; Flags: nowait postinstall skipifsilent
