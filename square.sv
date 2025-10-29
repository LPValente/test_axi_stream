module square (
        clk,
        en,
        in,
        out
    );

    input logic  clk, en;
    input logic  [31:0] in;
    output logic [31:0] out;

    always_ff @(posedge clk) begin
        if (en)
            out <= in * in;
    end

endmodule