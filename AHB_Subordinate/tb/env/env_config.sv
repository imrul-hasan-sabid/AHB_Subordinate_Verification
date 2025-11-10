class env_config extends uvm_object;
    `uvm_object_utils(env_config)
    bit has_scoreboard;
  
    function new(string name="env_config");
        super.new(name);
    endfunction
  
endclass
