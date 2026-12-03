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
- [接口、输入格式与示例](project-extensions/spi-host-verification/IMPLEMENTATION.md) · [OpenTitan 工程文档](README.upstream.md)
