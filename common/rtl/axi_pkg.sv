// Kea AXI4 types. 32-bit addresses, 64-bit data, 4-bit IDs.
// Request and response bundles in the style of many open-source AXI libraries:
// a master drives axi_req_t and receives axi_resp_t.
package axi_pkg;
  localparam int AW  = 32;
  localparam int DW  = 64;
  localparam int IDW = 4;
 
  typedef logic [AW-1:0]  addr_t;
  typedef logic [DW-1:0]  data_t;
  typedef logic [DW/8-1:0] strb_t;
  typedef logic [IDW-1:0] id_t;
 
  typedef enum logic [1:0] {BURST_FIXED = 2'b00, BURST_INCR = 2'b01, BURST_WRAP = 2'b10} burst_e;
  typedef enum logic [1:0] {RESP_OKAY = 2'b00, RESP_EXOKAY = 2'b01, RESP_SLVERR = 2'b10, RESP_DECERR = 2'b11} resp_e;
 
  typedef struct packed {
    id_t        id;
    addr_t      addr;
    logic [7:0] len;      // beats - 1
    logic [2:0] size;     // log2(bytes per beat)
    burst_e     burst;
  } ax_t;                 // AW and AR
 
  typedef struct packed {
    data_t data;
    strb_t strb;
    logic  last;
  } w_t;
 
  typedef struct packed {
    id_t   id;
    resp_e resp;
  } b_t;
 
  typedef struct packed {
    id_t   id;
    data_t data;
    resp_e resp;
    logic  last;
  } r_t;
 
  typedef struct packed {
    ax_t  aw; logic aw_valid;
    w_t   w;  logic w_valid;
    logic b_ready;
    ax_t  ar; logic ar_valid;
    logic r_ready;
  } axi_req_t;
 
  typedef struct packed {
    logic aw_ready;
    logic w_ready;
    b_t   b;  logic b_valid;
    logic ar_ready;
    r_t   r;  logic r_valid;
  } axi_resp_t;
 
  // AXI4-Lite (Phase 5 peripherals): one beat per transaction, full byte address, 64-bit data
  typedef struct packed {
    addr_t aw_addr; logic aw_valid;
    data_t w_data;  strb_t w_strb; logic w_valid;
    logic  b_ready;
    addr_t ar_addr; logic ar_valid;
    logic  r_ready;
  } axil_req_t;
 
  typedef struct packed {
    logic  aw_ready;
    logic  w_ready;
    resp_e b_resp; logic b_valid;
    logic  ar_ready;
    data_t r_data; resp_e r_resp; logic r_valid;
  } axil_resp_t;
endpackage
