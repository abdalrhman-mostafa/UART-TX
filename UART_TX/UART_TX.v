module UART_TX (
    input  CLK,
    input  RST,
    input  PAR_EN,
    input  PAR_TYP,
    input  [7:0] P_DATA,
    input  DATA_VALID,
    output reg  TX_OUT,
    output reg   Busy
);
parameter [2:0]    IDLE  = 3'b000,
                   START = 3'b001,
                   DATA  = 3'b010,
                   PARITY = 3'b011,
                   STOP  = 3'b100;


reg [2:0] current_state, next_state;
reg [7:0] data_reg;
reg [2:0] bit_counter;
reg parity_bit;

always @(posedge CLK or negedge RST) begin
    if (!RST) begin
        parity_bit <= 1'b0;
    end 
    else if (DATA_VALID && current_state == IDLE) begin
        if (PAR_EN) begin
            if (PAR_TYP) begin
                parity_bit <= ^P_DATA;  
            end else begin
                parity_bit <= ~^P_DATA;
            end
        end
    end
end
    
always @(posedge CLK or negedge RST) begin
    if (!RST) begin
        current_state <= IDLE;
        TX_OUT <= 1'b1;
        parity_bit <= 1'b0;
        data_reg <= 8'b0;
        bit_counter <= 3'b0;
        Busy <= 1'b0;
    end
    else begin
        current_state <= next_state;

        case (current_state)
            IDLE : begin
                TX_OUT <=1'b1;
                Busy <= 1'b0;
                bit_counter <= 3'b0;
                if (DATA_VALID) begin
                    data_reg <= P_DATA;
                    if (PAR_EN) begin
                        if (PAR_TYP) begin
                            parity_bit <= ^P_DATA;
                        end
                        else if (!PAR_TYP) begin
                            parity_bit <= ~(^P_DATA);
                        end
                    end
                end
            end
            START : begin
                TX_OUT <= 1'b0;
                Busy<= 1'b1;
            end
            DATA : begin
                TX_OUT <= data_reg[bit_counter]; 
                bit_counter <= bit_counter + 1; 
            end
            PARITY : begin
                TX_OUT <= parity_bit;
            end
            STOP : begin
                TX_OUT <= 1'b1;
                
            end
        endcase
    end      
end
    always @(*) begin
        case (current_state)
            IDLE : begin
                if (DATA_VALID && !Busy) begin
                    next_state <= START;
                end
                else begin
                    next_state <= IDLE;
                end
            end
            START : begin
                next_state <= DATA;
            end
            DATA : begin
                next_state = (bit_counter == 3'b111) ? (PAR_EN ? PARITY : STOP) : DATA;
            end
            PARITY : begin
                next_state <= STOP;
            end
            STOP : begin
                next_state <= IDLE;
            end
        endcase
    end
endmodule
