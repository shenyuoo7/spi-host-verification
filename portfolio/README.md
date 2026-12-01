# OpenTitan SPI_HOST FSM directed regression

This SystemVerilog test instantiates the upstream `spi_host_fsm` module and
OpenTitan's generic enable flop. Its checks follow the
[SPI_HOST specification](https://opentitan.org/book/hw/ip/spi_host/doc/theory_of_operation.html).

| Scenario | Observed boundary | Checks |
| --- | --- | --- |
| Two segments and CSAAT | Command and CSB | Write two bytes, retain CS0, read two bytes and end the transaction |
| RX backpressure | Shift-register interface | Hold RX ready low at a byte boundary; verify five stalled cycles with frozen SCK and suppressed data movement; resume with the expected count |
| Software reset | CSB, SCK and byte strobes | Hold CS1 after one byte, reset the FSM back to idle, then run a new bidirectional command on CS0 |

Run `sh portfolio/run.sh` with Verilator, g++ and make. The test drives the
command and shift-register ready/valid boundaries directly. It checks byte
strobes and pin-control timing; data content, TL-UL, FIFOs, full-IP UVM and
coverage collection require the upstream DVSim regression.
