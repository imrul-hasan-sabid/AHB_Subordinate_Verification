`uvm_analysis_imp_decl(_mntr2scb_imp)
`uvm_analysis_imp_decl(_prdt2scb_imp)

class ahb_scb extends uvm_scoreboard;
    `uvm_component_utils(ahb_scb)
    
    //sequence_item seq_itm;
    sequence_item exp_pkt[$]; 
    sequence_item exp_data;
    int pass;
    int fail;
    int total;
    int expt_data;
    int expt_addr;    

    uvm_analysis_imp_mntr2scb_imp #(sequence_item,ahb_scb) mntr2scb_imp;
    uvm_analysis_imp_prdt2scb_imp #(sequence_item, ahb_scb) prdt2scb_imp;
    
    function new( string name = "ahb_scb", uvm_component parent = null);
        super.new(name, parent);
        `uvm_info(get_full_name(),"Scb constructor is called... ",UVM_DEBUG)
    endfunction
    
    virtual function void build_phase( uvm_phase phase);
        super.build_phase(phase);
        `uvm_info(get_full_name(),"Scb build phase is called... ",UVM_DEBUG)
        mntr2scb_imp=new("mntr2scb_imp",this);
        prdt2scb_imp=new("prdt2scb_imp",this);
    endfunction
    
    virtual function void connect_phase( uvm_phase phase);
        super.connect_phase(phase);
        `uvm_info(get_full_name(),"Scb connect phase is called... ",UVM_DEBUG)
    endfunction
    
    function void write_prdt2scb_imp(sequence_item seq_itm);
        `uvm_info(get_full_name(),"Packet Received From Predictor to Scorebord",UVM_MEDIUM)
        expt_data = seq_itm.hrdata_o;
        expt_addr = seq_itm.haddr_i;
        `uvm_info(get_full_name(),$sformatf("@%0t: EXP data = 0x%0h  to EXP Address:0x%0h",$time, expt_data, expt_addr),UVM_MEDIUM)
    endfunction

    function void write_mntr2scb_imp(sequence_item seq_itm);
        `uvm_info(get_full_name(),"Packet Received From Monitor to Scorebord",UVM_MEDIUM)
        if(seq_itm.hwrite_i == 0 && seq_itm.hresetn ) begin
            compare(seq_itm);
        end
    endfunction
    
    task run_phase( uvm_phase phase);
        super.run_phase(phase);
        `uvm_info(get_full_name(),"Scb run phase is called... ",UVM_DEBUG)
    endtask
    
    function void compare(sequence_item seq_itm);
        if(expt_addr == seq_itm.haddr_i) begin
            $display("\t|------------------------------------------------------------------------------------------------------|"); 
            `uvm_info(get_full_name(),$sformatf("@%0t: PASSED :: Expected_Address:0x%0h Measured_Address:0x%0h",$time,expt_addr,seq_itm.haddr_i),UVM_LOW)
            if(expt_data == seq_itm.hrdata_o)begin
                pass=pass+1;
                `uvm_info(get_full_name(),$sformatf("@%0t PASSED :: Expected_hrdata_o:0x%0h Measured_hrdata_o:0x%0h",$time,expt_data,seq_itm.hrdata_o),UVM_LOW)
                $display("\t|------------------------------------------------------------------------------------------------------|");
            end
            else begin
                fail=fail+1;
                `uvm_error(get_full_name(),$sformatf("@%0t FAILED :: Expected_hrdata_o:0x%0h Measured_hrdata_o:0x%0h",$time,expt_data, seq_itm.hrdata_o))
            end
        end
        else begin
            fail=fail+1;
            `uvm_error(get_full_name(),$sformatf("@%0t: FAILED :: Expected_Address:0x%0h Measured_Address:0x%0h",$time,expt_addr,seq_itm.haddr_i))
        end
        total++;
    endfunction
  
    function void report();
        $display("\n\t############################# SIMULATION REPORT #############################");
        $display("\t                             Total Test Run :: %0d                            ",total);
        $display("\t                             Test passed    :: %0d                            ", pass );
        $display("\t                             Test failed    :: %0d                            ",fail);
        $display("\t#############################  SIMULATION END   #############################\n");
    endfunction


endclass
