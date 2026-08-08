module ram_design #(
    parameter DATA_WIDTH = 32,
    parameter ADDR_WIDTH = 4,
    parameter DEPTH      = 16
)
 (
    input                       clk,
    input                       rst_n,

    // Write Port
    input                       write_enb,
    input  [ADDR_WIDTH-1:0]     wr_addr,
    input  [DATA_WIDTH-1:0]     wdata,

    // Read Port
    input  [ADDR_WIDTH-1:0]     rd_addr,
    output reg [DATA_WIDTH-1:0] rdata
);

reg [DATA_WIDTH-1:0] memory [0:DEPTH-1];
integer i;

always @(posedge clk)
begin
    if(!rst_n)
    begin
        for(i=0; i<DEPTH; i=i+1)
            memory[i] <= {DATA_WIDTH{1'b0}};
        rdata <= {DATA_WIDTH{1'b0}};
    end
    else
    begin
        // WRITE: Write to RAM (combinational write - same cycle)
        if(write_enb && (wr_addr < DEPTH))
            memory[wr_addr] <= wdata;
        
        // READ: Read from RAM (registered output - next cycle)
        if(rd_addr < DEPTH)
            rdata <= memory[rd_addr];
        else
            rdata <= {DATA_WIDTH{1'b0}};
    end
end

endmodule