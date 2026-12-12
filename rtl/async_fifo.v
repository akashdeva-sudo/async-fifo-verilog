module async_fifo #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 4
)(
    input  wire                  wclk,
    input  wire                  wrst_n,
    input  wire                  winc,
    input  wire [DATA_WIDTH-1:0] wdata,
    output wire                  wfull,

    input  wire                  rclk,
    input  wire                  rrst_n,
    input  wire                  rinc,
    output wire [DATA_WIDTH-1:0] rdata,
    output wire                  rempty
);

    wire [ADDR_WIDTH-1:0] waddr, raddr;
    wire [ADDR_WIDTH:0]   wptr, rptr;
    wire [ADDR_WIDTH:0]   wq2_rgray;
    wire [ADDR_WIDTH:0]   rq2_wgray;

    wptr_full #(.ADDR_WIDTH(ADDR_WIDTH)) u_wptr_full (
        .wclk      (wclk),
        .wrst_n    (wrst_n),
        .winc      (winc),
        .rq2_wgray (rq2_wgray),
        .wfull     (wfull),
        .waddr     (waddr),
        .wptr      (wptr)
    );

    rptr_empty #(.ADDR_WIDTH(ADDR_WIDTH)) u_rptr_empty (
        .rclk      (rclk),
        .rrst_n    (rrst_n),
        .rinc      (rinc),
        .wq2_rgray (wq2_rgray),
        .rempty    (rempty),
        .raddr     (raddr),
        .rptr      (rptr)
    );

    sync_ptr #(.WIDTH(ADDR_WIDTH + 1)) u_sync_w2r (
        .clk    (rclk),
        .rst_n  (rrst_n),
        .d_in   (wptr),
        .q2_out (wq2_rgray)
    );

    sync_ptr #(.WIDTH(ADDR_WIDTH + 1)) u_sync_r2w (
        .clk    (wclk),
        .rst_n  (wrst_n),
        .d_in   (rptr),
        .q2_out (rq2_wgray)
    );

    fifo_mem #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) u_fifo_mem (
        .wclk   (wclk),
        .wclken (winc),
        .full   (wfull),
        .waddr  (waddr),
        .wdata  (wdata),
        .rclk   (rclk),
        .raddr  (raddr),
        .rdata  (rdata)
    );

endmodule