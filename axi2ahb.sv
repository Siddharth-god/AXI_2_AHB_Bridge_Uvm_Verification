import uvm_pkg::*;
`include "uvm_macros.svh"

//------------------------------------DEFAULT MACROS--------------------------------------
`define NEW_OBJ	\
function new(string name="");	\
	super.new(name);	\
endfunction 

`define NEW_COMP	\
function new(string name="",uvm_component parent);	\
	super.new(name,parent);	\
endfunction 
//------------------------------------DEFAULT MACROS--------------------------------------


//xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx SEQUENCERS xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ RESET CFG ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

//-------------- RESET CFG 
class axi_master_reset_agent_cfg extends uvm_object; 
	`uvm_object_utils(axi_master_reset_agent_cfg)
	`NEW_OBJ

	uvm_active_passive_enum is_active; 
	// virtual axi_master_if vif; 
endclass

class ahb_slave_reset_agent_cfg extends uvm_object; 
	`uvm_object_utils(ahb_slave_reset_agent_cfg)
	`NEW_OBJ

	uvm_active_passive_enum is_active; 
	// virtual ahb_slave_if vif; 
endclass
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ CFG ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
//-------------- CFG
class axi_master_agent_cfg extends uvm_object; 
	`uvm_object_utils(axi_master_agent_cfg)
	`NEW_OBJ

	uvm_active_passive_enum is_active; 
	// virtual axi_master_if vif; 
endclass 

class ahb_slave_agent_cfg extends uvm_object; 
	`uvm_object_utils(ahb_slave_agent_cfg)
	`NEW_OBJ

	uvm_active_passive_enum is_active; 
	// virtual ahb_slave_if vif; 
endclass


//xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx SEQUENCERS xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ RESET SEQR ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

//---------------- AXI_RESET_SEQR --------------------
class axi_master_reset_seqr extends uvm_sequencer; 
	`uvm_component_utils(axi_master_reset_seqr)
	`NEW_COMP
endclass 

//---------------- AHB_RESET_SEQR --------------------
class ahb_slave_reset_seqr extends uvm_sequencer; 
	`uvm_component_utils(ahb_slave_reset_seqr)
	`NEW_COMP
endclass 

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ SEQR ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
//---------------- AXI_SEQR --------------------
class axi_master_seqr extends uvm_sequencer; 
	`uvm_component_utils(axi_master_seqr)
	`NEW_COMP
endclass 

//---------------- AHB_SEQR --------------------
class ahb_slave_seqr extends uvm_sequencer; 
	`uvm_component_utils(ahb_slave_seqr)
	`NEW_COMP
endclass 


//xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx DRIVERS xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ RESET_DRV ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

//---------------- AXI_RESET_DRIVER --------------------
class axi_master_reset_driver extends uvm_driver; 
	`uvm_component_utils(axi_master_reset_driver)
	`NEW_COMP

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		
	endfunction 
endclass 

//---------------- AHB_RESET_DRIVER --------------------
class ahb_slave_reset_driver extends uvm_driver; 
	`uvm_component_utils(ahb_slave_reset_driver)
	`NEW_COMP

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		
	endfunction 
endclass 

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ DRV ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

//---------------- AXI_DRIVER --------------------
class axi_master_driver extends uvm_driver; 
	`uvm_component_utils(axi_master_driver)
	`NEW_COMP

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		
	endfunction 
endclass 

//---------------- AHB_DRIVER --------------------
class ahb_slave_driver extends uvm_driver; 
	`uvm_component_utils(ahb_slave_driver)
	`NEW_COMP

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		
	endfunction 
endclass 

//xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx MONITORS xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ RESET_MON ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

//---------------- AXI_MONITOR --------------------
class axi_master_reset_monitor extends uvm_monitor; 
	`uvm_component_utils(axi_master_reset_monitor)
	`NEW_COMP

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		
	endfunction 
endclass 

//---------------- AHB_MONITOR --------------------
class ahb_slave_reset_monitor extends uvm_monitor; 
	`uvm_component_utils(ahb_slave_reset_monitor)
	`NEW_COMP

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		
	endfunction 
endclass 

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ MON ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

//---------------- AXI_MONITOR --------------------
class axi_master_monitor extends uvm_monitor; 
	`uvm_component_utils(axi_master_monitor)
	`NEW_COMP

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		
	endfunction 
endclass 

//---------------- AHB_MONITOR --------------------
class ahb_slave_monitor extends uvm_monitor; 
	`uvm_component_utils(ahb_slave_monitor)
	`NEW_COMP

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		
	endfunction 
endclass 

//xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx AGENTS xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ RESET AGENT ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

//---------------- AXI_RESET_AGENT --------------------
class axi_master_reset_agent extends uvm_agent; 
    `uvm_component_utils(axi_master_reset_agent)
	`NEW_COMP

	axi_master_reset_seqr 		axi_master_reset_seqr_h; 
	axi_master_reset_driver 	axi_master_reset_driver_h; 
	axi_master_reset_monitor 	axi_master_reset_monitor_h; 

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		axi_master_reset_monitor_h 	= axi_master_reset_monitor::type_id::create("axi_master_reset_monitor_h",this);
		
		axi_master_reset_seqr_h 	= axi_master_reset_seqr::type_id::create("axi_master_reset_seqr_h",this);
		axi_master_reset_driver_h 	= axi_master_reset_driver::type_id::create("axi_master_reset_driver_h",this);
	endfunction 

	function void connect_phase(uvm_phase phase);
		axi_master_reset_driver_h.seq_item_port.connect(axi_master_reset_seqr_h);
	endfunction 	
endclass 


//---------------- AHB_RESET_AGENT --------------------
class ahb_slave_reset_agent extends uvm_agent; 
    `uvm_component_utils(ahb_slave_reset_agent)
	`NEW_COMP

	ahb_slave_reset_seqr 		ahb_slave_reset_seqr_h; 
	ahb_slave_reset_driver 		ahb_slave_reset_driver_h; 
	ahb_slave_reset_monitor 	ahb_slave_reset_monitor_h; 

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		
		ahb_slave_reset_seqr_h 		= ahb_slave_reset_seqr::type_id::create("ahb_slave_reset_seqr_h",this);
		ahb_slave_reset_driver_h 	= ahb_slave_reset_driver::type_id::create("ahb_slave_reset_driver_h",this);
		ahb_slave_reset_monitor_h 	= ahb_slave_reset_monitor::type_id::create("ahb_slave_reset_monitor_h",this);
	endfunction

	function void connect_phase(uvm_phase phase);
		ahb_slave_reset_driver_h.seq_item_port.connect(ahb_slave_reset_seqr_h);
	endfunction 
endclass 

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ AGENT ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
//---------------- AXI_AGENT --------------------
class axi_master_agent extends uvm_agent; 
    `uvm_component_utils(axi_master_agent)
	`NEW_COMP

	axi_master_seqr 	axi_master_seqr_h; 
	axi_master_driver 	axi_master_driver_h; 
	axi_master_monitor 	axi_master_monitor_h; 

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		
		axi_master_seqr_h 		= axi_master_seqr::type_id::create("axi_master_seqr_h",this);
		axi_master_driver_h 	= axi_master_driver::type_id::create("axi_master_driver_h",this);
		axi_master_monitor_h 	= axi_master_monitor::type_id::create("axi_master_monitor_h",this);
	endfunction 

	function void connect_phase(uvm_phase phase);
		axi_master_driver_h.seq_item_port.connect(axi_master_seqr_h);
	endfunction
endclass 

//---------------- AHB_AGENT --------------------
class ahb_slave_agent extends uvm_agent; 
    `uvm_component_utils(ahb_slave_agent)
	`NEW_COMP

	ahb_slave_seqr 		ahb_slave_seqr_h; 
	ahb_slave_driver 	ahb_slave_driver_h; 
	ahb_slave_monitor 	ahb_slave_monitor_h; 

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		
		ahb_slave_seqr_h 	= ahb_slave_seqr::type_id::create("ahb_slave_seqr_h",this);
		ahb_slave_driver_h 	= ahb_slave_driver::type_id::create("ahb_slave_driver_h",this);
		ahb_slave_monitor_h = ahb_slave_monitor::type_id::create("ahb_slave_monitor_h",this);
	endfunction 

	function void connect_phase(uvm_phase phase);
		ahb_slave_driver_h.seq_item_port.connect(ahb_slave_seqr_h);
	endfunction
endclass 

//xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx AGENT TOPS xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
//---------------------------------------- AXI_MASTER_TOP -------------------------------------------
class axi_master_agent_top extends uvm_agent; 
    `uvm_component_utils(axi_master_agent_top)
	`NEW_COMP

	axi_master_agent 		axi_master_agent_h;
	axi_master_reset_agent 	axi_master_reset_agent_h;

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		
		axi_master_reset_agent_h  	= axi_master_reset_agent::type_id::create("axi_master_reset_agent_h",this);
		axi_master_agent_h  		= axi_master_agent::type_id::create("axi_master_agent_h",this);
	endfunction 
endclass 

//---------------------------------------- AHB_SLAVE_TOP -------------------------------------------
class ahb_slave_agent_top extends uvm_agent; 
    `uvm_component_utils(ahb_slave_agent_top)
	`NEW_COMP

	ahb_slave_agent 		ahb_slave_agent_h;
	ahb_slave_reset_agent 	ahb_slave_reset_agent_h;

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		ahb_slave_agent_h 		= ahb_slave_agent::type_id::create("ahb_slave_agent_h",this);
		ahb_slave_reset_agent_h = ahb_slave_reset_agent::type_id::create("ahb_slave_reset_agent_h",this);
	endfunction 
endclass 

//---------------------------------------- ENV -------------------------------------------
class sb extends uvm_scoreboard; 
	`uvm_component_utils(sb)
	`NEW_COMP

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
	endfunction 
endclass 

//---------------------------------------- ENV -------------------------------------------
class env extends uvm_env; 
    `uvm_component_utils(env)
	`NEW_COMP

	ahb_slave_agent_top 	ahb_slave_agent_top_h;
	axi_master_agent_top 	axi_master_agent_top_h;
	sb 						sbh; 

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		
		ahb_slave_agent_top_h 	= ahb_slave_agent_top::type_id::create("ahb_slave_agent_top_h",this);
		axi_master_agent_top_h 	= axi_master_agent_top::type_id::create("axi_master_agent_top_h",this);
		sbh 					= sb::type_id::create("sbh",this);
	endfunction 
endclass 

//---------------------------------------- TEST -------------------------------------------
class test_base extends uvm_test; 
    `uvm_component_utils(test_base)
	`NEW_COMP

	env envh; 

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		
		envh = env::type_id::create("envh",this);
		//uvm_top.print_topology();	// build phase top down approach, and end of elaboration runs after all the components are created so topology we print in elaboration
	endfunction 

	function void end_of_elaboration_phase(uvm_phase phase);
		uvm_top.print_topology();	
	endfunction
endclass 

//---------------------------------------- TOP -------------------------------------------
module axi2ahb; 
    initial begin 
        run_test("test_base");
    end
endmodule 
