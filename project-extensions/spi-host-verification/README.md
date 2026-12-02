# OpenTitan SPI 主控连续传输与暂停恢复验证系统

针对同一 SPI 外设的连续写读和多片选切换构建周期级测试台，跟踪命令接收、片选、串行时钟与收发字节。检查接收端停顿和软件复位后事务能否在正确边界继续。

**[查看核心源码 · `tb_spi_host_fsm.sv`](tb_spi_host_fsm.sv)**

[tb_spi_host_fsm.sv](tb_spi_host_fsm.sv)

## 快速运行

在本仓库根目录运行。环境要求：Verilator、g++ 和 make。

```sh
sh run.sh
```

## 验证范围

Verilator 状态机仿真中，接收暂停五个时钟期间片选保持、串行时钟稳定，恢复就绪后读满两字节。软件复位后又完成一条单字节全双工命令。

[输入格式、接口说明与更多用法](IMPLEMENTATION.md)

## 接口与来源

随仓附有 opentitan 的相关设计文件及许可，供本地复现。[文件来源与版本](UPSTREAM.md)
