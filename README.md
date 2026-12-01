# OpenTitan SPI 主控制器 UVM 验证工程

SoC 团队要确认固件能可靠读写外部 SPI 器件。一个命令可由多段组成，队列暂停或软件复位会影响片选与数据边界。

[代码、样例和运行方式](portfolio/README.md)

原工程 https://github.com/lowRISC/opentitan ，对应提交为 `26decc722ba3f21d04908faee9fdd926d42d305e`。
需要原工程接口的用例，请检出此版本，将本仓库的 portfolio 目录放在其根目录，再按项目说明运行。
