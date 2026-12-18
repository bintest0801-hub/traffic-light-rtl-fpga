// ==========================================================
// TOP - ghep CU + 3 DP + light_decoder
// ==========================================================
module traffic_light_top #(
    parameter CNT_WIDTH     = 6,
    parameter T_GREEN_A     = 6'd30,
    parameter T_GREEN_A_EXT = 6'd50,
    parameter T_YEL_A       = 6'd6,
    parameter T_GREEN_B     = 6'd24,
    parameter T_GREEN_B_EXT = 6'd44,
    parameter T_YEL_B       = 6'd6,
    parameter DAY_START     = 5'd6,
    parameter NIGHT_START   = 5'd23,
    parameter BLINK_HALF    = 6'd10
)(
    input  wire       clk,
    input  wire       rst_n,
    input  wire [4:0] hour,
    input  wire       sensor_A,
    input  wire       sensor_B,
    output wire       A_green, A_yellow, A_red,
    output wire       B_green, B_yellow, B_red
);

    wire [2:0] state;
    wire [1:0] mode;
    wire       load;
    wire       en_normal, en_sensor, en_night;
    wire       done_normal, done_sensor;
    wire       sensor_alert, is_night, blink;

    control_unit cu (
        .clk          (clk),
        .rst_n        (rst_n),
        .done_normal  (done_normal),
        .done_sensor  (done_sensor),
        .is_night     (is_night),
        .sensor_alert (sensor_alert),
        .state        (state),
        .mode         (mode),
        .load         (load),
        .en_normal    (en_normal),
        .en_sensor    (en_sensor),
        .en_night     (en_night)
    );

    dp_normal #(
        .CNT_WIDTH (CNT_WIDTH),
        .T_GREEN_A (T_GREEN_A),
        .T_YEL_A   (T_YEL_A),
        .T_GREEN_B (T_GREEN_B),
        .T_YEL_B   (T_YEL_B)
    ) dp_n (
        .clk   (clk),
        .rst_n (rst_n),
        .en    (en_normal),
        .load  (load),
        .state (state),
        .done  (done_normal)
    );

    dp_sensor #(
        .CNT_WIDTH     (CNT_WIDTH),
        .T_GREEN_A     (T_GREEN_A),
        .T_GREEN_A_EXT (T_GREEN_A_EXT),
        .T_YEL_A       (T_YEL_A),
        .T_GREEN_B     (T_GREEN_B),
        .T_GREEN_B_EXT (T_GREEN_B_EXT),
        .T_YEL_B       (T_YEL_B)
    ) dp_s (
        .clk          (clk),
        .rst_n        (rst_n),
        .en           (en_sensor),
        .load         (load),
        .is_night     (is_night),
        .state        (state),
        .sensor_A     (sensor_A),
        .sensor_B     (sensor_B),
        .done         (done_sensor),
        .sensor_alert (sensor_alert)
    );

    dp_night #(
        .CNT_WIDTH   (CNT_WIDTH),
        .DAY_START   (DAY_START),
        .NIGHT_START (NIGHT_START),
        .BLINK_HALF  (BLINK_HALF)
    ) dp_t (
        .clk      (clk),
        .rst_n    (rst_n),
        .en       (en_night),
        .hour     (hour),
        .is_night (is_night),
        .blink    (blink)
    );

    light_decoder lights (
        .state    (state),
        .blink    (blink),
        .A_green  (A_green),
        .A_yellow (A_yellow),
        .A_red    (A_red),
        .B_green  (B_green),
        .B_yellow (B_yellow),
        .B_red    (B_red)
    );

endmodule