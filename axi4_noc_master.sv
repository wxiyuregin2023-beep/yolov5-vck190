module axi4_noc_master #(
    parameter ADDR_W = 32,
    parameter DATA_W = 512,
    parameter ID_W = 4
)(
    input  wire                clk,
    input  wire                rst_n,
    input  wire                rd_cmd_valid,
    output reg                 rd_cmd_ready,
    input  wire [ADDR_W-1:0]   rd_cmd_addr,
    input  wire [15:0]         rd_cmd_beats,
    output reg                 rd_data_valid,
    input  wire                rd_data_ready,
    output reg  [DATA_W-1:0]   rd_data,
    output reg                 rd_data_last,
    input  wire                wr_cmd_valid,
    output reg                 wr_cmd_ready,
    input  wire [ADDR_W-1:0]   wr_cmd_addr,
    input  wire [15:0]         wr_cmd_beats,
    input  wire [DATA_W-1:0]   wr_data,
    input  wire [DATA_W/8-1:0] wr_strb,
    input  wire                wr_data_valid,
    output reg                 wr_data_ready,
    input  wire                wr_data_last,
    output reg                 wr_done,
    output reg  [ID_W-1:0]     m_axi_awid,
    output reg  [ADDR_W-1:0]   m_axi_awaddr,
    output reg  [7:0]          m_axi_awlen,
    output reg  [2:0]          m_axi_awsize,
    output reg  [1:0]          m_axi_awburst,
    output reg                 m_axi_awvalid,
    input  wire                m_axi_awready,
    output reg  [DATA_W-1:0]   m_axi_wdata,
    output reg  [DATA_W/8-1:0] m_axi_wstrb,
    output reg                 m_axi_wlast,
    output reg                 m_axi_wvalid,
    input  wire                m_axi_wready,
    input  wire [ID_W-1:0]     m_axi_bid,
    input  wire [1:0]          m_axi_bresp,
    input  wire                m_axi_bvalid,
    output reg                 m_axi_bready,
    output reg  [ID_W-1:0]     m_axi_arid,
    output reg  [ADDR_W-1:0]   m_axi_araddr,
    output reg  [7:0]          m_axi_arlen,
    output reg  [2:0]          m_axi_arsize,
    output reg  [1:0]          m_axi_arburst,
    output reg                 m_axi_arvalid,
    input  wire                m_axi_arready,
    input  wire [ID_W-1:0]     m_axi_rid,
    input  wire [DATA_W-1:0]   m_axi_rdata,
    input  wire [1:0]          m_axi_rresp,
    input  wire                m_axi_rlast,
    input  wire                m_axi_rvalid,
    output reg                 m_axi_rready
);
    localparam int DATA_BYTES = DATA_W / 8;
    localparam [2:0] AXI_SIZE = $clog2(DATA_BYTES);

    typedef enum logic [1:0] {
        ST_IDLE = 2'd0,
        ST_RD   = 2'd1,
        ST_WR   = 2'd2,
        ST_RESP = 2'd3
    } state_t;

    state_t state;
    reg [15:0] wr_beats_left;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state         <= ST_IDLE;
            rd_cmd_ready  <= 1'b1;
            wr_cmd_ready  <= 1'b1;
            rd_data_valid <= 1'b0;
            rd_data       <= '0;
            rd_data_last  <= 1'b0;
            wr_data_ready <= 1'b0;
            wr_done       <= 1'b0;
            wr_beats_left <= 16'd0;
            m_axi_awid    <= '0;
            m_axi_awaddr  <= '0;
            m_axi_awlen   <= '0;
            m_axi_awsize  <= AXI_SIZE;
            m_axi_awburst <= 2'b01;
            m_axi_awvalid <= 1'b0;
            m_axi_wdata   <= '0;
            m_axi_wstrb   <= '0;
            m_axi_wlast   <= 1'b0;
            m_axi_wvalid  <= 1'b0;
            m_axi_bready  <= 1'b0;
            m_axi_arid    <= '0;
            m_axi_araddr  <= '0;
            m_axi_arlen   <= '0;
            m_axi_arsize  <= AXI_SIZE;
            m_axi_arburst <= 2'b01;
            m_axi_arvalid <= 1'b0;
            m_axi_rready  <= 1'b0;
        end else begin
            wr_done <= 1'b0;

            if (rd_data_valid && rd_data_ready) begin
                rd_data_valid <= 1'b0;
                rd_data_last  <= 1'b0;
            end

            case (state)
                ST_IDLE: begin
                    rd_cmd_ready  <= 1'b1;
                    wr_cmd_ready  <= 1'b1;
                    wr_data_ready <= 1'b0;
                    m_axi_bready  <= 1'b0;
                    m_axi_rready  <= 1'b0;

                    if (rd_cmd_valid) begin
                        rd_cmd_ready  <= 1'b0;
                        wr_cmd_ready  <= 1'b0;
                        m_axi_araddr  <= rd_cmd_addr;
                        m_axi_arlen   <= rd_cmd_beats[7:0] - 8'd1;
                        m_axi_arvalid <= 1'b1;
                        state         <= ST_RD;
                    end else if (wr_cmd_valid) begin
                        rd_cmd_ready  <= 1'b0;
                        wr_cmd_ready  <= 1'b0;
                        m_axi_awaddr  <= wr_cmd_addr;
                        m_axi_awlen   <= wr_cmd_beats[7:0] - 8'd1;
                        m_axi_awvalid <= 1'b1;
                        wr_beats_left <= wr_cmd_beats;
                        state         <= ST_WR;
                    end
                end

                ST_RD: begin
                    if (m_axi_arvalid && m_axi_arready) begin
                        m_axi_arvalid <= 1'b0;
                        m_axi_rready  <= 1'b1;
                    end

                    if (m_axi_rvalid && m_axi_rready && (!rd_data_valid || rd_data_ready)) begin
                        rd_data       <= m_axi_rdata;
                        rd_data_valid <= 1'b1;
                        rd_data_last  <= m_axi_rlast;
                        if (m_axi_rlast) begin
                            m_axi_rready <= 1'b0;
                            state        <= ST_IDLE;
                        end
                    end
                end

                ST_WR: begin
                    if (m_axi_awvalid && m_axi_awready) begin
                        m_axi_awvalid <= 1'b0;
                        wr_data_ready <= 1'b1;
                    end

                    if (wr_data_valid && wr_data_ready) begin
                        m_axi_wdata  <= wr_data;
                        m_axi_wstrb  <= wr_strb;
                        m_axi_wlast  <= (wr_beats_left == 16'd1) || wr_data_last;
                        m_axi_wvalid <= 1'b1;
                        wr_data_ready <= 1'b0;
                    end

                    if (m_axi_wvalid && m_axi_wready) begin
                        if (wr_beats_left != 16'd0) begin
                            wr_beats_left <= wr_beats_left - 16'd1;
                        end
                        m_axi_wvalid <= 1'b0;
                        if (m_axi_wlast) begin
                            wr_data_ready <= 1'b0;
                            m_axi_bready  <= 1'b1;
                            state         <= ST_RESP;
                        end else begin
                            wr_data_ready <= 1'b1;
                        end
                    end
                end

                ST_RESP: begin
                    if (m_axi_bvalid && m_axi_bready) begin
                        m_axi_bready <= 1'b0;
                        wr_done      <= 1'b1;
                        state        <= ST_IDLE;
                    end
                end
            endcase
        end
    end
endmodule
