module top(input clk_line, input cs_line, input mosi_line, output miso_line, input clk, input inter_trig);

reg[2:0] sclk_sync;
reg[2:0] cs_sync;
reg[1:0] mosi_sync;
reg[15:0] bit_cnt;
reg[15:0] rec_cnt;
reg[15:0] prescaler;

assign cs_active = !cs_sync[1];
assign miso_line = cs_active ? rec_cnt[15] : 1'bz; // Fix tmw

wire cs_falling = cs_sync[2] && !cs_sync[1];
wire sclk_negedge = !sclk_sync[1] && sclk_sync[2];

always @(posedge clk) begin
    sclk_sync <= {sclk_sync[1:0], clk_line}; 
    cs_sync <= {cs_sync[1:0], cs_line};
    mosi_sync <= {mosi_sync[0], mosi_line};

    prescaler <= prescaler + 1;
    inter_trig <= 1'b0;
    
    if (prescaler == 16'd50000) begin
        prescaler <= 0;
        bit_cnt <= bit_cnt + 1;
        inter_trig <= 1'b1;
    end
    
    if (cs_falling) begin
        rec_cnt <= bit_cnt;
  //      bit_cnt <= 0;
        prescaler <= 0;
    end else if (sclk_negedge && cs_active) begin
        rec_cnt <= {rec_cnt[14:0], 1'b0};
    end
    
end
endmodule