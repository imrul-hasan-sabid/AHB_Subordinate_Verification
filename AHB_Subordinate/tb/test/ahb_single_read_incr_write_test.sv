
class ahb_single_read_incr_write_test extends ahb_test;
    `uvm_component_utils(ahb_single_read_incr_write_test)

    function new( string name = "ahb_single_read_incr_write_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    
    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        phase.raise_objection(this);
            reset();
            // Sequential Write and Read            
            repeat(100) begin
                incr_transfer(.rnd_addr(1), .rnd_burst(1), .wr(1));  //, .burst(INCR4)); //, .addr(start_address), .burst(burst_types[$urandom_range(0,2)]), .size(transfer_size));
                single_transfer(.rnd_addr(0), .rnd_size(1), .wr(0), .trans(NONSEQ), .addr(fb_addr.pop_front())); //, .burst(burst_types[$urandom_range(0,2)]), .size(transfer_size));
            end
            // Sequential Write and Sequential Read            
            repeat(100) begin
                repeat(10) incr_transfer(.rnd_addr(1), .rnd_burst(1), .wr(1)); //, .addr(start_address), .burst(burst_types[$urandom_range(0,2)]), .size(transfer_size));
                repeat(10) single_transfer(.rnd_addr(0), .rnd_size(1), .wr(0), .trans(NONSEQ), .addr(fb_addr.pop_front())); //, .burst(burst_types[$urandom_range(0,2)]), .size(transfer_size));
            end            
            #10;
        phase.drop_objection(this);
    endtask

endclass
