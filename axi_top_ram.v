module axi_top_ram #(
    parameter DATA_WIDTH = 32,
    parameter ADDR_WIDTH = 4,
    parameter DEPTH      = 16
)(
    input  wire                     aclk,
    input  wire                     arstn,
    input  wire [ADDR_WIDTH-1:0]    s_axi_awaddr,
    input  wire                     s_axi_awvalid,
    output reg                      s_axi_awready,
    input  wire [DATA_WIDTH-1:0]    s_axi_wdata,
    input  wire                     s_axi_wvalid,
    output reg                      s_axi_wready,
    output reg [1:0]                s_axi_bresp,
    output reg                      s_axi_bvalid,
    input  wire                     s_axi_bready,
    input  wire [ADDR_WIDTH-1:0]    s_axi_araddr,
    input  wire                     s_axi_arvalid,
    output reg                      s_axi_arready,
    output reg [DATA_WIDTH-1:0]     s_axi_rdata,
    output reg [1:0]                s_axi_rresp,
    output reg                      s_axi_rvalid,
    input  wire                     s_axi_rready
);

localparam RESP_OKAY   = 2'b00;
localparam RESP_SLVERR = 2'b10;

// Write FSM States
localparam WR_IDLE = 2'd0;
localparam WR_DATA = 2'd1;
localparam WR_RESP = 2'd2;

// Read FSM States
localparam RD_IDLE = 2'd0;
localparam RD_DATA = 2'd1;

reg [1:0] write_state;
reg [1:0] read_state;
reg [ADDR_WIDTH-1:0] write_addr_reg;
reg [ADDR_WIDTH-1:0] read_addr_reg;

reg                     ram_write_enable;
reg [ADDR_WIDTH-1:0]    ram_wr_addr;
reg [ADDR_WIDTH-1:0]    ram_rd_addr;
reg [DATA_WIDTH-1:0]    ram_write_data;
wire [DATA_WIDTH-1:0]   ram_rdata;

ram_design #(
    .DATA_WIDTH(DATA_WIDTH),
    .ADDR_WIDTH(ADDR_WIDTH),
    .DEPTH(DEPTH)
) u_ram (
    .clk       (aclk),
    .rst_n     (arstn),
    .write_enb (ram_write_enable),
    .wr_addr   (ram_wr_addr),
    .wdata     (ram_write_data),
    .rd_addr   (ram_rd_addr),
    .rdata     (ram_rdata)
);

//============================================================
// WRITE FSM - SIMPLIFIED
//============================================================
always @(posedge aclk or negedge arstn)
begin
    if(!arstn)
    begin
        write_state       <= WR_IDLE;
        write_addr_reg    <= 0;
        s_axi_awready     <= 1'b0;
        s_axi_wready      <= 1'b0;
        s_axi_bvalid      <= 1'b0;
        s_axi_bresp       <= RESP_OKAY;
        ram_write_enable  <= 1'b0;
        ram_wr_addr       <= 0;
        ram_write_data    <= 0;
    end
    else
    begin
        // Defaults
        ram_write_enable <= 1'b0;
        s_axi_awready    <= 1'b0;
        s_axi_wready     <= 1'b0;

        case(write_state)
            WR_IDLE:
            begin
                s_axi_awready <= 1'b1;
                s_axi_wready  <= 1'b1;
                s_axi_bvalid  <= 1'b0;
                s_axi_bresp   <= RESP_OKAY;

                if(s_axi_awvalid && s_axi_awready) 
                begin
                    write_addr_reg <= s_axi_awaddr;
                    s_axi_awready  <= 1'b0;
                    
                    if(s_axi_wvalid && s_axi_wready) begin
                        ram_wr_addr      <= s_axi_awaddr;
                        ram_write_data   <= s_axi_wdata;
                        ram_write_enable <= 1'b1;
                        s_axi_wready     <= 1'b0;
                        write_state      <= WR_RESP;
                    end
                    else begin
                        write_state      <= WR_DATA;
                    end
                end
                else if(s_axi_wvalid && s_axi_wready) begin
                    ram_write_data <= s_axi_wdata;
                    s_axi_wready   <= 1'b0;
                    // Wait for address
                end
            end

            WR_DATA:
            begin
                s_axi_wready  <= 1'b1;
                s_axi_awready <= 1'b0;

                if(s_axi_wvalid && s_axi_wready)
                begin
                    ram_wr_addr      <= write_addr_reg;
                    ram_write_data   <= s_axi_wdata;
                    ram_write_enable <= 1'b1;
                    s_axi_wready     <= 1'b0;
                    write_state      <= WR_RESP;
                end
            end

            WR_RESP:
            begin
                s_axi_bvalid  <= 1'b1;
                s_axi_bresp   <= RESP_OKAY;
                s_axi_awready <= 1'b0;
                s_axi_wready  <= 1'b0;

                if(s_axi_bvalid && s_axi_bready)
                begin
                    s_axi_bvalid <= 1'b0;
                    write_state  <= WR_IDLE;
                end
            end

            default:
            begin
                write_state      <= WR_IDLE;
                s_axi_awready    <= 1'b0;
                s_axi_wready     <= 1'b0;
                s_axi_bvalid     <= 1'b0;
                s_axi_bresp      <= RESP_SLVERR;
                ram_write_enable <= 1'b0;
            end
        endcase
    end
end

//============================================================
// READ FSM - SIMPLIFIED
//============================================================
always @(posedge aclk or negedge arstn)
begin
    if(!arstn)
    begin
        read_state       <= RD_IDLE;
        read_addr_reg    <= 0;
        s_axi_arready    <= 1'b0;
        s_axi_rvalid     <= 1'b0;
        s_axi_rdata      <= 0;
        s_axi_rresp      <= RESP_OKAY;
        ram_rd_addr      <= 0;
    end
    else
    begin
        case(read_state)
            RD_IDLE:
            begin
                s_axi_arready <= 1'b1;
                s_axi_rvalid  <= 1'b0;
                
                if(s_axi_arvalid && s_axi_arready)
                begin
                    read_addr_reg <= s_axi_araddr;
                    s_axi_arready <= 1'b0;
                    ram_rd_addr   <= s_axi_araddr;
                    read_state    <= RD_DATA;
                end
            end
            
            RD_DATA:
            begin
                s_axi_arready <= 1'b0;
                s_axi_rdata   <= ram_rdata;
                s_axi_rresp   <= RESP_OKAY;
                s_axi_rvalid  <= 1'b1;
                
                if(s_axi_rvalid && s_axi_rready)
                begin
                    s_axi_rvalid <= 1'b0;
                    read_state   <= RD_IDLE;
                end
            end
            
            default:
            begin
                read_state    <= RD_IDLE;
                s_axi_arready <= 1'b0;
                s_axi_rvalid  <= 1'b0;
                s_axi_rresp   <= RESP_SLVERR;
            end
        endcase
    end
end

endmodule