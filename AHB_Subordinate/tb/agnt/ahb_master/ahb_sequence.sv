class ahb_sequence extends uvm_sequence#(sequence_item);
    `uvm_object_utils(ahb_sequence)
    
    sequence_item seq_itm;
    int rnd;
    int hsel;
    int hwrite; 
    int hwdata; 
    int haddr; 
    int htrans;  
    int hburst; 
    int hsize;
    int wrap_boundary;
    int address_n;
    int address;
    bit [1:0]transfer_size;
    bit [31:0]start_address;
    bit [2:0]burst_types[3];
    bit rnd_addr;
    bit rnd_size;
    bit rnd_burst;
    bit rnd_incr_len;
    int incr_len;
    bit busy_trans;
    bit burst_terminate;
    bit burst_termination_idle;
    int busy_cycle;
    int terminate_len;
    int busy_len;
    bit busy_done;

    function new(string name="ahb_sequence");
        super.new(name);
        `uvm_info(get_full_name(),"AHB Sequence is created...",UVM_DEBUG)
    endfunction
    
    virtual task body();
        `uvm_do(seq_itm)
    endtask
    
endclass


// Reset Sequence
class reset_sequence extends ahb_sequence;
    `uvm_object_utils(reset_sequence)
    
    function new(string name="reset_sequence");
        super.new(name);
    endfunction
    
    virtual task body();
        `uvm_do_with(seq_itm,{seq_itm.hresetn==0;})
    endtask
    
endclass

// Single Transfer Sequence
class single_trans_sequence extends ahb_sequence;
    `uvm_object_utils(single_trans_sequence)
    
    function new(string name="single_trans_sequence");
        super.new(name);
    endfunction
    
    virtual task body();
        transfer_size = $urandom_range(0,2);
        start_address = ($urandom_range(0,1023)/(2**transfer_size)) * (2**transfer_size);  
        if(rnd_addr) haddr = start_address;
        else haddr = (haddr/(2**transfer_size)) * (2**transfer_size);
        if(rnd_size) hsize = transfer_size;

        `uvm_do_with(seq_itm,{seq_itm.hresetn==1; 
                                     seq_itm.hsel_i == (htrans == NONSEQ ? 1 : 0);  
                                     seq_itm.hwrite_i==local::hwrite; 
                                     seq_itm.haddr_i==local::haddr; 
                                     seq_itm.htrans_i==local::htrans; 
                                     seq_itm.hburst_i==local::hburst; 
                                     seq_itm.hsize_i==local::hsize;
                                    })

    endtask
    
endclass

// Wrap all Trasnfer size Sequence
class wrap_all_size_sequence extends ahb_sequence;
    `uvm_object_utils(wrap_all_size_sequence)  

    // Variables
    int data1;
    int data2;
    int data3;
    int data4;
    int wrap_cycle;
    int trans_size;

    function new(string name="wrap_all_size_sequence");
        super.new(name);
    endfunction
    
    virtual task body();
    
        transfer_size = $urandom_range(0,2);
        start_address = ($urandom_range(0,1023)/(2**transfer_size)) * (2**transfer_size);
        burst_types = '{WRAP4,WRAP8,WRAP16};   
        if(rnd_addr) haddr = start_address;
        else haddr = (haddr/(2**transfer_size)) * (2**transfer_size);
        if(rnd_size) hsize = transfer_size;
        if(rnd_burst) hburst = burst_types[$urandom_range(0,2)];
    
        wrap_cycle = hburst == WRAP4 ? 4 : (hburst == WRAP8 ? 8 :(hburst == WRAP16 ? 16 : 0));
        trans_size = 2**hsize;

        for(int i = 1; i <= wrap_cycle; i++)begin

            wrap_boundary = (haddr/(wrap_cycle*trans_size)) * (wrap_cycle*trans_size);
            address_n = wrap_boundary + (wrap_cycle*trans_size);

            address = i == 1 ? haddr : ( i <= wrap_cycle ? ((address + trans_size) == address_n ? wrap_boundary : (address + trans_size)) : 0 );
            
            hwdata = hwrite == 1 ? (i == 1 ? 0 : (i == 2 ? data1 :(i == 3 ? data2:(i == 4 ? data3:(i == 5 ? data4:0))))) : 0;
            htrans =i == 1 ? NONSEQ : SEQ ;

            if(busy_trans && busy_len == i && !busy_done) begin
                repeat(busy_cycle) begin
                    `uvm_do_with(seq_itm,{seq_itm.hresetn==1;  
                                                seq_itm.hsel_i==1; 
                                                seq_itm.hwrite_i==local::hwrite; 
                                                seq_itm.haddr_i==local::address; 
                                                seq_itm.htrans_i== BUSY; 
                                                seq_itm.hburst_i==local::hburst; 
                                                seq_itm.hsize_i==local::hsize;
                                                })
                end
                busy_done = 1;
            end

            `uvm_do_with(seq_itm,{seq_itm.hresetn==1;  
                                         seq_itm.hsel_i==1; 
                                         seq_itm.hwrite_i==local::hwrite; 
                                         seq_itm.haddr_i==local::address; 
                                         seq_itm.htrans_i==local::htrans; 
                                         seq_itm.hburst_i==local::hburst; 
                                         seq_itm.hsize_i==local::hsize;
                                        })

        end
        
    endtask
    
