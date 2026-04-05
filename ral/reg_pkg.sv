class ral_ctrl_reg extends uvm_reg;
   uvm_reg_field start;
  uvm_reg_field reserved;
  
  `uvm_object_utils(ral_ctrl_reg)
  function new(string name = "ral_ctrl_reg");
    super.new(name, 32, build_coverage(UVM_NO_COVERAGE));
  endfunction
  
  virtual function void build();
    `uvm_info("CTRL_REG", "=======================CTRL_REG========================", UVM_NONE)
    start = uvm_reg_field::type_id::create("start");
    start.configure(this, 1, 0, "RW", 1, 1'b0, 1, 0, 0);
    
     reserved = uvm_reg_field::type_id::create("reserved");
    reserved.configure(this, 31, 1, "RO", 0, 31'h0, 1, 0, 0);
    
  
    `uvm_info("CTRL_REG", "=======================CTRL_REG========================", UVM_NONE)
    
    add_hdl_path_slice(.name("ctrl_reg"),.offset(0), .size(32)); 
  endfunction
endclass




class ral_data_reg extends uvm_reg;
  rand uvm_reg_field data1;
  `uvm_object_utils(ral_data_reg)
  function new(string name = "ral_data_reg");
    super.new(name, 32, build_coverage(UVM_NO_COVERAGE));
  endfunction
  virtual function void build();
    data1 = uvm_reg_field::type_id::create("data1");
    data1.configure(this, 32, 0, "RW", 0, 32'h0, 1, 1, 0);
     add_hdl_path_slice(.name("DATA_REG"), .offset(0), .size(32));
  endfunction
endclass
 

 
class ral_dataout_reg extends uvm_reg;
  uvm_reg_field dataout;
  `uvm_object_utils(ral_dataout_reg)
  function new(string name = "ral_dataout_reg");
    super.new(name, 32, build_coverage(UVM_NO_COVERAGE));
  endfunction
  virtual function void build();
    dataout = uvm_reg_field::type_id::create("dataout");
    dataout.configure(this, 32, 0, "RW", 0, 32'h0, 1, 0, 0);
     add_hdl_path_slice(.name("DATA_OUT"), .offset(0), .size(32)); 
  endfunction
endclass


class ral_status_reg extends uvm_reg;
  uvm_reg_field done;
  uvm_reg_field busy;
  uvm_reg_field error;
  `uvm_object_utils(ral_status_reg)
  function new(string name = "ral_status_reg");
    super.new(name, 32, build_coverage(UVM_NO_COVERAGE));
  endfunction
  virtual function void build();
    done  = uvm_reg_field::type_id::create("done");
    done.configure(this, 1, 0, "RO", 1, 1'b0, 1, 0, 0);
    busy  = uvm_reg_field::type_id::create("busy");
    busy.configure(this, 1, 1, "RO", 1, 1'b0, 1, 0, 0);
    error = uvm_reg_field::type_id::create("error");
    error.configure(this, 1, 2, "RO", 1, 1'b0, 1, 0, 0);
    
     add_hdl_path_slice("done",  0, 1);  
        add_hdl_path_slice("busy",  1, 1);
        add_hdl_path_slice("error", 2, 1);
  endfunction
endclass
 
 


 
class ral_status_clr_reg extends uvm_reg;
  rand uvm_reg_field done_clr;
  rand uvm_reg_field err_clr;
  `uvm_object_utils(ral_status_clr_reg)
  function new(string name = "ral_status_clr_reg");
    super.new(name, 32, build_coverage(UVM_NO_COVERAGE));
  endfunction
  virtual function void build();
    done_clr = uvm_reg_field::type_id::create("done_clr");
    done_clr.configure(this, 1, 0, "W1C", 0, 1'b0, 1, 0, 0);
    err_clr  = uvm_reg_field::type_id::create("err_clr");
    err_clr.configure(this, 1, 1, "W1C", 0, 1'b0, 1, 0, 0);
  endfunction
endclass




 
class model_reg extends uvm_reg_block;
  rand ral_ctrl_reg       ctrl_reg;
        ral_status_reg     status_reg;
   rand ral_data_reg       data_reg;
        ral_dataout_reg    data_out;
  rand ral_status_clr_reg status_clr;
 
  `uvm_object_utils(model_reg)
 
  function new(string name = "model_reg");
    super.new(name, build_coverage(UVM_NO_COVERAGE));
  endfunction
 
  virtual function void build();
    // base=0, n_bytes=4, endian=LITTLE_ENDIAN
    default_map = create_map("default_map", 0, 4, UVM_LITTLE_ENDIAN);
    
     this.add_hdl_path("top.dut", "RTL"); 
 
   ctrl_reg = ral_ctrl_reg::type_id::create("ctrl_reg");
   ctrl_reg.configure(this, null,""); 
   ctrl_reg.build();
 
     data_reg = ral_data_reg::type_id::create("data_reg");
     data_reg.configure(this, null,"");
     data_reg.build();
 
     data_out = ral_dataout_reg::type_id::create("data_out");
     data_out.configure(this, null,""); 
     data_out.build();
 
     status_reg = ral_status_reg::type_id::create("status_reg");
     status_reg.configure(this, null,""); 
     status_reg.build();
    
     status_clr = ral_status_clr_reg::type_id::create("status_clr");
     status_clr.configure(this, null,"top.dut"); 
     status_clr.build();
 
  
    
    default_map.add_reg(ctrl_reg,   'h00, "RW");
     default_map.add_reg(data_reg, 'h04, "RW");
     default_map.add_reg(data_out,   'h08, "RO");
     default_map.add_reg(status_reg,   'h0C, "RO");
    default_map.add_reg(status_clr, 'h10, "W1C");
    
    this.lock_model();
  endfunction
endclass
