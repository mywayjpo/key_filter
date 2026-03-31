`timescale 1ns / 1ns

module key_filter_tb;

  reg clk;
  reg rstn;
  reg key;
  wire key_p;
  wire key_r;

  key_filter  key_filter_inst (
    .clk(clk),
    .rstn(rstn),
    .key(key),
    .key_p(key_p),
    .key_r(key_r)
  );

initial clk = 0;
always #10 clk = ~clk;

initial begin
    rstn = 0;
    key = 1;
    #201;
    rstn = 1;

    //第一次
    key = 1;#100_000_000;

    key = 0;#18_000_000;
    key = 1;#2_000_000;
    key = 0;#1_000_000;
    key = 1;#200_000;
    key = 0;#20_000_000;

    key = 0;#50_000_000;
    
    key = 1;#2_000_000;
    key = 0;#1_000_000;
    key = 1;#20_000_000;

    key = 1;#50_000_000;

    //第二次
    key = 1;#100_000_000;

    key = 0;#18_000_000;
    key = 1;#2_000_000;
    key = 0;#1_000_000;
    key = 1;#200_000;
    key = 0;#20_000_000;

    key = 0;#50_000_000;
    
    key = 1;#2_000_000;
    key = 0;#1_000_000;
    key = 1;#20_000_000;

    key = 1;#50_000_000;
    $stop;
end
    

    


endmodule