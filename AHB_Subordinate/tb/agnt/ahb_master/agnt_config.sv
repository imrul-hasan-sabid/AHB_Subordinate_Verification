class agnt_config extends uvm_object;
    `uvm_object_utils(agnt_config)

    bit has_functional_coverage;
  
    uvm_active_passive_enum is_active=UVM_ACTIVE;
  
    function new(string name="agent_config");
        super.new(name);
    endfunction
  
endclass
