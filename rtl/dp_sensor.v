// ==========================================================
// DP_SENSOR - datapath che do cam bien: dong bo sensor, bang thoi gian
// keo dai, bo dem lui.
// - Sensor bao khi den xanh cua huong do dang chay: cong them thoi gian ngay
// - Sensor bao khi dang den vang hoac do: cho den pha xanh ke tiep (nap T_EXT)
// Yeu cau: T_GREEN_x_EXT >= T_GREEN_x
// ==========================================================
module dp_sensor #(
    parameter CNT_WIDTH     = 6,
    parameter T_GREEN_A     = 6'd30,
    parameter T_GREEN_A_EXT = 6'd50,
    parameter T_YEL_A       = 6'd6,
    parameter T_GREEN_B     = 6'd24,
    parameter T_GREEN_B_EXT = 6'd44,
    parameter T_YEL_B       = 6'd6
)(
    input  wire       clk,
    input  wire       rst_n,
    input  wire       en,
    input  wire       load,
    input  wire       is_night,
    input  wire [2:0] state,
    input  wire       sensor_A,
    input  wire       sensor_B,
    output wire       done,
    output wire       sensor_alert        // bao ve CU: it nhat mot huong dang dong
);

    localparam S_A_GREEN = 3'd0;
    localparam S_A_YEL   = 3'd1;
    localparam S_B_GREEN = 3'd2;
    localparam S_B_YEL   = 3'd3;

    // thoi gian cong them = thoi gian keo dai - thoi gian thuong
    localparam ADD_A = T_GREEN_A_EXT - T_GREEN_A;
    localparam ADD_B = T_GREEN_B_EXT - T_GREEN_B;

    reg [CNT_WIDTH-1:0] load_val;
    reg [CNT_WIDTH-1:0] add_val;
    reg add;                              // xung cong them thoi gian
    reg ext_done;                         // pha xanh nay da duoc keo dai roi
    reg a_mid, a_sync;                    // dong bo 2 flip-flop cho sensor_A
    reg b_mid, b_sync;                    // dong bo 2 flip-flop cho sensor_B

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            a_mid <= 1'b0;  a_sync <= 1'b0;
            b_mid <= 1'b0;  b_sync <= 1'b0;
        end else if (is_night) begin
            a_mid <= 1'b0;  a_sync <= 1'b0;
            b_mid <= 1'b0;  b_sync <= 1'b0;
        end else begin
            a_mid <= sensor_A;  a_sync <= a_mid;
            b_mid <= sensor_B;  b_sync <= b_mid;
        end
    end

    assign sensor_alert = a_sync | b_sync;

    // Bang thoi gian luc nap pha: huong nao dong thi xanh huong do keo dai
    always @(*) begin
        case (state)
            S_A_GREEN: begin
                if (a_sync)
                    load_val = T_GREEN_A_EXT;
                else
                    load_val = T_GREEN_A;
            end
            S_A_YEL: load_val = T_YEL_A;
            S_B_GREEN: begin
                if (b_sync)
                    load_val = T_GREEN_B_EXT;
                else
                    load_val = T_GREEN_B;
            end
            S_B_YEL: load_val = T_YEL_B;
            default: load_val = T_GREEN_A;
        endcase
    end

    // Nho pha xanh hien tai da keo dai chua (moi pha chi keo dai 1 lan)
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ext_done <= 1'b0;
        end else if (load) begin
            // nap pha moi: neu sensor dang bao thi load_val da la gia tri keo dai
            if (state == S_A_GREEN)
                ext_done <= a_sync;
            else if (state == S_B_GREEN)
                ext_done <= b_sync;
            else
                ext_done <= 1'b0;
        end else if (add) begin
            ext_done <= 1'b1;
        end
    end

    // Dang xanh cua huong nao ma sensor huong do bao thi cong them ngay
    always @(*) begin
        add     = 1'b0;
        add_val = ADD_A;
        if (!load && !ext_done) begin
            if (state == S_A_GREEN) begin
                if (a_sync) begin
                    add     = 1'b1;
                    add_val = ADD_A;
                end
            end else if (state == S_B_GREEN) begin
                if (b_sync) begin
                    add     = 1'b1;
                    add_val = ADD_B;
                end
            end
        end
    end

    datapath_timer #(
        .CNT_WIDTH (CNT_WIDTH)
    ) timer (
        .clk      (clk),
        .rst_n    (rst_n),
        .en       (en),
        .load     (load),
        .load_val (load_val),
        .add      (add),
        .add_val  (add_val),
        .done     (done)
    );

endmodule