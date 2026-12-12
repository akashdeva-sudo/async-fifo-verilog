`timescale 1ns/1ps

module tb_async_fifo;

    localparam DATA_WIDTH = 8;
    localparam ADDR_WIDTH = 4;
    localparam DEPTH      = 1 << ADDR_WIDTH;

    reg                   wclk = 0;
    reg                   wrst_n = 0;
    reg                   winc = 0;
    reg  [DATA_WIDTH-1:0] wdata = 0;
    wire                  wfull;

    reg                   rclk = 0;
    reg                   rrst_n = 0;
    reg                   rinc = 0;
    wire [DATA_WIDTH-1:0] rdata;
    wire                  rempty;

    async_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) dut (
        .wclk   (wclk),
        .wrst_n (wrst_n),
        .winc   (winc),
        .wdata  (wdata),
        .wfull  (wfull),
        .rclk   (rclk),
        .rrst_n (rrst_n),
        .rinc   (rinc),
        .rdata  (rdata),
        .rempty (rempty)
    );

    // 100 MHz Write Clock (10 ns period)
    always #5 wclk = ~wclk;

    // ~66.7 MHz Read Clock (15 ns period)
    always #7.5 rclk = ~rclk;

    integer i;

    initial begin
        wrst_n = 0;
        rrst_n = 0;
        winc   = 0;
        rinc   = 0;
        wdata  = 0;
        #25;
        wrst_n = 1;
        rrst_n = 1;

        // Write 16 items until full
        @(posedge wclk);
        for (i = 0; i < DEPTH; i = i + 1) begin
            if (!wfull) begin
                winc  <= 1'b1;
                wdata <= i[DATA_WIDTH-1:0] + 8'h10;
                @(posedge wclk);
            end
        end
        winc <= 1'b0;

        repeat (4) @(posedge wclk);
        $display("After 16 writes -> wfull = %b", wfull);

        // Read all items until empty
        @(posedge rclk);
        while (!rempty) begin
            rinc <= 1'b1;
            @(posedge rclk);
            $display("Read data = %h, rempty = %b", rdata, rempty);
        end
        rinc <= 1'b0;

        repeat (4) @(posedge rclk);
        $display("After draining -> rempty = %b", rempty);

        $finish;
    end

endmodule