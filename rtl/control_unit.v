// ==========================================================
// CONTROL_UNIT - FSM 5 trang thai + chon mode + dieu khien 3 datapath
// ==========================================================
module control_unit (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       done_normal,
    input  wire       done_sensor,
    input  wire       is_night,
    input  wire       sensor_alert,
    output reg  [2:0] state,
    output reg  [1:0] mode,        // co mode, doi ngay lap tuc
    output reg        load,
    output reg        en_normal,
    output reg        en_sensor,
    output reg        en_night
);

    localparam S_A_GREEN = 3'd0;
    localparam S_A_YEL   = 3'd1;
    localparam S_B_GREEN = 3'd2;
    localparam S_B_YEL   = 3'd3;
    localparam S_NIGHT   = 3'd4;

    localparam M_NORMAL  = 2'd0;
    localparam M_SENSOR  = 2'd1;
    localparam M_NIGHT   = 2'd2;

    reg [2:0] state_next;
    reg [1:0] run_mode;     // DP dang duoc nghe done (chot luc nap pha)
    reg       timer_done;

    // 1. Chon mode: dem > sensor > thuong
    always @(*) begin
        if (is_night)
            mode = M_NIGHT;
        else if (sensor_alert)
            mode = M_SENSOR;
        else
            mode = M_NORMAL;
    end

    // 2. Lay done tu DP dang chay
    always @(*) begin
        case (run_mode)
            M_NORMAL: timer_done = done_normal;
            M_SENSOR: timer_done = done_sensor;
            default:  timer_done = 1'b0;
        endcase
    end

    // 3. Next-state logic (to hop): dem ghi de ngay tu bat ky trang thai nao
    always @(*) begin
        state_next = state;
        if (is_night) begin
            state_next = S_NIGHT;
        end else begin
            case (state)
                S_A_GREEN: if (timer_done) state_next = S_A_YEL;
                S_A_YEL:   if (timer_done) state_next = S_B_GREEN;
                S_B_GREEN: if (timer_done) state_next = S_B_YEL;
                S_B_YEL:   if (timer_done) state_next = S_A_GREEN;
                S_NIGHT:   state_next = S_A_GREEN;
                default:   state_next = S_A_GREEN;
            endcase
        end
    end

    // 4. State register + load pulse + run_mode
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state    <= S_A_GREEN;
            load     <= 1'b1;
            run_mode <= M_NORMAL;
        end else begin
            state <= state_next;
            if (state_next != state) begin
                load     <= 1'b1;
                run_mode <= mode;
            end else begin
                load <= 1'b0;
                // dang chay pha ban ngay ma sensor vua bao: chuyen sang nghe DP sensor
                if (run_mode == M_NORMAL && mode == M_SENSOR)
                    run_mode <= M_SENSOR;
            end
        end
    end

    // 5. Ban ngay: bat ca 2 bo dem chay song song (DP sensor san sang tiep quan)
    //    Ban dem: chi bat DP night
    always @(*) begin
        en_normal = 1'b0;
        en_sensor = 1'b0;
        en_night  = 1'b0;
        if (run_mode == M_NIGHT) begin
            en_night = 1'b1;
        end else begin
            en_normal = 1'b1;
            en_sensor = 1'b1;
        end
    end

endmodule