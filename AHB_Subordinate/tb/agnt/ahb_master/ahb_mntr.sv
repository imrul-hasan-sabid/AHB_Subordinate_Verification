class ahb_mntr extends uvm_monitor;
    `uvm_component_utils(ahb_mntr)
    
    virtual intf_ahb vif;
    sequence_item seq_itm;
    uvm_analysis_port #(sequence_item) mntr2scb_port;
    semaphore pipeline_sema;
    int split_data;
    bit flag_halfword;
    bit [1:0]flag_byte;
    logic [31:0] sliced_data;

    function new( string name = "ahb_mntr", uvm_component parent = null);
        super.new(name, parent);
        `uvm_info(get_full_name(),"Mntr constructor is called... ",UVM_DEBUG)
    endfunction
    
    virtual function void build_phase( uvm_phase phase);
        super.build_phase(phase);
        `uvm_info(get_full_name(),"Mntr build phase is called... ",UVM_DEBUG)
        if(!uvm_config_db #(virtual intf_ahb)::get(this,"","intf",vif))begin
            `uvm_fatal("Monitor Build Phase","Vif hasn't get yet")
        end
        mntr2scb_port=new("mntr2scb_port",this);
    endfunction
    
    virtual function void connect_phase( uvm_phase phase);
        super.connect_phase(phase);
        `uvm_info(get_full_name(),"Mntr connect phase is called... ",UVM_DEBUG)
    endfunction
    
    task run_phase( uvm_phase phase);
        super.run_phase(phase);
        `uvm_info(get_full_name(),"Mntr run phase is called... ",UVM_DEBUG)
        //@(posedge vif.hresetn);
        pipeline_sema = new(1);
        fork
            monitor_data();
            monitor_data();
        join
    endtask

  task monitor_data();
	forever begin
            seq_itm = sequence_item::type_id::create("seq_itm");
            pipeline_sema.get();
            if(vif.hresetn == 0) begin
                do begin
                    @(posedge vif.hclk);
                end
                while(vif.hresetn == 0);
                seq_itm.hresetn = 0;
                pipeline_sema.put();
                mntr2scb_port.write(seq_itm);
            end
            else begin
                while((vif.hready_o && vif.hsel_i && vif.hresetn) != 1) begin
                    @(posedge vif.hclk);
                end
	            seq_itm.haddr_i  = vif.haddr_i;
                seq_itm.hwrite_i = vif.hwrite_i;
                seq_itm.htrans_i = vif.htrans_i;
                seq_itm.hsize_i  = vif.hsize_i;
                seq_itm.hresetn  = vif.hresetn;
                @(posedge vif.hclk);
                pipeline_sema.put();

                while((vif.hready_o && vif.hresetn) != 1) begin
                    if(vif.hresetn == 0) begin
                        seq_itm.hresetn  = vif.hresetn; 
                    end
                    @(posedge vif.hclk);
                end
                seq_itm.hwdata_i =  vif.hwdata_i;
                seq_itm.hrdata_o =  vif.hrdata_o;
                if((seq_itm.htrans_i != IDLE && seq_itm.htrans_i != BUSY) || !seq_itm.hresetn) begin
                    if(seq_itm.hwrite_i == 1) begin 
                        data_slice (seq_itm);
                        seq_itm.hwdata_i  = sliced_data;
                    end
                    else begin
                        data_slice (seq_itm);
                        seq_itm.hrdata_o  = sliced_data;
                    end
                    seq_itm.print();
                    mntr2scb_port.write(seq_itm);
                end
            end
        end
    endtask

    function data_slice(sequence_item data_slice_itm);
        int byte_lane;
        sliced_data = 0;
        byte_lane = data_slice_itm.haddr_i - ((data_slice_itm.haddr_i/4)*4);
        if(data_slice_itm.hsize_i == HALFWORD)begin
            sliced_data = data_slice_itm.hwrite_i ? seq_itm.hwdata_i[byte_lane*8 +: 16] : seq_itm.hrdata_o[byte_lane*8 +: 16];
        end
        else if(data_slice_itm.hsize_i == BYTE)begin
            sliced_data = data_slice_itm.hwrite_i ? seq_itm.hwdata_i[byte_lane*8 +: 8] : seq_itm.hrdata_o[byte_lane*8 +: 8];
        end
        else begin
            sliced_data = data_slice_itm.hwrite_i ? seq_itm.hwdata_i : seq_itm.hrdata_o;
        end
        //$display("Wdata = %0h , Rdata = %0h", seq_itm.hwdata_i,  seq_itm.hrdata_o);
        //$display("Addr = %0h, byte_lane = %0d, Data = %0h",data_slice_itm.haddr_i, byte_lane, sliced_data);
    endfunction

endclass
