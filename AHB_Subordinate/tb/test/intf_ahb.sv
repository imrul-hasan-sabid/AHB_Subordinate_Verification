interface intf_ahb( input bit hclk);
    logic hresetn; 
    logic hsel_i; 
    logic [31:0] haddr_i; 
    logic [1:0] htrans_i; 
    logic hwrite_i; 
    logic [2:0] hburst_i; 
    logic [2:0] hsize_i; 
    logic [31:0] hwdata_i; 
    logic hready_o; 
    logic [1:0] hresp_o; 
    logic [31:0] hrdata_o; 
endinterface
