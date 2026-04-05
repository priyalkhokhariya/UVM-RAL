


class apb_env extends uvm_env;
    
	`uvm_component_utils(apb_env)

	apb_agent agt;
	uvm_reg_predictor #(apb_seq_item) pred;
	apb_adapter adapter;
	model_reg ral_model;

	
    function new(string name,uvm_component parent);
            super.new(name,parent);
    endfunction

    function void build_phase(uvm_phase phase);
	    agt=apb_agent::type_id::create("agt",this);
	    pred=uvm_reg_predictor #(apb_seq_item)::type_id::create("pred",this);
	    adapter=apb_adapter::type_id::create("adapter",this);
	    ral_model=model_reg::type_id::create("ral_model",this);

	    ral_model.build();
    endfunction
    
    
    function void connect_phase(uvm_phase phase);
	ral_model.default_map.set_sequencer(.sequencer(agt.sqr), .adapter(adapter));
	pred.map=ral_model.default_map;
	pred.adapter=adapter;
        agt.mon.ap.connect(pred.bus_in);
    endfunction

endclass
