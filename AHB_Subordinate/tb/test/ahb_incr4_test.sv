
class ahb_incr4_test extends ahb_test;
    `uvm_component_utils(ahb_incr4_test)

    function new( string name = "incr4_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    
    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        phase.raise_objection(this);
            reset();
            // Sequential Write and Read            
            repeat(100) begin
                incr_transfer(.rnd_addr(1), .rnd_burst(0), .wr(1), .burst(INCR4)); //, .addr(start_address), .burst(burst_types[$urandom_range(0,2)]), .size(transfer_size));
                incr_transfer(.rnd_addr(0), .rnd_burst(0), .wr(0), .burst(INCR4), .addr(fb_addr.pop_front())); //, .burst(burst_types[$urandom_range(0,2)]), .size(transfer_size));
            end
            // Sequential Write and Sequential Read            
            repeat(100) begin
                repeat(10) incr_transfer(.rnd_addr(1), .rnd_burst(0), .wr(1), .burst(INCR4)); //, .addr(start_address), .burst(burst_types[$urandom_range(0,2)]), .size(transfer_size));
                repeat(10) incr_transfer(.rnd_addr(0), .rnd_burst(0), .wr(0), .burst(INCR4), .addr(fb_addr.pop_front())); //, .burst(burst_types[$urandom_range(0,2)]), .size(transfer_size));
            end            
            #10;
        phase.drop_objection(this);
    endtask

endclass
