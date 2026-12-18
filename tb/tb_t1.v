`timescale 1ns/1ps
module tb_t1;

    reg        clk, rst_n;
    reg  [4:0] hour;
    reg        sensor_A, sensor_B;
    wire       A_green, A_yellow, A_red;
    wire       B_green, B_yellow, B_red;

    traffic_light_top dut (
        .clk      (clk),
        .rst_n    (rst_n),
        .hour     (hour),
        .sensor_A (sensor_A),
        .sensor_B (sensor_B),
        .A_green  (A_green),
        .A_yellow (A_yellow),
        .A_red    (A_red),
        .B_green  (B_green),
        .B_yellow (B_yellow),
        .B_red    (B_red)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("tb_t1.vcd");
        $dumpvars(0, tb_t1);
    end

    initial begin
        hour = 12;  sensor_A = 0;  sensor_B = 0;
        rst_n = 0;
        #20 rst_n = 1;

        #1780;              // chay 2 chu trinh day du, den luc B xanh (1800ns)
        rst_n = 0;
        #20 rst_n = 1;      // nha reset luc 1820ns

        #700;               // chay lai tu dau, du 1 chu trinh
        $finish;
    end

endmodule