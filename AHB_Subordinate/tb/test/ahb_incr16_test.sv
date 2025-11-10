
class ahb_incr16_test extends ahb_test;
    `uvm_component_utils(ahb_incr16_test)

    function new( string name = "incr16_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    
    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        phase.raise_objection(this);
            reset();
            repeat(100) begin
                incr_transfer(.rnd_addr(1), .rnd_burst(0), .wr(1), .burst(INCR16)); //, .addr(start_address), .burst(burst_types[$urandom_range(0,2)]), .size(transfer_size));
                incr_transfer(.rnd_addr(0), .rnd_burst(0), .wr(0), .burst(INCR16), .addr(fb_addr.pop_front())); //, .burst(burst_types[$urandom_range(0,2)]), .size(transfer_size));
            end
            repeat(50) begin
                incr_transfer(.rnd_addr(1), .rnd_burst(0), .wr(1), .burst(INCR16)); //, .addr(start_address), .burst(burst_types[$urandom_range(0,2)]), .size(transfer_size));
                incr_transfer(.rnd_addr(0), .rnd_burst(0), .wr(0), .burst(INCR16), .addr(fb_addr.pop_front())); //, .burst(burst_types[$urandom_range(0,2)]), .size(transfer_size));
            end            
            #10;
        phase.drop_objection(this);
    endtask

endclass