endclass


// Increment all Trasnfer size Sequence
class incr_all_size_sequence extends ahb_sequence;
    `uvm_object_utils(incr_all_size_sequence)  

    // Variables
    int data1;
    int data2;
    int data3;
    int data4;
    int incr_cycle;
    int trans_size;

    function new(string name="incr_all_size_sequence");
        super.new(name);
    endfunction
    
    virtual task body();
    
        transfer_size = $urandom_range(0,2);
        start_address = ($urandom_range(0,1023)/(2**transfer_size)) * (2**transfer_size);
        burst_types = '{INCR4, INCR8,INCR16};   
        if(rnd_addr) haddr = start_address;
        else haddr = (haddr/(2**transfer_size)) * (2**transfer_size);
        if(rnd_size) hsize = transfer_size;
        if(rnd_burst) hburst = burst_types[$urandom_range(0,2)];
            
        incr_cycle = hburst == INCR4 ? 4 : (hburst == INCR8 ? 8 :(hburst == INCR16 ? 16 : 0));
        trans_size = 2**hsize;

        for(int i = 1; i <= incr_cycle; i++)begin

            address = i == 1 ? haddr : (address + trans_size) ;
            hwdata = hwrite == 1 ? (i == 1 ? 0 : (i == 2 ? data1 :(i == 3 ? data2:(i == 4 ? data3:(i == 5 ? data4:0))))) : 0;
            htrans =i == 1 ? NONSEQ : SEQ ;

            if(busy_trans && busy_len == i && !busy_done) begin
                repeat(busy_cycle) begin
                    `uvm_do_with(seq_itm,{seq_itm.hresetn==1;  
                                                seq_itm.hsel_i==1; 
                                                seq_itm.hwrite_i==local::hwrite; 
                                                seq_itm.haddr_i==local::address; 
                                                seq_itm.htrans_i== BUSY; 
                                                seq_itm.hburst_i==local::hburst; 
                                                seq_itm.hsize_i==local::hsize;
                                                })
                end
                busy_done = 1;
            end

            `uvm_do_with(seq_itm,{seq_itm.hresetn==1;  
                                         seq_itm.hsel_i==1;
                                         seq_itm.hwrite_i==local::hwrite; 
                                         seq_itm.haddr_i==local::address; 
                                         seq_itm.htrans_i==local::htrans; 
                                         seq_itm.hburst_i==local::hburst; 
                                         seq_itm.hsize_i==local::hsize;
                                        })

        end
        
    endtask
    
endclass


// Increment all Trasnfer size Sequence
class unspecified_incr_all_size_sequence extends ahb_sequence;
    `uvm_object_utils(unspecified_incr_all_size_sequence)  

    // Variables
    int trans_size;
        
    function new(string name="unspecified_incr_all_size_sequence");
        super.new(name);
    endfunction
    
    virtual task body();
        transfer_size = $urandom_range(0,2);
        start_address = ($urandom_range(0,1023)/(2**transfer_size)) * (2**transfer_size);  
        if(rnd_addr) haddr = start_address;
        else haddr = (haddr/(2**transfer_size)) * (2**transfer_size);
        if(rnd_size) hsize = transfer_size;
        if(rnd_incr_len) incr_len = $urandom;
        trans_size = 2**hsize;


        /*for(int i=1; i<=incr_len; i++) begin
            htrans = i == 1 ? NONSEQ : SEQ ;
            if(burst_terminate && (i>=incr_len-1)) begin
                htrans = i == incr_len-1 ? BUSY : IDLE;
                if(!burst_termination_idle && htrans == IDLE) break; 
            end
            address = i == 1 || htrans == BUSY || htrans == IDLE ? haddr : (address + trans_size) ;
            if(address + trans_size >= 32'h400) break;
            hsel = htrans == IDLE ? 0 : 1;


             `uvm_do_with(seq_itm,{ seq_itm.hresetn==1;  
                                    seq_itm.hsel_i==local::hsel;
                                    seq_itm.hwrite_i==local::hwrite; 
                                    seq_itm.haddr_i==local::address; 
                                    seq_itm.htrans_i==local::htrans; 
                                    seq_itm.hburst_i==local::hburst; 
                                    seq_itm.hsize_i==local::hsize;
                                 })           
        end */

        for(int i=1; i<=incr_len; i++) begin
            htrans = i == 1 ? NONSEQ : SEQ ;
            address = i == 1 || htrans == BUSY || htrans == IDLE ? haddr : (address + trans_size) ;

            if(busy_trans && busy_len == i && !busy_done) begin
                repeat(busy_cycle) begin
                    `uvm_do_with(seq_itm,{seq_itm.hresetn==1;  
                                          seq_itm.hsel_i==1; 
                                          seq_itm.hwrite_i==local::hwrite; 
                                          seq_itm.haddr_i==local::address; 
                                          seq_itm.htrans_i== BUSY; 
                                          seq_itm.hburst_i==local::hburst; 
                                          seq_itm.hsize_i==local::hsize;
                                         })
                end
                busy_done = 1;
            end

            if(burst_terminate && i>= terminate_len) begin  
                htrans = (i-terminate_len) < busy_cycle ? BUSY : IDLE;
                if((!burst_termination_idle && htrans == IDLE) || (hsel == 0 && htrans == IDLE)) break; 
            end
            if(address + trans_size >= 32'h400) break;
            hsel = htrans == IDLE ? 0 : 1;

             `uvm_do_with(seq_itm,{ seq_itm.hresetn==1;  
                                    seq_itm.hsel_i==local::hsel;
                                    seq_itm.hwrite_i==local::hwrite; 
                                    seq_itm.haddr_i==local::address; 
                                    seq_itm.htrans_i==local::htrans; 
                                    seq_itm.hburst_i==local::hburst; 
                                    seq_itm.hsize_i==local::hsize;
                                 })           
        end

        /*while(haddr <= 32'h1f40)begin
            htrans = flag == 0 ? NONSEQ : SEQ ;
            `uvm_do_with(seq_itm,{  seq_itm.hresetn==1;  
                                    seq_itm.ggnhsel_i==1;
                                    seq_itm.hwrite_i==local::hwrite; 
                                    seq_itm.haddr_i==local::haddr; 
                                    seq_itm.htrans_i==local::htrans; 
                                    seq_itm.hburst_i==local::hburst; 
                                    seq_itm.hsize_i==local::hsize;
                                 })
            haddr = haddr + trans_size;
            flag = 1;
        end */
        
    endtask
    
