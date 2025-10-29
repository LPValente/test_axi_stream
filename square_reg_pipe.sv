module square_reg_pipe (
        clk,
        en,
        in,
        out
    );

    input logic  clk, en;
    input logic  [31:0] in;
    output logic [31:0] out;

    logic [31:0] temp;

    logic [63:0] res;

    logic [15:0] temp1, temp2;

    logic [31:0] res1, res2, res3, res4;

    always_comb begin
        if (in[31])
            temp = -in;
        else
            temp = in; 
    end

    always_comb begin
        temp1 = res[7:0];
        temp2 = res[15:8];
    end

    always_ff @(posedge clk) begin
        if(en) begin
            // first register
            res <= temp;
        end
        // middle registers 
        res1 <= temp1 * temp1;
        res2 <= (temp1 * temp2) << 8;
        res3 <= (temp2 * temp1) << 8;
        res4 <= (temp2 * temp2) << 16;
        // final registers 
        out <= res1 + res2 + res3 + res4;
    end

endmodule