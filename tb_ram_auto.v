`timescale 1ns / 10ps

module tb_ram_top_auto;

    reg         clk;
    // Port A (Write)
    reg         write_en;
    reg  [7:0]  write_addr;
    reg  [31:0] write_data;
    // Port B (Read)
    reg         read_en;
    reg  [7:0]  read_addr;
    wire [31:0] read_data;

    integer i;
    integer errors;
    reg [31:0] expected_data;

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
        $dumpvars(0, tb_ram_top_auto);

        write_en   = 1'b0;
        write_addr = 8'h00;
        write_data = 32'h0000_0000;
        read_en    = 1'b0;
        read_addr  = 8'h00;
        errors     = 0;

        // ------------------------------------------------------------
        // Step 1: Write incremental data to all 256 locations (Port A)
        // ------------------------------------------------------------
        for (i = 0; i < 256; i = i + 1) begin
            @(negedge clk);
            write_en   = 1'b1;
            write_addr = i[7:0];
            write_data = i[31:0]; // 0x00000000 to 0x000000FF
        end

        // Finish final write cycle before starting readback
        @(negedge clk);
        write_en = 1'b0;

        // ------------------------------------------------------------
        // Step 2 (Read) & Step 3 (Check)
        // ------------------------------------------------------------
        for (i = 0; i < 256; i = i + 1) begin
            @(negedge clk);
            read_en   = 1'b1;
            read_addr = i[7:0];

            // Wait 1 clock cycle for registered read_data output
            @(posedge clk);
            #1;

            expected_data = i[31:0];
            if (read_data !== expected_data) begin
                $display("ERROR at Address %0d (0x%02h): Expected = 0x%08h, Received = 0x%08h",
                         i, i[7:0], expected_data, read_data);
                errors = errors + 1;
            end
        end

        @(negedge clk);
        read_en = 1'b0;

        // Final Summary Report
        $display("----------------------------------------");
        $display("MEMORY TEST COMPLETE");
        $display("Addresses tested : %0d", 256);
        $display("Errors           : %0d", errors);
        if (errors == 0)
            $display("RESULT           : PASS");
        else
            $display("RESULT           : FAIL");
        $display("----------------------------------------");

        #20;
        $finish;
    end

endmodule
