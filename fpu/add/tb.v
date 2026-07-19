`timescale 1ns/1ps

module tb_fp_add_exact;

  // SP
  reg  [31:0] sp_a, sp_b;
  reg  [5:0]  sp_ra;
  wire [31:0] sp_r;
  wire [5:0]  sp_flags;
  wire [4:0]  sp_exc;

  // DP
  reg  [63:0] dp_a, dp_b;
  reg  [5:0]  dp_ra;
  wire [63:0] dp_r;
  wire [5:0]  dp_flags;
  wire [4:0]  dp_exc;

  integer sp_pass = 0, sp_fail = 0;
  integer dp_pass = 0, dp_fail = 0;

  integer i;

  // DUT: SP
  fp_add_exact #(.WIDTH(32)) U_SP (
      .a(sp_a), .b(sp_b), .ra(sp_ra),
      .s(sp_r), .sFlags(sp_flags), .exception(sp_exc)
  );

  // DUT: DP
  fp_add_exact #(.WIDTH(64)) U_DP (
      .a(dp_a), .b(dp_b), .ra(dp_ra),
      .s(dp_r), .sFlags(dp_flags), .exception(dp_exc)
  );

  // SP TEST
  task sp_test;
    input [31:0] A,B;
    input [31:0] expected;

    begin
      sp_a=A; sp_b=B; #10;

      if(sp_r===expected) begin
        sp_pass++;
        $display("| A=%0d | B=%0d | EXP=%0d | OUT=%08h | PASS |",
                  A, B, expected, sp_r);
      end else begin
        sp_fail++;
        $display("| A=%0d | B=%0d | EXP=%08h | OUT=%08h | FAIL |",
                  A, B, expected, sp_r);
        $display("    Flags=%b  Exc=%b", sp_flags, sp_exc);
      end
    end
  endtask

  // DP TEST
  task dp_test;
    input [63:0] A,B;
    input [63:0] expected;

    begin
      dp_a=A; dp_b=B; #10;

      if(dp_r===expected) begin
        dp_pass++;
        $display("| A=%0d | B=%0d | EXP=%016h | OUT=%016h | PASS |",
                  A, B, expected, dp_r);
      end else begin
        dp_fail++;
        $display("| A=%0d | B=%0d | EXP=%016h | OUT=%016h | FAIL |",
                  A, B, expected, dp_r);
        $display("    Flags=%b  Exc=%b", dp_flags, dp_exc);
      end
    end
  endtask

  // MAIN TESTING
  initial begin
    sp_ra = 6'b000001;
    dp_ra = 6'b000001;

    $display("\n===========================================================");
    $display("                 STRONG CORNER-CASE FPU TESTS");
    $display("===========================================================\n");

    // SP HEADER
    $display("--------------------------------------------------------------------------------------------------------------------------------------");
    $display(" SINGLE PRECISION");
    $display("--------------------------------------------------------------------------------------------------------------------------------------");
    $display("| %-12s | %-12s | %-12s | %-12s | %-5s |",
             "A", "B", "EXPECTED", "OUTPUT", "OK");
    $display("--------------------------------------------------------------------------------------------------------------------------------------");

    // SP TESTS (without names)
    sp_test(32'h7FC00000, 32'h3F800000, 32'h7FC00000); // NaN + 1
    sp_test(32'h7F800000, 32'hFF800000, 32'h7FC00000); // +Inf + -Inf
    sp_test(32'h7F7FFFFF, 32'h7F7FFFFF, 32'h7F800000); // Max + Max
    sp_test(32'h3F7FFFFF, 32'h33800000, 32'h3F800000); // Rounding tie
    sp_test(32'h4B800000, 32'h3F800000, 32'h4B800000); // Large + tiny

    // DP HEADER
    $display("\n--------------------------------------------------------------------------------------------------------------------------------------");
    $display(" DOUBLE PRECISION");
    $display("--------------------------------------------------------------------------------------------------------------------------------------");
    $display("| %-18s | %-18s | %-18s | %-18s | %-5s |",
             "A", "B", "EXPECTED", "OUTPUT", "OK");
    $display("--------------------------------------------------------------------------------------------------------------------------------------");

    // DP TESTS (without names)
    dp_test(64'h7FF8000000000000, 64'h3FF0000000000000, 64'h7FF8000000000000); // NaN + 1
    dp_test(64'h7FF0000000000000, 64'hFFF0000000000000, 64'h7FF8000000000000); // +Inf + -Inf
    dp_test(64'h7FEFFFFFFFFFFFFF, 64'h7FEFFFFFFFFFFFFF, 64'h7FF0000000000000); // Max + Max
    dp_test(64'h3FEFFFFFFFFFFFFF, 64'h3CA0000000000000, 64'h3FF0000000000000); // Rounding tie
    dp_test(64'h4340000000000000, 64'h3FF0000000000000, 64'h4340000000000000); // Large + small

    // SUMMARY
    $display("\n===========================================================");
    $display("                           SUMMARY");
    $display("===========================================================");
    $display(" SP: Passed=%0d  Failed=%0d", sp_pass, sp_fail);
    $display(" DP: Passed=%0d  Failed=%0d", dp_pass, dp_fail);
    $display("-----------------------------------------------------------");
    $display(" TOTAL Passed=%0d   TOTAL Failed=%0d",
             sp_pass + dp_pass, sp_fail + dp_fail);
    $display("===========================================================\n");

    $finish;
  end

endmodule
