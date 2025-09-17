`timescale 1ns/1ps


// Memory Wishbone Module
module mem_wb (
    input  logic       clk,
    input  logic       we,
    input  logic       strb,
    input  logic       rst,
    input  logic [7:0] addr,
    input  logic [7:0] wdata,
    output logic [7:0] rdata,
    output logic       ack
);

    // Internal memory
    logic [7:0] mem [256];
    logic [7:0] temp;

    // FSM state definition
    typedef enum logic [1:0] { 
        IDLE       = 2'd0, 
        CHECK_MODE = 2'd1, 
        WRITE      = 2'd2, 
        READ       = 2'd3 
    } state_type;

    state_type state, next_state;

    // State register
    always_ff @(posedge clk) begin
        if (rst)
            state <= IDLE;
        else
            state <= next_state;
    end

    // Next-state logic & outputs
    always_comb begin
        // Default assignments
        ack      = 1'b0;
        rdata    = 8'h00;
        next_state = state;

        case (state)

            IDLE: begin
                next_state = CHECK_MODE;
                for (int i = 0; i < 256; i++) begin
                    mem[i] <= 8'h11;
                end
            end

            CHECK_MODE: begin
                if (strb && we) begin
                    next_state = WRITE;
                end 
                else if (strb && !we) begin
                    temp       = mem[addr];
                    next_state = READ;
                end 
                else begin
                    next_state = CHECK_MODE;
                end
            end

            WRITE: begin
                mem[addr]  = wdata;
                ack        = 1'b1;
                next_state = IDLE;
            end

            READ: begin
                rdata      = temp;
                ack        = 1'b1;
                next_state = IDLE;
            end

            default: next_state = IDLE;
        endcase
    end

endmodule


// Wishbone Interface
interface wb_if;
    logic        clk;
    logic        we;
    logic        strb;
    logic        rst;
    logic [7:0]  addr;
    logic [7:0]  wdata;
    logic [7:0]  rdata;
    logic        ack;
endinterface
