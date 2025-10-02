unit CommonFunc;

interface

uses
  Forms, System.Variants, System.Classes, Vcl.Dialogs, Vcl.Controls,
  SysUtils, ComCtrls, IdHTTP, Winapi.Windows, Winapi.Messages;

type
  TVendor = array[0..11] of char;

procedure TypeStringToTarget(str: string; waitTime: Integer = 0);

function DialogQuestion(msg: string): boolean;

procedure DialogError(msg: string);

procedure DialogWarning(msg: string);

procedure DialogInformation(msg: string);

procedure Delay(MSecs: Cardinal);

function GetIpBydomain(domain: string): string;

function EncryptString(Source: string; Key: string=''): string;

function UnEncryptString(Source: string; Key: string=''): string;

function GetIniDBScript(dbtype:string=''):TStrings;


implementation

//将域名解析成IP
function GetIpBydomain(domain: string): string;
var
  JSONStr: string;
  idhttp: TIdHttp;
begin
  idhttp := TIdHttp.Create;
  Result := '';
  try
    JSONStr := idhttp.Get('http://dns.alidns.com/resolve?name=' + domain + '&type=1&short=1');
    if JSONStr = '' then
      Exit;
    Result := Copy(JSONStr, 3, Length(JSONStr) - 4);
  finally
    idhttp.Free;
  end;
end;

procedure Delay(MSecs: Cardinal);
var
  WaitedTime: Cardinal;
begin
  WaitedTime := 0;
  while (WaitedTime < MSecs) do
  begin
    SleepEx(100, False);
    Inc(WaitedTime, 100);
    Application.ProcessMessages;
  end
end;

 //输出字符串，回车后等待时间
procedure TypeStringToTarget(str: string; waitTime: Integer = 0);
var
  i: Integer;
begin
  //发送字符串
  for i := 1 to Length(str) do
  begin
    if (VkKeyScan(str[i]) > 256) then
    begin
      keybd_event(Ord(str[i]), 0, 0, 0);
      keybd_event(Ord(str[i]), 0, 2, 0);
    end
    else
    begin
      keybd_event(VkKeyScan(str[i]), 0, 0, 0);
      keybd_event(VkKeyScan(str[i]), 0, 2, 0);
    end;
  end;
  //回车
  keybd_event(VK_RETURN, 0, 0, 0);
  Delay(waitTime);
end;

function DialogQuestion(msg: string): boolean;
begin
  Result := MessageDlg(msg, TMsgDlgType.mtConfirmation, [mbYes, mbNo], 0) = mrYes;
end;

procedure DialogError(msg: string);
begin
  MessageDlg(msg, TMsgDlgType.mtError, [TMsgDlgBtn.mbOK], 0);
end;

procedure DialogWarning(msg: string);
begin
  MessageDlg(msg, TMsgDlgType.mtWarning, [TMsgDlgBtn.mbOK], 0);
end;

procedure DialogInformation(msg: string);
begin
  MessageDlg(msg, TMsgDlgType.mtInformation, [TMsgDlgBtn.mbOK], 0);
end;

function EncryptString(Source: string; Key: string): string;
var
  KeyLen: integer;
  KeyPos: integer;
  Offset: integer;
  Dest: string;
  SrcPos: integer;
  SrcAsc: integer;
  Range: integer;
begin
  KeyLen := Length(Key);
  if KeyLen = 0 then
    Key := 'delphi';
  KeyPos := 0;
  Range := 256;
  randomize;
  Offset := random(Range);
  Dest := format('%1.2x', [Offset]);
  for SrcPos := 1 to Length(Source) do
  begin
    SrcAsc := (Ord(Source[SrcPos]) + Offset) mod 255;
    if KeyPos < KeyLen then
      KeyPos := KeyPos + 1
    else
      KeyPos := 1;
    SrcAsc := SrcAsc xor Ord(Key[KeyPos]);
    Dest := Dest + format('%1.2x', [SrcAsc]);
    Offset := SrcAsc;
  end;
  result := Dest;
end;

function UnEncryptString(Source: string; Key: string): string;
var
  KeyLen: integer;
  KeyPos: integer;
  Offset: integer;
  Dest: string;
  SrcPos: integer;
  SrcAsc: integer;
  TmpSrcAsc: integer;
begin
  KeyLen := Length(Key);
  if KeyLen = 0 then
    Key := 'delphi';
  KeyPos := 0;
  Offset := strtoint('$' + copy(Source, 1, 2));
  SrcPos := 3;
  repeat
    SrcAsc := strtoint('$' + copy(Source, SrcPos, 2));
    if KeyPos < KeyLen then
      KeyPos := KeyPos + 1
    else
      KeyPos := 1;
    TmpSrcAsc := SrcAsc xor Ord(Key[KeyPos]);
    if TmpSrcAsc <= Offset then
      TmpSrcAsc := 255 + TmpSrcAsc - Offset
    else
      TmpSrcAsc := TmpSrcAsc - Offset;
    Dest := Dest + chr(TmpSrcAsc);
    Offset := SrcAsc;
    SrcPos := SrcPos + 2;
  until SrcPos >= Length(Source);
  result := Dest;
end;

function GetIniDBScript(dbtype:string):TStrings;
var
  incStr:string;
begin
  Result.Clear;
  if dbtype='' then incStr:='autoincrement'
  else  incStr:='AUTO_INCREMENT';
  //创建分组表
  Result.Add('create table Groups ('
                +'  id integer PRIMARY KEY '+incStr+','
                +'  caption varchar (50),'
                +'  pid integer'
                +');');
  Result.Add('insert into Groups (caption,pid) values (''根目录'',0);');
  //创建服务器表
  Result.Add('create table Servers('
                +'  id integer PRIMARY KEY '+incStr+','
                +'  host_type varchar (20),'      //V3版本增加此字段
                +'  GroupID integer,'
                +'  host_name varchar (50),'
                +'  host_ip varchar (50),'
                +'  host_port integer,'
                +'  user_name varchar (50),'
                +'  user_pwd varchar (50),'
                +'  remark varchar (300),'
                +'  orderby integer default 1'
                +');');
  //创建全局参数表
  if dbtype='' then
  begin
    Result.Add('create table Global('
                  +'  id integer PRIMARY KEY '+incStr+','
                  +'  param_name varchar (50),'
                  +'  param_value varchar (200)'
                  +');');
    Result.Add('insert into Global (param_name,param_value) values (''isAdmin'',''True'');');      //登录方式
    Result.Add('insert into Global (param_name,param_value) values (''ConnDisk'',''False'');');    //连接本地磁盘
    Result.Add('insert into Global (param_name,param_value) values (''ShowWallpaper'',''False'');'); //桌面背景
    Result.Add('insert into Global (param_name,param_value) values (''FullScreen'',''False'');');  //是否全屏
    Result.Add('insert into Global (param_name,param_value) values (''RadminFullScreen'',''False'');');  //是否全屏
    Result.Add('insert into Global (param_name,param_value) values (''PPI'',''8'');');             //分辨率
    Result.Add('insert into Global (param_name,param_value) values (''ExportPwd'','''');');        //导出密码
    Result.Add('insert into Global (param_name,param_value) values (''SoftPwd'','''');');          //软件密码
    Result.Add('insert into Global (param_name,param_value) values (''IsSamePwd'',''False'');');   //两个密码是否相同
    Result.Add('insert into Global (param_name,param_value) values (''MultiSelect'',''False'');'); //Grid可多选
  end;

end;

end.

