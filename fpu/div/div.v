`timescale 1ns / 1ps

module fp_div #(
  parameter WIDTH = 32
)(
  input clk,
  input start,
  input [WIDTH-1:0] a,
  input [WIDTH-1:0] b,
  input [NRAS:0] ra,
  output [WIDTH-1:0] q,
  output [NTYPES-1:0] qFlags,
  output [NEXCEPTIONS-1:0] exception,
  output done
);

  localparam NEXP = (WIDTH == 32) ? 8 : 11;
  localparam NSIG = (WIDTH == 32) ? 23 : 52;

  `include "ieee-754-flags.vh"

  clog2 clog2_inst();
  localparam CLOG2_NSIG = clog2_inst.CLOG2(NSIG+1);

  reg [CLOG2_NSIG-1:0] counter = 0;

  wire signed [NEXP+1:0] aExp, bExp;
  wire [NSIG:0] aSigWire, bSigWire;
  wire [NTYPES-1:0] aFlags, bFlags;

  fp_class #(.WIDTH(WIDTH)) aClass(a, aExp, aSigWire, aFlags);
  fp_class #(.WIDTH(WIDTH)) bClass(b, bExp, bSigWire, bFlags);

  wire qSign = a[WIDTH-1] ^ b[WIDTH-1];
  reg signed [NEXP+1:0] normExp, expIn, qExp;
  wire signed [NEXP+1:0] expOut;
  wire [NSIG:0] sigOut;
  wire inexact;
  reg [NSIG+2:0] qSig;

  localparam SPECIAL_CYCLE_COUNT = 1;
  localparam DIVIDE_CYCLE_COUNT = NSIG+4;

  reg si;
  reg signed [NSIG+2:0] aSig, bSig, rSig;
  reg special = 0;

  reg [WIDTH-1:0] q_reg = 0;
  reg [NTYPES-1:0] qFlags_reg = 0;
  reg [NEXCEPTIONS-1:0] exception_reg = 0;

  always @(posedge clk) begin
    if (start)
      begin
        special = 1;
        counter = SPECIAL_CYCLE_COUNT;

        qFlags_reg = 0;
        q_reg = 0;
        exception_reg = 0;

        casex(aFlags | bFlags)
          // For the cases where one, or both, of the operands is a NaN
          6'b1xxxxx: begin
              q_reg = aFlags[SNAN] ? a : b;
              qFlags_reg = aFlags[SNAN] ? aFlags : bFlags;
              exception_reg[INVALID] = 1;
            end
          6'b01xxxx: begin
              q_reg = aFlags[QNAN] ? a : b;
              qFlags_reg = aFlags[QNAN] ? aFlags : bFlags;
            end
          // Both of the operands are Infinity.
          6'b001000: begin
              qFlags_reg[QNAN] = 1;
              q_reg = {qSign, {(WIDTH-1){1'b1}}};
              exception_reg[INVALID] = 1;
            end
          // One finite operand and the other is Infinity.
          6'b001xxx: begin
              if (aFlags[INFINITY])
                begin
                  si = ra[roundTowardZero] |
                      (ra[roundTowardNegative] & ~qSign) |
                      (ra[roundTowardPositive] &  qSign);
                  q_reg = {qSign, {(NEXP-1){1'b1}}, ~si, {NSIG{si}}};
                  qFlags_reg[INFINITY] = ~si;
                  qFlags_reg[NORMAL]   =  si;
                  exception_reg[OVERFLOW] = 1;
                end
              else
                begin
                   qFlags_reg[ZERO] = 1;
                   q_reg = {qSign, {(WIDTH-1){1'b0}}};
                end
            end
          // Both operands are Zero.
          6'b000100: begin
              qFlags_reg[QNAN] = 1;
              q_reg = {qSign, {(WIDTH-1){1'b1}}};
              exception_reg[INVALID] = 1;
            end
          // One operand is Zero, the other is Normal/Subnormal.
          6'b0001xx: begin
              if (aFlags[ZERO]) begin
                  qFlags_reg[ZERO] = 1;
                  q_reg = {qSign, {(WIDTH-1){1'b0}}};
                end
              else
                begin
                  si = ra[roundTowardZero] |
                      (ra[roundTowardNegative] & ~qSign) |
                      (ra[roundTowardPositive] &  qSign);
                  q_reg = {qSign, {(NEXP-1){1'b1}}, ~si, {NSIG{si}}};
                  qFlags_reg[INFINITY] = ~si;
                  qFlags_reg[NORMAL]   =  si;
                  exception_reg[DIVIDEBYZERO] = 1;
                end
            end
          // Both operands are Normal/Subnormal numbers
          default: begin
              special = 0;
              counter = DIVIDE_CYCLE_COUNT;
              qSig = 0;
              aSig = {2'b00, aSigWire};
              bSig = {2'b00, bSigWire};
              normExp = 0;
              rSig = aSig - bSig;
              qSig = {qSig[NSIG+1:0], ~rSig[NSIG+2]};
              aSig = {(rSig[NSIG+2] ? aSig[NSIG+1:0] : rSig[NSIG+1:0]), 1'b0};
              q_reg = {3'b000, qSig};
            end
        endcase
      end
    else if (counter > 2)
      begin
        counter = counter - 1;

        rSig = aSig - bSig;
        qSig = {qSig[NSIG+1:0], ~rSig[NSIG+2]};
        aSig = {(rSig[NSIG+2] ? aSig[NSIG+1:0] : rSig[NSIG+1:0]), 1'b0};

        q_reg = {3'b000, qSig};
      end
    else if (counter > 1)
      begin
        counter = counter - 1;
        normExp[0] = ~qSig[NSIG+2];
        expIn = aExp - bExp - normExp;
        qSig = qSig << ~qSig[NSIG+2];
        q_reg = {3'b000, qSig};
      end
    else if (counter > 0)
      begin
        counter = counter - 1;
        if (~special)
          begin
            if (~|sigOut) // Zero
              begin
                qFlags_reg[ZERO] = 1;
                q_reg = {ra[roundTowardNegative], {(WIDTH-1){1'b0}}};
                exception_reg[UNDERFLOW] = 1;
              end
            else if (expOut < EMIN) // Subnormal
              begin
                qFlags_reg[SUBNORMAL] = 1;
                q_reg = {qSign, {NEXP{1'b0}}, sigOut[NSIG:1]};
              end
            else if (expOut > EMAX) // Infinity
              begin
                si = ra[roundTowardZero] |
                    (ra[roundTowardNegative] & ~qSign) |
                    (ra[roundTowardPositive] &  qSign);
                q_reg = {qSign, {(NEXP-1){1'b1}}, ~si, {NSIG{si}}};
                qFlags_reg[INFINITY] = ~si;
                qFlags_reg[NORMAL]   =  si;
                exception_reg[OVERFLOW] = 1;
                exception_reg[INEXACT] = 1;
              end
            else // Normal
              begin
                qFlags_reg[NORMAL] = 1;
                qExp = expOut + BIAS;

                q_reg = {qSign, qExp[NEXP-1:0], sigOut[NSIG-1:0]};
              end

            exception_reg[INEXACT] = exception_reg[INEXACT] | inexact;
          end

        special = 0;
      end
  end

  localparam INTn = 2*NSIG+6;

  round #(.WIDTH(WIDTH), .INTn(INTn)) U0(
    qSign, expIn, {qSig, aSig}, ra,
    expOut, sigOut, inexact
  );

  reg running = 0;

  always @(negedge clk) begin
    if (counter > 0)
      begin
        running <= 1;
        done_reg <= 0;
      end
    else if (running)
      begin
        running <= 0;
        done_reg <= 1;
      end
    else
      done_reg <=0;
  end

  reg done_reg = 0;

  assign q = q_reg;
  assign qFlags = qFlags_reg;
  assign exception = exception_reg;
  assign done = done_reg;

endmodule
