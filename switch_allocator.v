// Module 3: 5-Request Round-Robin Arbiter for Switch Allocation

module round_robin_arbiter (
    input  wire       clk,
    input  wire       rst,
    input  wire [4:0] request, // Requests: [4:Local, 3:West, 2:South, 1:East, 0:North]
    output reg  [4:0] grant    // One-hot Grant vector
);

    reg [2:0] priority_ptr;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            grant        <= 5'b00000;
            priority_ptr <= 3'd0;
        end else begin
            grant <= 5'b00000;
            
            case (priority_ptr)
                3'd0: begin
                    if      (request[0]) begin grant[0] <= 1'b1; priority_ptr <= 3'd1; end
                    else if (request[1]) begin grant[1] <= 1'b1; priority_ptr <= 3'd2; end
                    else if (request[2]) begin grant[2] <= 1'b1; priority_ptr <= 3'd3; end
                    else if (request[3]) begin grant[3] <= 1'b1; priority_ptr <= 3'd4; end
                    else if (request[4]) begin grant[4] <= 1'b1; priority_ptr <= 3'd0; end
                end
                
                3'd1: begin
                    if      (request[1]) begin grant[1] <= 1'b1; priority_ptr <= 3'd2; end
                    else if (request[2]) begin grant[2] <= 1'b1; priority_ptr <= 3'd3; end
                    else if (request[3]) begin grant[3] <= 1'b1; priority_ptr <= 3'd4; end
                    else if (request[4]) begin grant[4] <= 1'b1; priority_ptr <= 3'd0; end
                    else if (request[0]) begin grant[0] <= 1'b1; priority_ptr <= 3'd1; end
                end

                3'd2: begin
                    if      (request[2]) begin grant[2] <= 1'b1; priority_ptr <= 3'd3; end
                    else if (request[3]) begin grant[3] <= 1'b1; priority_ptr <= 3'd4; end
                    else if (request[4]) begin grant[4] <= 1'b1; priority_ptr <= 3'd0; end
                    else if (request[0]) begin grant[0] <= 1'b1; priority_ptr <= 3'd1; end
                    else if (request[1]) begin grant[1] <= 1'b1; priority_ptr <= 3'd2; end
                end

                3'd3: begin
                    if      (request[3]) begin grant[3] <= 1'b1; priority_ptr <= 3'd4; end
                    else if (request[4]) begin grant[4] <= 1'b1; priority_ptr <= 3'd0; end
                    else if (request[0]) begin grant[0] <= 1'b1; priority_ptr <= 3'd1; end
                    else if (request[1]) begin grant[1] <= 1'b1; priority_ptr <= 3'd2; end
                    else if (request[2]) begin grant[2] <= 1'b1; priority_ptr <= 3'd3; end
                end

                3'd4: begin
                    if      (request[4]) begin grant[4] <= 1'b1; priority_ptr <= 3'd0; end
                    else if (request[0]) begin grant[0] <= 1'b1; priority_ptr <= 3'd1; end
                    else if (request[1]) begin grant[1] <= 1'b1; priority_ptr <= 3'd2; end
                    else if (request[2]) begin grant[2] <= 1'b1; priority_ptr <= 3'd3; end
                    else if (request[3]) begin grant[3] <= 1'b1; priority_ptr <= 3'd4; end
                end

                default: priority_ptr <= 3'd0;
            endcase
        end
    end

endmodule