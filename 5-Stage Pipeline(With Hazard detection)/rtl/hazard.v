module hazard_unit(rst,reg_writeM,reg_writeW,rd_addrM,rd_writeW,rs1_E,rs2_E,forwardAE,forwardBE);

    // Declaration of I/Os
    input rst,reg_writeM,reg_writeW;
    input [4:0] rd_addrM,rd_writeW,rs1_E,rs2_E;
    output [1:0] forwardAE,forwardBE;

    assign forwardAE = (rst == 1'b0) ? 2'b00 :
                       ((reg_writeM == 1'b1) & (rd_addrM != 5'h00) & (rd_addrM == rs1_E)) ? 2'b10 :
                       ((reg_writeW == 1'b1) & (rd_writeW != 5'h00) & (rd_writeW == rs1_E)) ? 2'b01 : 2'b00;

    assign forwardBE = (rst == 1'b0) ? 2'b00 :
                       ((reg_writeM == 1'b1) & (rd_addrM != 5'h00) & (rd_addrM == rs2_E)) ? 2'b10 :
                       ((reg_writeW == 1'b1) & (rd_writeW != 5'h00) & (rd_writeW == rs2_E)) ? 2'b01 : 2'b00;

endmodule
