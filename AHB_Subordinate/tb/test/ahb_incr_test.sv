class ahb_incr_test extends ahb_test;
    `uvm_component_utils(ahb_incr_test)

    function new(string name = "incr_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    
    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        phase.raise_objection(this);
            reset();
            repeat(5) begin
                unspecified_incr_transfer(.rnd_addr(1), .rnd_incr_len(0), .wr(1), .incr_len($urandom_range(1,11))); 
                unspecified_incr_transfer(.rnd_addr(0), .rnd_incr_len(0), .wr(0), .incr_len($urandom_range(1,11)), .addr(fb_addr.pop_front()));
            end
            repeat(5) begin
                repeat(5) unspecified_incr_transfer(.rnd_addr(1), .rnd_incr_len(0), .wr(1), .incr_len($urandom_range(1,11))); 
                repeat(5) unspecified_incr_transfer(.rnd_addr(0), .rnd_incr_len(0), .wr(0), .incr_len($urandom_range(1,11)), .addr(fb_addr.pop_front()));
            end
            #10;
        phase.drop_objection(this);
    endtask
    
endclass
