`timescale 1ns/1ns

module div_model #(
    parameter WIDTH   = 32,
    parameter LATENCY = 1)(
    input logic clkIn,
    input logic rstIn   = 0,
    input logic enIn    = 1,
    input logic validIn = 1,
    input logic [WIDTH-1:0] numIn,
    input logic [WIDTH-1:0] denIn,
    output logic validOut,
    output logic [WIDTH-1:0] quoOut,
    output logic [WIDTH-1:0] remOut);
    
    logic [WIDTH-1:0] quo;
    logic [WIDTH-1:0] rem;
    
    assign quo = numIn / denIn;
    assign rem = numIn % denIn;
    
    delay #(
        .LATENCY (LATENCY),
        .WIDTH   (WIDTH)) delay_quo (
        .clkIn   (clkIn),
        .rstIn   (rstIn),
        .enIn    (enIn),
        .validIn (validIn), 
        .dataIn  (quo),
        .validOut(validOut),
        .dataOut (quoOut));
        
    delay #(
        .LATENCY (LATENCY),
        .WIDTH   (WIDTH)) delay_rem (
        .clkIn   (clkIn),
        .rstIn   (rstIn),
        .enIn    (enIn),
        .dataIn  (rem),
        .dataOut (remOut));
        
endmodule
