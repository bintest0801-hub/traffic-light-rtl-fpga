`timescale 1ns/1ps
module tb_t4_1;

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
        $dumpfile("tb_t4_1.vcd");
        $dumpvars(0, tb_t4_1);
    end

    task cho_pha;
        input [2:0] s;
        begin
            @(posedge clk);
            while (dut.state != s) @(posedge clk);
            @(negedge clk);
        end
    endtask

    initial begin
        hour = 12;  sensor_A = 0;  sensor_B = 0;
        rst_n = 0;
        #20 rst_n = 1;

        // A keo dai, sang dem khi dang keo dai, sensor van giu den dem
        cho_pha(3'd0);  #100 sensor_A = 1;
        #100 hour = 2;
        #100 sensor_A = 0;
        #400 hour = 12;

        // B keo dai, sang dem khi dang keo dai
        cho_pha(3'd2);  #100 sensor_B = 1;
        #100 hour = 2;
        #100 sensor_B = 0;
        #400 hour = 12;

        // sensor va hour doi cung luc
        cho_pha(3'd0);  #100 sensor_A = 1;  sensor_B = 1;  hour = 2;
        #200 sensor_A = 0;  sensor_B = 0;
        #400 hour = 12;

        #800;
        $finish;
    end

endmodule