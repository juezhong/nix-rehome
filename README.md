# nix-rehome

Arch Linux 的可选命令行工具，帮助普通用户准备 Nix、对比 pacman 软件清单。可独立运行，个人配置无需导入本仓库。

## 初始化

在已更新的 Arch 上检查脚本和网络代理后运行 `./nix-rehome init`，不要用 sudo 启动整个脚本。

缺少 Nix 时检查安装痕迹，发现残留就停止。使用 pacman 安装和启用 socket 需分别确认。socket 负责监听，首次连接会按需启动服务。对于 pacman 管理的 /usr/bin/nix，工具先通过 daemon 查询 Store，再验证基础求值。其他来源的 Nix 仅检查版本和求值。不会安装 Home Manager 或激活个人配置。

## 只读比较

需要 Bash、pacman 和 GNU coreutils。文件输入另需支持 nix-command 的 Nix。仅对可信的 Nix 列表求值。

```bash
./nix-rehome plan examples/arch.nix
printf '%s\n' git neovim | ./nix-rehome plan -
```

两种输入任选其一。标准输入每行一个包名，无需 Nix。present 和 missing 只表示本机数据库有无同名包，不解析虚拟提供者，不查询远端仓库，不安装或卸载软件。

## 许可

[GNU GPL 第 2 版或后续版本](LICENSE)（GPL-2.0-or-later）。
