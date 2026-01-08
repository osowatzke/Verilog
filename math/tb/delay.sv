`timescale 1ns/1ns

module delay #(
    parameter LATENCY = 1,
    parameter WIDTH = 32) (
    input logic clkIn,
    input logic rstIn   = 0,
    input logic enIn    = 1,
    input logic validIn = 1,
    input logic [WIDTH-1:0] dataIn,
    output logic validOut,
    output logic [WIDTH-1:0] dataOut);
    
    generate
        if (LATENCY == 0) begin
            assign dataOut  = dataIn;
            assign validOut = validIn;
        end else begin
            
            reg [WIDTH-1:0] dataR [LATENCY:0];
            reg [LATENCY:0] validR;
            
            assign dataR [0] = dataIn;
            assign validR[0] = validIn;
            
            integer i;
            
            always @(posedge clkIn) begin
                if (rstIn) begin
                    validR[LATENCY:1] <= {LATENCY{1'b0}};
                end else begin
                    if (enIn) begin
                        for (i = 0; i < LATENCY; i = i + 1) begin
                            dataR [i+1] <= dataR [i];
                            validR[i+1] <= validR[i];
                        end
                    end
                end
            end
            
            assign dataOut  = dataR [LATENCY];
            assign validOut = validR[LATENCY];
        end
    endgenerate
endmodule
