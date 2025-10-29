module dut_reg_pipe (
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
    logic [15:0] temp_res1, temp_res2, temp_res3;
    logic [7:0]  A_low, A_high;
    logic        A_tvalid_ff;

    assign A_tready = !A_tvalid_ff;

    always_comb begin
        if(A[31])
            A_temp = -A;
        else
            A_temp = A; 
    end

    always_comb begin
        A_low  = A_temp[7:0];
        A_high = A_temp[15:8];
    end

    always_ff @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            temp_res1   <= 'd0;
            temp_res2   <= 'd0;
            temp_res3   <= 'd0;
            A_tvalid_ff <= 'b0;
        end
        else begin
            if (A_tvalid && A_tready) begin
                temp_res1   <= A_low * A_low;
                temp_res2   <= A_low * A_high;
                temp_res3   <= A_high * A_high;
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
                result        <= temp_res1 + (temp_res2 << 9) + (temp_res3 << 16);
                result_tvalid <= 'b1;
            end
            else if (result_tvalid && result_tready) begin
                result_tvalid <= 'b0;
            end
        end
    end

endmodule