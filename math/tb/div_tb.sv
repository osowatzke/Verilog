`timescale 1ns/1ns

module div_tb;

    parameter RUN_TIME = 10000;
    parameter RESET_TIME = 100;
    parameter CLK_PERIOD = 10;

    reg rst;
    reg clk;
    
    initial begin
        rst <= 1;
        #RESET_TIME;
        rst <= 0;
    end
    
    initial begin
        clk <= 0;
    end
    
    always begin
        #(CLK_PERIOD/2);
        clk <= ~clk;
    end
    
    reg validR;
    reg [31:0] numR;
    reg [31:0] denR;
    
    always @(posedge clk) begin
        if (rst) begin
            numR    <= 0;
            denR    <= 0;
            validR  <= 0;
        end else begin
            numR    <= $random;
            denR    <= $random;
            validR  <= 1;
        end 
    end
    
    localparam DIV_LATENCY = 32;
    
    wire validModel;
    wire [31:0] quoModel;
    wire [31:0] remModel;
    
    div_model #(
        .WIDTH   (32),
        .LATENCY (DIV_LATENCY)) model (
        .clkIn   (clk),
        .rstIn   (rst),
        .validIn (validR),
        .numIn   (numR),
        .denIn   (denR),
        .validOut(validModel),
        .quoOut  (quoModel),
        .remOut  (remModel));
        
    wire validDiv;
    wire [31:0] quoDiv;
    wire [31:0] remDiv;
    
    div #(
        .WIDTH   (32)) uut (
        .clkIn   (clk),
        .rstIn   (rst),
        .validIn (validR),
        .numIn   (numR),
        .denIn   (denR),
        .validOut(validDiv),
        .quoOut  (quoDiv),
        .remOut  (remDiv));

    wire quoErr;
    wire remErr;
    wire err;
    
    error_checker #(
        .WIDTH(32)) quo_check (
        .clkIn  (clk),
        .rstIn  (rst),
        .validIn(validDiv),
        .dataIn (quoDiv),
        .refIn  (quoModel),
        .errOut (quoErr));
        
    error_checker #(
        .WIDTH(32)) rem_check (
        .clkIn  (clk),
        .rstIn  (rst),
        .validIn(validDiv),
        .dataIn (remDiv),
        .refIn  (remModel),
        .errOut (remErr));
      
    assign err = quoErr || remErr;
    
    integer numErrors;
    
    always @(posedge clk) begin
        if (rst) begin
            numErrors <= 0;
        end else if (err) begin
            numErrors <= numErrors + 1;
        end
    end
      
    initial begin
        #RUN_TIME
        if (numErrors == 0) begin
            $display("No Errors Detected :)");
        end else begin
            $display("%d Errors Detected", numErrors);
        end
        $finish;
    end
endmodule