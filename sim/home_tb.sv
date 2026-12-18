`timescale 1ns/1ps
module home_tb;
    reg clk = 0, reset = 1, ir1 = 1, ir2 = 1, ntc = 1;
    reg [3:0] password = 0;
    wire fan, gate_open, corridor_light;
    wire [3:0] an;
    wire [6:0] seg;

    fan_light_pass dut (
        .clk(clk), .reset(reset), .ir1(ir1), .ir2(ir2), .ntc(ntc),
        .password(password), .fan(fan), .gate_open(gate_open),
        .corridor_light(corridor_light), .an(an), .seg(seg)
    );
    always #5 clk = ~clk;

    // Drive at falling edges so each pattern spans one sampling edge.
    task automatic sensors(input [1:0] pattern);
        {ir1, ir2} = pattern;
        @(negedge clk);
    endtask

    task automatic check_display(input [6:0] expected);
        repeat (4) begin
            @(negedge clk);
            if (an === 4'b1110) begin
                if (seg !== expected) $fatal(1, "Unexpected occupancy segments %b", seg);
                disable check_display;
            end
        end
        $fatal(1, "Occupancy digit never enabled");
    endtask

    task automatic check_access(input expected);
        @(negedge clk);
        if ({gate_open, corridor_light} !== {2{expected}})
            $fatal(1, "Gate and corridor light should both be %b", expected);
    endtask

    initial begin
        if ($test$plusargs("waves")) begin
            $dumpfile("home.vcd");
            $dumpvars(0, home_tb);
        end
        check_access(0);
        reset = 0;
        check_display(7'b1111110);
        if (fan !== 0) $fatal(1, "Fan running in empty room");

        sensors(2'b01); sensors(2'b00); sensors(2'b10); sensors(2'b11);
        check_display(7'b0110000);
        repeat (64) @(negedge clk);
        if (fan !== 1) $fatal(1, "Expected high phase of low-speed fan");
        ntc = 0;
        @(negedge clk);
        if (fan !== 0) $fatal(1, "Fan ignored temperature input");
        ntc = 1;

        sensors(2'b10); sensors(2'b00); sensors(2'b01); sensors(2'b11);
        check_display(7'b1111110);
        if (fan !== 0) $fatal(1, "Fan still running after exit");

        password = 4'b0101;
        check_access(0);
        password = 4'b1010;
        check_access(1);
        password = 0;
        check_access(1);
        reset = 1;
        check_access(0);
        $display("PASS: occupancy display, fan, access and reset");
        $finish;
    end
endmodule
