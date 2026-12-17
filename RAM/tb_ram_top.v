`timescale 1ns / 10ps

module tb_ram_top_basic;

    reg         clk;
    // Port A (Write)
    reg         write_en;
    reg  [7:0]  write_addr;
    reg  [31:0] write_data;
    // Port B (Read)
    reg         read_en;
    reg  [7:0]  read_addr;
    wire [31:0] read_data;

    // Instantiate top-level RAM wrapper
    ram_top dut (
        .write_clk  (clk),
        .write_en   (write_en),
        .write_addr (write_addr),
        .write_data (write_data),
        .read_clk   (clk),
        .read_en    (read_en),
        .read_addr  (read_addr),
        .read_data  (read_data)
    );

    // 100 MHz clock (10 ns period)
    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_ram_top_basic);

        write_en   = 1'b0;
        write_addr = 8'h00;
        write_data = 32'h0000_0000;
        read_en    = 1'b0;
        read_addr  = 8'h00;

        // 1. Write data to one address using Port A (Addr 0x10 <- 0xDEADBEEF)
        @(negedge clk);
        write_en   = 1'b1;
        write_addr = 8'h10;
        write_data = 32'hDEAD_BEEF;

        @(negedge clk);
        write_en   = 1'b0;

        // 2. Read that address using Port B (Addr 0x10)
        read_en    = 1'b1;
        read_addr  = 8'h10;

        @(posedge clk);
        #1;
        $display("[Test 1 & 2] Read Addr 0x10 = 0x%08h (Expected: 0xDEADBEEF)", read_data);

        // 3. Write different data to another address and read it back (Addr 0x25 <- 0x12345678)
        @(negedge clk);
        read_en    = 1'b0;
        write_en   = 1'b1;
        write_addr = 8'h25;
        write_data = 32'h1234_5678;

        @(negedge clk);
        write_en   = 1'b0;
        read_en    = 1'b1;
        read_addr  = 8'h25;

        @(posedge clk);
        #1;
        $display("[Test 3]     Read Addr 0x25 = 0x%08h (Expected: 0x12345678)", read_data);

        // 4. Access different addresses simultaneously through both ports
        @(negedge clk);
        write_en   = 1'b1;
        write_addr = 8'h30;
        write_data = 32'hCAFE_BABE;
        read_en    = 1'b1;
        read_addr  = 8'h10;

        @(posedge clk);
        #1;
        $display("[Test 4a]    Simultaneous Write 0x30 & Read 0x10 -> read_data = 0x%08h (Expected: 0xDEADBEEF)", read_data);

        // Verify simultaneous write to 0x30 succeeded
        @(negedge clk);
        write_en   = 1'b0;
        read_en    = 1'b1;
        read_addr  = 8'h30;

        @(posedge clk);
        #1;
        $display("[Test 4b]    Read back Addr 0x30 = 0x%08h (Expected: 0xCAFEBABE)", read_data);

        @(negedge clk);
        read_en = 1'b0;
        #20;
        $finish;
    end

endmodule
