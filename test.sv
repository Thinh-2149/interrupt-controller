`timescale 1ns/1ps
module test;
    logic clk;
    logic rst;
    logic [3:0] pulses;
    logic [3:0] mask;
    logic ack;
    logic [3:0] pending;
    logic irq_valid;
    logic [1:0] irq_id;
    interrupt_controller dut(.*);
    integer csv, cycle=0, checks=0, i;
    task tick;
        begin
            #4; clk=1; #1; cycle=cycle+1;
            $fwrite(csv,"%0d,%0h,%0h,%0h,%0h,%0h,%0h\n",cycle,pulses,mask,ack,pending,irq_valid,irq_id);
            #4; clk=0; #1;
        end
    endtask
    task check(input logic passed, input string message);
        begin
            checks=checks+1;
            if(passed !== 1'b1) $fatal(1,"Cycle %0d: %s",cycle,message);
        end
    endtask

    initial begin
        $dumpfile("build/trace.vcd"); $dumpvars(0,test);
        csv=$fopen("build/samples.csv","w");
        if(!csv) $fatal(1,"Cannot open sample file");
        $fdisplay(csv,"cycle,pulses,mask,ack,pending,irq_valid,irq_id");
        clk=0; rst=1; pulses=0; mask=0; ack=0;
        tick; rst=0;
        pulses=4'b1010; tick; pulses=0;
        check(irq_valid && irq_id==1,"priority of simultaneous requests");
        ack=1; tick; check(irq_id==3,"next pending source");
        tick; check(!irq_valid,"both acknowledged");
        ack=0; mask=4; pulses=4; tick; pulses=0;
        check(!irq_valid && pending==4,"masked pulse retained");
        mask=0; #1; check(irq_valid && irq_id==2,"unmask delivers");
        ack=1; tick; ack=0; pulses=1; tick;
        ack=1; pulses=1; tick; check(pending==1 && irq_id==0,"pulse wins over acknowledge");
        $display("PASS: %0d checks, %0d clock edges",checks,cycle);
        $fclose(csv); $finish;
    end
    initial begin #1000000; $fatal(1,"Testbench timeout"); end
endmodule
