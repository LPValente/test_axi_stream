module square_reg_mid (
        clk,
        en,
        in,
        out
    );

    input logic  clk, en;
    input logic  [31:0] in;
    output logic [31:0] out;

    logic [31:0] temp;

    logic [31:0] res;

    always_comb begin
        if (in[31])
            temp = -in;
        else
            temp = in; 
    end

    always_ff @(posedge clk) begin
        if(en) begin
            res <= temp;
        end
        out <= res*res;
    end

endmodule