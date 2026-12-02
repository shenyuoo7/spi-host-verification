`timescale 1ns / 1ps
module tb_spi_host_fsm;
    import spi_host_cmd_pkg::*;
    bit clk_i = 0;
    always #5 clk_i = ~clk_i;
    logic rst_ni = 0, en_i = 0, sw_rst_i = 0;
    command_t command_i = '0;
    logic command_csid_i = 0, command_valid_i = 0;
    wire command_ready_o, sck_o;
    wire [1:0] csb_o;
    wire [3:0] sd_en_o;
    wire last_read_o, last_write_o, wr_en_o, rd_en_o, sample_en_o, shift_en_o;
    wire [1:0] speed_o;
    wire full_cyc_o, rx_stall_o, tx_stall_o, active_o;
    logic sr_wr_ready_i = 1, sr_rd_ready_i = 1;
    int tx_bytes = 0, rx_bytes = 0, fired_commands = 0;
    int last_rx_bytes = 0, last_tx_bytes = 0;
    bit chain = 0;
    spi_host_fsm #(.NumCS(2)) dut (.*);

    always @(posedge clk_i) begin
        if (rst_ni) begin
            if (wr_en_o) tx_bytes++;
            if (rd_en_o) rx_bytes++;
            if (wr_en_o && last_write_o) last_tx_bytes++;
            if (rd_en_o && last_read_o) last_rx_bytes++;
            if (command_valid_i && command_ready_o) fired_commands++;
            if (chain && rx_bytes < 2 && csb_o !== 2'b10)
                $fatal(1, "CS0 deasserted before contiguous segments finished");
            if (csb_o == 2'b00) $fatal(1, "both chip selects asserted");
        end
    end

    task send(input bit cs, input bit write_data, input bit read_data,
              input bit keep_cs, input int bytes);
        @(negedge clk_i);
        command_valid_i = 1;
        command_csid_i = cs;
        command_i = '0;
        command_i.configopts.clkdiv = 2;
        command_i.segment.speed = Standard;
        command_i.segment.cmd_wr_en = write_data;
        command_i.segment.cmd_rd_en = read_data;
        command_i.segment.csaat = keep_cs;
        command_i.segment.len = 20'(bytes - 1);
        do @(posedge clk_i); while (!command_ready_o);
        @(negedge clk_i);
        command_valid_i = 0;
    endtask

    task idle_with_cs(input logic [1:0] expected);
        do @(negedge clk_i); while (active_o || csb_o != expected);
    endtask

    initial begin
        #30000;
        $fatal(1, "SPI FSM regression timed out: commands=%0d bytes=%0d/%0d cs=%b",
               fired_commands, tx_bytes, rx_bytes, csb_o);
    end

    initial begin
        logic frozen_sck;
        repeat (4) @(negedge clk_i);
        rst_ni = 1;
        en_i = 1;
        send(0, 1, 0, 1, 2);
        idle_with_cs(2'b10);
        if (tx_bytes != 2 || rx_bytes != 0)
            $fatal(1, "write segment count mismatch");
        chain = 1;
        sr_rd_ready_i = 0;
        send(0, 0, 1, 0, 2);
        do @(negedge clk_i); while (!rx_stall_o);
        frozen_sck = sck_o;
        repeat (5) begin
            @(negedge clk_i);
            if (!rx_stall_o || wr_en_o || rd_en_o || shift_en_o || sample_en_o ||
                sck_o !== frozen_sck || csb_o !== 2'b10)
                $fatal(1, "SPI activity escaped RX stall");
        end
        sr_rd_ready_i = 1;
        idle_with_cs(2'b11);
        chain = 0;
        if (tx_bytes != 2 || rx_bytes != 2 || last_rx_bytes != 1)
            $fatal(1, "resumed segment count mismatch");

        send(1, 1, 0, 1, 1);
        idle_with_cs(2'b01);
        if (tx_bytes != 3) $fatal(1, "second device TX count mismatch");
        sw_rst_i = 1;
        idle_with_cs(2'b11);
        if (sck_o !== 0 || sd_en_o !== 0)
            $fatal(1, "software reset did not leave idle outputs");
        sw_rst_i = 0;
        send(0, 1, 1, 0, 1);
        idle_with_cs(2'b11);
        if (fired_commands != 4 || tx_bytes != 4 || rx_bytes != 3 ||
            last_rx_bytes != 2 || last_tx_bytes != 3)
            $fatal(1, "command or byte count mismatch after software reset: %0d, %0d, %0d, %0d, %0d",
                   fired_commands, tx_bytes, rx_bytes, last_tx_bytes, last_rx_bytes);
        $display("PASS: %0d commands, %0d TX and %0d RX bytes with CS continuity, stall and reset",
                 fired_commands, tx_bytes, rx_bytes);
        $finish;
    end
endmodule
