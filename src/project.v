`default_nettype none

module tt_um_alu_4bit (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n
);


    wire _unused = &{uio_in, clk, rst_n};


    assign uio_out = 8'b00000000;
    assign uio_oe  = 8'b00000000;


    wire [3:0] A      = ui_in[3:0];
    wire [3:0] B_ext  = {3'b000, ui_in[4]};  // Explicitly widen B
    wire [2:0] opcode = ui_in[7:5];


    reg [4:0] result_ext;

    always @(*) begin
        if (!ena) begin
            result_ext = 5'b00000;
        end else begin
            case (opcode)
                3'b000: result_ext = A + B_ext;              // ADD
                3'b001: result_ext = A - B_ext;              // SUB
                3'b010: result_ext = {1'b0, A & B_ext};      // AND
                3'b011: result_ext = {1'b0, A | B_ext};      // OR
                3'b100: result_ext = {1'b0, A ^ B_ext};      // XOR
                3'b101: result_ext = {1'b0, ~A};             // NOT
                3'b110: result_ext = {1'b0, A << 1};         // SHL
                3'b111: result_ext = {1'b0, A >> 1};         // SHR
                default: result_ext = 5'b00000;
            endcase
        end
    end

    wire [3:0] result = result_ext[3:0];
    wire       carry  = result_ext[4];
    wire       zero   = (result == 4'b0000);

    assign uo_out[3:0] = result;
    assign uo_out[4]   = carry;
    assign uo_out[5]   = zero;
    assign uo_out[7:6] = 2'b00;

endmodule
