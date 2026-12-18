// ==========================================================
// DP_NIGHT - datapath che do ban dem: giai ma gio ngay/dem (dong bo 2 FF)
// + tao xung nhap nhay. is_night luon hoat dong, bo nhay chi chay khi en=1
// ==========================================================
module dp_night #(
    parameter CNT_WIDTH   = 6,
    parameter DAY_START   = 5'd6,
    parameter NIGHT_START = 5'd23,
    parameter BLINK_HALF  = 6'd10
)(
    input  wire       clk,
    input  wire       rst_n,
    input  wire       en,
    input  wire [4:0] hour,
    output wire       is_night,
    output reg        blink
);

    reg                 night_raw;        // giai ma tu hour (to hop)
    reg                 night_mid, night_sync;
    reg [CNT_WIDTH-1:0] blink_cnt;

    // Ban ngay: DAY_START <= hour < NIGHT_START
    always @(*) begin
        if (hour < DAY_START)
            night_raw = 1'b1;
        else if (hour >= NIGHT_START)
            night_raw = 1'b1;
        else
            night_raw = 1'b0;
    end

    // Dong bo 1 bit is_night bang 2 flip-flop (khong dong bo tung bit cua hour)
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            night_mid  <= 1'b0;
            night_sync <= 1'b0;
        end else begin
            night_mid  <= night_raw;
            night_sync <= night_mid;
        end
    end

    assign is_night = night_sync;

    // Bo nhay: dem BLINK_HALF chu ky thi dao blink
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            blink_cnt <= 0;
            blink     <= 1'b1;
        end else if (!en) begin
            blink_cnt <= 0;
            blink     <= 1'b1;
        end else if (blink_cnt == BLINK_HALF - 1) begin
            blink_cnt <= 0;
            blink     <= ~blink;
        end else begin
            blink_cnt <= blink_cnt + 1;
        end
    end

endmodule