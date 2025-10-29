module dut_reg (
    A,
    A_tvalid,
    A_tready,
    result,
    result_tvalid,
    result_tready,
    clk,
    resetn
);

    input  logic [31:0] A;
    input  logic        A_tvalid;
    output logic        A_tready;

    output logic [31:0] result;
    output logic        result_tvalid;
    input  logic        result_tready;

    input  logic        clk;
    input  logic        resetn;

    logic [15:0] A_temp;
    logic [31:0] res_ff;
    logic        A_tvalid_ff;

    assign A_tready = !A_tvalid_ff;

    always_comb begin
        if(A[31])
            A_temp = -A;
        else
            A_temp = A; 
    end

    always_ff @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            res_ff      <= 'd0;
            A_tvalid_ff <= 'b0;
        end
        else begin
            if (A_tvalid && A_tready) begin
                res_ff      <= A_temp;
                A_tvalid_ff <= 'b1;
            end
            else if (A_tvalid_ff && !result_tvalid) begin
                A_tvalid_ff <= 'b0;
            end
        end
    end

    always_ff @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            result        <= 'd0;
            result_tvalid <= 'b0;
        end
        else begin
            if (A_tvalid_ff && !result_tvalid) begin
                result        <= res_ff*res_ff;
                result_tvalid <= 'b1;
            end
            else if (result_tvalid && result_tready) begin
                result_tvalid <= 'b0;
            end
        end
    end

endmodule