endclass


// Randomize Sequence
class ahb_randomize_sequence extends uvm_sequence#(sequence_item);
    `uvm_object_utils(ahb_randomize_sequence)
    ahb_sequencer sequencer;
    bit [31:0] fb_addr[$];
    
    int randomize_iteration;
    bit [2:0] burst_transaction;
    bit wr;
    bit nonseq_idle;
    bit [31:0] addr;
    int addr_index;
    bit r_addr_rnd;

    function new(string name="ahb_randomize_sequence");
        super.new(name);
    endfunction

    virtual task body();
        reset();
        for(int i=0; i <=randomize_iteration; i++)begin
            burst_transaction = $urandom_range(0,7);
            wr = $urandom_range(0,1);
            nonseq_idle = $urandom_range(0,1);
            if(wr == 0 && fb_addr.size() != 0) begin
                addr_index = $urandom_range(0,fb_addr.size()-1);
                addr = fb_addr[addr_index];
            end
            r_addr_rnd = wr || fb_addr.size() == 0;

            if(burst_transaction == WRAP4 || burst_transaction == WRAP8 || burst_transaction == WRAP16) begin
                wrap_transfer(.rnd_addr(r_addr_rnd), .rnd_burst(1), .wr(wr), .addr(addr)); 
            end
            else if(burst_transaction == INCR4 || burst_transaction == INCR8 || burst_transaction == INCR16) begin
                incr_transfer(.rnd_addr(r_addr_rnd), .rnd_burst(1), .wr(wr), .addr(addr)); 
            end
            else if(burst_transaction == INCR)begin
                unspecified_incr_transfer(.rnd_addr(r_addr_rnd), .rnd_incr_len(0), .wr(wr), .incr_len($urandom_range(9,11)), .addr(addr)); 
            end
            else begin
                single_transfer(.rnd_addr(r_addr_rnd), .rnd_size(1), .wr(wr), .trans(nonseq_idle ? NONSEQ:IDLE), .addr(addr)); 
            end
        end

    endtask

    task reset();
        reset_sequence rs_sqnce=reset_sequence::type_id::create("rs_sqnce");
        rs_sqnce.start(sequencer);
    endtask

    // Single Transfer With Any Size
    task single_transfer(bit rnd_addr=1, bit rnd_size=1, bit wr=1, bit [31:0]addr=0, int size=0, bit [1:0]trans=NONSEQ);
        single_trans_sequence sngl_trns_seq = single_trans_sequence::type_id::create("single_trans_sequence");
        sngl_trns_seq.rnd_addr     = rnd_addr;
        sngl_trns_seq.rnd_size     = rnd_size;
        sngl_trns_seq.hwrite  = wr; 
        sngl_trns_seq.haddr   = addr; 
        sngl_trns_seq.htrans  = trans;  
        sngl_trns_seq.hburst  = SINGLE;
        sngl_trns_seq.hsize   = size;
        sngl_trns_seq.start(sequencer);
        if(sngl_trns_seq.htrans != 0 && sngl_trns_seq.hwrite) begin
            fb_addr.push_back(sngl_trns_seq.haddr);
            #10;
        end
    endtask

    // Any Wrap With Any Size of Transfer
    task wrap_transfer(bit rnd_addr=1, bit rnd_burst=1, bit rnd_size=1, bit wr=1, bit [31:0]addr=0, int burst=0, int size=0, bit busy_trans=0, int busy_len=3, int busy_cycle=1);
        wrap_all_size_sequence wrap_size_seq = wrap_all_size_sequence::type_id::create("wrap_size_seq");
        wrap_size_seq.rnd_addr     = rnd_addr;
        wrap_size_seq.rnd_size     = rnd_size;
        wrap_size_seq.rnd_burst    = rnd_burst;
        wrap_size_seq.busy_trans   = busy_trans;
        wrap_size_seq.busy_len = busy_len;
        wrap_size_seq.busy_cycle = busy_cycle;
        wrap_size_seq.hwrite  = wr;
        wrap_size_seq.haddr   = addr;  
        wrap_size_seq.hburst  = burst;
        wrap_size_seq.hsize   = size;
        wrap_size_seq.start(sequencer);
        if(wrap_size_seq.hwrite) fb_addr.push_back(wrap_size_seq.haddr);
        
    endtask

    // Any Increment With Any Size of Transfer
    task incr_transfer(bit rnd_addr=1, bit rnd_burst=1, bit rnd_size=1, bit wr=1, bit [31:0]addr=0, int burst=0, int size=0, bit busy_trans=0, int busy_len=3, int busy_cycle=1);
        incr_all_size_sequence incr_size_seq = incr_all_size_sequence::type_id::create("incr_size_seq");
        incr_size_seq.rnd_addr     = rnd_addr;
        incr_size_seq.rnd_size     = rnd_size;
        incr_size_seq.rnd_burst    = rnd_burst;  
        incr_size_seq.busy_trans   = busy_trans;   
        incr_size_seq.busy_len = busy_len;
        incr_size_seq.busy_cycle = busy_cycle;
        incr_size_seq.hwrite  = wr;
        incr_size_seq.haddr   = addr;  
        incr_size_seq.hburst  = burst;
        incr_size_seq.hsize   = size;
        incr_size_seq.start(sequencer);
        if(incr_size_seq.hwrite) fb_addr.push_back(incr_size_seq.haddr);      
    endtask
    
    // Unspecified Increment With Any Size of Transfer
    task unspecified_incr_transfer(bit rnd_addr=1, bit rnd_size=1, bit rnd_incr_len=1,bit wr=1, bit [31:0]addr=0, int size=0, int incr_len=1, bit burst_terminate=0, int terminate_len=3, bit burst_termination_idle=0, bit busy_trans=0, int busy_len=3, int busy_cycle=1);  
        unspecified_incr_all_size_sequence usf_incr_seq = unspecified_incr_all_size_sequence::type_id::create("usf_incr_seq");
        usf_incr_seq.rnd_addr     = rnd_addr;
        usf_incr_seq.rnd_size     = rnd_size;
        usf_incr_seq.rnd_incr_len = rnd_incr_len; 
        usf_incr_seq.burst_terminate = burst_terminate;
        usf_incr_seq.burst_termination_idle = burst_termination_idle;
        usf_incr_seq.busy_trans   = busy_trans;   
        usf_incr_seq.busy_len = busy_len;
        usf_incr_seq.busy_cycle = busy_cycle;
        usf_incr_seq.terminate_len = terminate_len;
        usf_incr_seq.incr_len = incr_len;       
        usf_incr_seq.hwrite  = wr;
        usf_incr_seq.haddr   = addr;  
        usf_incr_seq.hburst  = INCR;
        usf_incr_seq.hsize   = size;
        usf_incr_seq.start(sequencer);
        if(usf_incr_seq.hwrite) fb_addr.push_back(usf_incr_seq.haddr); 
    endtask

endclass

