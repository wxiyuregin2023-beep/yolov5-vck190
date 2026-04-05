module ddr4_axi_sim #(
    parameter ADDR_W = 32,
    parameter DATA_W = 512,
    parameter ID_W = 4,
    parameter MEM_BYTES = 1 << 20
)(
    input  wire                  clk,
    input  wire                  rst_n,
    input  wire [ID_W-1:0]       s_axi_awid,
    input  wire [ADDR_W-1:0]     s_axi_awaddr,
    input  wire [7:0]            s_axi_awlen,
    input  wire [2:0]            s_axi_awsize,
    input  wire [1:0]            s_axi_awburst,
    input  wire                  s_axi_awvalid,
    output reg                   s_axi_awready,
    input  wire [DATA_W-1:0]     s_axi_wdata,
    input  wire [DATA_W/8-1:0]   s_axi_wstrb,
    input  wire                  s_axi_wlast,
    input  wire                  s_axi_wvalid,
    output reg                   s_axi_wready,
    output reg  [ID_W-1:0]       s_axi_bid,
    output reg  [1:0]            s_axi_bresp,
    output reg                   s_axi_bvalid,
    input  wire                  s_axi_bready,
    input  wire [ID_W-1:0]       s_axi_arid,
    input  wire [ADDR_W-1:0]     s_axi_araddr,
    input  wire [7:0]            s_axi_arlen,
    input  wire [2:0]            s_axi_arsize,
    input  wire [1:0]            s_axi_arburst,
    input  wire                  s_axi_arvalid,
    output reg                   s_axi_arready,
    output reg  [ID_W-1:0]       s_axi_rid,
    output reg  [DATA_W-1:0]     s_axi_rdata,
    output reg  [1:0]            s_axi_rresp,
    output reg                   s_axi_rlast,
    output reg                   s_axi_rvalid,
    input  wire                  s_axi_rready
);
    localparam int BYTE_LANES = DATA_W / 8;

    reg [7:0] mem [0:MEM_BYTES-1];

    reg              wr_active;
    reg [ADDR_W-1:0] wr_addr;
    reg [7:0]        wr_beats_left;
    reg [ID_W-1:0]   wr_id;

    reg              rd_active;
    reg [ADDR_W-1:0] rd_addr;
    reg [7:0]        rd_beats_left;
    reg [ID_W-1:0]   rd_id;

    integer i;
    integer byte_idx;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            s_axi_awready <= 1'b1;
            s_axi_wready  <= 1'b0;
            s_axi_bid     <= '0;
            s_axi_bresp   <= 2'b00;
            s_axi_bvalid  <= 1'b0;
            wr_active     <= 1'b0;
            wr_addr       <= '0;
            wr_beats_left <= '0;
            wr_id         <= '0;
        end else begin
            if (s_axi_bvalid && s_axi_bready) begin
                s_axi_bvalid <= 1'b0;
            end

            if (!wr_active && s_axi_awvalid && s_axi_awready) begin
                wr_active     <= 1'b1;
                wr_addr       <= s_axi_awaddr;
                wr_beats_left <= s_axi_awlen + 8'd1;
                wr_id         <= s_axi_awid;
                s_axi_awready <= 1'b0;
                s_axi_wready  <= 1'b1;
            end else if (wr_active && s_axi_wvalid && s_axi_wready) begin
                for (byte_idx = 0; byte_idx < BYTE_LANES; byte_idx = byte_idx + 1) begin
                    if (s_axi_wstrb[byte_idx] && (wr_addr + byte_idx) < MEM_BYTES) begin
                        mem[wr_addr + byte_idx] <= s_axi_wdata[byte_idx*8 +: 8];
                    end
                end
                wr_addr <= wr_addr + BYTE_LANES;
                if (wr_beats_left != 0) begin
                    wr_beats_left <= wr_beats_left - 8'd1;
                end
                if ((wr_beats_left == 8'd1) || s_axi_wlast) begin
                    wr_active     <= 1'b0;
                    s_axi_wready  <= 1'b0;
                    s_axi_awready <= 1'b1;
                    s_axi_bid     <= wr_id;
                    s_axi_bresp   <= 2'b00;
                    s_axi_bvalid  <= 1'b1;
                end
            end
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            s_axi_arready <= 1'b1;
            s_axi_rid     <= '0;
            s_axi_rdata   <= '0;
            s_axi_rresp   <= 2'b00;
            s_axi_rlast   <= 1'b0;
            s_axi_rvalid  <= 1'b0;
            rd_active     <= 1'b0;
            rd_addr       <= '0;
            rd_beats_left <= '0;
            rd_id         <= '0;
        end else begin
            if (!rd_active && s_axi_arvalid && s_axi_arready) begin
                rd_active     <= 1'b1;
                rd_addr       <= s_axi_araddr;
                rd_beats_left <= s_axi_arlen + 8'd1;
                rd_id         <= s_axi_arid;
                s_axi_arready <= 1'b0;
            end

            if (rd_active && (!s_axi_rvalid || (s_axi_rvalid && s_axi_rready))) begin
                for (i = 0; i < BYTE_LANES; i = i + 1) begin
                    if ((rd_addr + i) < MEM_BYTES) begin
                        s_axi_rdata[i*8 +: 8] <= mem[rd_addr + i];
                    end else begin
                        s_axi_rdata[i*8 +: 8] <= 8'h00;
                    end
                end
                s_axi_rid    <= rd_id;
                s_axi_rresp  <= 2'b00;
                s_axi_rvalid <= 1'b1;
                s_axi_rlast  <= (rd_beats_left == 8'd1);
                rd_addr      <= rd_addr + BYTE_LANES;
                if (rd_beats_left != 0) begin
                    rd_beats_left <= rd_beats_left - 8'd1;
                end
                if (rd_beats_left == 8'd1) begin
                    rd_active     <= 1'b0;
                    s_axi_arready <= 1'b1;
                end
            end else if (s_axi_rvalid && s_axi_rready) begin
                s_axi_rvalid <= 1'b0;
                s_axi_rlast  <= 1'b0;
            end
        end
    end
endmodule
