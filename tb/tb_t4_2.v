`timescale 1ns/1ps
module tb_t4_2;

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
        $dumpfile("tb_t4_2.vcd");
        $dumpvars(0, tb_t4_2);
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
        hour = 2;  sensor_A = 0;  sensor_B = 0;
        rst_n = 0;
        #20 rst_n = 1;

        #500 hour = 12;                         // dem -> ngay, sensor = 0

        #800 hour = 2;  sensor_A = 1;           // ngay -> dem, bat sensor luc dem
        #400 hour = 12;                         // sang troi sensor van = 1
        #600 sensor_A = 0;

        cho_pha(3'd0);  #100 hour = 2;          // hour nhieu 1 chu ky
        #10 hour = 12;

        #700;
        $finish;
    end

endmodule