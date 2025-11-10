class ahb_test extends uvm_test;
    `uvm_component_utils(ahb_test)

    ahb_env env;
    env_config env_con;
    bit [31:0] fb_addr[$];
    
    function new( string name = "ahb_test", uvm_component parent = null);
        super.new(name, parent);
        `uvm_info(get_full_name(),"Test constructor is called... ",UVM_DEBUG)
    endfunction


    virtual function void build_phase( uvm_phase phase);
        super.build_phase(phase);
        `uvm_info(get_full_name(),"Test build phase is called... ",UVM_DEBUG)
        env = ahb_env::type_id::create("env", this);
        env_con = env_config::type_id::create("env_con");
        env_con.has_scoreboard = 1;
        uvm_config_db #(env_config)::set(this, "env", "env_config", env_con);
    endfunction


    virtual function void connect_phase( uvm_phase phase);
        super.connect_phase(phase);
        `uvm_info(get_full_name(),"Test connect phase is called... ",UVM_DEBUG)
    endfunction


    task run_phase( uvm_phase phase);
        super.run_phase(phase);
        `uvm_info(get_full_name(),"Test run phase is called... ",UVM_DEBUG)
    endtask

    task reset();
        reset_sequence rs_sqnce=reset_sequence::type_id::create("rs_sqnce");
        rs_sqnce.start(env.agnt.sequencer);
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
        sngl_trns_seq.start(env.agnt.sequencer);
        if(sngl_trns_seq.htrans != 0) begin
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
        wrap_size_seq.start(env.agnt.sequencer);
        fb_addr.push_back(wrap_size_seq.haddr);
        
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
        incr_size_seq.start(env.agnt.sequencer);
        fb_addr.push_back(incr_size_seq.haddr);      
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
        usf_incr_seq.start(env.agnt.sequencer);
        fb_addr.push_back(usf_incr_seq.haddr); 
    endtask

endclass
