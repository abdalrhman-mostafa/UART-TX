`timescale 1ns/1ps

module UART_TX_TB();

    reg CLK;
    reg RST;
    reg PAR_TYPE;
    reg PAR_EN;
    reg [7:0] P_DATA;
    reg DATA_VALID;
    wire TX_OUT;
    wire Busy;

    
    UART_TX DUT (
        .CLK(CLK),
        .RST(RST),
        .PAR_EN(PAR_EN),
        .PAR_TYP(PAR_TYP),
        .P_DATA(P_DATA),
        .DATA_VALID(DATA_VALID),
        .TX_OUT(TX_OUT),
        .Busy(Busy)
    );

    initial begin
        CLK = 0;
        forever #5 CLK = ~CLK;
    end

    initial begin
        RST = 0;
        PAR_TYPE = 0;
        PAR_EN = 0;
        P_DATA = 0;
        DATA_VALID = 0;

        #20 RST = 1;
        #40;

        // Test case 1: No parity
        PAR_EN = 0;
        P_DATA = 8'hA5;
        DATA_VALID = 1;
        #10 DATA_VALID = 0;
        
        wait(Busy == 0);
        #200;
        
        // Test case 2: Even parity
        PAR_EN = 1;
        PAR_TYPE = 0;
        P_DATA = 8'b10101010; 
        DATA_VALID = 1;
        #10 DATA_VALID = 0;
        
        
        wait(Busy == 0);
        #200;
        
        // Test case 3: Odd parity
        PAR_EN = 1;
        PAR_TYPE = 1; 
        P_DATA = 8'b10101011;
        DATA_VALID = 1;
        #10 DATA_VALID = 0;
        
        wait(Busy == 0);
        #200;
        
        
        wait(Busy == 0);
        #100;
        $finish;
    end

endmodule
