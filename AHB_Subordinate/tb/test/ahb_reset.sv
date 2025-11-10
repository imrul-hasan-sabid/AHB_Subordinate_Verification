
class ahb_reset extends ahb_test;
    `uvm_component_utils(ahb_reset)

    function new( string name = "reset", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    
    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        phase.raise_objection(this);
            reset();
        phase.drop_objection(this);
    endtask

    task reset();
        reset_sequence rs_sqnce=reset_sequence::type_id::create("rs_sqnce");
        rs_sqnce.start(env.agnt.sequencer);
    endtask

endclass
