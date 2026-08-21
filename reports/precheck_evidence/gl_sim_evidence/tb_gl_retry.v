`timescale 1ns/1ps
// GL retry probe: can repeated (trigger + wait) unlock the unreset-state x deadlock?
module tb_gl_retry;
    reg wb_clk_i, wb_rst_i, wbs_stb_i, wbs_cyc_i, wbs_we_i;
    reg [3:0] wbs_sel_i;
    reg [31:0] wbs_dat_i, wbs_adr_i;
    wire wbs_ack_o;
    wire [31:0] wbs_dat_o;
    reg [127:0] la_data_in, la_oenb;
    wire [127:0] la_data_out;
    wire [15:0] io_in, io_out, io_oeb;
    wire [2:0] irq;
    wire vccd1 = 1'b1;
    wire vssd1 = 1'b0;
    integer errors = 0;

    user_proj_example dut (
        .wb_clk_i(wb_clk_i), .wb_rst_i(wb_rst_i),
        .wbs_stb_i(wbs_stb_i), .wbs_cyc_i(wbs_cyc_i), .wbs_we_i(wbs_we_i),
        .wbs_sel_i(wbs_sel_i), .wbs_dat_i(wbs_dat_i), .wbs_adr_i(wbs_adr_i),
        .wbs_ack_o(wbs_ack_o), .wbs_dat_o(wbs_dat_o),
        .la_data_in(la_data_in), .la_data_out(la_data_out), .la_oenb(la_oenb),
        .io_in(io_in), .io_out(io_out), .io_oeb(io_oeb), .irq(irq),
        .vccd1(vccd1), .vssd1(vssd1)
    );

    initial wb_clk_i = 0;
    always #7.5 wb_clk_i = ~wb_clk_i;

    task wb_write(input [31:0] addr, input [31:0] data);
        begin
            @(posedge wb_clk_i);
            wbs_cyc_i=1; wbs_stb_i=1; wbs_we_i=1; wbs_sel_i=4'hf;
            wbs_adr_i=addr; wbs_dat_i=data;
            @(posedge wb_clk_i);
            while (!wbs_ack_o) @(posedge wb_clk_i);
            wbs_cyc_i=0; wbs_stb_i=0; wbs_we_i=0;
        end
    endtask

    task wb_read(input [31:0] addr, output [31:0] data);
        begin
            @(posedge wb_clk_i);
            wbs_cyc_i=1; wbs_stb_i=1; wbs_we_i=0; wbs_sel_i=4'hf;
            wbs_adr_i=addr; wbs_dat_i=0;
            @(posedge wb_clk_i);
            while (!wbs_ack_o) @(posedge wb_clk_i);
            data = wbs_dat_o;
            wbs_cyc_i=0; wbs_stb_i=0;
        end
    endtask

    reg [31:0] read_data, expected_hash [0:7];
    integer i, attempt, unlocked;

    initial begin
        expected_hash[0]=32'hba7816bf; expected_hash[1]=32'h8f01cfea;
        expected_hash[2]=32'h414140de; expected_hash[3]=32'h5dae2223;
        expected_hash[4]=32'hb00361a3; expected_hash[5]=32'h96177a9c;
        expected_hash[6]=32'hb410ff61; expected_hash[7]=32'hf20015ad;

        wb_rst_i=1; wbs_stb_i=0; wbs_cyc_i=0; wbs_we_i=0; wbs_sel_i=0;
        wbs_dat_i=0; wbs_adr_i=0; la_data_in=0; la_oenb={128{1'b1}};
        repeat(3) @(posedge wb_clk_i);
        wb_rst_i=0;
        repeat(2) @(posedge wb_clk_i);

        // write message ("abc" padded)
        wb_write(32'h0, 32'h61626380);
        for (i=1; i<15; i=i+1) wb_write(32'h0, 32'h0);
        wb_write(32'h0, 32'h00000018);
        $display("[%0t] msg written", $time);

        unlocked = 0;
        for (attempt = 0; (attempt < 8) && (unlocked == 0); attempt = attempt + 1) begin
            wb_write(32'h4, 32'h00000001);          // trigger
            repeat (600) @(posedge wb_clk_i);        // wait > 64 rounds
            wb_read(32'h0, read_data);               // status
            $display("[%0t] attempt %0d: status=0x%08x eoc=%b",
                     $time, attempt, read_data, read_data[31]);
            if (read_data[31] === 1'b1) begin
                unlocked = 1;
                $display("[%0t] UNLOCKED at attempt %0d", $time, attempt);
            end
        end

        if (unlocked) begin
            for (i = 0; i < 8; i = i + 1) begin
                wb_read(32'h4, read_data);
                if (read_data === expected_hash[i])
                    $display("  H[%0d] = 0x%08x OK", i, read_data);
                else begin
                    $display("  H[%0d] = 0x%08x EXP 0x%08x MISMATCH", i, read_data, expected_hash[i]);
                    errors = errors + 1;
                end
            end
            if (errors == 0) $display("=== RETRY SIM: ALL HASH WORDS CORRECT ===");
            else $display("=== RETRY SIM: %0d HASH ERRORS ===", errors);
        end else begin
            $display("=== RETRY SIM: DEADLOCK - 8 TRIGGERS ALL FAILED (x not recoverable) ===");
        end
        $finish;
    end
endmodule
