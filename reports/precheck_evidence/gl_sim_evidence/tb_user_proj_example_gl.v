// GL (gate-level) simulation testbench - auto-generated from tb_user_proj_example.v
// DUT: m3_run16 GL netlist + sky130_fd_sc_hd functional models (zero delay)
`timescale 1ns/1ps

// Testbench for user_proj_example (SHA-256 Wishbone interface)
// Tests: reset → write 16 msg words → start → poll eoc → read 8 hash words
// Test vector: SHA-256("abc") = ba7816bf 8f01cfea 414140de 5dae2223 b00361a3 96177a9c b410ff61 f20015ad

module tb_user_proj_example;

    reg         wb_clk_i;
    reg         wb_rst_i;
    reg         wbs_stb_i;
    reg         wbs_cyc_i;
    reg         wbs_we_i;
    reg  [3:0]  wbs_sel_i;
    reg  [31:0] wbs_dat_i;
    reg  [31:0] wbs_adr_i;
    wire        wbs_ack_o;
    wire [31:0] wbs_dat_o;

    reg  [127:0] la_data_in;
    wire [127:0] la_data_out;
    reg  [127:0] la_oenb;
    wire [15:0]  io_in;
    wire [15:0]  io_out;
    wire [15:0]  io_oeb;
    wire [2:0]   irq;

    integer errors = 0;
    wire vccd1 = 1'b1;  // GL power
    wire vssd1 = 1'b0;  // GL ground


    user_proj_example dut (
        .wb_clk_i(wb_clk_i),
        .wb_rst_i(wb_rst_i),
        .wbs_stb_i(wbs_stb_i),
        .wbs_cyc_i(wbs_cyc_i),
        .wbs_we_i(wbs_we_i),
        .wbs_sel_i(wbs_sel_i),
        .wbs_dat_i(wbs_dat_i),
        .wbs_adr_i(wbs_adr_i),
        .wbs_ack_o(wbs_ack_o),
        .wbs_dat_o(wbs_dat_o),
        .la_data_in(la_data_in),
        .la_data_out(la_data_out),
        .la_oenb(la_oenb),
        .io_in(io_in),
        .io_out(io_out),
        .io_oeb(io_oeb),
        .irq(irq),
        .vccd1(vccd1),
        .vssd1(vssd1)
    );

    // Clock — 15ns period (66.7MHz)
    initial wb_clk_i = 0;
    always #7.5 wb_clk_i = ~wb_clk_i;

    // Wishbone write task
    task wb_write;
        input [31:0] addr;
        input [31:0] data;
        begin
            @(posedge wb_clk_i);
            wbs_cyc_i = 1; wbs_stb_i = 1; wbs_we_i = 1;
            wbs_sel_i = 4'hf; wbs_adr_i = addr; wbs_dat_i = data;
            @(posedge wb_clk_i);
            while (!wbs_ack_o) @(posedge wb_clk_i);
            wbs_cyc_i = 0; wbs_stb_i = 0; wbs_we_i = 0;
        end
    endtask

    // Wishbone read task
    task wb_read;
        input  [31:0] addr;
        output [31:0] data;
        begin
            @(posedge wb_clk_i);
            wbs_cyc_i = 1; wbs_stb_i = 1; wbs_we_i = 0;
            wbs_sel_i = 4'hf; wbs_adr_i = addr; wbs_dat_i = 0;
            @(posedge wb_clk_i);
            while (!wbs_ack_o) @(posedge wb_clk_i);
            data = wbs_dat_o;
            wbs_cyc_i = 0; wbs_stb_i = 0;
        end
    endtask

    reg [31:0] read_data;
    reg [31:0] expected_hash [0:7];
    integer i, j;

    initial begin
        // Expected SHA-256("abc")
        expected_hash[0] = 32'hba7816bf;
        expected_hash[1] = 32'h8f01cfea;
        expected_hash[2] = 32'h414140de;
        expected_hash[3] = 32'h5dae2223;
        expected_hash[4] = 32'hb00361a3;
        expected_hash[5] = 32'h96177a9c;
        expected_hash[6] = 32'hb410ff61;
        expected_hash[7] = 32'hf20015ad;

        // Init
        wb_rst_i   = 1;
        wbs_stb_i  = 0;
        wbs_cyc_i  = 0;
        wbs_we_i   = 0;
        wbs_sel_i  = 0;
        wbs_dat_i  = 0;
        wbs_adr_i  = 0;
        la_data_in = 0;
        la_oenb    = {128{1'b1}}; // all LA high-Z (use wb_clk)

        // Reset
        repeat(3) @(posedge wb_clk_i);
        wb_rst_i = 0;
        repeat(2) @(posedge wb_clk_i);

        // ============================================================
        // Test 1: Write 16 message words (SHA-256 "abc" padded to 512 bits)
        // ============================================================
        $display("[%0t] TEST 1: Write 16 message words (SHA-256 'abc' padded)", $time);
        // W0 = 0x61626380 ("abc" + 0x80 padding)
        wb_write(32'h0, 32'h61626380);
        // W1..W14 = 0
        for (i = 1; i < 15; i = i + 1) begin
            wb_write(32'h0, 32'h00000000);
        end
        // W15 = 0x00000018 (24 bits = 0x18)
        wb_write(32'h0, 32'h00000018);
        $display("[%0t]   16 message words written OK", $time);

        // ============================================================
        // Test 2: Read status (should be not busy, wr_ptr=0 after wrap)
        // ============================================================
        $display("[%0t] TEST 2: Read status from addr 0x0", $time);
        wb_read(32'h0, read_data);
        $display("[%0t]   status = 0x%08x (eoc=%b, busy=%b, wr_ptr=%0d)",
                 $time, read_data, read_data[31], read_data[30], read_data[29:26]);

        // ============================================================
        // Test 3: Trigger hash computation (write to addr 0x4)
        // ============================================================
        $display("[%0t] TEST 3: Trigger hash (write 0x1 to addr 0x4)", $time);
        wb_write(32'h4, 32'h00000001);
        $display("[%0t]   Hash triggered OK", $time);

        // ============================================================
        // Test 4: Poll status until eoc=1
        // ============================================================
        $display("[%0t] TEST 4: Poll for EOC...", $time);
        for (i = 0; i < 200; i = i + 1) begin
            wb_read(32'h0, read_data);
            if (read_data[31] === 1'b1) begin
                $display("[%0t]   EOC received after %0d polls", $time, i);
                i = 200; // exit loop
            end
        end

        if (read_data[31] !== 1'b1) begin
            $display("[%0t]   ERROR: EOC never received!", $time);
            errors = errors + 1;
        end

        // ============================================================
        // Test 5: Read 8 hash words and compare with expected
        // ============================================================
        $display("[%0t] TEST 5: Read 8 hash words from addr 0x4", $time);
        for (j = 0; j < 8; j = j + 1) begin
            wb_read(32'h4, read_data);
            $display("[%0t]   H[%0d] = 0x%08x (expected 0x%08x) %s",
                     $time, j, read_data, expected_hash[j],
                     (read_data === expected_hash[j]) ? "OK" : "MISMATCH");
            if (read_data !== expected_hash[j])
                errors = errors + 1;
        end

        // ============================================================
        // Summary
        // ============================================================
        if (errors == 0)
            $display("\n=== ALL TESTS PASSED ===");
        else
            $display("\n=== %0d ERRORS ===", errors);

        $finish;
    end

    // Watchdog
    initial begin
        #200000;
        $display("ERROR: Timeout");
        $finish;
    end

endmodule
