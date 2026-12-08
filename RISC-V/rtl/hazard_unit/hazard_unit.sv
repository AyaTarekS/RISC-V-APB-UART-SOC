import risc_pkg::*;
module hazard_unit(
    input logic CLK,
    input logic rst_n,
    input reg_add_t Rs1D,
    input reg_add_t Rs2D,
    input reg_add_t Rs1E,
    input reg_add_t Rs2E,
    input reg_add_t RdE,
    input logic PCSrcE,
    input logic ResultSrcE0,
    input reg_add_t RdM,
    input logic RegWriteM,
    input logic RegWriteW,
    input reg_add_t RdW, 
    output logic StallF,
    output logic StallD,
    output logic FlushD,
    output logic FlushE,
    output logic [1:0] ForwardAE,
    output logic [1:0] ForwardBE
);


logic StallD_q, StallD_next;
logic StallF_q, StallF_next;
logic FlushD_q, FlushD_next;
logic FlushE_q, FlushE_next;
logic [1:0] ForwardAE_q, ForwardAE_next;
logic [1:0] ForwardBE_q, ForwardBE_next;

logic lwStall;

// current state logic 
always_ff @(posedge CLK or negedge rst_n)begin
    if(~rst_n)begin
        StallD_q    <= '0;
        StallF_q    <= '0;
        FlushD_q    <= '0;
        FlushE_q    <= '0;
        ForwardAE_q <= '0;
        ForwardBE_q <= '0;
    end
    else begin
        StallD_q    <= StallD_next;
        StallF_q    <= StallF_next;
        FlushD_q    <= FlushD_next;
        FlushE_q    <= FlushE_next;
        ForwardAE_q <= ForwardAE_next;
        ForwardBE_q <= ForwardBE_next;
    end
end

// Next state logic
always_comb begin
    StallD_next    = '0;
    StallF_next    = '0;
    FlushD_next    = '0;
    FlushE_next    = '0;
    ForwardAE_next = '0;
    ForwardBE_next = '0;

    // Read After Write -> normal case
    if(((Rs1E == RdM) & RegWriteM) & Rs1E != 0) //Mem Stage
        ForwardAE_next = 2'b10;
    else if(((Rs1E == RdW) & RegWriteW) & Rs1E != 0)//Write back Stage
        ForwardAE_next = 2'b01;
    else 
        ForwardAE_next = 2'b00;

    if(((Rs2E == RdM) & RegWriteM) & Rs2E != 0) //Mem Stage
        ForwardBE_next = 2'b10;
    else if(((Rs2E == RdW) & RegWriteW) & Rs2E != 0)//Write back Stage
        ForwardBE_next = 2'b01;
    else 
        ForwardBE_next = 2'b00;

    // Read After Write -> load case(2 latency cycles) working with decoding stage
    lwStall = ResultSrcE0 & ((Rs1D == RdE)|(Rs2D == RdE));
    StallF_next = lwStall;
    StallD_next = lwStall;

    // Control Hazards handling -> predicting for BEQ
    FlushD_next = PCSrcE;
    FlushE_next = lwStall | PCSrcE; // flushing after the stalling register and flushing if there an equal for the branch
    
end

// output logic 
assign StallF    = StallF_q;
assign StallD    = StallD_q;
assign FlushD    = FlushD_q;
assign FlushE    = FlushE_q;
assign ForwardAE = ForwardAE_q;
assign ForwardBE = ForwardBE_q;

endmodule