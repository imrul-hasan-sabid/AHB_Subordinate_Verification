
class ahb_single_transfer extends ahb_test;
    `uvm_component_utils(ahb_single_transfer)

    function new( string name = "single_transferfer", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    
    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        phase.raise_objection(this);
            reset();
            /*//single_transfer(1, 1, 1, NONSEQ, 32'h24, HALFWORD); //  rnd, wr, hsel, trans, addr, size
            single_transfer(1, 1, 1, NONSEQ, 32'h24, WORD);
            //single_transfer(1, 1, 0, IDLE, 32'h28, WORD);
            single_transfer(1, 0, 1, NONSEQ, 32'h24, WORD); //  rnd, wr, hsel, trans, addr, size
            single_transfer(1, 0, 1, NONSEQ, 32'h28, HALFWORD);
            single_transfer(1, 0, 0, IDLE, 32'h28, WORD);*/
            single_transfer(.rnd_addr(1), .rnd_size(1), .wr(1), .trans(NONSEQ));
            single_transfer(.rnd_addr(0), .rnd_size(1), .wr(0), .trans(NONSEQ), .addr(fb_addr.pop_front()));
            #10;
        phase.drop_objection(this);
    endtask

endclass
