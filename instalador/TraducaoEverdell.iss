; Instalador da tradução PT-BR para Everdell (Steam)
; Compilar com Inno Setup 6:  ISCC.exe instalador\TraducaoEverdell.iss

#define AppVersao "1.0.0"
#define VersaoJogo "2.0.3.1068"
#define SteamAppId "1722840"
; MD5 do arquivo oficial de idiomas da versão do jogo para a qual a tradução foi feita
#define Md5Oficial "3010af45d749c272b1af8df8ffe8d13d"
#define Md5Traducao GetMD5OfFile(AddBackslash(SourcePath) + "arquivos\localization")
#define CacheHashPadrao "4febe6aa86b5dcd39474e066de63b42a"

[Setup]
AppId={{6F1B8E52-3C4A-4D8E-9B7A-2E5D1C0F9A31}
AppName=Tradução PT-BR para Everdell
AppVersion={#AppVersao}
AppVerName=Tradução PT-BR para Everdell {#AppVersao} (jogo {#VersaoJogo})
AppPublisher=lfguerino
AppPublisherURL=https://github.com/lfguerino/traducao_everdell
AppSupportURL=https://github.com/lfguerino/traducao_everdell/issues
AppUpdatesURL=https://github.com/lfguerino/traducao_everdell/releases
DefaultDirName={code:PastaDoJogo}
AppendDefaultDirName=no
DirExistsWarning=no
UsePreviousAppDir=yes
DisableProgramGroupPage=yes
DisableReadyMemo=no
PrivilegesRequired=admin
InfoBeforeFile=antes_de_instalar.txt
UninstallFilesDir={app}\TraducaoPTBR
UninstallDisplayName=Tradução PT-BR para Everdell
OutputDir=..\saida
OutputBaseFilename=TraducaoEverdell-PTBR-v{#AppVersao}-Instalador
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
ArchitecturesInstallIn64BitMode=x64compatible

[Languages]
Name: "ptbr"; MessagesFile: "compiler:Languages\BrazilianPortuguese.isl"

[Messages]
ptbr.SelectDirLabel3=Selecione a pasta onde o Everdell está instalado (a pasta que contém Everdell.exe).
ptbr.SelectDirBrowseLabel=O instalador tentou encontrar o jogo automaticamente. Se a pasta abaixo estiver errada, clique em Procurar.

[Files]
Source: "arquivos\localization"; DestDir: "{app}\Everdell_Data\StreamingAssets\Localization\win"; Flags: ignoreversion uninsneveruninstall
Source: "arquivos\game.cfg"; DestDir: "{app}\Everdell_Data"; Flags: ignoreversion uninsneveruninstall
Source: "arquivos\localization"; DestDir: "{app}\TraducaoPTBR"; Flags: ignoreversion
Source: "antes_de_instalar.txt"; DestDir: "{app}\TraducaoPTBR"; DestName: "LEIAME.txt"; Flags: ignoreversion

[Code]
const
  SUFIXO_BAK = '.bak_original';

function PastaCache: String;
begin
  Result := ExpandConstant('{%USERPROFILE}') + '\AppData\LocalLow\Unity\Dire Wolf Digital_Everdell\localization';
end;

function PastaDoJogo(Param: String): String;
var
  Caminho: String;
begin
  Result := '';
  if RegQueryStringValue(HKLM64, 'SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Steam App {#SteamAppId}', 'InstallLocation', Caminho) or
     RegQueryStringValue(HKLM32, 'SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Steam App {#SteamAppId}', 'InstallLocation', Caminho) then
    if FileExists(AddBackslash(Caminho) + 'Everdell.exe') then
      Result := Caminho;

  if Result = '' then
    if RegQueryStringValue(HKLM32, 'SOFTWARE\Valve\Steam', 'InstallPath', Caminho) or
       RegQueryStringValue(HKCU, 'Software\Valve\Steam', 'SteamPath', Caminho) then
    begin
      Caminho := AddBackslash(Caminho) + 'steamapps\common\Everdell';
      StringChangeEx(Caminho, '/', '\', True);
      if FileExists(Caminho + '\Everdell.exe') then
        Result := Caminho;
    end;

  if Result = '' then
    Result := ExpandConstant('{commonpf32}\Steam\steamapps\common\Everdell');
end;

{ Lista as pastas do cache que contêm __data }
procedure ListarCaches(Lista: TStringList);
var
  Busca: TFindRec;
begin
  if FindFirst(PastaCache + '\*', Busca) then
  try
    repeat
      if (Busca.Attributes and FILE_ATTRIBUTE_DIRECTORY <> 0) and (Busca.Name <> '.') and (Busca.Name <> '..') then
        if FileExists(PastaCache + '\' + Busca.Name + '\__data') then
          Lista.Add(PastaCache + '\' + Busca.Name);
    until not FindNext(Busca);
  finally
    FindClose(Busca);
  end;
end;

{ Horário Unix atual (usado no __info do cache do Unity) }
function DiasCivis(A, M, D: Integer): Integer;
var
  Era, Yoe, Doy, Doe: Integer;
begin
  if M <= 2 then A := A - 1;
  Era := A div 400;
  Yoe := A - Era * 400;
  if M > 2 then Doy := (153 * (M - 3) + 2) div 5 + D - 1
  else Doy := (153 * (M + 9) + 2) div 5 + D - 1;
  Doe := Yoe * 365 + Yoe div 4 - Yoe div 100 + Doy;
  Result := Era * 146097 + Doe - 719468;
end;

function AgoraUnix: String;
var
  S: String;
  Dias: Integer;
begin
  S := GetDateTimeString('yyyy/mm/dd/hh/nn/ss', '/', ':');
  Dias := DiasCivis(StrToInt(Copy(S, 1, 4)), StrToInt(Copy(S, 6, 2)), StrToInt(Copy(S, 9, 2)));
  { horário local; diferença de fuso não importa para o cache }
  Result := Format('%d', [Dias * 86400 + StrToInt(Copy(S, 12, 2)) * 3600 + StrToInt(Copy(S, 15, 2)) * 60 + StrToInt(Copy(S, 18, 2))]);
end;

function JogoAberto: Boolean;
begin
  Result := FindWindowByWindowName('Everdell') <> 0;
end;

function NextButtonClick(CurPageID: Integer): Boolean;
var
  Lista: TStringList;
  I: Integer;
  Md5: String;
  Estranho: Boolean;
begin
  Result := True;

  if CurPageID = wpSelectDir then
  begin
    if not FileExists(AddBackslash(WizardDirValue) + 'Everdell.exe') then
    begin
      MsgBox('Não encontrei o Everdell.exe nesta pasta:' + #13#10 + WizardDirValue + #13#10#13#10 +
             'Escolha a pasta onde o Everdell está instalado.' + #13#10 +
             'Dica: na Steam, clique com o botão direito no jogo > Gerenciar > Explorar arquivos locais.',
             mbError, MB_OK);
      Result := False;
    end;
  end;

  if CurPageID = wpReady then
  begin
    while JogoAberto do
      if MsgBox('O Everdell parece estar aberto. Feche o jogo e clique em OK para continuar.',
                mbInformation, MB_OKCANCEL) = IDCANCEL then
      begin
        Result := False;
        Exit;
      end;

    Lista := TStringList.Create;
    try
      ListarCaches(Lista);
      Estranho := False;
      for I := 0 to Lista.Count - 1 do
      begin
        if FileExists(Lista[I] + '\__data' + SUFIXO_BAK) then
          Md5 := GetMD5OfFile(Lista[I] + '\__data' + SUFIXO_BAK)
        else
          Md5 := GetMD5OfFile(Lista[I] + '\__data');
        if (Md5 <> '{#Md5Oficial}') and (Md5 <> '{#Md5Traducao}') then
          Estranho := True;
      end;
      if Estranho then
        if MsgBox('O arquivo de idiomas do seu jogo é diferente do esperado.' + #13#10 +
                  'Esta tradução foi feita para a versão {#VersaoJogo} do Everdell; o jogo pode ter sido atualizado.' + #13#10#13#10 +
                  'Instalar mesmo assim? Alguns textos novos do jogo podem ficar faltando.' + #13#10 +
                  'Veja se há versão mais nova em github.com/lfguerino/traducao_everdell/releases',
                  mbConfirmation, MB_YESNO or MB_DEFBUTTON2) = IDNO then
          Result := False;
    finally
      Lista.Free;
    end;
  end;
end;

procedure FazerBackup(Arquivo: String);
begin
  if FileExists(Arquivo) and not FileExists(Arquivo + SUFIXO_BAK) then
    FileCopy(Arquivo, Arquivo + SUFIXO_BAK, True);
end;

procedure RestaurarBackup(Arquivo: String);
begin
  if FileExists(Arquivo + SUFIXO_BAK) then
  begin
    DeleteFile(Arquivo);
    RenameFile(Arquivo + SUFIXO_BAK, Arquivo);
  end;
end;

procedure InstalarNoCache;
var
  Lista: TStringList;
  I: Integer;
  Origem, Pasta, Raiz: String;
begin
  Origem := ExpandConstant('{app}\TraducaoPTBR\localization');
  Lista := TStringList.Create;
  try
    ListarCaches(Lista);
    for I := 0 to Lista.Count - 1 do
    begin
      FazerBackup(Lista[I] + '\__data');
      if not FileCopy(Origem, Lista[I] + '\__data', False) then
        MsgBox('Não foi possível copiar a tradução para:' + #13#10 + Lista[I], mbError, MB_OK);
    end;

    if Lista.Count = 0 then
    begin
      { O jogo ainda não criou o cache: cria um com a tradução }
      Raiz := ExtractFileDir(PastaCache);
      Pasta := PastaCache + '\{#CacheHashPadrao}';
      ForceDirectories(Pasta);
      if not FileExists(Raiz + '\__info') then
        SaveStringToFile(Raiz + '\__info', '2147483647' + #10 + '1' + #10 + AgoraUnix + #10, False);
      FileCopy(Origem, Pasta + '\__data', False);
      SaveStringToFile(Pasta + '\__info', '-1' + #10 + AgoraUnix + #10 + '1' + #10 + '__data' + #10, False);
      MsgBox('O cache de idiomas do jogo ainda não existia, então ele foi criado com a tradução.' + #13#10#13#10 +
             'Se o jogo abrir em inglês, abra-o uma vez até o menu, feche e rode este instalador de novo.',
             mbInformation, MB_OK);
    end;
  finally
    Lista.Free;
  end;
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssInstall then
  begin
    FazerBackup(ExpandConstant('{app}\Everdell_Data\StreamingAssets\Localization\win\localization'));
    FazerBackup(ExpandConstant('{app}\Everdell_Data\game.cfg'));
  end;
  if CurStep = ssPostInstall then
    InstalarNoCache;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  Lista: TStringList;
  I: Integer;
begin
  if CurUninstallStep = usUninstall then
  begin
    RestaurarBackup(ExpandConstant('{app}\Everdell_Data\StreamingAssets\Localization\win\localization'));
    RestaurarBackup(ExpandConstant('{app}\Everdell_Data\game.cfg'));
    Lista := TStringList.Create;
    try
      ListarCaches(Lista);
      for I := 0 to Lista.Count - 1 do
        if FileExists(Lista[I] + '\__data' + SUFIXO_BAK) then
          RestaurarBackup(Lista[I] + '\__data')
        else if GetMD5OfFile(Lista[I] + '\__data') = '{#Md5Traducao}' then
          DelTree(Lista[I], True, True, True); { sem backup: apaga e o jogo baixa o original de novo }
    finally
      Lista.Free;
    end;
  end;
end;
