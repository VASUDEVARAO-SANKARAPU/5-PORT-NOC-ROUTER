// ============================================================================
// Module 1: FIFO Input Buffer
// ============================================================================
module fifo_buffer #(
    parameter DATA_WIDTH = 32,
    parameter DEPTH      = 8,
    parameter ADDR_WIDTH = 3
)(
    input  wire                  clk,
    input  wire                  rst,
    input  wire                  wr_en,
    input  wire [DATA_WIDTH-1:0] din,
    output wire                  full,
    input  wire                  rd_en,
    output wire [DATA_WIDTH-1:0] dout,
    output wire                  empty
);
    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];
    reg [ADDR_WIDTH-1:0] wr_ptr;
    reg [ADDR_WIDTH-1:0] rd_ptr;
    reg [ADDR_WIDTH:0]   count;

    assign full  = (count == DEPTH);
    assign empty = (count == 0);
    assign dout  = mem[rd_ptr];

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            wr_ptr <= 0;
            rd_ptr <= 0;
            count  <= 0;
        end else begin
            case ({wr_en && !full, rd_en && !empty})
                2'b10: begin
                    mem[wr_ptr] <= din;
                    wr_ptr      <= wr_ptr + 1'b1;
                    count       <= count + 1'b1;
                end
                2'b01: begin
                    rd_ptr <= rd_ptr + 1'b1;
                    count  <= count - 1'b1;
                end
                2'b11: begin
                    mem[wr_ptr] <= din;
                    wr_ptr      <= wr_ptr + 1'b1;
                    rd_ptr      <= rd_ptr + 1'b1;
                end
                default: ;
            endcase
        end
    end
endmodule

// ============================================================================
// Module 2: XY Routing Computation Unit
// ============================================================================
module routing_computation #(
    parameter ADDR_WIDTH = 4
)(
    input  wire [ADDR_WIDTH-1:0] current_x,
    input  wire [ADDR_WIDTH-1:0] current_y,
    input  wire [ADDR_WIDTH-1:0] dest_x,
    input  wire [ADDR_WIDTH-1:0] dest_y,
    output reg  [2:0]            dest_port
);
    localparam LOCAL = 3'b000;
    localparam NORTH = 3'b001;
    localparam EAST  = 3'b010;
    localparam SOUTH = 3'b011;
    localparam WEST  = 3'b100;

    always @(*) begin
        if (dest_x > current_x)       dest_port = EAST;
        else if (dest_x < current_x)  dest_port = WEST;
        else if (dest_y > current_y)  dest_port = NORTH;
        else if (dest_y < current_y)  dest_port = SOUTH;
        else                          dest_port = LOCAL;
    end
endmodule

