class ahb_sequencer extends uvm_sequencer#(sequence_item);
    `uvm_component_utils(ahb_sequencer)
  
    function new(string name="ahb_sequencer",uvm_component parent);
        super.new(name,parent);
        `uvm_info(get_full_name(),"AHB Sequencer is created...",UVM_DEBUG)
    endfunction  
  
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        `uvm_info(get_full_name(),"AHB Sequencer Build Phase...",UVM_DEBUG)
    endfunction 
  
    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        `uvm_info(get_full_name(),"AHB Sequencer Connect Phase...",UVM_DEBUG)
    endfunction
  
endclass
