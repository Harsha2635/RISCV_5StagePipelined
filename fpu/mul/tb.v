`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Enhanced Testbench for hp_mul - IEEE 754 Floating Point Multiplier
// Shows Expected vs Actual results with PASS/FAIL indication
//////////////////////////////////////////////////////////////////////////////////

module tb_hp_mul;

    // Parameters for testing
    localparam WIDTH_32 = 32;
    localparam WIDTH_64 = 64;

    // Test signals for 32-bit
    reg [31:0] a_32, b_32;
    reg [4:0] rmode_32;
    wire [31:0] p_32;
    wire snan_32, qnan_32, inf_32, zero_32, subn_32, norm_32, inex_32;

    // Test signals for 64-bit
    reg [63:0] a_64, b_64;
    reg [4:0] rmode_64;
    wire [63:0] p_64;
    wire snan_64, qnan_64, inf_64, zero_64, subn_64, norm_64, inex_64;

    // Test counters
    integer pass_count_32, fail_count_32;
    integer pass_count_64, fail_count_64;

    // Instantiate 32-bit multiplier
    hp_mul #(.WIDTH(32), .INTn(128)) mul32 (
        .a(a_32),
        .b(b_32),
        .rounding_mode(rmode_32),
        .p(p_32),
        .out_snan(snan_32),
        .out_qnan(qnan_32),
        .out_infinity(inf_32),
        .out_zero(zero_32),
        .out_subnormal(subn_32),
        .out_normal(norm_32),
        .out_inexact(inex_32)
    );

    // Instantiate 64-bit multiplier
    hp_mul #(.WIDTH(64), .INTn(128)) mul64 (
        .a(a_64),
        .b(b_64),
        .rounding_mode(rmode_64),
        .p(p_64),
        .out_snan(snan_64),
        .out_qnan(qnan_64),
        .out_infinity(inf_64),
        .out_zero(zero_64),
        .out_subnormal(subn_64),
        .out_normal(norm_64),
        .out_inexact(inex_64)
    );

    // Test task for 32-bit with expected result
    task test_32bit;
        input [31:0] operand_a, operand_b;
        input [4:0] rmode;
        input [31:0] expected_result;
        input expected_snan, expected_qnan, expected_inf, expected_zero, expected_subn, expected_norm;
        input [255:0] test_name;
        reg test_passed;
        begin
            a_32 = operand_a;
            b_32 = operand_b;
            rmode_32 = rmode;
            #10;

            // Check if result matches expected
            test_passed = (p_32 == expected_result) &&
                         (snan_32 == expected_snan) &&
                         (qnan_32 == expected_qnan) &&
                         (inf_32 == expected_inf) &&
                         (zero_32 == expected_zero) &&
                         (subn_32 == expected_subn) &&
                         (norm_32 == expected_norm);

            $display("========================================");
            $display("TEST [32-bit]: %s", test_name);
            $display("----------------------------------------");
            $display("  Input A    : %08h", a_32);
            $display("  Input B    : %08h", b_32);
            $display("  Rounding   : %b", rmode);
            $display("----------------------------------------");
            $display("  EXPECTED   : %08h", expected_result);
            $display("  GOT        : %08h", p_32);
            $display("----------------------------------------");
            $display("  Expected Flags: sNaN=%b qNaN=%b Inf=%b Zero=%b Subn=%b Norm=%b",
                     expected_snan, expected_qnan, expected_inf, expected_zero, expected_subn, expected_norm);
            $display("  Got Flags     : sNaN=%b qNaN=%b Inf=%b Zero=%b Subn=%b Norm=%b",
                     snan_32, qnan_32, inf_32, zero_32, subn_32, norm_32);
            $display("  Inexact       : %b", inex_32);
            $display("----------------------------------------");

            if (test_passed) begin
                $display("  RESULT: *** PASS ***");
                pass_count_32 = pass_count_32 + 1;
            end else begin
                $display("  RESULT: *** FAIL ***");
                fail_count_32 = fail_count_32 + 1;
            end
            $display("========================================");
            $display("");
        end
    endtask

    // Test task for 64-bit with expected result
    task test_64bit;
        input [63:0] operand_a, operand_b;
        input [4:0] rmode;
        input [63:0] expected_result;
        input expected_snan, expected_qnan, expected_inf, expected_zero, expected_subn, expected_norm;
        input [255:0] test_name;
        reg test_passed;
        begin
            a_64 = operand_a;
            b_64 = operand_b;
            rmode_64 = rmode;
            #10;

            // Check if result matches expected
            test_passed = (p_64 == expected_result) &&
                         (snan_64 == expected_snan) &&
                         (qnan_64 == expected_qnan) &&
                         (inf_64 == expected_inf) &&
                         (zero_64 == expected_zero) &&
                         (subn_64 == expected_subn) &&
                         (norm_64 == expected_norm);

            $display("========================================");
            $display("TEST [64-bit]: %s", test_name);
            $display("----------------------------------------");
            $display("  Input A    : %016h", a_64);
            $display("  Input B    : %016h", b_64);
            $display("  Rounding   : %b", rmode);
            $display("----------------------------------------");
            $display("  EXPECTED   : %016h", expected_result);
            $display("  GOT        : %016h", p_64);
            $display("----------------------------------------");
            $display("  Expected Flags: sNaN=%b qNaN=%b Inf=%b Zero=%b Subn=%b Norm=%b",
                     expected_snan, expected_qnan, expected_inf, expected_zero, expected_subn, expected_norm);
            $display("  Got Flags     : sNaN=%b qNaN=%b Inf=%b Zero=%b Subn=%b Norm=%b",
                     snan_64, qnan_64, inf_64, zero_64, subn_64, norm_64);
            $display("  Inexact       : %b", inex_64);
            $display("----------------------------------------");

            if (test_passed) begin
                $display("  RESULT: *** PASS ***");
                pass_count_64 = pass_count_64 + 1;
            end else begin
                $display("  RESULT: *** FAIL ***");
                fail_count_64 = fail_count_64 + 1;
            end
            $display("========================================");
            $display("");
        end
    endtask


    initial begin
        // Initialize counters
        pass_count_32 = 0;
        fail_count_32 = 0;
        pass_count_64 = 0;
        fail_count_64 = 0;

        $display("");
        $display("========================================");
        $display("IEEE 754 FLOATING POINT MULTIPLIER TEST");
        $display("========================================");
        $display("");

        // ============ 32-BIT TESTS ============
        $display("");
        $display("╔════════════════════════════════════════╗");
        $display("║  32-BIT (SINGLE PRECISION) TESTS      ║");
        $display("╚════════════════════════════════════════╝");
        $display("");

        // (ALL YOUR 32-BIT TEST CASES — UNCHANGED)
        // ---------------------------------------
        test_32bit(32'h40000000, 32'h40400000, 5'b00001, 32'h40C00000, 0,0,0,0,0,1, "Normal: 2.0 × 3.0 = 6.0");
        test_32bit(32'h40000000, 32'hC0400000, 5'b00001, 32'hC0C00000, 0,0,0,0,0,1, "Sign: 2.0 × -3.0 = -6.0");
        test_32bit(32'h00000000, 32'h40000000, 5'b00001, 32'h00000000, 0,0,0,1,0,0, "Zero: 0.0 × 2.0 = 0.0");
        test_32bit(32'h7F800000, 32'h40000000, 5'b00001, 32'h7F800000, 0,0,1,0,0,0, "Infinity: +Inf × 2.0 = +Inf");
        test_32bit(32'h7F800000, 32'h00000000, 5'b00001, 32'h7FC00000, 0,1,0,0,0,0, "Invalid: +Inf × 0.0 = qNaN");
        test_32bit(32'h7FC00000, 32'h40000000, 5'b00001, 32'h7FC00000, 0,1,0,0,0,0, "qNaN: qNaN × 2.0 = qNaN");
        test_32bit(32'h7FA00000, 32'h40000000, 5'b00001, 32'h7FA00000, 1,0,0,0,0,0, "sNaN: sNaN × 2.0 = sNaN");
        test_32bit(32'h3F800000, 32'h3F800000, 5'b00001, 32'h3F800000, 0,0,0,0,0,1, "Identity: 1.0 × 1.0 = 1.0");
        test_32bit(32'hC0000000, 32'hC0400000, 5'b00001, 32'h40C00000, 0,0,0,0,0,1, "Sign: -2.0 × -3.0 = 6.0");
        test_32bit(32'h7F000000, 32'h7F000000, 5'b00001, 32'h7F800000, 0,0,1,0,0,0, "Overflow: Large × Large = +Inf");


        // ============ 64-BIT TESTS ============
        $display("");
        $display("╔════════════════════════════════════════╗");
        $display("║  64-BIT (DOUBLE PRECISION) TESTS      ║");
        $display("╚════════════════════════════════════════╝");
        $display("");

        test_64bit(64'h4000000000000000, 64'h4008000000000000, 5'b00001, 64'h4018000000000000, 0,0,0,0,0,1, "Normal: 2.0 × 3.0 = 6.0");
        test_64bit(64'h4000000000000000, 64'hC008000000000000, 5'b00001, 64'hC018000000000000, 0,0,0,0,0,1, "Sign: 2.0 × -3.0 = -6.0");
        test_64bit(64'h0000000000000000, 64'h4000000000000000, 5'b00001, 64'h0000000000000000, 0,0,0,1,0,0, "Zero: 0.0 × 2.0 = 0.0");
        test_64bit(64'h7FF0000000000000, 64'h4000000000000000, 5'b00001, 64'h7FF0000000000000, 0,0,1,0,0,0, "Infinity: +Inf × 2.0 = +Inf");
        test_64bit(64'h7FF0000000000000, 64'h0000000000000000, 5'b00001, 64'h7FF8000000000000, 0,1,0,0,0,0, "Invalid: +Inf × 0.0 = qNaN");
        test_64bit(64'h7FF8000000000000, 64'h4000000000000000, 5'b00001, 64'h7FF8000000000000, 0,1,0,0,0,0, "qNaN: qNaN × 2.0 = qNaN");
        test_64bit(64'h3FF0000000000000, 64'h3FF0000000000000, 5'b00001, 64'h3FF0000000000000, 0,0,0,0,0,1, "Identity: 1.0 × 1.0 = 1.0");
        test_64bit(64'hC000000000000000, 64'hC008000000000000, 5'b00001, 64'h4018000000000000, 0,0,0,0,0,1, "Sign: -2.0 × -3.0 = 6.0");
        test_64bit(64'h7FE0000000000000, 64'h7FE0000000000000, 5'b00001, 64'h7FF0000000000000, 0,0,1,0,0,0, "Overflow: Large × Large = +Inf");
        test_64bit(64'h8000000000000000, 64'h4000000000000000, 5'b00001, 64'h8000000000000000, 0,0,0,1,0,0, "Zero: -0.0 × 2.0 = -0.0");

        $display("");
        $display("========================================");
        $display("          TEST SUMMARY                  ");
        $display("========================================");
        $display("32-bit Tests: PASS = %0d, FAIL = %0d", pass_count_32, fail_count_32);
        $display("64-bit Tests: PASS = %0d, FAIL = %0d", pass_count_64, fail_count_64);
        $display("----------------------------------------");
        $display("Total PASS: %0d", pass_count_32 + pass_count_64);
        $display("Total FAIL: %0d", fail_count_32 + fail_count_64);
        $display("========================================");

        if ((fail_count_32 + fail_count_64) == 0) begin
            $display("  ✓✓✓ ALL TESTS PASSED! ✓✓✓");
        end else begin
            $display("  ✗✗✗ SOME TESTS FAILED ✗✗✗");
        end
        $display("========================================");
        $display("");

        $finish;
    end

endmodule
