class sequence_item extends uvm_sequence_item;
  
    rand bit hresetn; 
    rand bit hsel_i;
    rand bit [31:0] haddr_i; 
    rand bit [1:0] htrans_i; 
    rand bit hwrite_i; 
    rand bit [2:0] hburst_i; 
    rand bit [2:0] hsize_i; 
    rand bit [31:0] hwdata_i; 
    bit hready_o; 
    bit [1:0] hresp_o; 
    bit [31:0] hrdata_o; 
    
    string name;    
    
    constraint addr{ 
                     if(hresetn) haddr_i%(2**hsize_i) == 0;
    };
    
    constraint sizes{ 
                     hsize_i inside{0,1,2};
    };  
      
      
    `uvm_object_utils_begin(sequence_item)
        `uvm_field_int (hresetn,UVM_ALL_ON)
        `uvm_field_int (hsel_i,UVM_ALL_ON)
        `uvm_field_string (name,UVM_ALL_ON)
        `uvm_field_int (haddr_i,UVM_ALL_ON)
        `uvm_field_int(htrans_i,UVM_ALL_ON)
        `uvm_field_int(hwrite_i,UVM_ALL_ON)
        `uvm_field_int(hburst_i,UVM_ALL_ON)
        `uvm_field_int (hsize_i,UVM_ALL_ON)
        `uvm_field_int(hwdata_i,UVM_ALL_ON)
        `uvm_field_int(hready_o,UVM_ALL_ON)
        `uvm_field_int (hresp_o,UVM_ALL_ON)
        `uvm_field_int(hrdata_o,UVM_ALL_ON)
    `uvm_object_utils_end
  
    function new(string name="sequence_item");
        super.new(name);
	endfunction
  
endclass
