
class ahb_single_write_undefined_incr_read_test extends ahb_test;
    `uvm_component_utils(ahb_single_write_undefined_incr_read_test)

    function new( string name = "ahb_single_write_undefined_incr_read_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    
    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        phase.raise_objection(this);
            reset();
            // Sequential Write and Read            
            repeat(100) begin
                single_transfer(.rnd_addr(1), .rnd_size(1), .wr(1), .trans(NONSEQ));  //, .burst(INCR4)); //, .addr(start_address), .burst(burst_types[$urandom_range(0,2)]), .size(transfer_size));
                unspecified_incr_transfer(.rnd_addr(0), .rnd_incr_len(0), .wr(0), .incr_len($urandom_range(1,11)), .addr(fb_addr.pop_front())); //, .burst(burst_types[$urandom_range(0,2)]), .size(transfer_size));
            end
            // Sequential Write and Sequential Read            
            repeat(100) begin
                repeat(10) single_transfer(.rnd_addr(1), .rnd_size(1), .wr(1), .trans(NONSEQ)); //, .addr(start_address), .burst(burst_types[$urandom_range(0,2)]), .size(transfer_size));
                repeat(10) unspecified_incr_transfer(.rnd_addr(0), .rnd_incr_len(0), .wr(0), .incr_len($urandom_range(1,11)), .addr(fb_addr.pop_front())); //, .burst(burst_types[$urandom_range(0,2)]), .size(transfer_size));
            end            
            #10;
        phase.drop_objection(this);
    endtask

endclass
