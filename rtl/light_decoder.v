// ==========================================================
// LIGHT_DECODER - giai ma den; ban dem: 2 den vang nhap nhay theo blink
// ==========================================================
module light_decoder (
    input  wire [2:0] state,
    input  wire       blink,
    output reg        A_green, A_yellow, A_red,
    output reg        B_green, B_yellow, B_red
);

    localparam S_A_GREEN = 3'd0;
    localparam S_A_YEL   = 3'd1;
    localparam S_B_GREEN = 3'd2;
    localparam S_B_YEL   = 3'd3;
    localparam S_NIGHT   = 3'd4;

    always @(*) begin
        case (state)
            S_A_GREEN: {A_green, A_yellow, A_red, B_green, B_yellow, B_red} = 6'b100001;
            S_A_YEL:   {A_green, A_yellow, A_red, B_green, B_yellow, B_red} = 6'b010001;
            S_B_GREEN: {A_green, A_yellow, A_red, B_green, B_yellow, B_red} = 6'b001100;
            S_B_YEL:   {A_green, A_yellow, A_red, B_green, B_yellow, B_red} = 6'b001010;
            S_NIGHT:   {A_green, A_yellow, A_red, B_green, B_yellow, B_red} = {1'b0, blink, 1'b0, 1'b0, blink, 1'b0};
            default:   {A_green, A_yellow, A_red, B_green, B_yellow, B_red} = 6'b001001;
        endcase
    end

endmodule