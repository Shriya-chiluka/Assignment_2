`timescale 1ns / 10ps
`include "ram_dp_generic.v"

module ram_dp #(
    parameter DataWidth   = 8,
    parameter DataDepth   = 1024,
    parameter AddrWidth   = 10,
    parameter MaskEnable  = 0,
    parameter InitFile    = "",
    parameter InitValue   = 0,
    parameter InitCount   = 0,
    parameter VendorImpl  = "",
    parameter VendorDebug = 0
) (
    input  wire                 write_clk,
    input  wire                 write_en,
    input  wire [AddrWidth-1:0] write_addr,
    input  wire [DataWidth-1:0] write_data,
    input  wire [DataWidth-1:0] write_mask,

    input  wire                 read_clk,
    input  wire                 read_en,
    input  wire [AddrWidth-1:0] read_addr,
    output wire [DataWidth-1:0] read_data
);

generate
case (VendorImpl)

default: // Generic synthesizable Verilog memory
    ram_dp_generic #(
        .DataWidth  (DataWidth),
        .DataDepth  (DataDepth),
        .AddrWidth  (AddrWidth),
        .MaskEnable (MaskEnable),
        .InitFile   (InitFile),
        .InitValue  (InitValue),
        .InitCount  (InitCount)
    ) ram_dp_generic_0 (
        .write_clk  (write_clk),
        .write_en   (write_en),
        .write_addr (write_addr),
        .write_data (write_data),
        .write_mask (write_mask),
        .read_clk   (read_clk),
        .read_en    (read_en),
        .read_addr  (read_addr),
        .read_data  (read_data)
    );

endcase
endgenerate

endmodule
