module dut_pipe (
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
    logic [7:0] A_low;
    logic [7:0] A_high;

    logic [15:0] A1_ff, A2_ff, A3_ff;

    logic [1:0] counter;
    logic       valid1, valid2;

    always_comb begin
        if (A[31])
            A_temp = -A;
        else
            A_temp = A; 
    end

    always_ff @( posedge clk or negedge resetn ) begin
        if (!resetn) begin
            counter <= 0;
        end
        else begin
            if (A_tvalid && A_tready)
                counter <= counter + 'b1;
            else if (result_tready && result_tvalid && ~(A_tvalid && A_tready))
                counter <= counter - 'b1;
        end
    end 

    always_ff @( posedge clk or negedge resetn ) begin
        if (!resetn) begin
            valid1        <= 'b0;
            valid2        <= 'b0;
            result_tvalid <= 'b0;
        end
        else begin
            if (A_tvalid && A_tready) begin
                valid1 <= 'b1;
            end
            else if (valid1 && ~valid2)
                valid1 <= 0;

            if (valid2 == 0) begin
                valid2 <= valid1;
                if (result_tvalid == 0)
                    result_tvalid <= valid2;
            end

            if (result_tready && result_tvalid && ~(A_tready && A_tvalid)) begin
                valid1 <= 0;
            end
        end
    end

    always_ff @( posedge clk or negedge resetn ) begin
        if (!resetn) begin
            A_low  <= 'b0;
            A_high <= 'b0;
        end
        else begin
            if (A_tvalid && A_tready) begin
                A_low  <= A_temp[7:0];
                A_high <= A_temp[15:8];
            end
        end
    end

    always_ff @( posedge clk or negedge resetn ) begin
        if(!resetn) begin
            A1_ff <= 'b0;
            A2_ff <= 'b0;
            A3_ff <= 'b0;
        end
        else begin
            if (valid1) begin
                A1_ff <= A_low  * A_low;
                A2_ff <= A_low  * A_high;
                A3_ff <= A_high * A_high;
            end
        end
    end

    always_ff @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            result <= 'b0;
        end
        else begin
            if (valid2)
            result <= A1_ff + (A2_ff << 9) + (A3_ff << 16);
        end
    end

    always_comb begin
        if (counter < 3)
            A_tready = 'b1;
        else
            A_tready = 'b0; 
    end

endmodule