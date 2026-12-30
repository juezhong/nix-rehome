# nix-rehome

换一台 Arch Linux 电脑，还能照常开工吗？用 Nix 写下你需要的工具，让 pacman 继续管理系统软件。

## 先看差异

plan 只读比较软件清单。准备好基础 Arch、Bash、Nix（支持 nix-command）、pacman 和 GNU coreutils。使用普通用户，仓库根目录下执行

```bash
./nix-rehome plan examples/arch.nix
```

示例只使用 Nix 列表。命令将清单与 pacman 本地数据库逐名对比，输出 present 或 missing。它不查询远端仓库，不解析虚拟提供者，也不自动安装、删除或提权。missing 只说明本机没有同名包。

把示例复制到自己的配置仓库，改成需要的包名，再把该文件路径传给 plan。只使用可信的 Nix 文件。个人配置、凭据和本机历史请保留在公共项目之外。

**网络与代理**　在获取仓库和安装依赖之前，请按网络需要配置代理，分别确认 Git、Arch 镜像和所需的 Nix 下载源可达。Nix daemon 可能使用独立的网络环境。示例清单比较本身无需下载软件。

## 初始化 Arch

在已更新的基础 Arch 上以普通用户执行 `./nix-rehome init`。缺少 Nix 时先检查已有安装痕迹，逐项询问是否用 pacman 安装和启用 daemon socket。已有其他来源的 Nix 时只验证命令。新安装后可重新登录。不要用 sudo 运行整个脚本。

需要直接输入 `nix-rehome` 时，可将仓库中的同名脚本链接到 PATH 中的个人 bin 目录。旧入口 `./rehome` 仍可用。

## 作为独立工具使用

无需固定的配置仓库、Flake、Home Manager 模块或子模块。传入任意可信的 Nix 包名列表，也可从标准输入读取每行一个包名，此时不需要 Nix。

```bash
printf '%s\n' git neovim | ./nix-rehome plan -
bash tests/plan.sh
```

只实现 init 和 plan。后续按需增加交互安装、本机历史和统一入口。个人配置、系统文件与激活步骤由使用者维护。pacman Hook 可以调用未来的记录接口，工具无需理解触发规则。自动记录不等于功能验证，不上传本机历史。

## 许可

[GNU GPL 第 2 版或后续版本](LICENSE)（GPL-2.0-or-later）。
