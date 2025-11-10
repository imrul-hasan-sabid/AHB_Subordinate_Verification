
// HBURST signals

parameter SINGLE = 0, 
          INCR   = 1, 
          WRAP4  = 2,
          INCR4  = 3,
          WRAP8  = 4,
          INCR8  = 5,
          WRAP16 = 6,
          INCR16 = 7;

// HSIZE Signals

parameter BYTE         = 0, 
          HALFWORD     = 1, 
          WORD         = 2,
          WORD_2       = 3,
          WORD_4_line  = 4,
          WORD_8_line  = 5,
          WORD_16_line = 6,
          WORD_32_line = 7;


// HTRANS Signals

parameter IDLE   = 0, 
          BUSY   = 1, 
          NONSEQ = 2,
          SEQ    = 3;


