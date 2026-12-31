// Module 2: Routing Computation Unit using Deterministic XY Routing
// Port Encoding: 3'b000 = LOCAL, 3'b001 = NORTH, 3'b010 = EAST, 3'b011 = SOUTH, 3'b100 = WEST

module routing_computation #(
    parameter ADDR_WIDTH = 2  // Supports 2x2 up to 4x4 mesh topologies
)(
    input  wire [ADDR_WIDTH-1:0] current_x,
    input  wire [ADDR_WIDTH-1:0] current_y,
    input  wire [ADDR_WIDTH-1:0] dest_x,
    input  wire [ADDR_WIDTH-1:0] dest_y,
    
    output reg  [2:0]            dest_port
);

    // One-hot / Encoded Directional Constants
    localparam LOCAL = 3'b000;
    localparam NORTH = 3'b001;
    localparam EAST  = 3'b010;
    localparam SOUTH = 3'b011;
    localparam WEST  = 3'b100;

    always @(*) begin
        // XY Routing Algorithm Strategy
        if (dest_x > current_x) begin
            dest_port = EAST;   // Move right along X-axis
        end else if (dest_x < current_x) begin
            dest_port = WEST;   // Move left along X-axis
        end else begin
            // X matches, evaluate Y-axis movement
            if (dest_y > current_y) begin
                dest_port = NORTH;  // Move up along Y-axis
            end else if (dest_y < current_y) begin
                dest_port = SOUTH;  // Move down along Y-axis
            end else begin
                dest_port = LOCAL;  // Reached target node, route to core
            end
        end
    end

endmodule