class ahb_agnt extends uvm_agent;
    `uvm_component_utils(ahb_agnt)
    ahb_drv drv;
    ahb_mntr mntr;
    agnt_config agnt_con;
    ahb_sequencer sequencer;
    
    function new( string name = "ahb_agnt", uvm_component parent = null);
        super.new(name, parent);
        `uvm_info(get_full_name(),"Agnt constructor is called... ",UVM_DEBUG)
    endfunction
    
    virtual function void build_phase( uvm_phase phase);
        super.build_phase(phase);
        `uvm_info(get_full_name(),"Agnt build phase is called... ",UVM_DEBUG)
        
        if(! uvm_config_db #(agnt_config)::get(this, "", "agnt_config", agnt_con) )begin
            `uvm_fatal ("Agent build_phase", "Agent config hasn't get yet");
        end
        
        if(agnt_con.is_active == UVM_ACTIVE) begin
            drv = ahb_drv::type_id::create("Drv", this);
            sequencer = ahb_sequencer::type_id::create("sequencer", this);
        end
        mntr = ahb_mntr::type_id::create("mntr", this);
    endfunction
    
    virtual function void connect_phase( uvm_phase phase);
        super.connect_phase(phase);
        `uvm_info(get_full_name(),"Agnt connect phase is called... ",UVM_DEBUG)
        if(agnt_con.is_active == UVM_ACTIVE) begin
	        drv.seq_item_port.connect(sequencer.seq_item_export);
        end
    endfunction
    
    task run_phase( uvm_phase phase);
        super.run_phase(phase);
        `uvm_info(get_full_name(),"Agnt run phase is called... ",UVM_DEBUG)
    endtask
    
endclass
