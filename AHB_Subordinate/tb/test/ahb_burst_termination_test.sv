class ahb_burst_termination_test extends ahb_test;
    `uvm_component_utils(ahb_burst_termination_test)

    function new(string name = "ahb_burst_termination_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    
    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        phase.raise_objection(this);
            reset();
            repeat(2) begin
                unspecified_incr_transfer(.rnd_addr(1), .rnd_incr_len(0), .wr(1), .incr_len(11), .burst_terminate(1), .busy_cycle(2)); 
                unspecified_incr_transfer(.rnd_addr(0), .rnd_incr_len(0), .wr(0), .incr_len(11), .addr(fb_addr.pop_front()), .burst_terminate(1), .busy_cycle(2));
            end
            repeat(2) begin
                unspecified_incr_transfer(.rnd_addr(1), .rnd_incr_len(0), .wr(1), .incr_len(11), .burst_terminate(1), .burst_termination_idle(1), .busy_cycle(2)); 
                unspecified_incr_transfer(.rnd_addr(0), .rnd_incr_len(0), .wr(0), .incr_len(11), .addr(fb_addr.pop_front()), .burst_terminate(1), .burst_termination_idle(1), .busy_cycle(2));
            end
            repeat(2) begin
                unspecified_incr_transfer(.rnd_addr(1), .rnd_incr_len(0), .wr(1), .incr_len(11), .burst_terminate(1), .burst_termination_idle(1), .busy_cycle(2), .terminate_len(7)); 
                unspecified_incr_transfer(.rnd_addr(0), .rnd_incr_len(0), .wr(0), .incr_len(11), .addr(fb_addr.pop_front()), .burst_terminate(1), .burst_termination_idle(1), .busy_cycle(3), .terminate_len(5));
            end
            #10;
        phase.drop_objection(this);
    endtask
    
endclass

