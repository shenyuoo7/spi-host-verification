# OpenTitan SPI 主控连续传输与暂停恢复验证系统

针对同一 SPI 外设的连续写读和多片选切换构建周期级测试台，跟踪命令接收、片选、串行时钟与收发字节。检查接收端停顿和软件复位后事务能否在正确边界继续。

## 系统源码

系统采用 [opentitan](https://github.com/lowRISC/opentitan/tree/26decc722ba3f21d04908faee9fdd926d42d305e) 的源码快照，点击下列目录或文件即可查看实现。

- [SPI控制器RTL与验证](hw/ip/spi_host)
- [SoC集成](hw)
- [设备软件](sw/device)

[原工程构建与运行说明](README.upstream.md)

## 本仓库扩展

**[查看核心源码 · `tb_spi_host_fsm.sv`](project-extensions/spi-host-verification/tb_spi_host_fsm.sv)**

[扩展说明、输入样例及运行步骤](project-extensions/spi-host-verification/README.md)。运行其中命令前，将当前目录切换到 `project-extensions/spi-host-verification`。

本快照收录芯片设计与功能验证工程；独立渗透测试与侧信道实验套件未纳入。

原工程的 GitHub Actions 配置保存在 `.github/upstream-workflows/`，可在本地查阅。

