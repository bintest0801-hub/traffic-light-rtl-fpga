// ==========================================================
// DATAPATH_TIMER - bo dem lui, duoc dung lai trong DP_NORMAL va DP_SENSOR
// done la thanh ghi, chi len 1 trong dung 1 chu ky
// Pha dai dung T chu ky (T nho hon hoac bang 2 thi cung ra 2 chu ky)
// add = 1: cong them add_val vao bo dem dang chay (van dem lui 1 nhip)
// ==========================================================
module datapath_timer #(
    parameter CNT_WIDTH = 6
)(
    input  wire                 clk,
    input  wire                 rst_n,
    input  wire                 en,
    input  wire                 load,
    input  wire [CNT_WIDTH-1:0] load_val,
    input  wire                 add,
    input  wire [CNT_WIDTH-1:0] add_val,
    output reg                  done
);

    reg [CNT_WIDTH-1:0] count;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            count <= 0;
            done  <= 0;
        end else begin
            done <= 0;                       // mac dinh: khong bao
            if (en) begin
                if (load) begin
                    count <= load_val;
                    if (load_val <= 2)       // pha ngan: bao xong luon
                        done <= 1;
                end else if (add) begin
                    count <= count - 1 + add_val;   // dem lui 1 nhip va cong them
                end else if (count != 0) begin
                    count <= count - 1;
                    if (count == 3)          // bao som de pha dai dung T
                        done <= 1;
                end
            end
        end
    end

endmodule