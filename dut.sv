module dut(
        A,
        A_tvalid,
        A_tready,
        result,
        result_tvalid,
        result_tready,
        clk,
        resetn
    );

    input logic [31:0] A;
    input logic A_tvalid;
    output logic A_tready;
    output logic [31:0] result;
    output logic result_tvalid;
    input logic result_tready;
    input logic clk;
    input logic resetn;

    logic [31:0] temp;

    assign result_tvalid = A_tvalid;
    assign A_tready = result_tready;

    always_comb begin
        result = A*A;
        
        if (~resetn) begin
            result = 'b0;
        end
    end

endmodule