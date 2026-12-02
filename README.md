# OpenTitan SPI 主控连续传输与暂停恢复验证系统

针对同一 SPI 外设的连续写读和多片选切换构建周期级测试台，跟踪命令接收、片选、串行时钟与收发字节。检查接收端停顿和软件复位后事务能否在正确边界继续。

## 仿真接收暂停后的 SPI 连续传输

运行环境为 Verilator、g++ 和 make。

```sh
cd project-extensions/spi-host-verification
sh run.sh
```

Verilator 状态机仿真中，接收暂停五个时钟期间片选保持、串行时钟稳定，恢复就绪后读满两字节。软件复位后又完成一条单字节全双工命令。

## 实现与文档

- [查看核心源码 · tb_spi_host_fsm.sv](project-extensions/spi-host-verification/tb_spi_host_fsm.sv)
- [SPI控制器RTL与验证](hw/ip/spi_host) · [SoC集成](hw) · [设备软件](sw/device)
- [接口、输入格式与示例](project-extensions/spi-host-verification/IMPLEMENTATION.md)

## 开源组件与许可

OpenTitan 提供SPI Host 控制器及其 RTL。这里验证 SPI Host 的功能行为。 [OpenTitan 固定版本](https://github.com/lowRISC/opentitan/tree/26decc722ba3f21d04908faee9fdd926d42d305e) · [构建文档](README.upstream.md) · [许可说明](LICENSE) · [NOTICE](NOTICE)
