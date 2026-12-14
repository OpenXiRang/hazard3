`timescale 1ns/1ps
module tb_rtos;
  reg clk = 1'b0;
  reg rst_n = 1'b0;
  always #5 clk = ~clk;

  wire        pwrup_req;
  wire        clk_en;
  wire        unblock_out;

  wire [31:0] i_haddr;
  wire        i_hwrite;
  wire [1:0]  i_htrans;
  wire [2:0]  i_hsize;
  wire [2:0]  i_hburst;
  wire [3:0]  i_hprot;
  wire        i_hmastlock;
  wire [7:0]  i_hmaster;
  wire [31:0] i_hwdata;
  reg  [31:0] i_hrdata = 32'd0;

  wire [31:0] d_haddr;
  wire        d_hwrite;
  wire [1:0]  d_htrans;
  wire [2:0]  d_hsize;
  wire [2:0]  d_hburst;
  wire [3:0]  d_hprot;
  wire        d_hmastlock;
  wire [7:0]  d_hmaster;
  wire        d_hexcl;
  wire [31:0] d_hwdata;
  reg  [31:0] d_hrdata = 32'd0;

  wire        fence_i_vld, fence_d_vld;
  wire        dbg_halted, dbg_running;
  wire [31:0] dbg_data0_wdata;
  wire        dbg_data0_wen, dbg_instr_data_rdy, dbg_instr_caught_exception, dbg_instr_caught_ebreak;
  wire        dbg_sbus_rdy, dbg_sbus_err;
  wire [31:0] dbg_sbus_rdata;

  reg [31:0] mem [0:65535];
  reg [63:0] mtime = 64'd0;
  reg [63:0] mtimecmp = 64'hFFFF_FFFF_FFFF_FFFF;
  wire       timer_irq = (mtime >= mtimecmp);

  reg [1023:0] hex_path;
  integer cyc = 0;
  localparam integer MAX_CYC = 2000000;

  hazard3_cpu_2port #(
    .RESET_VECTOR(32'h80000000),
    .MTVEC_INIT(32'h80000000),
    .EXTENSION_A(1),
    .EXTENSION_C(1),
    .EXTENSION_M(1),
    .CSR_M_MANDATORY(1),
    .CSR_M_TRAP(1),
    .CSR_COUNTER(1)
  ) dut (
    .clk(clk),
    .clk_always_on(clk),
    .rst_n(rst_n),
    .pwrup_req(pwrup_req),
    .pwrup_ack(pwrup_req),
    .clk_en(clk_en),
    .unblock_out(unblock_out),
    .unblock_in(unblock_out),
    .i_haddr(i_haddr),
    .i_hwrite(i_hwrite),
    .i_htrans(i_htrans),
    .i_hsize(i_hsize),
    .i_hburst(i_hburst),
    .i_hprot(i_hprot),
    .i_hmastlock(i_hmastlock),
    .i_hmaster(i_hmaster),
    .i_hready(1'b1),
    .i_hresp(1'b0),
    .i_hwdata(i_hwdata),
    .i_hrdata(i_hrdata),
    .d_haddr(d_haddr),
    .d_hwrite(d_hwrite),
    .d_htrans(d_htrans),
    .d_hsize(d_hsize),
    .d_hburst(d_hburst),
    .d_hprot(d_hprot),
    .d_hmastlock(d_hmastlock),
    .d_hmaster(d_hmaster),
    .d_hexcl(d_hexcl),
    .d_hready(1'b1),
    .d_hresp(1'b0),
    .d_hexokay(1'b1),
    .d_hwdata(d_hwdata),
    .d_hrdata(d_hrdata),
    .fence_i_vld(fence_i_vld),
    .fence_d_vld(fence_d_vld),
    .fence_rdy(1'b1),
    .dbg_req_halt(1'b0),
    .dbg_req_halt_on_reset(1'b0),
    .dbg_req_resume(1'b0),
    .dbg_halted(dbg_halted),
    .dbg_running(dbg_running),
    .dbg_data0_rdata(32'd0),
    .dbg_data0_wdata(dbg_data0_wdata),
    .dbg_data0_wen(dbg_data0_wen),
    .dbg_instr_data(32'd0),
    .dbg_instr_data_vld(1'b0),
    .dbg_instr_data_rdy(dbg_instr_data_rdy),
    .dbg_instr_caught_exception(dbg_instr_caught_exception),
    .dbg_instr_caught_ebreak(dbg_instr_caught_ebreak),
    .dbg_sbus_addr(32'd0),
    .dbg_sbus_write(1'b0),
    .dbg_sbus_size(2'd0),
    .dbg_sbus_vld(1'b0),
    .dbg_sbus_rdy(dbg_sbus_rdy),
    .dbg_sbus_err(dbg_sbus_err),
    .dbg_sbus_wdata(32'd0),
    .dbg_sbus_rdata(dbg_sbus_rdata),
    .mhartid_val(32'd0),
    .eco_version(4'd0),
    .irq(1'b0),
    .soft_irq(1'b0),
    .timer_irq(timer_irq)
  );

  // AHB5 data-phase latch for D port
  reg        d_phase_vld   = 1'b0;
  reg        d_phase_write = 1'b0;
  reg [31:0] d_phase_addr  = 32'd0;
  reg [2:0]  d_phase_size  = 3'd2;

  wire [3:0] d_wstrb = (d_phase_size == 3'd2) ? 4'b1111 :
                       (d_phase_size == 3'd1) ? (d_phase_addr[1] ? 4'b1100 : 4'b0011) :
                                                (4'b0001 << d_phase_addr[1:0]);
  wire       d_inram = (d_phase_addr[31:18] == 14'h2000);
  wire [15:0] d_ix   = d_phase_addr[17:2];

  always @(posedge clk) begin
    cyc <= cyc + 1;
    if (rst_n) mtime <= mtime + 64'd1;

    // Instruction fetch (0-wait-state AHB5)
    if (rst_n && i_htrans[1] && (i_haddr[31:18] == 14'h2000))
      i_hrdata <= mem[i_haddr[17:2]];
    else
      i_hrdata <= 32'd0;

    // Data phase execution for previous cycle's D request
    if (rst_n && d_phase_vld && d_phase_write) begin
      if (d_inram) begin
        if (d_wstrb[0]) mem[d_ix][7:0]   <= d_hwdata[7:0];
        if (d_wstrb[1]) mem[d_ix][15:8]  <= d_hwdata[15:8];
        if (d_wstrb[2]) mem[d_ix][23:16] <= d_hwdata[23:16];
        if (d_wstrb[3]) mem[d_ix][31:24] <= d_hwdata[31:24];
      end else begin
        case ({d_phase_addr[31:2], 2'b00})
          32'h02004000: mtimecmp[31:0]  <= d_hwdata;
          32'h02004004: mtimecmp[63:32] <= d_hwdata;
          32'h10000000: begin
            $write("%c", d_hwdata[7:0]);
            $fflush();
          end
          32'h10000004: begin
            $display("SIM_EXIT");
            $finish;
          end
          default: ;
        endcase
      end
    end

    // Read response + capture next D address phase
    d_phase_vld   <= rst_n && d_htrans[1];
    d_phase_write <= d_hwrite;
    d_phase_addr  <= d_haddr;
    d_phase_size  <= d_hsize;

    if (rst_n && d_htrans[1] && !d_hwrite) begin
      if (d_haddr[31:18] == 14'h2000) begin
        d_hrdata <= mem[d_haddr[17:2]];
      end else begin
        case ({d_haddr[31:2], 2'b00})
          32'h02004000: d_hrdata <= mtimecmp[31:0];
          32'h02004004: d_hrdata <= mtimecmp[63:32];
          32'h0200BFF8: d_hrdata <= mtime[31:0];
          32'h0200BFFC: d_hrdata <= mtime[63:32];
          default:      d_hrdata <= 32'd0;
        endcase
      end
    end else begin
      d_hrdata <= 32'd0;
    end

    if (cyc >= MAX_CYC) begin
      $display("TIMEOUT cyc=%0d", cyc);
      $fatal(1);
    end
  end

  initial begin
    if (!$value$plusargs("hex=%s", hex_path)) begin
      $display("Missing +hex=");
      $fatal(1);
    end
    $readmemh(hex_path, mem);
    repeat (8) @(posedge clk);
    rst_n <= 1'b1;
  end
endmodule
