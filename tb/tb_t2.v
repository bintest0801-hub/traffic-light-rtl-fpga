`timescale 1ns/1ps
module tb_t2;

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
        $dumpfile("tb_t2.vcd");
        $dumpvars(0, tb_t2);
    end

    initial begin
        hour = 2;  sensor_A = 0;  sensor_B = 0;
        rst_n = 0;
        #20 rst_n = 1;

        #200 sensor_A = 1;
        #100 sensor_B = 1;
        #100 sensor_A = 0;
        #100 sensor_B = 0;

        #80  rst_n = 0;         // reset giua dem
        #20  rst_n = 1;

        #100 sensor_A = 1;  sensor_B = 1;
        #200 sensor_A = 0;  sensor_B = 0;

        #100 sensor_A = 1;      // xung 1 chu ky
        #10  sensor_A = 0;

        #800;
        $finish;
    end

endmodule