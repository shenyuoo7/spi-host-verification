# OpenTitan SPI_HOST 分段传输与暂停恢复验证

SPI 外设常要求主机先写指令再读数据，两段之间片选必须连续有效。OpenTitan SPI_HOST 的命令段描述长度、方向和段末片选策略，由状态机驱动片选、串行时钟和移位寄存器的字节使能。该工程直接实例化 `spi_host_fsm`，在命令和移位寄存器接口施加激励，观察接收端暂停时能否保持同一笔事务。

## 四段命令中的引脚与字节边界

| 命令 | 激励 | 测试台检查 |
| --- | --- | --- |
| 1 | CS0 写 2 字节，置 `CSAAT` | 段末 CS0 继续为低，写使能共两次 |
| 2 | CS0 读 2 字节，拉低 `sr_rd_ready_i` | 进入 `rx_stall_o` 后连续五个时钟，SCK 稳定，CS0 保持选中，收发、移位和采样使能均为零 |
| 3 | CS1 写 1 字节，段末保持片选，再执行软件复位 | 两路片选均释放，SCK 及数据输出使能回到零 |
| 4 | CS0 发起单字节全双工 | 复位后重新接收命令，读写各完成一字节 |

第二段恢复 ready 后，状态机收满两个字节，最后一个字节只产生一次末字节读指示。测试台按时钟统计命令握手和收发使能，同时检查两路低有效片选不会一起拉低。这里验证引脚控制时序与字节数量，整 IP 的 FIFO 数据内容、TL-UL 寄存器访问和 UVM 覆盖率属于另一层验证。

## 在 Verilator 中运行定向用例

从仓库根目录运行，需要 sh、支持 `--binary --timing` 的 Verilator、g++ 和 make。

```sh
sh project-extensions/spi-host-verification/run.sh
```

回归汇总行是 `PASS: 4 commands, 4 TX and 3 RX bytes with CS continuity, stall and reset`。这些计数来自直接驱动状态机的模块仿真。
