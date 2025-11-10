
import uvm_pkg::*;
`include "uvm_macros.svh"
import test_pkg::*;


module tb_top_ahb;
	
  	bit hclk;
  	always #5 hclk = ~ hclk;
  	
  	intf_ahb vif(hclk);
  
  	ahbslv DUT(
        .hclk		(vif.hclk)		, 
        .hresetn	(vif.hresetn)	, 
        .hsel_i	(vif.hsel_i)	, 
        .haddr_i	(vif.haddr_i)	, 
        .htrans_i	(vif.htrans_i)	, 
        .hwrite_i	(vif.hwrite_i)	, 
        .hburst_i	(vif.hburst_i)	, 
        .hsize_i	(vif.hsize_i)	, 
        .hwdata_i	(vif.hwdata_i)	, 
        .hready_o	(vif.hready_o)	, 
        .hresp_o	(vif.hresp_o)	, 
        .hrdata_o	(vif.hrdata_o) 
  	);
  	
  	initial begin
        uvm_config_db #(virtual intf_ahb)::set(null, "*", "intf", vif);
        //run_test("ahb_reset");
        //run_test("ahb_single_trans");
        run_test("");
    end

endmodule
