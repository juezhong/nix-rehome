# nix-rehome

面向 Arch Linux 的可选辅助工具。**当前支持 init 和 plan。尚无 apply。** 个人配置独立维护。使用 [nix-config](https://github.com/juezhong/nix-config) 时，从它的 README 开始即可。

## 选择当前需要的操作

以下示例在本仓库根目录以普通用户执行。各命令独立使用。旧入口 `./rehome` 仍可用，无需修改 PATH。

| 场景 | 命令 | 会改变什么 |
|---|---|---|
| 新装 Arch，准备 Nix | `./nix-rehome init` | 经确认可安装 Nix、启用服务 |
| 已有 Nix，比较软件清单 | `./nix-rehome plan examples/arch.nix` | 只读，不安装 |
| 只有包名，未安装 Nix | `printf '%s\n' git neovim \| ./nix-rehome plan -` | 只读，不调用 Nix |

### init 的边界

使用已更新的 Arch。按需配置代理，分别检查 GitHub、Arch 镜像和 Nix 下载源，守护进程可能使用独立网络环境。不要用 sudo 启动整个脚本。

找不到 Nix 时检查安装痕迹。遇到遗留目录会停止，请先核对安装来源、PATH、服务和挂载。不会自动清理。pacman 安装与 daemon socket 操作需逐项确认。新安装后可能需要重新登录。版本和基础求值通过不代表已完成用户配置。使用个人仓库的 bootstrap 时通常无需重复运行 init。

### plan 的边界

需要 Bash、pacman 和 GNU coreutils。文件输入另需支持 nix-command 的 Nix。只读取可信的 Nix 列表，例如 [示例](examples/arch.nix)。示例本身不用联网下载软件。标准输入每行一个包名。

present 表示本机 pacman 数据库有同名包，missing 表示没有。不会查询远端仓库、解析虚拟提供者、删除软件或提权。可用 `bash tests/plan.sh` 运行模拟测试。

## 后续目标（尚不可执行）

在个人仓库的原生部署流程通过验证后，计划提供 `nix-rehome apply` 作为便捷入口，复用配置仓库的 `nix run .#apply`。两者选其一。工具不要求个人配置导入专用模块，不接管文件和服务策略。交互安装和仅保存在本机的历史记录也属于规划。

## 许可

[GNU GPL 第 2 版或后续版本](LICENSE)（GPL-2.0-or-later）。
