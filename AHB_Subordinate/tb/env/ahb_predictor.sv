`uvm_analysis_imp_decl(_mntr2prdtr_imp)

class ahb_predictor extends uvm_component;
    `uvm_component_utils(ahb_predictor)

    sequence_item new_seq_itm;
    //sequence_item new_seq_itm;
    uvm_analysis_imp_mntr2prdtr_imp #(sequence_item, ahb_predictor) mntr2prdtr_imp;
    uvm_analysis_port #(sequence_item) prdt2scb_port;

    bit [7:0]memory[int];

    function new( string name = "ahb_predictor", uvm_component parent = null);
        super.new(name, parent);
        `uvm_info(get_full_name(),"Predictor constructor is called... ",UVM_DEBUG)
    endfunction

    virtual function void build_phase( uvm_phase phase);
        super.build_phase(phase);
        `uvm_info(get_full_name(),"Predictor build phase is called... ",UVM_DEBUG)
        mntr2prdtr_imp = new("mntr2prdtr_imp", this);
        prdt2scb_port = new("prdt2scb_port", this);
    endfunction
    
    virtual function void connect_phase( uvm_phase phase);
        super.connect_phase(phase);
        `uvm_info(get_full_name(),"Predictor connect phase is called... ",UVM_DEBUG)
    endfunction

    task run_phase( uvm_phase phase);
        super.run_phase(phase);
        `uvm_info(get_full_name(),"Predictor run phase is called... ",UVM_DEBUG)
    endtask  

    function void write_mntr2prdtr_imp(sequence_item seq_itm);
        `uvm_info(get_full_name(),"Packet Received From Monitor to Predictor",UVM_MEDIUM)
        if(seq_itm.hresetn == 0) begin
            foreach(memory[i]) memory[i] = 'b0;
        end
        else begin
            if(seq_itm.hwrite_i == 1) begin
                if(seq_itm.hsize_i == WORD) begin
                    memory[seq_itm.haddr_i + 3] = seq_itm.hwdata_i[31:24];
                    memory[seq_itm.haddr_i + 2] = seq_itm.hwdata_i[23:16];
                    memory[seq_itm.haddr_i + 1] = seq_itm.hwdata_i[15:8];
                    memory[seq_itm.haddr_i + 0] = seq_itm.hwdata_i[7:0];
                end 
                else if(seq_itm.hsize_i == HALFWORD) begin
                    memory[seq_itm.haddr_i + 1] = seq_itm.hwdata_i[15:8];
                    memory[seq_itm.haddr_i + 0] = seq_itm.hwdata_i[7:0];
                end
                else memory[seq_itm.haddr_i] = seq_itm.hwdata_i;
            end
            else begin
                new_seq_itm =sequence_item::type_id::create("new_seq_itm");
                new_seq_itm.haddr_i = seq_itm.haddr_i;
                if(seq_itm.hsize_i == WORD) begin
                    new_seq_itm.hrdata_o = {memory[seq_itm.haddr_i + 3], memory[seq_itm.haddr_i + 2], memory[seq_itm.haddr_i + 1], memory[seq_itm.haddr_i + 0]};
                end 
                else if(seq_itm.hsize_i == HALFWORD) begin
                    new_seq_itm.hrdata_o = {memory[seq_itm.haddr_i + 1], memory[seq_itm.haddr_i + 0]};
                end
                else new_seq_itm.hrdata_o = memory[seq_itm.haddr_i];
                new_seq_itm.name = "P_to_scb";
                prdt2scb_port.write(new_seq_itm);
            end
        end
    endfunction



endclass
