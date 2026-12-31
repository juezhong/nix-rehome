# nix-rehome

Arch Linux 的可选命令行工具，帮助普通用户准备 Nix、对比 pacman 软件清单。可独立运行，个人配置无需导入本仓库。

## 初始化

每次请求提权前都会显示完整的 sudo 命令和实际参数。输入 y 或 Y 仅批准本次命令，回车或输入结束会取消。

在已更新的 Arch 上检查脚本和网络代理后运行 `./nix-rehome init`，不要用 sudo 启动整个脚本。

缺少 Nix 时检查安装痕迹，发现残留就停止。使用 pacman 安装和启用 socket 需分别确认。socket 负责监听，首次连接会按需启动服务。对于 pacman 管理的 /usr/bin/nix，工具先通过 daemon 查询 Store，再验证基础求值。其他来源的 Nix 仅检查版本和求值。不会安装 Home Manager 或激活个人配置。

## 只读比较

需要 Bash、pacman 和 GNU coreutils。文件输入优先用支持 --raw 的 nix-instantiate，否则为本次 nix eval 启用 nix-command。仅对可信的 Nix 列表求值。

```bash
./nix-rehome plan examples/arch.nix
printf '%s\n' git neovim | ./nix-rehome plan -
```

两种输入任选其一。标准输入每行一个包名，无需 Nix。present 和 missing 只表示本机数据库有无同名包，不解析虚拟提供者，不查询远端仓库，不安装或卸载软件。

## 安装清单中缺少的仓库软件

在已更新的 Arch 上用普通用户运行 `./nix-rehome install packages.nix`。先核对缺失项与本机同步数据库中的同名包。发现未知包或软件组时停止。回车取消。输入 y 后调用 sudo 和 pacman，终端实时显示事务、依赖及安装输出。成功后仅汇总本次目标。无需安装时只显示一行提示，不提权。plan 先列 present，再列 missing，组内按名称排序。交互终端以黄色显示缺失项，设置 NO_COLOR=1 可关闭颜色。

安装后用 pacman -Q 复查新增目标。程序功能需另行验证。不会更新同步数据库、处理 AUR 或自动卸载软件。若事务被中断，先检查 pacman 状态，再用 plan 核对差异。

## 本机日志

每次调用在 `${XDG_STATE_HOME:-$HOME/.local/state}/nix-rehome/YYYY-MM-DD/操作名/` 创建独立日志，文件名包含时间和随机标识。目录权限为 700，文件为 600。无法创建日志时停止操作。比较阶段仅记录清单相关项，省略本机软件库全量列表。

日志保留阶段、求值和查询输出、依赖明细、安装及复查输出、标准错误、结果和退出码。末行的 `stage=end exit=` 表示已完成收尾。标准输出和错误流的相邻消息可能交错。失败时终端提示日志路径。不会录制键盘输入或直接写往终端的密码提示。外部程序的输出可能包含本机路径或敏感信息，分享前请脱敏。日志仅保存在本机，不自动清理或上传。

## 许可

[GNU GPL 第 2 版或后续版本](LICENSE)（GPL-2.0-or-later）。
