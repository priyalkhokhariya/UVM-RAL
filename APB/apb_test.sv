
class apb_base_test extends uvm_test;
    `uvm_component_utils(apb_base_test)
    apb_env env;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = apb_env::type_id::create("env", this);
    endfunction

    task print_reg(string reg_name, uvm_reg r);
        `uvm_info("REG_STATUS", $sformatf(
            "%s -> desired=0x%0h  mirrored=0x%0h",
            reg_name, r.get(), r.get_mirrored_value()), UVM_NONE)
    endtask
endclass



class ctrl_reg_test extends apb_base_test;
    `uvm_component_utils(ctrl_reg_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        uvm_status_e   status;
        uvm_reg_data_t rdata;
        phase.raise_objection(this);

        `uvm_info("TEST", "=== ctrl_reg_test START ===", UVM_NONE)

        // --- Write 0x1 
        `uvm_info("TEST", "write(0x1) to CTRL_REG", UVM_NONE)
        env.ral_model.ctrl_reg.write(status, 32'h1);
        `uvm_info("TEST", $sformatf("write status=%s", status.name()), UVM_NONE)
        print_reg("ctrl_reg after write", env.ral_model.ctrl_reg);
     

        // --- set(0x1) 
        `uvm_info("TEST", "set(0x1) — updates desired only, no HW access", UVM_NONE)
        env.ral_model.ctrl_reg.set(32'h1);
        print_reg("ctrl_reg after set(0x1)", env.ral_model.ctrl_reg);
     

        // --- update() 
        `uvm_info("TEST", "update() — no bus tx since desired==mirrored", UVM_NONE)
        env.ral_model.ctrl_reg.update(status);
        print_reg("ctrl_reg after update", env.ral_model.ctrl_reg);
       
        // --- read() 
        `uvm_info("TEST", "read() CTRL_REG", UVM_NONE)
        env.ral_model.ctrl_reg.read(status, rdata);
        `uvm_info("TEST", $sformatf("read=0x%0h status=%s", rdata, status.name()), UVM_NONE)
     

        // --- Write 0x0 
        `uvm_info("TEST", "write(0x0) to clear CTRL_REG", UVM_NONE)
        env.ral_model.ctrl_reg.write(status, 32'h0);
        env.ral_model.ctrl_reg.read(status, rdata);
        `uvm_info("TEST", $sformatf("after clear read=0x%0h", rdata), UVM_NONE)
        

        `uvm_info("TEST", "=== ctrl_reg_test DONE ===", UVM_NONE)
        phase.drop_objection(this);
    endtask
endclass





class data_reg_test extends apb_base_test;
    `uvm_component_utils(data_reg_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        uvm_status_e   status;
        uvm_reg_data_t rdata;
        phase.raise_objection(this);

        `uvm_info("TEST", "=== data_reg_test START ===", UVM_NONE)

        // --- write 0xABCD1234 ---
        `uvm_info("TEST", "write(0xABCD1234) to DATA_REG", UVM_NONE)
        env.ral_model.data_reg.write(status, 32'hABCD_1234);
        `uvm_info("TEST", $sformatf("write status=%s", status.name()), UVM_NONE)
        print_reg("data_reg after write", env.ral_model.data_reg);
        

        // --- set(0x1111_1111) 
        `uvm_info("TEST", "set(0x11111111)", UVM_NONE)
        env.ral_model.data_reg.set(32'h1111_1111);
        print_reg("data_reg after set", env.ral_model.data_reg);
       

        // --- predict(0xABCD1234) 
        `uvm_info("TEST", "predict(0xABCD1234) — sync RAL", UVM_NONE)
        env.ral_model.data_reg.predict(32'hABCD_1234);
        print_reg("data_reg after predict", env.ral_model.data_reg);
        

        // --- read() ---
        `uvm_info("TEST", "read() DATA_REG", UVM_NONE)
        env.ral_model.data_reg.read(status, rdata);
        `uvm_info("TEST", $sformatf("read=0x%0h status=%s", rdata, status.name()), UVM_NONE)
       

        // --- mirror(UVM_CHECK) 
        `uvm_info("TEST", "mirror(UVM_CHECK) ", UVM_NONE)
        env.ral_model.data_reg.mirror(status, UVM_CHECK);
        print_reg("data_reg after mirror", env.ral_model.data_reg);
      

        `uvm_info("TEST", "=== data_reg_test DONE ===", UVM_NONE)
        phase.drop_objection(this);
    endtask
endclass





class dataout_reg_test extends apb_base_test;
    `uvm_component_utils(dataout_reg_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        uvm_status_e   status;
        uvm_reg_data_t rdata;
        phase.raise_objection(this);

        `uvm_info("TEST", "=== dataout_reg_test START ===", UVM_NONE)

        
        `uvm_info("TEST", "write(0x1234ABCD) to DATA_OUT — RO, HW ignores", UVM_NONE)
        env.ral_model.data_out.write(status, 32'h1234_ABCD);
        print_reg("data_out after write(ignored)", env.ral_model.data_out);
        

        env.ral_model.data_out.read(status, rdata);
        `uvm_info("TEST", $sformatf("DATA_OUT read=0x%0h status=%s", rdata, status.name()), UVM_NONE)
        if (rdata === 32'h1234_AABB)
            `uvm_info("TEST", "DATA_OUT CORRECT — PASS", UVM_NONE)
        else
            `uvm_error("TEST", $sformatf("DATA_OUT WRONG — got 0x%0h, expected 0x1234_aabb", rdata))

        
        `uvm_info("TEST", "predict(0x8888) — updates RAL", UVM_NONE)
        env.ral_model.data_out.predict(32'h8888);
        `uvm_info("TEST", $sformatf("data_out after predict: desired=0x%0h mirrored=0x%0h",
            env.ral_model.data_out.get(),
            env.ral_model.data_out.get_mirrored_value()), UVM_NONE)
       

      
        `uvm_info("TEST", "mirror(UVM_NO_CHECK)", UVM_NONE)
        env.ral_model.data_out.mirror(status, UVM_NO_CHECK);
        `uvm_info("TEST", $sformatf("data_out after mirror: desired=0x%0h mirrored=0x%0h",
            env.ral_model.data_out.get(),
            env.ral_model.data_out.get_mirrored_value()), UVM_NONE)
       
        `uvm_info("TEST", "=== dataout_reg_test DONE ===", UVM_NONE)
        phase.drop_objection(this);
    endtask
endclass





class status_reg_test extends apb_base_test;
    `uvm_component_utils(status_reg_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        uvm_status_e   status;
        uvm_reg_data_t rdata;
        phase.raise_objection(this);

        `uvm_info("TEST", "=== status_reg_test START ===", UVM_NONE)

       
        `uvm_info("TEST", "write(0x7) to STATUS_REG — HW ignores (RO)", UVM_NONE)
        env.ral_model.status_reg.write(status, 32'h7);
        print_reg("status_reg after write(ignored)", env.ral_model.status_reg);

        // read() — 
        `uvm_info("TEST", "read() STATUS_REG", UVM_NONE)
        env.ral_model.status_reg.read(status, rdata);
        //`uvm_info("TEST", $sformatf("read=0x%0h (done=%0b busy=%0b error=%0b) status=%s",
            rdata, rdata[0], rdata[1], rdata[2], status.name()), UVM_NONE)
       

        // mirror(UVM_CHECK) 
        `uvm_info("TEST", "before mirror:", UVM_NONE)
        print_reg("status_reg", env.ral_model.status_reg);
        env.ral_model.status_reg.mirror(status, UVM_CHECK);
        `uvm_info("TEST", "after mirror(UVM_CHECK):", UVM_NONE)
        print_reg("status_reg", env.ral_model.status_reg);
       

        
        `uvm_info("TEST", "predict(0x1)", UVM_NONE)
        env.ral_model.status_reg.predict(32'h1);
        `uvm_info("TEST", $sformatf("status_reg after predict(0x1): desired=0x%0h mirrored=0x%0h",
            env.ral_model.status_reg.get(),
            env.ral_model.status_reg.get_mirrored_value()), UVM_NONE)
        

        `uvm_info("TEST", "=== status_reg_test DONE ===", UVM_NONE)
        phase.drop_objection(this);
    endtask
endclass




class status_clr_test extends apb_base_test;
    `uvm_component_utils(status_clr_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        uvm_status_e   status;
        uvm_reg_data_t rdata;
        phase.raise_objection(this);

        `uvm_info("TEST", "=== status_clr_test START ===", UVM_NONE)

        env.ral_model.data_reg.write(status, 32'hABCD_1234);
        env.ral_model.ctrl_reg.write(status, 32'h1);
        #(15 * 30); 
        
        env.ral_model.status_reg.read(status, rdata);
        `uvm_info("TEST", $sformatf("Before Clear: STATUS_REG = 0x%0h", rdata), UVM_LOW)

       `uvm_info("STATUS_CLR_REG", "=======================STATUS_CLR_REG========================", UVM_NONE)

        // --- status_CLR_REG WRITE ---
       `uvm_info("TEST", "Writing 0x3 to STATUS_CLR_REG (0x010) to clear done and error", UVM_NONE)
       env.ral_model.status_clr.write(status, 32'h3);
       `uvm_info("TEST", $sformatf("STATUS_CLR_REG write status = %s", status.name()), UVM_NONE)
      
          #200;
       env.ral_model.status_reg.read(status, rdata);
       `uvm_info("TEST", $sformatf("After Clear: STATUS_REG = 0x%0h", rdata), UVM_LOW)

        `uvm_info("TEST", "=== status_clr_test DONE ===", UVM_NONE)
        phase.drop_objection(this);
    endtask
endclass





class backdoor_test extends apb_base_test;
    `uvm_component_utils(backdoor_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        uvm_status_e   status;
        uvm_reg_data_t rdata;
        phase.raise_objection(this);

        `uvm_info("TEST", "=== backdoor_test START ===", UVM_NONE)

        // --- CTRL_REG backdoor ---
        `uvm_info("TEST", "CTRL_REG BACKDOOR write(0x1) — no bus, no adapter print", UVM_NONE)
        env.ral_model.ctrl_reg.write(status, 32'h1, UVM_BACKDOOR);
        `uvm_info("TEST", $sformatf("backdoor write status=%s", status.name()), UVM_NONE)
       

        env.ral_model.ctrl_reg.read(status, rdata, UVM_BACKDOOR);
        `uvm_info("TEST", $sformatf("CTRL_REG BACKDOOR read=0x%0h (expected 0x1)", rdata), UVM_NONE)
       

        // --- DATA_REG backdoor ---
        `uvm_info("TEST", "DATA_REG BACKDOOR write(0xABCD1234)", UVM_NONE)
        env.ral_model.data_reg.write(status, 32'hABCD_1234, UVM_BACKDOOR);
        env.ral_model.data_reg.read(status, rdata, UVM_BACKDOOR);
        `uvm_info("TEST", $sformatf("DATA_REG BACKDOOR read=0x%0h (expected 0xabcd1234)", rdata), UVM_NONE)
        

        // --- DATA_OUT backdoor read after 7-cycle op ---
        #(15 * 30); 
        `uvm_info("TEST", "DATA_OUT BACKDOOR read — RO register, direct from HW signal", UVM_NONE)
        env.ral_model.data_out.read(status, rdata, UVM_BACKDOOR);
        `uvm_info("TEST", $sformatf("DATA_OUT BACKDOOR read=0x%0h", rdata), UVM_NONE)
        

        
        `uvm_info("TEST", "DATA_OUT BACKDOOR write(0x1234ABCD) — RO ", UVM_NONE)
        env.ral_model.data_out.write(status, 32'h1234_ABCD, UVM_BACKDOOR);
        env.ral_model.data_out.read(status, rdata, UVM_BACKDOOR);
        `uvm_info("TEST", $sformatf("DATA_OUT after backdoor write read=0x%0h ", rdata), UVM_NONE)
        

        // --- STATUS_REG backdoor WRITE —
        `uvm_info("TEST", "STATUS_REG BACKDOOR write(0x7) — wire signals,", UVM_NONE)
        env.ral_model.status_reg.write(status, 32'h7, UVM_BACKDOOR);
        env.ral_model.status_reg.read(status, rdata, UVM_BACKDOOR);
        `uvm_info("TEST", $sformatf("STATUS_REG after backdoor write=0x%0h", rdata), UVM_NONE)


        `uvm_info("TEST", "=== backdoor_test DONE ===", UVM_NONE)
        phase.drop_objection(this);
    endtask
endclass






class bit_bash_test extends apb_base_test;
    `uvm_component_utils(bit_bash_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        uvm_reg_bit_bash_seq seq;
        phase.raise_objection(this);

        `uvm_info("TEST", "=== bit_bash_test START ===", UVM_NONE)

        seq = uvm_reg_bit_bash_seq::type_id::create("seq");
        seq.model = env.ral_model;
        seq.start(null);

        `uvm_info("TEST", "=== bit_bash_test DONE ===", UVM_NONE)

        phase.drop_objection(this);
    endtask
endclass
