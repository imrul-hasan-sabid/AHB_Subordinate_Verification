class ahb_drv extends uvm_driver#(sequence_item);
    `uvm_component_utils(ahb_drv)
    
    virtual intf_ahb vif;
    semaphore pipeline_sema;
    
    function new( string name = "ahb_drv", uvm_component parent = null);
        super.new(name, parent);
        `uvm_info(get_full_name(),"Drv constructor is called... ",UVM_DEBUG)
    endfunction
    
    virtual function void build_phase( uvm_phase phase);
        super.build_phase(phase);
        `uvm_info(get_full_name(),"Drv build phase is called... ",UVM_DEBUG)
        if(!uvm_config_db #(virtual intf_ahb)::get(this,"","intf",vif))begin
            `uvm_fatal("Driver Build Phase","Vif hasn't get yet")
        end
    endfunction
    
    virtual function void connect_phase( uvm_phase phase);
        super.connect_phase(phase);
        `uvm_info(get_full_name(),"Drv connect phase is called... ",UVM_DEBUG)
    endfunction
    
    task run_phase( uvm_phase phase);
        super.run_phase(phase);
        `uvm_info(get_full_name(),"Drv run phase is called... ",UVM_DEBUG)
        pipeline_sema = new(1);
        fork
            drive_data();
            drive_data();
        join
    endtask
    
    task drive_data();
        sequence_item seq_itm;
        forever begin
            pipeline_sema.get();
            seq_item_port.get_next_item(seq_itm);
            if(seq_itm.hresetn == 0) begin
                reset();
            end
            else begin
                vif.hsel_i   <= seq_itm.hsel_i; 
                vif.haddr_i  <= seq_itm.haddr_i; 
                vif.htrans_i <= seq_itm.htrans_i;
                vif.hwrite_i <= seq_itm.hwrite_i;
                vif.hburst_i <= seq_itm.hburst_i; 
                vif.hsize_i  <= seq_itm.hsize_i; 
                while(vif.hready_o != 1)begin
                    @(negedge vif.hclk);
                end
                @(negedge vif.hclk);
                vif.hsel_i   <= 0; 
                vif.htrans_i <= IDLE;
                if(seq_itm.hwrite_i == 1 && seq_itm.htrans_i != 0 && vif.hresetn == 1) begin
                    vif.hwdata_i <= seq_itm.hwdata_i;
                end
            end
            pipeline_sema.put();
            seq_item_port.item_done();
        end
    endtask

    task reset();
        vif.hresetn  <= 0; 
        vif.hsel_i   <= 0; 
        vif.haddr_i  <= 0; 
        vif.htrans_i <= 0; 
        vif.hwrite_i <= 0; 
        vif.hburst_i <= 0; 
        vif.hsize_i  <= 0; 
        vif.hwdata_i <= 0;
        @(negedge vif.hclk);
        vif.hresetn  <=1;
    endtask
       
endclass