// ============================================================================
// Module 3: Round-Robin Arbiter
// ============================================================================
module round_robin_arbiter (
    input  wire       clk,
    input  wire       rst,
    input  wire [4:0] request,
    output reg  [4:0] grant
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

// ============================================================================
// Module 4: 5x5 Crossbar Switch
// ============================================================================
module crossbar_switch #(
    parameter DATA_WIDTH = 32
)(
    input  wire [DATA_WIDTH-1:0] in_local,
    input  wire [DATA_WIDTH-1:0] in_north,
    input  wire [DATA_WIDTH-1:0] in_east,
    input  wire [DATA_WIDTH-1:0] in_south,
    input  wire [DATA_WIDTH-1:0] in_west,

    input  wire [2:0] sel_out_local,
    input  wire [2:0] sel_out_north,
    input  wire [2:0] sel_out_east,
    input  wire [2:0] sel_out_south,
    input  wire [2:0] sel_out_west,

    output reg  [DATA_WIDTH-1:0] out_local,
    output reg  [DATA_WIDTH-1:0] out_north,
    output reg  [DATA_WIDTH-1:0] out_east,
    output reg  [DATA_WIDTH-1:0] out_south,
    output reg  [DATA_WIDTH-1:0] out_west
);
    always @(*) begin
        case (sel_out_local)
            3'b000: out_local = in_local;
            3'b001: out_local = in_north;
            3'b010: out_local = in_east;
            3'b011: out_local = in_south;
            3'b100: out_local = in_west;
            default: out_local = {DATA_WIDTH{1'b0}};
        endcase

        case (sel_out_north)
            3'b000: out_north = in_local;
            3'b001: out_north = in_north;
            3'b010: out_north = in_east;
            3'b011: out_north = in_south;
            3'b100: out_north = in_west;
            default: out_north = {DATA_WIDTH{1'b0}};
        endcase

        case (sel_out_east)
            3'b000: out_east = in_local;
            3'b001: out_east = in_north;
            3'b010: out_east = in_east;
            3'b011: out_east = in_south;
            3'b100: out_east = in_west;
            default: out_east = {DATA_WIDTH{1'b0}};
        endcase

        case (sel_out_south)
            3'b000: out_south = in_local;
            3'b001: out_south = in_north;
            3'b010: out_south = in_east;
            3'b011: out_south = in_south;
            3'b100: out_south = in_west;
            default: out_south = {DATA_WIDTH{1'b0}};
        endcase

        case (sel_out_west)
            3'b000: out_west = in_local;
            3'b001: out_west = in_north;
            3'b010: out_west = in_east;
            3'b011: out_west = in_south;
            3'b100: out_west = in_west;
            default: out_west = {DATA_WIDTH{1'b0}};
        endcase
    end
endmodule

// ============================================================================
// Module 5: Top-Level 5-Port NoC Router
// ============================================================================
module noc_router #(
    parameter DATA_WIDTH = 32,
    parameter DEPTH      = 8,
    parameter COORD_BITS = 4
)(
    input  wire                  clk,
    input  wire                  rst,

    // Router Position Coordinates
    input  wire [COORD_BITS-1:0] current_x,
    input  wire [COORD_BITS-1:0] current_y,

    // Input Ports Interfaces
    input  wire                  wr_local,
    input  wire [DATA_WIDTH-1:0] din_local,
    output wire                  full_local,

    input  wire                  wr_north,
    input  wire [DATA_WIDTH-1:0] din_north,
    output wire                  full_north,

    input  wire                  wr_east,
    input  wire [DATA_WIDTH-1:0] din_east,
    output wire                  full_east,

    input  wire                  wr_south,
    input  wire [DATA_WIDTH-1:0] din_south,
    output wire                  full_south,

    input  wire                  wr_west,
    input  wire [DATA_WIDTH-1:0] din_west,
    output wire                  full_west,

    // Output Ports Interfaces
    output wire [DATA_WIDTH-1:0] dout_local,
    output wire [DATA_WIDTH-1:0] dout_north,
    output wire [DATA_WIDTH-1:0] dout_east,
    output wire [DATA_WIDTH-1:0] dout_south,
    output wire [DATA_WIDTH-1:0] dout_west
);

    // Internal FIFO Interconnects
    wire [DATA_WIDTH-1:0] fifo_out_0, fifo_out_1, fifo_out_2, fifo_out_3, fifo_out_4;
    wire                  fifo_empty_0, fifo_empty_1, fifo_empty_2, fifo_empty_3, fifo_empty_4;
    reg                   fifo_rd_en_0, fifo_rd_en_1, fifo_rd_en_2, fifo_rd_en_3, fifo_rd_en_4;

    // Routing Outputs
    wire [2:0] req_port_0, req_port_1, req_port_2, req_port_3, req_port_4;

    // Arbiter Requests & Grants
    reg [4:0] req_local, req_north, req_east, req_south, req_west;
    wire [4:0] grant_local, grant_north, grant_east, grant_south, grant_west;

    // Crossbar Select Signals
    reg [2:0] sel_local, sel_north, sel_east, sel_south, sel_west;

    // 1. Instantiate 5 Input FIFOs
    fifo_buffer #(.DATA_WIDTH(DATA_WIDTH), .DEPTH(DEPTH)) fifo_loc (
        .clk(clk), .rst(rst), .wr_en(wr_local), .din(din_local), .full(full_local),
        .rd_en(fifo_rd_en_0), .dout(fifo_out_0), .empty(fifo_empty_0)
    );
    fifo_buffer #(.DATA_WIDTH(DATA_WIDTH), .DEPTH(DEPTH)) fifo_nor (
        .clk(clk), .rst(rst), .wr_en(wr_north), .din(din_north), .full(full_north),
        .rd_en(fifo_rd_en_1), .dout(fifo_out_1), .empty(fifo_empty_1)
    );
    fifo_buffer #(.DATA_WIDTH(DATA_WIDTH), .DEPTH(DEPTH)) fifo_eas (
        .clk(clk), .rst(rst), .wr_en(wr_east),  .din(din_east),  .full(full_east),
        .rd_en(fifo_rd_en_2), .dout(fifo_out_2), .empty(fifo_empty_2)
    );
    fifo_buffer #(.DATA_WIDTH(DATA_WIDTH), .DEPTH(DEPTH)) fifo_sou (
        .clk(clk), .rst(rst), .wr_en(wr_south), .din(din_south), .full(full_south),
        .rd_en(fifo_rd_en_3), .dout(fifo_out_3), .empty(fifo_empty_3)
    );
    fifo_buffer #(.DATA_WIDTH(DATA_WIDTH), .DEPTH(DEPTH)) fifo_wes (
        .clk(clk), .rst(rst), .wr_en(wr_west),  .din(din_west),  .full(full_west),
        .rd_en(fifo_rd_en_4), .dout(fifo_out_4), .empty(fifo_empty_4)
    );

    // 2. Instantiate 5 XY Routing Computation Units
    routing_computation #(.ADDR_WIDTH(COORD_BITS)) rc0 (
        .current_x(current_x), .current_y(current_y),
        .dest_x(fifo_out_0[31:28]), .dest_y(fifo_out_0[27:24]), .dest_port(req_port_0)
    );
    routing_computation #(.ADDR_WIDTH(COORD_BITS)) rc1 (
        .current_x(current_x), .current_y(current_y),
        .dest_x(fifo_out_1[31:28]), .dest_y(fifo_out_1[27:24]), .dest_port(req_port_1)
    );
    routing_computation #(.ADDR_WIDTH(COORD_BITS)) rc2 (
        .current_x(current_x), .current_y(current_y),
        .dest_x(fifo_out_2[31:28]), .dest_y(fifo_out_2[27:24]), .dest_port(req_port_2)
    );
    routing_computation #(.ADDR_WIDTH(COORD_BITS)) rc3 (
        .current_x(current_x), .current_y(current_y),
        .dest_x(fifo_out_3[31:28]), .dest_y(fifo_out_3[27:24]), .dest_port(req_port_3)
    );
    routing_computation #(.ADDR_WIDTH(COORD_BITS)) rc4 (
        .current_x(current_x), .current_y(current_y),
        .dest_x(fifo_out_4[31:28]), .dest_y(fifo_out_4[27:24]), .dest_port(req_port_4)
    );

    // 3. Address Decoding and Request Matrix Setup
    always @(*) begin
        req_local = 5'b00000; req_north = 5'b00000;
        req_east  = 5'b00000; req_south = 5'b00000; req_west = 5'b00000;

        if (!fifo_empty_0) begin
            case (req_port_0)
                3'b000: req_local[0] = 1'b1;
                3'b001: req_north[0] = 1'b1;
                3'b010: req_east[0]  = 1'b1;
                3'b011: req_south[0] = 1'b1;
                3'b100: req_west[0]  = 1'b1;
            endcase
        end
        if (!fifo_empty_1) begin
            case (req_port_1)
                3'b000: req_local[1] = 1'b1;
                3'b001: req_north[1] = 1'b1;
                3'b010: req_east[1]  = 1'b1;
                3'b011: req_south[1] = 1'b1;
                3'b100: req_west[1]  = 1'b1;
            endcase
        end
        if (!fifo_empty_2) begin
            case (req_port_2)
                3'b000: req_local[2] = 1'b1;
                3'b001: req_north[2] = 1'b1;
                3'b010: req_east[2]  = 1'b1;
                3'b011: req_south[2] = 1'b1;
                3'b100: req_west[2]  = 1'b1;
            endcase
        end
        if (!fifo_empty_3) begin
            case (req_port_3)
                3'b000: req_local[3] = 1'b1;
                3'b001: req_north[3] = 1'b1;
                3'b010: req_east[3]  = 1'b1;
                3'b011: req_south[3] = 1'b1;
                3'b100: req_west[3]  = 1'b1;
            endcase
        end
        if (!fifo_empty_4) begin
            case (req_port_4)
                3'b000: req_local[4] = 1'b1;
                3'b001: req_north[4] = 1'b1;
                3'b010: req_east[4]  = 1'b1;
                3'b011: req_south[4] = 1'b1;
                3'b100: req_west[4]  = 1'b1;
            endcase
        end
    end

    // 4. Instantiate 5 Arbiters
    round_robin_arbiter arb_loc (clk, rst, req_local, grant_local);
    round_robin_arbiter arb_nor (clk, rst, req_north, grant_north);
    round_robin_arbiter arb_eas (clk, rst, req_east,  grant_east);
    round_robin_arbiter arb_sou (clk, rst, req_south, grant_south);
    round_robin_arbiter arb_wes (clk, rst, req_west,  grant_west);

    // 5. Multiplexer Select Control & FIFO Read Enable Logic
    always @(*) begin
        sel_local = 3'b111; sel_north = 3'b111;
        sel_east  = 3'b111; sel_south = 3'b111; sel_west  = 3'b111;
        
        fifo_rd_en_0 = 0; fifo_rd_en_1 = 0; fifo_rd_en_2 = 0;
        fifo_rd_en_3 = 0; fifo_rd_en_4 = 0;

        if      (grant_local[0]) begin sel_local = 3'b000; fifo_rd_en_0 = 1; end
        else if (grant_local[1]) begin sel_local = 3'b001; fifo_rd_en_1 = 1; end
        else if (grant_local[2]) begin sel_local = 3'b010; fifo_rd_en_2 = 1; end
        else if (grant_local[3]) begin sel_local = 3'b011; fifo_rd_en_3 = 1; end
        else if (grant_local[4]) begin sel_local = 3'b100; fifo_rd_en_4 = 1; end

        if      (grant_north[0]) begin sel_north = 3'b000; fifo_rd_en_0 = 1; end
        else if (grant_north[1]) begin sel_north = 3'b001; fifo_rd_en_1 = 1; end
        else if (grant_north[2]) begin sel_north = 3'b010; fifo_rd_en_2 = 1; end
        else if (grant_north[3]) begin sel_north = 3'b011; fifo_rd_en_3 = 1; end
        else if (grant_north[4]) begin sel_north = 3'b100; fifo_rd_en_4 = 1; end

        if      (grant_east[0])  begin sel_east  = 3'b000; fifo_rd_en_0 = 1; end
        else if (grant_east[1])  begin sel_east  = 3'b001; fifo_rd_en_1 = 1; end
        else if (grant_east[2])  begin sel_east  = 3'b010; fifo_rd_en_2 = 1; end
        else if (grant_east[3])  begin sel_east  = 3'b011; fifo_rd_en_3 = 1; end
        else if (grant_east[4])  begin sel_east  = 3'b100; fifo_rd_en_4 = 1; end

        if      (grant_south[0]) begin sel_south = 3'b000; fifo_rd_en_0 = 1; end
        else if (grant_south[1]) begin sel_south = 3'b001; fifo_rd_en_1 = 1; end
        else if (grant_south[2]) begin sel_south = 3'b010; fifo_rd_en_2 = 1; end
        else if (grant_south[3]) begin sel_south = 3'b011; fifo_rd_en_3 = 1; end
        else if (grant_south[4]) begin sel_south = 3'b100; fifo_rd_en_4 = 1; end

        if      (grant_west[0])  begin sel_west  = 3'b000; fifo_rd_en_0 = 1; end
        else if (grant_west[1])  begin sel_west  = 3'b001; fifo_rd_en_1 = 1; end
        else if (grant_west[2])  begin sel_west  = 3'b010; fifo_rd_en_2 = 1; end
        else if (grant_west[3])  begin sel_west  = 3'b011; fifo_rd_en_3 = 1; end
        else if (grant_west[4])  begin sel_west  = 3'b100; fifo_rd_en_4 = 1; end
    end

    // 6. Instantiate Crossbar Switch
    crossbar_switch #(.DATA_WIDTH(DATA_WIDTH)) cb (
        .in_local(fifo_out_0), .in_north(fifo_out_1), .in_east(fifo_out_2),
        .in_south(fifo_out_3), .in_west(fifo_out_4),
        .sel_out_local(sel_local), .sel_out_north(sel_north), .sel_out_east(sel_east),
        .sel_out_south(sel_south), .sel_out_west(sel_west),
        .out_local(dout_local), .out_north(dout_north), .out_east(dout_east),
        .out_south(dout_south), .out_west(dout_west)
    );

endmodule