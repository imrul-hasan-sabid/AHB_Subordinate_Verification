class ahb_env extends uvm_env;
    `uvm_component_utils(ahb_env)

    ahb_agnt agnt;
    ahb_scb scb;
    ahb_predictor predictor;
    env_config env_con;
    agnt_config agnt_con;

    function new( string name = "ahb_env", uvm_component parent = null);
        super.new(name, parent);
        `uvm_info(get_full_name(),"Env constructor is called... ",UVM_DEBUG)
    endfunction

    virtual function void build_phase( uvm_phase phase);
        super.build_phase(phase);
        `uvm_info(get_full_name(),"Env build phase is called... ",UVM_DEBUG)

        agnt_con = agnt_config::type_id::create("agnt_con");
        agnt_con.has_functional_coverage = 0;
        agnt_con.is_active = UVM_ACTIVE;
        uvm_config_db #(agnt_config)::set(this, "agnt", "agnt_config", agnt_con);
        agnt = ahb_agnt::type_id::create("agnt", this);

        if(! uvm_config_db #(env_config)::get(this, "", "env_config", env_con)) begin
            `uvm_fatal("Env build_phase", "Env config hasn't get yet")
        end

        if(env_con.has_scoreboard) begin
            scb = ahb_scb::type_id::create("scb", this);
            predictor = ahb_predictor::type_id::create("predictor", this);
        end

    endfunction

    virtual function void connect_phase( uvm_phase phase);
        super.connect_phase(phase);
        `uvm_info(get_full_name(),"Env connect phase is called... ",UVM_DEBUG)
        if(env_con.has_scoreboard) begin
            agnt.mntr.mntr2scb_port.connect(scb.mntr2scb_imp);
            agnt.mntr.mntr2scb_port.connect(predictor.mntr2prdtr_imp);
            predictor.prdt2scb_port.connect(scb.prdt2scb_imp);
        end
    endfunction

    task run_phase( uvm_phase phase);
        super.run_phase(phase);
        `uvm_info(get_full_name(),"Env run phase is called... ",UVM_DEBUG)
    endtask

endclass
