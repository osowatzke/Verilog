module error_checker #(
    parameter WIDTH = 32)(
    input clkIn,
    input rstIn,
    input validIn,
    input [WIDTH-1:0] dataIn,
    input [WIDTH-1:0] refIn,
    output errOut);
    
    reg errR;
    
    always @(posedge clkIn) begin
        errR <= 0;
        if (!rstIn && validIn) begin
            if (dataIn != refIn) begin
                errR <= 1;
                $display("Mismatch at time %t. Expected: %08X. Received: %08X", $time, dataIn, refIn);
            end
        end
    end
    
    assign errOut = errR;
    
endmodule