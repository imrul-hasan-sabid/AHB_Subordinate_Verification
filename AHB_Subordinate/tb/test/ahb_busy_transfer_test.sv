
class ahb_busy_transfer_test extends ahb_test;
    `uvm_component_utils(ahb_busy_transfer_test)

    function new( string name = "ahb_busy_transfer_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    
    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        phase.raise_objection(this);
            reset();
            repeat(2) begin
                wrap_transfer(.rnd_addr(1), .rnd_burst(1), .wr(1), .busy_trans(1));  //, .burst(INCR4)); //, .addr(start_address), .burst(burst_types[$urandom_range(0,2)]), .size(transfer_size));
                incr_transfer(.rnd_addr(0), .rnd_burst(1), .wr(0), .addr(fb_addr.pop_front()), .busy_trans(1)); //, .burst(burst_types[$urandom_range(0,2)]), .size(transfer_size));
            end   
            repeat(2) begin
                wrap_transfer(.rnd_addr(1), .rnd_burst(1), .wr(1), .busy_trans(1), .busy_cycle(2));  //, .burst(INCR4)); //, .addr(start_address), .burst(burst_types[$urandom_range(0,2)]), .size(transfer_size));
                incr_transfer(.rnd_addr(0), .rnd_burst(1), .wr(0), .addr(fb_addr.pop_front()), .busy_trans(1), .busy_cycle(5)); //, .burst(burst_types[$urandom_range(0,2)]), .size(transfer_size));
            end 
            repeat(2) begin
                unspecified_incr_transfer(.rnd_addr(1), .rnd_incr_len(0), .wr(1), .incr_len(15), .busy_trans(1), .busy_len(5)); 
                unspecified_incr_transfer(.rnd_addr(0), .rnd_incr_len(0), .wr(0), .incr_len(11), .addr(fb_addr.pop_front()), .busy_trans(1), .busy_len(7));
            end                           
            repeat(2) begin
                unspecified_incr_transfer(.rnd_addr(1), .rnd_incr_len(0), .wr(1), .incr_len(15), .busy_trans(1), .busy_len(5), .busy_cycle(5)); 
                unspecified_incr_transfer(.rnd_addr(0), .rnd_incr_len(0), .wr(0), .incr_len(11), .addr(fb_addr.pop_front()), .busy_trans(1), .busy_len(7), .busy_cycle(3));
            end              
            #10;
        phase.drop_objection(this);
    endtask

endclass
