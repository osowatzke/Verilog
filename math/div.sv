`timescale 1ns/1ns

module div #(
    parameter WIDTH = 32)(
    input logic clkIn,
    input logic rstIn   = 0,
    input logic enIn    = 1,
    input logic validIn = 1,
    input logic [WIDTH-1:0] numIn,
    input logic [WIDTH-1:0] denIn,
    output logic validOut,
    output logic [WIDTH-1:0] quoOut,
    output logic [WIDTH-1:0] remOut);
    
    reg [WIDTH-1:0] denR [WIDTH:0];
    reg [WIDTH-1:0] numR [WIDTH:0];
    reg [WIDTH-1:0] quoR [WIDTH:0];
    
    assign quoR[0] = 0;
    assign denR[0] = denIn;
    assign numR[0] = numIn;
    
    genvar i;
    
    generate 
        for (i = 0; i < WIDTH; i = i + 1) begin
            
            localparam STAGE_WIDTH = 2*WIDTH - i - 1;
            localparam PAD = STAGE_WIDTH - WIDTH;
            
            reg [STAGE_WIDTH-1:0] numVar;
            reg [STAGE_WIDTH-1:0] denVar;
            
            always @(posedge clkIn) begin
            
                numVar = {{PAD{1'b0}}, numR[i]};
                denVar = {denR[i], {PAD{1'b0}}};
                
                quoR[i+1] <= quoR[i];
                
                if (numVar >= denVar) begin
                    quoR[i+1][WIDTH-i-1] <= 1;
                    numR[i+1] <= numR[i] - denVar[WIDTH-1:0];
                end
                else begin
                    numR[i+1] <= numR[i];
                end
                
                denR[i+1] <= denR[i];
            end        
        end 
    endgenerate
    
    assign quoOut = quoR[WIDTH];
    assign remOut = numR[WIDTH];
    
    localparam LATENCY = WIDTH;
    
    reg [LATENCY:0] validR;
    
    assign validR[0] = validIn;
    
    integer j;
    
    always @(posedge clkIn) begin
        if (rstIn) begin
            validR[LATENCY:1] <= {LATENCY{1'b0}}; 
        end else if (enIn) begin
            for (j = 0; j < LATENCY; j = j + 1) begin
                validR[j+1] <= validR[j];
            end
        end
    end
    
    assign validOut = validR[LATENCY];
            
endmodule
