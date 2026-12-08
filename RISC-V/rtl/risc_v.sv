import risc_pkg::*;
module risc_v(
    input logic CLK,
    input logic rst_n
);

    //  <- CONTROL UNIT
    logic RegWrite;
    logic [RESULT_SRC_WIDTH-1:0] ResultSrc;
    logic MemWrite;
    logic Jump;
    logic Branch;
    ALUControl_t ALUControl;
    logic ALUSrc;
    logic [IMM_SRC_WIDTH-1:0] ImmSrc;

    //  <- HAZARDS UNIT
    logic StallF;
    logic StallD;
    logic FlushD;
    logic FlushE;
    logic [1:0] ForwardAE;
    logic [1:0] ForwardBE;

    //  -> CONTROL UNIT
    OP_t op;
    logic [FUNC3_WIDTH-1:0] funct3;
    logic funct7;

    //  -> HAZARD UNIT
    reg_add_t Rs1D;
    reg_add_t Rs2D;
    reg_add_t Rs1E;
    reg_add_t Rs2E;
    reg_add_t RdE;
    reg_add_t RdM;
    logic PCSrcE;
    logic ResultSrcE0;
    reg_add_t RdW;
    logic RegWriteW;

    // Modules Instances
    data_path DataPath(
        .CLK(CLK),
        .rst_n(rst_n),

        .RegWrite(RegWrite),
        .ResultSrc(ResultSrc),
        .MemWrite(MemWrite),
        .Jump(Jump),
        .Branch(Branch),
        .ALUControl(ALUControl),
        .ALUSrc(ALUSrc),
        .ImmSrc(ImmSrc),

        .StallF(StallF),
        .StallD(StallD),
        .FlushD(FlushD),
        .FlushE(FlushE),
        .ForwardAE(ForwardAE),
        .ForwardBE(ForwardBE),

        .op(op),
        .funct3(funct3),
        .funct7(funct7),
        .Zero(Zero),

        .Rs1D(Rs1D),
        .Rs2D(Rs2D),
        .Rs1E(Rs1E),
        .Rs2E(Rs2E),
        .RdE(RdE),
        .RdM(RdM),
        .PCSrcE(PCSrcE),
        .ResultSrcE0(ResultSrcE0),
        .RdW(RdW),
        .RegWriteW(RegWriteW)
    );

    hazard_unit HazardUnit(
        .CLK(CLK),
        .rst_n(rst_n),
        .Rs1D(Rs1D),
        .Rs2D(Rs2D),
        .Rs1E(Rs1E),
        .Rs2E(Rs2E),
        .RdE(RdE),
        .PCSrcE(PCSrcE),
        .ResultSrcE0(ResultSrcE0),
        .RdM(RdM),
        .RegWriteM(RegWriteM),
        .RegWriteW(RegWriteW),
        .RdW(RdW),

        .StallF(StallF),
        .StallD(StallD),
        .FlushD(FlushD),
        .FlushE(FlushE),
        .ForwardAE(ForwardAE),
        .ForwardBE(ForwardBE)
    );

    control_unit ControlUnit(
        .Zero(Zero),
        .op(op),
        .funct3(funct3),
        .funct7(funct7),

        .Branch(Branch),
        .Jump(Jump),
        .ResultSrc(ResultSrc),
        .MemWrite(MemWrite),
        .ALUSrc(ALUSrc),
        .ImmSrc(ImmSrc),
        .RegWrite(RegWrite),
        .ALUControl(ALUControl)
    );
endmodule