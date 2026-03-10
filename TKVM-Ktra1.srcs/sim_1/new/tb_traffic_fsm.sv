module tb_traffic_fsm;

  logic clk, rst, C;
  logic HG, HY, HR, FG, FY, FR;
  logic [1:0] state_dbg;
  logic timer_done;

  // dùng tham số nhỏ cho dễ nhìn waveform
  localparam int TL = 10;
  localparam int TS = 3;

  traffic_fsm #(.TL_CYCLES(TL), .TS_CYCLES(TS)) dut (
    .clk(clk), .rst(rst), .C(C),
    .HG(HG), .HY(HY), .HR(HR),
    .FG(FG), .FY(FY), .FR(FR),
    .state_dbg(state_dbg),
    .timer_done(timer_done)
  );

  // clock 10ns
  initial clk = 0;
  always #5 clk = ~clk;

  task wait_cycles(input int n);
    repeat(n) @(posedge clk);
  endtask

  initial begin
    // init
    rst = 1; C = 0;
    wait_cycles(2);
    rst = 0;

    // ---- Scenario 1: no side car ----
    // giữ C=0 lâu hơn TL vài lần => state phải luôn S0
    wait_cycles(12);   // đợi qua TL

    // ---- Scenario 2: side car arrives ----
    // bật xe phụ, chờ hệ thống nhường theo luật
    C = 1;
    wait_cycles(40);

    // xe phụ hết
    C = 0;
    wait_cycles(40);

    $finish;
  end

endmodule