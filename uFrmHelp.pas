unit uFrmHelp;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls;

type
  TFormHelp = class(TForm)
    Memo1: TMemo;
    procedure FormCreate(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  FormHelp: TFormHelp;

implementation

{$R *.dfm}

procedure TFormHelp.FormCreate(Sender: TObject);
begin
  // 设置窗体属性
  Caption := '软件使用帮助';
  Width := 700;   // 设置窗体宽度
  Height := 500;  // 设置窗体高度
  Position := poScreenCenter;  // 屏幕居中显示

  // 设置 Memo 属性 - 随窗体调整大小
  Memo1.Align := alClient;     // 充满整个客户区，随窗体自动调整
  Memo1.WordWrap := True;      // 启用自动换行
  Memo1.ScrollBars := ssVertical;  // 显示垂直滚动条
  Memo1.ReadOnly := True;      // 设置为只读

  // 设置窗体支持按键关闭
  KeyPreview := True;          // 允许窗体先接收按键事件

  // 设置帮助内容
  Memo1.Lines.Text :=
    '使用说明（v5.8）：' + sLineBreak +
    '本程序用于连接远程桌面' + sLineBreak + sLineBreak +

    '功能点：' + sLineBreak +
    '1、方便多台设备的快速选择及连接' + sLineBreak +
    '2、方便的快捷键操作' + sLineBreak + sLineBreak +

    '快捷键：' + sLineBreak +
    '1、Ctrl + N：添加连接' + sLineBreak +
    '2、Ctrl + L 或 回车：快速连接当前' + sLineBreak +
    '   连按2次 ESC 退出窗口' + sLineBreak +
    '3、Ctrl + E：修改当前连接' + sLineBreak + sLineBreak +

    '相关软件下载链接：' + sLineBreak +
    '链接：https://pan.wo.cn/s/1F1e2X30823' + sLineBreak +
    '提取码：0u0F' + sLineBreak + sLineBreak +

    '注意：发现1个问题' + sLineBreak +
    '1. 使用PuTTY登录Telnet后，有可能出现不能使用键盘上Backspace键删除' + sLineBreak +
    '   解决办法：' + sLineBreak +
    '   Terminal-Keyboard, 把the Backspace key改成Control-H，' + sLineBreak +
    '   把The Function keys and keypad设置成VT100+，' + sLineBreak +
    '   并在session选择Default Settings，点save' + sLineBreak + sLineBreak +

    '计划新增功能：' + sLineBreak +
    '桌面便签，时间管理4象限。' + sLineBreak + sLineBreak +
    'email：244451644@qq.com' + sLineBreak + sLineBreak +
    'GitHub地址：https://github.com/q2444/rmstsc';
end;

procedure TFormHelp.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  // 支持 ESC 键关闭窗体
  if Key = VK_ESCAPE then
    Close;

  // 支持 Alt+F4 关闭窗体（系统默认已支持）
  // 支持 Enter 键关闭窗体（可选）
  if Key = VK_RETURN then
    Close;
end;

end.
