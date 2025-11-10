class ahb_randomize_test extends ahb_test;
    `uvm_component_utils(ahb_randomize_test)

    function new( string name = "randomize_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        phase.raise_objection(this);
             randdomize_all_transfer(100);
             #10;
        phase.drop_objection(this);
    endtask

    // Unspecified Increment With Any Size of Transfer
    task randdomize_all_transfer(int randomize_iteration);
        ahb_randomize_sequence rand_seq = ahb_randomize_sequence::type_id::create("rand_seq");
        rand_seq.randomize_iteration = randomize_iteration;
        rand_seq.sequencer = env.agnt.sequencer;
        rand_seq.start(null);
    endtask

endclass
