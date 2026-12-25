// Tree pseudo-LRU for a 4-way cache set: 3 bits per set. b[0] picks the half, b[1] or b[2] the way inside it.
// Each bit points at the side to evict next. Practises: package functions.
`default_nettype none
package plru4_pkg;

  // TODO 1: plru_victim: follow the bits. b[0] = 0 means ways 0/1 (then b[1] picks), 1 means ways 2/3 (then
  //   b[2] picks).
  function automatic logic [1:0] plru_victim(logic [2:0] b);
  endfunction

  // TODO 2: plru_touch: way was just used, so make the bits on its path point away from it. The other bits
  //   keep their value.
  function automatic logic [2:0] plru_touch(logic [2:0] b, logic [1:0] way);
  endfunction
endpackage
`default_nettype wire
