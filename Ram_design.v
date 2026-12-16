module ram_dp #(
    parameter DataWidth  = 32,
    parameter DataDepth  = 256,
    parameter AddrWidth  = 8,
    parameter InitFile   = "",
    parameter InitValue  = 0,
    parameter InitCount  = 0,
    parameter VendorImpl = ""
)(
    input  wire                 write_clk,
    input  wire                 write_en,
    input  wire [AddrWidth-1:0] write_addr,
    input  wire [DataWidth-1:0] write_data,

    input  wire                 read_clk,
    input  wire                 read_en,
    input  wire [AddrWidth-1:0] read_addr,
    output wire [DataWidth-1:0] read_data
);

    ram_dp_generic #(
        .DataWidth(DataWidth),
        .DataDepth(DataDepth),
        .AddrWidth(AddrWidth),
        .InitFile(InitFile),
        .InitValue(InitValue),
        .InitCount(InitCount)
    ) inst (
        .write_clk(write_clk),
        .write_en(write_en),
        .write_addr(write_addr),
        .write_data(write_data),
        .read_clk(read_clk),
        .read_en(read_en),
        .read_addr(read_addr),
        .read_data(read_data)
    );

endmodule

module ram_dp_generic #(
    parameter DataWidth = 32,
    parameter DataDepth = 256,
    parameter AddrWidth = 8,
    parameter InitFile  = "",
    parameter InitValue = 0,
    parameter InitCount = 0
)(
    input  wire                 write_clk,
    input  wire                 write_en,
    input  wire [AddrWidth-1:0] write_addr,
    input  wire [DataWidth-1:0] write_data,

    input  wire                 read_clk,
    input  wire                 read_en,
    input  wire [AddrWidth-1:0] read_addr,
    output reg  [DataWidth-1:0] read_data
);

    reg [DataWidth-1:0] mem [0:DataDepth-1];
    integer i;

    initial begin
        if (InitFile != "") begin
            $readmemh(InitFile, mem);
        end else if (InitCount > 0) begin
            for (i = 0; i < InitCount; i = i + 1)
                mem[i] = InitValue;
        end
    end

    always @(posedge write_clk) begin
        if (write_en)
            mem[write_addr] <= write_data;
    end

    always @(posedge read_clk) begin
        if (read_en)
            read_data <= mem[read_addr];
    end

endmodule
