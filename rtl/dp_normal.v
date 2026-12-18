// ==========================================================
// DP_NORMAL - datapath che do thuong: bang thoi gian + bo dem lui
// ==========================================================
module dp_normal #(
    parameter CNT_WIDTH = 6,
    parameter T_GREEN_A = 6'd30,
    parameter T_YEL_A   = 6'd6,
    parameter T_GREEN_B = 6'd24,
    parameter T_YEL_B   = 6'd6
)(
    input  wire       clk,
    input  wire       rst_n,
    input  wire       en,
    input  wire       load,
    input  wire [2:0] state,
    output wire       done
);

    localparam S_A_GREEN = 3'd0;
    localparam S_A_YEL   = 3'd1;
    localparam S_B_GREEN = 3'd2;
    localparam S_B_YEL   = 3'd3;

    reg  [CNT_WIDTH-1:0] load_val;
    wire [CNT_WIDTH-1:0] no_add;          // che do thuong khong cong them thoi gian
    assign no_add = 0;

    always @(*) begin
        case (state)
            S_A_GREEN: load_val = T_GREEN_A;
            S_A_YEL:   load_val = T_YEL_A;
            S_B_GREEN: load_val = T_GREEN_B;
            S_B_YEL:   load_val = T_YEL_B;
            default:   load_val = T_GREEN_A;
        endcase
    end

    datapath_timer #(
        .CNT_WIDTH (CNT_WIDTH)
    ) timer (
        .clk      (clk),
        .rst_n    (rst_n),
        .en       (en),
        .load     (load),
        .load_val (load_val),
        .add      (1'b0),
        .add_val  (no_add),
        .done     (done)
    );

endmodule