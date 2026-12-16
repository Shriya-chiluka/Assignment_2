`timescale 1ns / 1ps

module tb_ram_basic;

    localparam DATA_WIDTH = 32;
    localparam DATA_DEPTH = 256;
    localparam ADDR_WIDTH = 8;

    reg                   clk;
    // Port A (Write)
    reg                   write_en;
    reg  [ADDR_WIDTH-1:0] write_addr;
    reg  [DATA_WIDTH-1:0] write_data;
    // Port B (Read)
    reg                   read_en;
    reg  [ADDR_WIDTH-1:0] read_addr;
    wire [DATA_WIDTH-1:0] read_data;

    // 100 MHz clock (10 ns period)
    initial clk = 1'b0;
    always #5 clk = ~clk;

    // Instantiate Dual-Port RAM
    ram_dp #(
        .DataWidth(DATA_WIDTH),
        .DataDepth(DATA_DEPTH),
        .AddrWidth(ADDR_WIDTH)
    ) dut (
        .write_clk  (clk),
        .write_en   (write_en),
        .write_addr (write_addr),
        .write_data (write_data),
        .read_clk   (clk),
        .read_en    (read_en),
        .read_addr  (read_addr),
        .read_data  (read_data)
    );

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_ram_basic);

        // Initialize signals
        write_en   = 1'b0;
        write_addr = 8'd0;
        write_data = 32'd0;
        read_en    = 1'b0;
        read_addr  = 8'd0;

        @(posedge clk);

        // 1. Write data to address 10 using Port A
        #1;
        write_en   = 1'b1;
        write_addr = 8'd10;
        write_data = 32'hDEAD_BEEF;
        @(posedge clk);

        // 2. Read address 10 using Port B
        #1;
        write_en   = 1'b0;
        read_en    = 1'b1;
        read_addr  = 8'd10;
        @(posedge clk);
        #1;
        $display("Time %0t: Read Addr 10 -> 0x%08h", $time, read_data);

        // 3. Write different data to address 20 and read it back
        write_en   = 1'b1;
        write_addr = 8'd20;
        write_data = 32'hCAFE_1234;
        read_en    = 1'b0;
        @(posedge clk);

        #1;
        write_en   = 1'b0;
        read_en    = 1'b1;
        read_addr  = 8'd20;
        @(posedge clk);
        #1;
        $display("Time %0t: Read Addr 20 -> 0x%08h", $time, read_data);

        // 4. Simultaneous access: Write to Addr 30 (Port A) while reading Addr 10 (Port B)
        write_en   = 1'b1;
        write_addr = 8'd30;
        write_data = 32'h1122_3344;
        read_en    = 1'b1;
        read_addr  = 8'd10;
        @(posedge clk);
        #1;
        $display("Time %0t: Simultaneous Read Addr 10 -> 0x%08h (while writing Addr 30)", $time, read_data);

        // Read back Addr 30 to confirm simultaneous write succeeded
        write_en   = 1'b0;
        read_addr  = 8'd30;
        @(posedge clk);
        #1;
        $display("Time %0t: Read Addr 30 -> 0x%08h", $time, read_data);

        repeat (2) @(posedge clk);
        $finish;
    end

endmodule
