`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/23/2026 03:21:37 PM
// Design Name: 
// Module Name: traffic_fsm
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module traffic_fsm #(
  parameter int unsigned TL_CYCLES = 20, 
  parameter int unsigned TS_CYCLES = 5   
)(
  input  logic clk,
  input  logic rst,     
  input  logic C,      

  output logic HG, HY, HR,
  output logic FG, FY, FR,

  output logic [1:0] state_dbg, 
  output logic       timer_done  
);

  typedef enum logic [1:0] {S0=2'd0, S1=2'd1, S2=2'd2, S3=2'd3} state_t;
  state_t cur, nxt;

  // cho thời gian trong mỗi state
  logic [$clog2((TL_CYCLES>TS_CYCLES)?TL_CYCLES:TS_CYCLES+1)-1:0] cnt;
  logic load_cnt;
  logic [$bits(cnt)-1:0] cnt_load_val;

  assign timer_done = (cnt == '0);

  always_comb begin
    // default all off
    HG=0; HY=0; HR=0;
    FG=0; FY=0; FR=0;

    unique case (cur)
      S0: begin HG=1; FR=1; end // Main green, Side red
      S1: begin HY=1; FR=1; end // Main yellow, Side red
      S2: begin HR=1; FG=1; end // Main red, Side green
      S3: begin HR=1; FY=1; end // Main red, Side yellow
      default: begin HG=1; FR=1; end
    endcase
  end

  always_comb begin
    nxt = cur;

    unique case (cur)
      S0: begin
        // ở lại cho đến khi timer_done và có xe phụ
        if (timer_done && C) nxt = S1;
        else                 nxt = S0;
      end

      S1: begin
        // vàng chính hết TS -> nhường phụ
        if (timer_done) nxt = S2;
        else            nxt = S1;
      end

      S2: begin
        // xanh phụ: giữ nếu còn xe và chưa hết max
        if (timer_done || !C) nxt = S3;
        else                  nxt = S2;
      end

      S3: begin
        // vàng phụ hết TS -> về chính xanh
        if (timer_done) nxt = S0;
        else            nxt = S3;
      end
    endcase
  end

  always_comb begin
    load_cnt = 1'b0;
    cnt_load_val = cnt;

    // nạp counter khi:
    // (1) reset
    // (2) vừa chuyển state (cur != nxt) tại cạnh clock
    //
    // để đơn giản: ta quyết định giá trị sẽ nạp dựa trên nxt
    if (cur != nxt) begin
      load_cnt = 1'b1;
      unique case (nxt)
        S0, S2: cnt_load_val = TL_CYCLES[$bits(cnt)-1:0];
        S1, S3: cnt_load_val = TS_CYCLES[$bits(cnt)-1:0];
        default: cnt_load_val = TL_CYCLES[$bits(cnt)-1:0];
      endcase
    end
  end

  always_ff @(posedge clk) begin
    if (rst) begin
      cur <= S0;
      cnt <= TL_CYCLES[$bits(cnt)-1:0]; // reset cũng start timer
    end else begin
      cur <= nxt;

      if (load_cnt) begin
        cnt <= cnt_load_val;
      end else if (!timer_done) begin
        cnt <= cnt - 1'b1;
      end
      // nếu timer_done=1 và không load, giữ cnt=0
    end
  end

  assign state_dbg = cur;

endmodule