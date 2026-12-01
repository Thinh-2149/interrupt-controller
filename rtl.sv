module interrupt_controller(
    input logic clk,
    input logic rst,
    input logic [3:0] pulses,
    input logic [3:0] mask,
    input logic ack,
    output logic [3:0] pending,
    output logic irq_valid,
    output logic [1:0] irq_id
);
wire [3:0] eligible=pending & ~mask;
assign irq_valid=|eligible;
assign irq_id=eligible[0]?0:eligible[1]?1:eligible[2]?2:eligible[3]?3:0;
wire [3:0] clear_mask=ack && irq_valid ? (4'b0001<<irq_id) : 0;
always_ff @(posedge clk) begin
    if(rst) pending<=0;
    else pending<=(pending & ~clear_mask) | pulses;
end
endmodule
