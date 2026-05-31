import uvm_pkg::*;
`include "uvm_macros.svh"

// NOTE : axi ==> MASTER & ahb ==> SLAVE

//-- interface --
interface axi_if (input bit clk); 

endinterface

interface axi_rst_if (input bit clk); 

endinterface

interface ahb_if (input bit clk); 

endinterface

interface ahb_rst_if (input bit clk); 

endinterface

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


//xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx CONFIG xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ rst CFG ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

//-------------- rst CFG 
class axi_rst_agent_cfg extends uvm_object; 
	`uvm_object_utils(axi_rst_agent_cfg)
	`NEW_OBJ

	uvm_active_passive_enum is_active; 
	virtual axi_rst_if vif; 
endclass

class ahb_rst_agent_cfg extends uvm_object; 
	`uvm_object_utils(ahb_rst_agent_cfg)
	`NEW_OBJ

	uvm_active_passive_enum is_active; 
	virtual ahb_rst_if vif; 
endclass
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ CFG ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
//-------------- CFG
class axi_agent_cfg extends uvm_object; 
	`uvm_object_utils(axi_agent_cfg)
	`NEW_OBJ

	uvm_active_passive_enum is_active; 
	virtual axi_if vif; 
endclass 

class ahb_agent_cfg extends uvm_object; 
	`uvm_object_utils(ahb_agent_cfg)
	`NEW_OBJ

	uvm_active_passive_enum is_active; 
	virtual ahb_if vif; 
endclass


class env_cfg extends uvm_object; 
	`uvm_object_utils(env_cfg)
	`NEW_OBJ

	axi_agent_cfg axi_cfg[];
	ahb_agent_cfg ahb_cfg[];

	axi_rst_agent_cfg axi_rst_cfg[];
	ahb_rst_agent_cfg ahb_rst_cfg[];

	int has_sb = 1; 

	int has_axi_agent = 1; 
	int has_ahb_agent = 1; 
	int has_axi_rst_agent = 1; 
	int has_ahb_rst_agent = 1; 

	int no_of_duts = 1; 

	int ahb_length[$];  // ahb length of transaction is decided by burst signal correct. So how this will work? 
	int axi_length[$];
	
endclass

//xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx TRANSACTION xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ rst XTN ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
class ahb_rst_xtn extends uvm_sequence_item;
	`uvm_object_utils(ahb_rst_xtn)
	`NEW_OBJ

	rand bit hresetn;
	bit hready;
	logic [1:0] htrans; // Why do we need htrans ? 

	function void do_print(uvm_printer printer);
	   printer.print_field("hresetn", this.hresetn, 1, UVM_DEC);
	endfunction
endclass 	

class axi_rst_xtn extends uvm_sequence_item;
    `uvm_object_utils(axi_rst_xtn)
    `NEW_OBJ

    rand bit aresetn;
    logic bvalid;
    logic rvalid;

    function void do_print(uvm_printer printer);
       printer.print_field("nn", 	this.aresetn, 	1, UVM_DEC);
       printer.print_field("bvalid", 	this.bvalid, 	1, UVM_DEC);
       printer.print_field("rvalid", 	this.rvalid, 	1, UVM_DEC);
    endfunction
 endclass
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ XTN ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

class ahb_xtn extends uvm_sequence_item;
	`uvm_object_utils(ahb_xtn)
	`NEW_OBJ

	bit [31:0] haddr; 
	bit [1:0] htrans;
	bit [2:0] hburst; 
	bit [3:0] hsize; 
	bit hwrite; 

	bit [3:0] hmaster; 
	rand bit [1:0] delay_cycle; 

	// Unused in out project
	bit hmastlock; // locks master and slave for the transaction 
	bit hprot; // Protect the control info

	// bus access signals 
	bit hbusreq; 
	bit hlock; 

	// Data signals
	bit [63:0] hwdata;
	rand bit [63:0] hrdata; // This will be sent to master so rand 

	// Handshake/Response
	rand bit hready;
	bit [1:0] hresp; // handshake signals will be sent to master - hresponse we are sending based on resp 

	rand enum {okay, okay_with_wait, error} resp; 

	constraint delay_c{delay_cycle inside {[0:1]};}; 
	constraint hresp_c{hresp inside {[0:1]};}; 

	function void do_print(uvm_printer printer);
	   printer.print_field("haddr", 	this.haddr, 	32, UVM_DEC);
	   printer.print_field("htrans", 	this.htrans,	2, 	UVM_DEC);
	   printer.print_field("hburst", 	this.hburst,	8, 	UVM_DEC);
	   printer.print_field("hsize", 	this.hsize, 	8, 	UVM_DEC);
	   printer.print_field("hwrite", 	this.hwrite,	1, 	UVM_DEC);
	   printer.print_field("hmastlock", this.hmastlock, 1, 	UVM_DEC);
	   printer.print_field("hprot", 	this.hprot, 	1, 	UVM_DEC);
	   printer.print_field("hwdata", 	this.hwdata, 	32, UVM_DEC);
	   printer.print_field("hrdata", 	this.hrdata, 	32, UVM_DEC);
	   printer.print_field("hready", 	this.hready, 	1, 	UVM_DEC);
	   printer.print_field("hresp", 	this.hresp, 	1, 	UVM_DEC);
	endfunction
endclass 	

class axi_xtn extends uvm_sequence_item;
    `uvm_object_utils(axi_xtn)
    `NEW_OBJ

	bit 		nn; // why are we declaring it again ? We already used in reset agent !
	bit [63:0]	temp_wdata;
	bit [63:0]	temp_rdata;

	// Write address channel 
	rand bit [31:0]	awaddr; 
	rand bit [1:0]	awburst;
	rand bit [2:0]	awsize;
	rand bit [2:0]	awprot;
	rand bit [7:0]	awlen; // axi4 supports [7:0]
	rand bit [1:0]	awlock; // axi4 supports 1 bit
	rand bit [7:0]	awid;
	rand bit [3:0]	awcache;
	rand bit 		awvalid;
	bit 			awready; // Ask sir how ready will go to master if the channel is unidirectional or it goes only to interconnect/bridge

	// Write data channel 
	rand bit [63:0]	wdata[]; 
	rand bit [7:0]	wid; 
	bit [7:0]		wstrb[]; // controls the byte data (if same data or updated data) in wdata
	bit 			wready; 
	bit 			wvalid; 
	bit 			wlast; 

	// Write Response channel 
	bit [1:0]	bresp; // Why not dynamic ? Because bresp has it's own seperate channel and it comes at the end of transaction - it doesn't need to be dynamic (rather it can't be dynamic) Dynamic concept is used for the signals which comes per transfer, wdata,rdata,wstrb,rresp comes each transfer so they must be dynamic.
	bit 		bready; 
	bit 		bvalid; 
	bit [7:0]	bid; 

	// Read address channel 
	rand bit [31:0]	araddr; 
	rand bit [1:0]	arburst;
	rand bit [2:0]	arsize;
	rand bit [2:0]	arprot;
	rand bit [7:0]	arlen; // axi4 supports [7:0]
	rand bit [1:0]	arlock; // axi4 supports 1 bit
	rand bit [7:0]	arid;
	rand bit [3:0]	arcache;
	rand bit 		arvalid;
	bit 			arready;

	// Read data channel 
	bit [63:0]	rdata[]; 
	bit [1:0]	rresp[]; 
	bit 		rready; 
	bit 		rvalid; 
	bit [7:0]	rid; 
	bit 		rlast; 

	int delay_cycles; // Why we need this ? 

	constraint same_ids {
		wid == awid; 
		wid == bid; 
		rid == arid;
	}

	constraint write_burst{awburst inside {0,1,2};} // 0 - fixed, 1 - INCR, 2 - WRAP
	// 3 is reserved in axi burst as it only has fixed, incr, wrap (AHB has single, incr, incr4, incr8 ..... and wrap, wrap4 and so on)

	constraint read_burst{arburst inside {0,1,2};}

	constraint awsizeee {awsize inside {0,1,2,3};} // 0 = 1 byte, 1 = 2 byte, 2 = 3 byte, 3 = 4 byte. 
	constraint arsizeee {arsize inside {0,1,2,3};}

	// We are only calculating the start address as Axi will send only the first address 
	constraint wr_start_valid_adr1 {((awburst == 2'b10 || awburst == 2'b00) && (awsize == 1)) -> awaddr%2 == 0;}
	constraint wr_start_valid_adr2 {((awburst == 2'b10 || awburst == 2'b00) && (awsize == 2)) -> awaddr%4 == 0;}
	constraint wr_start_valid_adr3 {((awburst == 2'b10 || awburst == 2'b00) && (awsize == 3)) -> awaddr%8 == 0;}

	constraint rd_start_valid_adr1 {((arburst == 2'b10 || arburst == 2'b00) && (arsize == 1)) -> araddr%2 == 0;}
	constraint rd_start_valid_adr2 {((arburst == 2'b10 || arburst == 2'b00) && (arsize == 2)) -> araddr%4 == 0;}
	constraint rd_start_valid_adr3 {((arburst == 2'b10 || arburst == 2'b00) && (arsize == 3)) -> araddr%8 == 0;}

	// Wdata is all the data in transactions so if awlen is 7 and awsize is 4 bytes then 7x4 = 28 bytes. 
	constraint wdata_total {wdata.size() == awlen+1;}  
	// Note : If awlen is 2 then 2+1 = 3 transfers. so size of wdata is wdata[3] --> wdata[0], wdata[1], wdata[2] (wdata is send for each transfer in transaction)

	function void post_randomize();
		int j=0;
		bit [31:0] start_address = awaddr; // Assigning randomized awaddr to start address 
		int no_of_bytes = 2**awsize; // int because we don't know the actual size (it can be anything based on awsize)
		int burst_length = awlen+1; // int for same reason as above, why +1 ask sir. 

		bit [31:0] aligned_address = (start_address/no_of_bytes)*no_of_bytes; // no of bytes won't cancle each other there is a bracket 
		wstrb = new[awlen+1]; // why +1 because wlen starts from 0,1,2 -- but 0 indicates 1 byte. and 1 indicates 2 and so on. so +1

		for(int i=(start_address%8); i<((aligned_address%8)+no_of_bytes); i++) begin 
			wstrb[j][i] = 1;
		end

		for(int k=1; k<burst_length; k++)begin 
			aligned_address = aligned_address + no_of_bytes;
			j++;
			for(int l=(aligned_address%8); l<((aligned_address%8)+no_of_bytes); l++) 
			wstrb[j][l] = 1;
		end
		
	endfunction

    function void do_print(uvm_printer printer);
		// Write address channel
		$display("----------------- WRITE ADDRESS CHANNEL ------------------");
       	printer.print_field("awaddr", 	this.awaddr, 	32, UVM_DEC);
       	printer.print_field("awburst", 	this.awburst, 	2, UVM_DEC);
	   	printer.print_field("awsize", 	this.awsize, 	3, UVM_DEC);
       	printer.print_field("awlen", 	this.awlen, 	8, UVM_DEC);
       	printer.print_field("awid", 	this.awid, 		8, UVM_DEC);
       	printer.print_field("awready", 	this.awready, 	1, UVM_DEC);
       	printer.print_field("awvalid", 	this.awvalid, 	1, UVM_DEC);

		// Write data channel
		$display("----------------- WRITE DATA CHANNEL ------------------");
		foreach(wdata[i]) 
	   		printer.print_field($sformatf("wdata[%0d]",i), 	this.wdata[i], 	64, UVM_DEC);
		foreach(wstrb[i])  
       		printer.print_field($sformatf("wstrb[%0d]",i), 	this.wstrb[i], 	8, UVM_DEC);
	   	printer.print_field("wid", 		this.wid, 		8, UVM_DEC);
       	printer.print_field("wready", 	this.wready, 	1, UVM_DEC);
       	printer.print_field("wvalid", 	this.wvalid, 	1, UVM_DEC);
       	printer.print_field("wlast", 	this.wlast, 	1, UVM_DEC);
		
		// Write resp channel 
		$display("----------------- WRITE RESP CHANNEL ------------------");
       	printer.print_field("bready", 	this.bready, 	1, UVM_DEC);
	   	printer.print_field("bvalid", 	this.bvalid, 	1, UVM_DEC);
       	printer.print_field("bresp", 	this.bresp, 	2, UVM_DEC);
       	printer.print_field("bid", 		this.bid, 		8, UVM_DEC);

		// Read address channel
		$display("----------------- READ ADDRESS CHANNEL ------------------");
		printer.print_field("araddr", 	this.araddr, 	32, UVM_DEC);
       	printer.print_field("arburst", 	this.arburst, 	2, UVM_DEC);
	   	printer.print_field("arsize", 	this.arsize, 	3, UVM_DEC);
       	printer.print_field("arlen", 	this.arlen, 	8, UVM_DEC);
       	printer.print_field("arid", 	this.arid, 		8, UVM_DEC);
       	printer.print_field("arready", 	this.arready, 	1, UVM_DEC);
       	printer.print_field("arvalid", 	this.arvalid, 	1, UVM_DEC);

		// Read data channel
		$display("----------------- READ DATA CHANNEL ------------------");
		foreach(rdata[i])
	   		printer.print_field($sformatf("rdata[%0d]",i), 	this.rdata[i], 	64, UVM_DEC);
		foreach(rresp[i])
       		printer.print_field($sformatf("rresp[%0d]",i), 	this.rresp[i], 	2, UVM_DEC);
	   	printer.print_field("rid", 		this.rid, 		8, UVM_DEC);
       	printer.print_field("rready", 	this.rready, 	1, UVM_DEC);
       	printer.print_field("rvalid", 	this.rvalid, 	1, UVM_DEC);
       	printer.print_field("rlast", 	this.rlast, 	1, UVM_DEC);
    endfunction
 endclass

//xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx SEQUENCE xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
//~~~~~~~~~~~~~ ahb reset seq 

class ahb_rst_seq_base extends uvm_sequence #(ahb_rst_xtn);
	`uvm_object_utils(ahb_rst_seq_base)
	`NEW_OBJ
endclass

class ahb_rst_seq extends ahb_rst_seq_base; 
	`uvm_object_utils(ahb_rst_seq)
	`NEW_OBJ

	task body();
		super.body();
		req = ahb_rst_xtn::type_id::create("req");

		start_item(); 
		assert(req.randomize() with {hresetn == 0;});
		finish_item();
	endtask
endclass

//~~~~~~~~~~~~~~ axi reset seq 

class axi_rst_seq_base extends uvm_sequence #(axi_rst_xtn);
	`uvm_object_utils(axi_rst_seq_base)
	`NEW_OBJ
endclass

class axi_rst_seq extends ahb_rst_seq_base; 
	`uvm_object_utils(axi_rst_seq)
	`NEW_OBJ

	task body();
		super.body();
		req = axi_rst_xtn::type_id::create("req");

		start_item(); 
		assert(req.randomize() with {aresetn == 0;});
		finish_item();
	endtask
endclass

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ seqs ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

//~~~~~~~~~~~~~~ axi seq 

class axi_seq_base extends uvm_sequence #(axi_xtn);
	`uvm_object_utils(axi_seq_base)
	`NEW_OBJ

	env_cfg env_cfg_h; // Why env_cfg here ? Because we need to configure the length for axi (that we do in TEST class for more control over awlen and to configure we need sequence so we get the length here using env_cfg and we assign it to temp variable)
	int temp;  // why temp ? 
endclass

class axi_seq extends axi_seq_base; // this is for fixed and incr -- ahb can accept only read or write (so we check the malfunction using this seq) --> Checking the arbitration mechanism of bridge/interconnect
	`uvm_object_utils(axi_seq)
	`NEW_OBJ

	task body();
		super.body();
		req = axi_xtn::type_id::create("req");
		if(!uvm_config_db #(env_cfg)::get(null,get_full_name(),"env_cfg",env_cfg_h))
			`uvm_fatal(get_type_name(),"Failed to get env_cfg from TEST in axi_seq")

		temp = env_cfg_h.axi_length.pop_front(); // axi_length is inside env_cfg and we will pop from this queue. 

		start_item(req);
		assert(req.randomize() with { // master is sending the transactions (all the signals that go from master to slave)
			arlen 	== temp; 
			arvalid == 1;    
			awlen 	== temp;
			awvalid == 1;
			wvalid  == 1;
			awburst inside {[0:1]};}); // why ar and aw valid are 1 here ? because both read and write is happening at the same time here
		finish_item(req);
	endtask
endclass

class axi_wr_burst_seq extends axi_seq_base;  // wrap we check here
	`uvm_object_utils(axi_wr_burst_seq)
	`NEW_OBJ

	task body();
		super.body();
		req = axi_xtn::type_id::create("req");

		if(!uvm_config_db #(env_cfg)::get(null,get_full_name(),"env_cfg",env_cfg_h))
			`uvm_fatal(get_type_name(),"Failed to get env_cfg from TEST in axi_wr_burst_seq")

		temp = env_cfg_h.axi_length.pop_front();

		start_item(req);
		assert(req.randomize() with { // master is sending the transactions (all the signals that go from master to slave)
			arlen 	== temp; // Do we need this for write ? 
			arvalid == 0;    // Why arvalid is 0 ? Because this is write burst transaction 
			awlen 	== temp; 
			awvalid == 1;
			wvalid  == 1;
			awburst == 2;});
		finish_item(req);
	endtask
endclass 


class axi_read_seq extends axi_seq_base; 
	`uvm_object_utils(axi_read_seq)
	`NEW_OBJ

	task body();
		super.body();
		req = axi_xtn::type_id::create("req");

		if(!uvm_config_db #(env_cfg)::get(null,get_full_name(),"env_cfg",env_cfg_h))
			`uvm_fatal(get_type_name(),"Failed to get env_cfg from TEST in axi_wr_burst_seq")

		temp = env_cfg_h.axi_length.pop_front();

		start_item(req);
		assert(req.randomize() with { // master is sending the transactions (all the signals that go from master to slave)
			arlen 	== temp; 
			arvalid == 1;    
			awlen 	== temp; // Do we need this in read ? 
			awvalid == 0;
			wvalid  == 0;
			asize  inside {[0:3]};
			arburst inside {[0:2]};});
		finish_item(req);
	endtask
endclass 

//----------------- AHB Sequence 
class ahb_seq_base extends uvm_sequence #(ahb_xtn);
	`uvm_object_utils(ahb_seq_base)
	`NEW_OBJ

	env_cfg env_cfg_h;
endclass 

class ahb_seq extends ahb_seq_base; 
	`uvm_object_utils(ahb_seq)
	`NEW_OBJ

	task body(); 
		super.body(); 

		if(!uvm_config_db #(env_cfg)::get(null,get_full_name(),"env_cfg",env_cfg_h))
			`uvm_fatal(get_next_item(),"Failed to get env_config from TEST in ahb_seq")
		
		repeat(2*(env_cfg_h.ahb_length.pop_front())) begin // 2* because ahb takes 2 cc to complete 1 transfer
			req = ahb_xtn::type_id::create("req");
			start_item(req);
			assert(req.randomize() with {delay_cycle == 2;}); 
			finish_item(req); 
		end
	endtask 
endclass 

class ahb_read_seq extends ahb_seq_base; 
	`uvm_object_utils(ahb_read_seq)
	`NEW_OBJ

	task body(); 
		super.body(); 

		if(!uvm_config_db #(env_cfg)::get(null,get_full_name(),"env_cfg",env_cfg_h))
			`uvm_fatal(get_next_item(),"Failed to get env_config from TEST in ahb_seq")
		
		repeat(2*(env_cfg_h.ahb_length.pop_front())) begin // 2* because ahb takes 2 cc to complete 1 transfer
			req = ahb_xtn::type_id::create("req");
			start_item(req);
			assert(req.randomize() with {delay_cycle == 2;}); 
			finish_item(req); 
		end
	endtask 
endclass 
//xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx SEQUENCERS xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ rst SEQR ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

//---------------- AXI_rst_SEQR --------------------
class axi_rst_seqr extends uvm_sequencer#(axi_rst_xtn); 
	`uvm_component_utils(axi_rst_seqr)
	`NEW_COMP
endclass 

//---------------- AHB_rst_SEQR --------------------
class ahb_rst_seqr extends uvm_sequencer#(ahb_rst_xtn); 
	`uvm_component_utils(ahb_rst_seqr)
	`NEW_COMP
endclass 

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ SEQR ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
//---------------- AXI_SEQR --------------------
class axi_seqr extends uvm_sequencer#(axi_xtn); 
	`uvm_component_utils(axi_seqr)
	`NEW_COMP
endclass 

//---------------- AHB_SEQR --------------------
class ahb_seqr extends uvm_sequencer#(ahb_xtn); 
	`uvm_component_utils(ahb_seqr)
	`NEW_COMP
endclass 


//xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx DRIVERS xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ rst_DRV ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

//---------------- AXI_rst_DRIVER -------------------- ===> AXI agents are acting as masters in out project
class axi_rst_driver extends uvm_driver #(axi_rst_xtn); 
	`uvm_component_utils(axi_rst_driver)
	`NEW_COMP

	virtual axi_rst_if vif; 
	virtual axi_if avif; 
	axi_rst_agent_cfg axi_rst_cfg;
	axi_agent_cfg axi_cfg;

	// In axi monitor we are sampling valid signals but why are we not driving ? Monitor only drives them na. so we also need to get cfg for them. 

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		if(!uvm_config_db #(axi_rst_agent_cfg)::get(this,"","axi_rst_agent_cfg",axi_rst_cfg))
			`uvm_fatal(get_type_name(),"Failed to get axi_rst_cfg from ENV in AXI_RST_MON")

		// We need aready signal - look ahb explaination it's the same
		if(!uvm_config_db #(axi_agent_cfg)::get(this,"","axi_agent_cfg",axi_cfg))
			`uvm_fatal(get_type_name(),"Failed to get axi_cfg from ENV in AXI AGENT")
	endfunction 

	function void connect_phase(uvm_phase phase);
		vif = axi_rst_cfg.vif; 
		avif = axi_cfg.vif; 
	endfunction 

	task run_phase(uvm_phase phase);
		forever begin
			seq_item_port.get_next_item(req); 
			send_to_dut(req); 
			seq_item_port.item_done();
		end		
	endtask

	task send_to_dut(axi_rst_xtn req); 
		@(vif.axi_rst_drv_cb)
		vif.axi_rst_drv_cb.aresetn <= req.aresetn; 
		repeat(2) @(vif.axi_rst_drv_cb)
		vif.axi_rst_drv_cb.aresetn <= 1; 
	endtask
endclass 

//---------------- AHB_rst_DRIVER -------------------- ===> AHB agents are acting as slaves in out project
class ahb_rst_driver extends uvm_driver #(ahb_rst_xtn); 
	`uvm_component_utils(ahb_rst_driver)
	`NEW_COMP

	virtual ahb_rst_if vif; 
	virtual ahb_if hvif; 
	ahb_rst_agent_cfg ahb_rst_cfg; 
	ahb_agent_cfg ahb_cfg; 

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		
		if(!uvm_config_db #(ahb_rst_agent_cfg)::get(this,"","ahb_rst_agent_cfg",ahb_rst_cfg))
			`uvm_fatal(get_type_name(),"Failed to get ahb_rst_cfg from ENV in AHB_RST_MON")

		// reset signal should be active till hready is asserted, so we need hready is not present in ahb reset if - to get that we need to use ahb_cfg ka vif. so from here we can get the hready. WHY not present in rst if? because in top we cannot declare same signal twice till now we never had another agent which had reset in another if - but here we do so that's why we have to get vif which holds the ready signal. (reset to not there in main if of ahb or even axi so that we can directly take from rst if) 
		if(!uvm_config_db #(ahb_agent_cfg)::get(this,"","ahb_agent_cfg",ahb_cfg))
			`uvm_fatal(get_type_name(),"Failed to get ahb cfg from ENV in AHB AGENT")
	endfunction 

	function void connect_phase(uvm_phase phase);
		hvif = ahb_cfg.vif; 
		vif = ahb_rst_cfg.vif;
	endfunction

	task run_phase(uvm_phase phase);
		forever begin 
			seq_item_port.get_next_item(req); 
			send_to_dut(req); 
			seq_item_port.item_done();
		end
	endtask

	task send_to_dut(ahb_rst_xtn req); 
		@(vif.ahb_rst_drv_cb)
		vif.ahb_rst_drv_cb.hresetn <= req.hresetn;  
		hvif.ahb_drv_cb.hready <= 1;  // To start the transfer in ahb we need to have hready high (this ready we take from main interface)
		repeat(2) @(vif.ahb_rst_drv_cb)
		vif.ahb_rst_drv_cb.hresetn <= 1; 
		hvif.ahb_drv_cb.hready <= 0; 
		repeat(2) @(vif.ahb_rst_drv_cb);
	endtask
endclass 

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ DRV ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

//---------------- AXI_DRIVER --------------------
class axi_driver extends uvm_driver #(axi_xtn); 
	`uvm_component_utils(axi_driver)
	`NEW_COMP

	virtual axi_if vif; 
	axi_agent_cfg axi_cfg; 

	axi_xtn q_aw[$], q_w[$], q_b[$], q_ar[$], q_r[$];

	// This 5 semaphores are used for synchronization between channels 
	semaphore	sem_aw	= new(1); 
	semaphore	sem_w	= new(); 
	semaphore	sem_b	= new(); 

	semaphore	sem_ar	= new(1);
	semaphore	sem_r	= new(); 

	// Used when outstanding transactions are given - In T1 - write data channel might be overridden becasue address phase is only 1 cycle long but data phase can take many cycles due to multiple transfers in transaction, by then T2 is given by master (outstanding) which can override the Write data channel to avoid that we make use of this 3 semaphores (one for write data channel, one for read data and one for write resp)
	semaphore	sem_w_do_not_override	= new(1); // This will stop the next transaction from overriding write data
	semaphore	sem_b_do_not_override	= new(1);
	semaphore	sem_r_do_not_override	= new(1);

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		if(!uvm_config_db #(axi_agent_cfg)::get(this,"","axi_agent_cfg",axi_cfg))
			`uvm_fatal(get_type_name(),"Failed to get axi_cfg from ENV in AXI AGENT")
		
	endfunction 

	function void connect_phase(uvm_phase phase);
		vif = axi_cfg.vif; 
	endfunction 

	task run_phase(uvm_phase phase); 
		forever begin
			seq_item_port.get_next_item(req);
			send_to_dut(req); 
			seq_item_port.item_done(); 
		end
	endtask	

	task send_to_dut(axi_xtn xtn); 
		q_aw.push_back(xtn);
		q_w.push_back(xtn);
		q_b.push_back(xtn);
		q_ar.push_back(xtn);
		q_r.push_back(xtn);

		fork
			begin 
				sem_aw.get(1);
				write_address_channel(q_aw.pop_front()); // T1 completes for address and T2 starts 
				sem_w.put(1); // this will get the key 
				sem_aw.put(1); 
			end
			begin 
				sem_w_do_not_override.get(1); // This is always on for first transaction - Once this key used - this sem is empty unless put again
				sem_w.get(1); // This we get after write address completes 
				write_data_channel(q_w.pop_front()); // Run 
				sem_b.put(1);
				sem_w_do_not_override.put(1); // This will put the key back to write address semaphore
			end
			begin 
				sem_b_do_not_override.get(1); // why we need this one ? Feels redundant -- In axi 3 response can come early ?? How ask sir
				sem_b.get(1);
				write_response_channel(q_b.pop_front()); 
				sem_b_do_not_override.get(1);
			end
			begin 
				sem_ar.get(1);
				read_address_channel(q_ar.pop_front()); 
				sem_r.put(1);
				sem_ar.get(1);
			end
			begin 
				sem_r_do_not_override.get(1); 
				sem_r.get(1);
				read_data_channel(q_r.pop_front()); 
				sem_r_do_not_override.put(1);
			end
		join_any // Why join_any --> Because we want write address to happen first then only everything should run in bg
	endtask 

	task write_address_channel(axi_xtn xtn); 
		@(vif.axi_drv_cb) begin 
			vif.axi_drv_cb.awaddr  <= xtn.awaddr;
			vif.axi_drv_cb.awburst <= xtn.awburst;
			vif.axi_drv_cb.awsize  <= xtn.awsize;
			vif.axi_drv_cb.awlen   <= xtn.awlen;
			vif.axi_drv_cb.awid    <= xtn.awid;
			vif.axi_drv_cb.awvalid <= xtn.awvalid;

			wait(!vif.axi_drv_cb.awready) // we are not driving the ready but we are waiting for the slave to make ready high which master can check using interface
				@(vif.axi_drv_cb)
			vif.axi_drv_cb.awvalid <= 0; // Once we get the ready from the slave - master will stop valid

			repeat(xtn.delay_cycles) // why are we waiting for this ? what is this in the first place. --> Just some extra delay to check if master waits for few cycle then will slave (bridge) work properly still ? We can remove this still bridge should work so we check both. 
				@(vif.axi_drv_cb);
		end
	endtask

	task write_data_channel(axi_xtn xtn); // xtn holds whole transaction object of axi transaction
		@(vif.axi_drv_cb) begin 
			foreach(xtn.wdata[i]) begin // for each transfer --> Why we are not using awlen+1 here ? This is also dependent on length right ? and here who will calculate the next address slave ? that's what sir said, but how master will know how many data transfers master have to send ? --> This we are doing in test, we set the length for write data transfer and ahb write data transfer using axi_length and ahb_length variables. then we get the length in sequence and then we set the length there so we don't need to do it here for write. but for read we do it. 
				vif.axi_drv_cb.wid    <= xtn.wid;
				vif.axi_drv_cb.wdata  <= xtn.wdata[i];   
				vif.axi_drv_cb.wstrb  <= xtn.wstrb[i];
				vif.axi_drv_cb.wvalid <= xtn.wvalid;

				if(i == xtn.awlen)
					vif.axi_drv_cb.wlast  <= 1; 
				else 
					vif.axi_drv_cb.wlast  <= 0; 

				wait(!vif.axi_drv_cb.wready) 
					@(vif.axi_drv_cb)
				vif.axi_drv_cb.wvalid <= 0; // Once master gets wready from slave it makes valid low
				vif.axi_drv_cb.wlast <= 0; // Once master gets wready from slave it makes wlast low ?

				repeat(xtn.delay_cycles) // why are we waiting for this ? what is this in the first place. 
				@(vif.axi_drv_cb);
			end
		end
	endtask

	task write_response_channel(axi_xtn xtn); // master sends ready high before slave responds
		@(vif.axi_drv_cb) begin 
			vif.axi_drv_cb.bready	<= 1;   // How the destination(master) will send the ready to source(slave)  ???? ask sir
			// I think master is not sending but it is just making it high - and then slave can check using interface
			wait(!vif.axi_drv_cb.bvalid) 
				@(vif.axi_drv_cb)
			vif.axi_drv_cb.bready	<= 0;  
			
			repeat(xtn.delay_cycles) // why are we waiting for this ? what is this in the first place. 
				@(vif.axi_drv_cb);
		end
	endtask 


	task read_address_channel(axi_xtn xtn);
		@(vif.axi_drv_cb) begin 
			vif.axi_drv_cb.araddr	<= xtn.araddr; 
			vif.axi_drv_cb.arburst  <= xtn.arburst;
			vif.axi_drv_cb.arsize  	<= xtn.arsize;
			vif.axi_drv_cb.arlen  	<= xtn.arlen;
			vif.axi_drv_cb.arid  	<= xtn.arid;
			vif.axi_drv_cb.arvalid  <= xtn.arvalid;

			wait(!vif.axi_drv_cb.arready) 
				@(vif.axi_drv_cb)
			vif.axi_drv_cb.arvalid  <= 0;
			
			repeat(xtn.delay_cycles) // why are we waiting for this ? what is this in the first place. 
				@(vif.axi_drv_cb);
		end
	endtask 

	task read_data_channel(axi_xtn xtn); // Whatever master sends that only comes here on axi side
		@(vif.axi_drv_cb) begin 
			repeat(vif.axi_drv_cb.arlen+1) begin  // why arlen we are taking in read data channel ?? In axi based on len we know how many transfers but in ahb we know no of packets based on burst like incr4 or 8 or wrap4 and so on. 
				@(vif.axi_drv_cb)  // We want to read the no data packets based on the addressses slave have generated (so arlen decides the no of packets - and slave will use arlen to generate addresses for no of packets) - based on arlen only interconnect/bridge will calculate next addresses of slave. 
				vif.axi_drv_cb.rready	<= 1; 

				wait(!vif.axi_drv_cb.rvalid) 
					@(vif.axi_drv_cb)
				vif.axi_drv_cb.rready	<= 0;  // check where we are getting this data from dut ? in monitor ? 

				repeat(xtn.delay_cycles) // why are we waiting for this ? what is this in the first place. 
					@(vif.axi_drv_cb);
			end
		end
	endtask
endclass 

//---------------- AHB_DRIVER --------------------
class ahb_driver extends uvm_driver; 
	`uvm_component_utils(ahb_driver)
	`NEW_COMP

	virtual ahb_if vif; 
	ahb_agent_cfg ahb_cfg; 

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		
		if(!uvm_config_db #(ahb_agent_cfg)::get(this,"","ahb_agent_cfg",ahb_cfg))
			`uvm_fatal(get_type_name(),"Failed to get ahb cfg from ENV in AHB AGENT")

	endfunction 

	function void connect_phase(uvm_phase phase);
		vif = ahb_cfg.vif; 
	endfunction

	task run_phase(uvm_phase phase); 
		forever begin 
			seq_item_port.get_next_item(req); 
			send_to_dut(req); 
			seq_item_port.item_done(); 
		end
	endtask 

	task send_to_dut(ahb_xtn xtn); 
		@(vif.ahb_drv_cb) begin
		vif.ahb_drv_cb.hmaster <= 4'b0; // Only 1 master (which is brigde)
			if(xtn.resp == 0) begin // Okay with no wait state
				if(vif.ahb_drv_cb.hwrite) begin
					vif.ahb_drv_cb.hready <= 1; // Because 1 transfer takes 2 cycle to complete in AHB (address + data phase)
					vif.ahb_drv_cb.hresp  <= 0; 
					@(vif.ahb_drv_cb) 
					vif.ahb_drv_cb.hready <= 1; // we send 2 times ready and response to master
					vif.ahb_drv_cb.hresp  <= 0;
				end
				else if(vif.ahb_drv_cb.hwrite == 0) begin
					vif.ahb_drv_cb.hready <= 1; // Here only once bcoz it's read operation and there will be only addr phase incoming no data pahse
					vif.ahb_drv_cb.hresp  <= 0; 
					vif.ahb_drv_cb.hrdata <= xtn.hrdata; // send the data to master (This is AHB slave - master requested read so we send data to master when master writes we only send hready and hresp to master)
					@(vif.ahb_drv_cb); // Go to next cycle
				end
			end
			else if(xtn.resp == 1) begin // Okay with wait state
				if(vif.ahb_drv_cb.hwrite) begin
					vif.ahb_drv_cb.hready <= 1'b0; // to make it behave as wait state
					vif.ahb_drv_cb.hresp  <= 2'b00; // don't need to send response (as ready is not high anyways but still we can send)
					repeat(xtn.delay_cycle)
						@(vif.ahb_drv_cb);
					@(vif.ahb_drv_cb);
					vif.ahb_drv_cb.hready <= 1'b1; // Address phase
					vif.ahb_drv_cb.hresp  <= 2'b00;
					@(vif.ahb_drv_cb);
					vif.ahb_drv_cb.hready <= 1'b1; // Data Phase
					vif.ahb_drv_cb.hresp  <= 2'b00;

					@(vif.ahb_drv_cb);
					vif.ahb_drv_cb.hready <= 1'b0; // again ready 0 to add wait state before moving to next transfer
				end
				else if(vif.ahb_drv_cb.hwrite == 0) begin
					vif.ahb_drv_cb.hready <= 1'b0; // to make it behave as wait state
					vif.ahb_drv_cb.hresp  <= 2'b00; // Even if slave ready or not it has to send the response to master (mandetory)
					repeat(xtn.delay_cycle)
						@(vif.ahb_drv_cb);

					@(vif.ahb_drv_cb);
					vif.ahb_drv_cb.hready <= 1'b1; // Address phase
					vif.ahb_drv_cb.hresp  <= 2'b00;
					vif.ahb_drv_cb.hrdata <= xtn.hrdata; // Send the data to master -- sir is sending data 2 times i think it is wrong or copy paste mistake confirm with sir why ?


					@(vif.ahb_drv_cb);
					vif.ahb_drv_cb.hready <= 1'b0; // again ready 0 to add wait state before moving to next transfer
				end
			end
			else if(xtn.resp == 2) begin // Error 
				if(vif.ahb_drv_cb.hwrite) begin 
					@(vif.ahb_drv_cb) //==========> Why are we moving to next cycle ? 
					if(vif.ahb_drv_cb.htrans == 2'b10) begin // 00 - idle, 01 - busy, 10 - non seq, 11 - seq (Why are we terminating tranfer here ? If there is error even is sequential the transfer should be terminated right ?)
						vif.ahb_drv_cb.hready <= 1'b0; // Address phase - Terminate the address phase (if error so hready = 0)
						vif.ahb_drv_cb.hresp  <= 2'b01; // Error response
						@(vif.ahb_drv_cb); 
						vif.ahb_drv_cb.hready <= 1'b1; // Ready high - terminate the transfer (if ready not high then error response won't be accepted by master ????? check with sir)
						vif.ahb_drv_cb.hresp  <= 2'b01; // Error response

						@(vif.ahb_drv_cb); 
						vif.ahb_drv_cb.hready <= 0; 
					end

					else if(vif.ahb_drv_cb.htrans == 2'b11) begin // Why will we accept if sequential (It can also be terminated if error)
						vif.ahb_drv_cb.hready <= 1'b1; // Address phase 
						vif.ahb_drv_cb.hresp  <= 2'b00; // send okay (we are accepting but why ? ask sir)
						@(vif.ahb_drv_cb); 
						vif.ahb_drv_cb.hready <= 1'b1; // Data phase 
						vif.ahb_drv_cb.hresp  <= 2'b00;

						@(vif.ahb_drv_cb); 
						vif.ahb_drv_cb.hready <= 1'b0; // Why we ready 0 after accepting data from master ? How to decide when to use this ?
					end
				end

				else if(vif.ahb_drv_cb.hwrite == 0) begin 
					@(vif.ahb_drv_cb)
					if(vif.ahb_drv_cb.htrans == 2'b10) begin // 00 - idle, 01 - busy, 10 - non seq, 11 - seq (Why are we terminating tranfer here ? If there is error even is sequential the transfer should be terminated right ?)
						vif.ahb_drv_cb.hready <= 1'b0; // Address phase - Terminate the address phase (if error so hready = 0)
						vif.ahb_drv_cb.hresp  <= 2'b01; // Error response
						@(vif.ahb_drv_cb); 
						vif.ahb_drv_cb.hready <= 1'b1; // Ready high - terminate the transfer (if ready not high then error response won't be accepted by master ????? check with sir)
						vif.ahb_drv_cb.hresp  <= 2'b01; // Error response

						@(vif.ahb_drv_cb); 
						vif.ahb_drv_cb.hready <= 0; 
					end

					else if(vif.ahb_drv_cb.htrans == 2'b11) begin // Why will we accept if sequential (It can also be terminated if error)
						vif.ahb_drv_cb.hready <= 1'b1; // Address phase 
						vif.ahb_drv_cb.hresp  <= 2'b00; // send okay (we are accepting but why ? ask sir)
						vif.ahb_drv_cb.hresp  <= xtn.hrdata; // send data to master if sequential transfer
						
						@(vif.ahb_drv_cb); 
						vif.ahb_drv_cb.hready <= 1'b0; // Why we ready 0 after accepting data from master ? How to decide when to use this ?
					end
				end
			end
		end
	endtask
endclass 

//xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx MONITORS xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ rst_MON ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

//---------------- AXI_rst_MONITOR --------------------
class axi_rst_monitor extends uvm_monitor; 
	`uvm_component_utils(axi_rst_monitor)
	`NEW_COMP

	virtual axi_rst_if vif; 
	axi_rst_agent_cfg axi_rst_cfg;

	virtual axi_if avif; 
	axi_agent_cfg axi_cfg;

	axi_rst_xtn axi_xtn; 

	uvm_analysis_port #(axi_rst_xtn) axi_rst_mon_port; 

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		axi_rst_mon_port = new("axi_rst_mon_port",this);

		if(!uvm_config_db #(axi_rst_agent_cfg)::get(this,"","axi_rst_agent_cfg",axi_rst_cfg))
			`uvm_fatal(get_type_name(),"Failed to get axi_rst_cfg from ENV in AXI_RST_MON")

		if(!uvm_config_db #(axi_agent_cfg)::get(this,"","axi_agent_cfg",axi_cfg))
			`uvm_fatal(get_type_name(),"Failed to get axi_cfg from ENV in AXI AGENT")
	endfunction 

	function void connect_phase(uvm_phase phase);
		vif = axi_rst_cfg.vif;
		avif = axi_cfg.vif; 
	endfunction 

	task run_phase(uvm_phase phase);
		forever begin 
			collect(); 
		end
	endtask

	task collect(); 
		axi_xtn = axi_rst_xtn::type_id::create("axi_xtn",this);

		wait(!vif.axi_rst_mon_cb.aresetn)
			@(vif.axi_rst_mon)

		axi_xtn.aresetn 	= vif.axi_rst_mon_cb.aresetn;
		axi_xtn.bvalid		= vif.axi_rst_mon_cb.bvalid;  //
		axi_xtn.rvalid	 	= vif.axi_rst_mon_cb.rvalid;

		axi_rst_mon_port.write(axi_xtn);
	endtask
endclass 

//---------------- AHB_rst_MONITOR --------------------
class ahb_rst_monitor extends uvm_monitor; 
	`uvm_component_utils(ahb_rst_monitor)
	`NEW_COMP

	virtual ahb_rst_if vif; 
	virtual ahb_if hvif; 

	ahb_rst_agent_cfg ahb_rst_cfg; 
	ahb_agent_cfg ahb_cfg; 

	ahb_rst_xtn ahb_xtn; 
	uvm_analysis_port #(ahb_rst_xtn) ahb_rst_mon_port;

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		ahb_rst_mon_port = new("ahb_rst_mon_port",this);

		if(!uvm_config_db #(ahb_rst_agent_cfg)::get(this,"","ahb_rst_agent_cfg",ahb_rst_cfg))
			`uvm_fatal(get_type_name(),"Failed to get ahb_rst_cfg from ENV in AHB_RST_MON")

		if(!uvm_config_db #(ahb_agent_cfg)::get(this,"","ahb_agent_cfg",ahb_cfg))
			`uvm_fatal(get_type_name(),"Failed to get ahb cfg from ENV in AHB AGENT")
	endfunction 

	function void connect_phase(uvm_phase phase);
		vif = ahb_rst_cfg.vif;
		hvif = ahb_cfg.vif;
	endfunction

	task run_phase(uvm_phase phase);
		forever begin 
			collect(); 
		end
	endtask

	task collect(); 
		ahb_xtn = ahb_rst_xtn::type_id::create("ahb_xtn");

		wait(!vif.ahb_rst_mon_cb.hresetn)
			@(vif.ahb_rst_mon_cb)

		ahb_xtn.hresetn = vif.ahb_rst_mon_cb.hresetn; // Why we are collecting hready in ahb_mon
		ahb_xtn.htrans  = vif.ahb_rst_mon_cb.htrans; // Why are we not driving this ? What is the use of this ?

		ahb_rst_mon_port.write(ahb_xtn); // Send to sb
	endtask
endclass 

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ MON ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

//---------------- AXI_MONITOR --------------------
class axi_monitor extends uvm_monitor; 
	`uvm_component_utils(axi_monitor)
	`NEW_COMP

	virtual axi_if vif; 
	axi_agent_cfg axi_cfg; 

	axi_xtn xtn1, axi_xtn1, axi_xtn2, axi_xtn3, axi_xtn4, axi_wdata_xtn, axi_rdata_xtn; 
	axi_xtn q_w[$], q_r[$]; // one for write, one for read

	uvm_analysis_port #(axi_xtn) axi_mon_port; 
	uvm_analysis_port #(axi_xtn) axi_wdata_mon_port; 
	uvm_analysis_port #(axi_xtn) axi_rdata_mon_port; 

	// This 5 semaphores are used for synchronization between channels 
	semaphore	sem_aw	= new(1); 
	semaphore	sem_w	= new(); 
	semaphore	sem_b	= new(); 

	semaphore	sem_ar	= new(1);
	semaphore	sem_r	= new(); 

	// Used to control outstanding transactions 
	semaphore	sem_w_do_not_override	= new(1); 
	semaphore	sem_b_do_not_override	= new(1);
	semaphore	sem_r_do_not_override	= new(1);

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		axi_mon_port	= new("axi_mon_port",this);
		axi_wdata_mon_port		= new("axi_wdata_mon_port",this); 
		axi_rdata_mon_port		= new("axi_rdata_mon_port",this);

		if(!uvm_config_db #(axi_agent_cfg)::get(this,"","axi_agent_cfg",axi_cfg))
			`uvm_fatal(get_type_name(),"Failed to get axi_cfg from ENV in AXI AGENT")

	endfunction 

	function void connect_phase(uvm_phase phase);
		vif = axi_cfg.vif; 
	endfunction 

	task run_phase(uvm_phase phase);
		forever begin
			collect_axi_data(); 
		end
	endtask 

	task collect_axi_data(); 
		xtn1 = axi_xtn::type_id::create("xtn1"); 

		fork
			begin 
				sem_aw.get(1); 
				write_address_channel(); // Why we don't have anything on this channel ? 
				sem_w.put(1);
				sem_aw.put(1);
			end
			begin 
				sem_w_do_not_override.get(1); 
				sem_w.get(1); 
				write_data_channel(q_w.pop_front());
				sem_b.put(1);
				sem_w_do_not_override.put(1); 
			end
			begin 
				sem_b.get(1); 
				write_response_channel(q_w.pop_front());
			end
			begin 
				sem_ar.get(1); 
				read_address_channel();
				sem_r.put(1);
				sem_ar.put(1); 
			end
			begin 
				sem_r_do_not_override.get(1); 
				sem_r.get(1); 
				read_data_channel(q_r.pop_front());
				sem_r_do_not_override.get(1); 
			end
		join_any
	endtask 

	task write_address_channel(); 
		wait(vif.axi_mon_cb.awvalid && vif.axi_mon_cb.awready) // awready to slave se aayega - valid to master se jayega. 
			xtn1.awaddr		=	vif.axi_mon_cb.awaddr; 
			xtn1.awburst	=	vif.axi_mon_cb.awburst; 
			xtn1.awsize		=	vif.axi_mon_cb.awsize; 
			xtn1.awlen		=	vif.axi_mon_cb.awlen;
			xtn1.awid		=	vif.axi_mon_cb.awid;
			xtn1.awvalid	=	vif.axi_mon_cb.awvalid;
			xtn1.awready 	=	vif.axi_mon_cb.awready; // awready is asserted by axi slave(bridge), we sample it from interface as our bridge is DUT but we don't drive it back to master because we only need to check if slave is ready but to compare if the ready is asserted when master sent valid - so we need to sample and compare in scoreboard. 

			q_w.push_back(xtn1); // We are pushing addresses for write transaction here, and then we pop it in write data channel becasue based on address only write data will be sent (kitna transfers and all info will be in address channel) to slave so to verify that we do this. 
			@(vif.axi_mon_cb); // Don't we need to write this to scoreboard ? 
	endtask

	task write_data_channel(axi_xtn xtn); // now this is getting all the address channel data
		axi_xtn1 = axi_xtn::type_id::create("axi_xtn1"); // we are using another object because when we pass the address channel data to data channel till then everything is fine, but the issue comes when there are outstanding transactions, that time while data channel is running {New transaction can start - overriding the previous object data so we need seperate object for it} plus we are keeping seperate object for seperate channel so there will be no overriding of data and no loss of information. 
		
		axi_xtn1 = xtn; // why can't we directly use xtn ? ==> Because as i said above address phase can start before data phase is over causing overriding and loss of info - so we make the shallow copy of the address info and now even if new xtn comes we still got previous info while new object is created using same handle name which stores new transaction data. 

		axi_xtn1.wdata = new[axi_xtn1.awlen+1]; // Wdata is dynamic so we assign len to it so based on transfers we can verify in sb
		axi_xtn1.wstrb = new[axi_xtn1.awlen+1]; 

		foreach(axi_xtn1.wdata[i]) begin 
			axi_wdata_xtn = axi_xtn::type_id::create("axi_wdata_xtn"); // we create new object for data seperately so that we can compare data in scoreboard. 
				wait(vif.axi_mon_cb.wvalid && vif.axi_mon_cb.wready)

				xtn1.wready			= vif.axi_mon_cb.wready;  // Does xtn1 hold all the control signals information ? 
				xtn1.wid			= vif.axi_mon_cb.wid;  //we store it in xtn1 because we want to compare ID's ? So to make access easy we are doing this ? 
				axi_xtn1.wvalid		= vif.axi_mon_cb.wvalid; 
				axi_xtn1.wdata[i]	= vif.axi_mon_cb.wdata; 
				axi_xtn1.wstrb[i]	= vif.axi_mon_cb.wstrb; // Interface signals are not dynamic

				// We are taking this because we want to compare axi write data with ahb received data to check whether they match in sb. 
				foreach(axi_xtn1.wstrb[i]) begin 
					axi_wdata_xtn.temp_wdata[7:0]	= axi_xtn1.wstrb[i][0] ? vif.axi_mon_cb.wdata[7:0] : 0; 
					axi_wdata_xtn.temp_wdata[15:8]	= axi_xtn1.wstrb[i][1] ? vif.axi_mon_cb.wdata[15:8] : 0; 
					axi_wdata_xtn.temp_wdata[23:16]	= axi_xtn1.wstrb[i][2] ? vif.axi_mon_cb.wdata[23:16] : 0; 
					axi_wdata_xtn.temp_wdata[31:24]	= axi_xtn1.wstrb[i][3] ? vif.axi_mon_cb.wdata[31:24] : 0; 
					axi_wdata_xtn.temp_wdata[39:32]	= axi_xtn1.wstrb[i][4] ? vif.axi_mon_cb.wdata[39:32] : 0; 
					axi_wdata_xtn.temp_wdata[47:40]	= axi_xtn1.wstrb[i][5] ? vif.axi_mon_cb.wdata[47:40] : 0; 
					axi_wdata_xtn.temp_wdata[55:48]	= axi_xtn1.wstrb[i][6] ? vif.axi_mon_cb.wdata[55:48] : 0; 
					axi_wdata_xtn.temp_wdata[63:56]	= axi_xtn1.wstrb[i][7] ? vif.axi_mon_cb.wdata[63:56] : 0; 
				end
				
				if(i == (axi_xtn1.wdata.size() - 1)) begin // When wdata[n-1] that is out last data transfer so we send last (-1 because we count from 0 to n-1)
					axi_xtn1.wlast	= vif.axi_mon_cb.wlast; 
				end
				@(vif.axi_drv_cb);
				axi_wdata_mon_port.write(axi_wdata_xtn); // we are not sending other write signals to sb because we want to compare whether only the data we drove is correct. 
		end
		q_w.push_back(axi_xtn1); // push into the queue of write so now this will be passed to response and it can use address info as well as data channel info as resp is dependent on this two
	endtask

	task write_response_channel(axi_xtn xtn); // getting write data info
		axi_xtn2 = axi_xtn::type_id::create("axi_xtn2"); // New object to keep this channel seperate, because if we use write data channel object - that might be overriden with new info we don't want that 
		axi_xtn2 = xtn; // we store write data info here so we can use it further - can't use xtn directly as it might get overridden if new xtn started

		wait(vif.axi_mon_cb.bvalid && vif.axi_mon_cb.bready)
		xtn1.bvalid		= vif.axi_mon_cb.bvalid; // why are wo doing this ? this time we are not taking bid ? so it's now about id - to be same ? 
		xtn1.bready		= vif.axi_mon_cb.bready; 

		axi_xtn2.bvalid	= vif.axi_mon_cb.bvalid; 
		axi_xtn2.bresp	= vif.axi_mon_cb.bresp; 
		axi_xtn2.bid	= vif.axi_mon_cb.bid; 

		axi_mon_port.write(axi_xtn2); // now if we see, we don't push to queue because nothing is dependent on resp channel info
		@(vif.axi_mon_cb);
	endtask 


	task read_address_channel();
		
		axi_xtn3 = axi_xtn::type_id::create("axi_xtn3"); // seperate channel for read address, nothing related to write here so this is completely new start
		@(vif.axi_mon_cb) // clk event

		wait(vif.axi_mon_cb.arready && vif.axi_mon_cb.arvalid) 
		axi_xtn3.araddr		= vif.axi_mon_cb.araddr; 		
		axi_xtn3.arburst	= vif.axi_mon_cb.arburst;		
		axi_xtn3.arsize		= vif.axi_mon_cb.arsize;		
		axi_xtn3.arlen		= vif.axi_mon_cb.arlen;		
		axi_xtn3.arid		= vif.axi_mon_cb.arid;		
		axi_xtn3.arvalid	= vif.axi_mon_cb.arvalid;	

		q_r.push_back(axi_xtn3); // push to read related queue
		@(vif.axi_mon_cb);
	endtask 

	task read_data_channel(axi_xtn xtn); // This channel get the address info from queue in xtn
		bit a; 

		axi_xtn4 = axi_xtn::type_id::create("axi_xtn4"); // new object - for copying address into it so we can use it in this channel and then also storing data into it.
		axi_xtn4 = xtn; 
		axi_xtn4.rdata = new[axi_xtn4.awlen + 1];

		foreach(axi_xtn4.rdata[i]) begin
			wait(vif.axi_mon_cb.rready && vif.axi_mon_cb.rvalid)
			axi_rdata_xtn 	= axi_xtn::type_id::create("axi_rdata_xtn"); // new object for data so we can compare it in sb - ahb write and axi read like that. 
			
			axi_xtn4.rid		= vif.axi_mon_cb.rid; // Whatever master sends that only comes here on axi side
			axi_xtn4.rready		= vif.axi_mon_cb.rready;
			axi_xtn4.rvalid		= vif.axi_mon_cb.rvalid;
			axi_xtn4.rdata[i]	= vif.axi_mon_cb.rdata;
			axi_xtn4.rresp[i]	= vif.axi_mon_cb.rresp;

			axi_rdata_xtn.temp_rdata = vif.axi_mon_cb.rdata; // slave will send the proper data, in master we just want to accept it. Read side doesn't have strobe so master cannot select which data to read. 

			if(i == (axi_xtn4.rdata.size() - 1)) begin 
				axi_xtn4.rlast = vif.axi_mon_cb.rlast; 
				a = vif.axi_mon_cb.rlast; // Why are we doing this one ? 
			end

			@(vif.axi_mon_cb)
			axi_rdata_mon_port.write(axi_rdata_xtn);
		end
		axi_mon_port.write(axi_xtn4); // we did not do this for write data -- because we are doing that in write response, if you see we are assigning the xtn to axi_xtn2 in "write response" that axi_xtn2 holds write address, write data and write resp ka info all together and that we are sending to scoreboard. so that is why we didn't do it in write data channel. (so we are sending 3 times to sb - 2 times from data ports and 2 time from non_data(non data once for write and once for read))
	endtask
endclass 

//---------------- AHB_MONITOR --------------------
class ahb_monitor extends uvm_monitor; 
	`uvm_component_utils(ahb_monitor)
	`NEW_COMP

	virtual ahb_if vif; 
	ahb_agent_cfg ahb_cfg; 
	ahb_xtn ahb_mon_xtn; 

	uvm_analysis_port #(ahb_xtn) ahb_mon_port; 

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		ahb_mon_port = new("ahb_mon_port",this);

		if(!uvm_config_db #(ahb_agent_cfg)::get(this,"","ahb_agent_cfg",ahb_cfg))
			`uvm_fatal(get_type_name(),"Failed to get ahb cfg from ENV in AHB AGENT")

	endfunction 

	function void connect_phase(uvm_phase phase);
		vif = ahb_cfg.vif; 
	endfunction 

	task run_phase(uvm_phase phase); 
		forever begin
			collect_ahb_data(); 
		end
	endtask 

	task collect_ahb_data(); 
		ahb_mon_xtn = ahb_xtn::type_id::create("ahb_mon_xtn"); 

		// Note : If the bridge is invloved in ahb transactions that time bridge will always provide ahb transaction as non sequential even in burst mode. Non seq then seq only works when ahb master and ahb slave are communicating not when axi to ahb is there. 

		while(!(vif.ahb_mon_cb.hready && vif.ahb_mon_cb.htrans == 2'b10)) // As bridge will always convert axi burst to ahb burst but it will always send non seq transfer means only single transfer (if axi sent 10 transfer burst then then bridge will send to ahb slave 10 single transfers which are non_seq - there will be no seq)
			@(vif.ahb_mon_cb); 

		ahb_mon_xtn.haddr 	=	vif.ahb_mon_cb.haddr;
		ahb_mon_xtn.hready	=	vif.ahb_mon_cb.hready;
		ahb_mon_xtn.hsize 	=	vif.ahb_mon_cb.hsize;
		ahb_mon_xtn.htrans 	=	vif.ahb_mon_cb.htrans;
		ahb_mon_xtn.hresp 	=	vif.ahb_mon_cb.hresp;
		ahb_mon_xtn.hburst 	=	vif.ahb_mon_cb.hburst;
		ahb_mon_xtn.hwrite 	=	vif.ahb_mon_cb.hwrite;

		if(ahb_mon_xtn.hwrite) begin 
			wait(vif.ahb_mon_cb.hready);
			@(vif.ahb_mon_cb); // Why this delay ? 
			ahb_mon_xtn.hwdata = vif.ahb_mon_cb.hwdata; 
			ahb_mon_port.write(ahb_mon_xtn);
		end
		else begin 
			wait(vif.ahb_mon_cb.hready);
			@(vif.ahb_mon_cb);
			ahb_mon_xtn.hrdata = vif.ahb_mon_cb.hrdata; 
			ahb_mon_port.write(ahb_mon_xtn);
		end
		`uvm_info(get_type_name(),$sformatf("Sampled Data at time :%0t\n%p",ahb_mon_xtn.sprint()),UVM_LOW)
	endtask 
endclass 

//xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx AGENTS xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ rst AGENT ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

//---------------- AXI_rst_AGENT --------------------
class axi_rst_agent extends uvm_agent; 
    `uvm_component_utils(axi_rst_agent)
	`NEW_COMP

	axi_rst_agent_cfg axi_rst_cfg;

	axi_rst_seqr 		axi_rst_seqr_h; 
	axi_rst_driver 	axi_rst_driver_h; 
	axi_rst_monitor 	axi_rst_monitor_h; 

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		if(!uvm_config_db #(axi_rst_agent_cfg)::get(this,"","axi_rst_agent_cfg",axi_rst_cfg))
			`uvm_fatal(get_type_name(),"Failed to get axi rst cfg from ENV in AXI RST AGENT")

		axi_rst_monitor_h 	= axi_rst_monitor::type_id::create("axi_rst_monitor_h",this);

		if(axi_rst_cfg.is_active == UVM_ACTIVE) begin 
			axi_rst_seqr_h 	= axi_rst_seqr::type_id::create("axi_rst_seqr_h",this);
			axi_rst_driver_h 	= axi_rst_driver::type_id::create("axi_rst_driver_h",this);
		end
	endfunction 

	function void connect_phase(uvm_phase phase);
		if(axi_rst_cfg.is_active == UVM_ACTIVE) begin 
			axi_rst_driver_h.seq_item_port.connect(axi_rst_seqr_h.seq_item_export);
		end
	endfunction 	
endclass 


//---------------- AHB_rst_AGENT --------------------
class ahb_rst_agent extends uvm_agent; 
    `uvm_component_utils(ahb_rst_agent)
	`NEW_COMP

	ahb_rst_agent_cfg ahb_rst_cfg;

	ahb_rst_seqr 		ahb_rst_seqr_h; 
	ahb_rst_driver 		ahb_rst_driver_h; 
	ahb_rst_monitor 	ahb_rst_monitor_h; 

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		if(!uvm_config_db #(ahb_rst_agent_cfg)::get(this,"","ahb_rst_agent_cfg",ahb_rst_cfg))
			`uvm_fatal(get_type_name(),"Failed to get ahb rst cfg from ENV in AHB RST AGENT")
		
		ahb_rst_monitor_h 	= ahb_rst_monitor::type_id::create("ahb_rst_monitor_h",this);

		if(ahb_rst_cfg.is_active == UVM_ACTIVE) begin 
			ahb_rst_seqr_h 		= ahb_rst_seqr::type_id::create("ahb_rst_seqr_h",this);
			ahb_rst_driver_h 	= ahb_rst_driver::type_id::create("ahb_rst_driver_h",this);
		end
	endfunction

	function void connect_phase(uvm_phase phase);
		if(ahb_rst_cfg.is_active == UVM_ACTIVE) begin 
			ahb_rst_driver_h.seq_item_port.connect(ahb_rst_seqr_h.seq_item_export);
		end
	endfunction 
endclass 

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ AGENT ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
//---------------- AXI_AGENT --------------------
class axi_agent extends uvm_agent; 
    `uvm_component_utils(axi_agent)
	`NEW_COMP

	axi_agent_cfg axi_cfg; 

	axi_seqr 	axi_seqr_h; 
	axi_driver 	axi_driver_h; 
	axi_monitor axi_monitor_h; 

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		
		if(!uvm_config_db #(axi_agent_cfg)::get(this,"","axi_agent_cfg",axi_cfg))
			`uvm_fatal(get_type_name(),"Failed to get axi cfg from ENV in AXI AGENT")
		
		axi_monitor_h 	= axi_monitor::type_id::create("axi_monitor_h",this);

		if(axi_cfg.is_active == UVM_ACTIVE) begin 
			axi_seqr_h 		= axi_seqr::type_id::create("axi_seqr_h",this);
			axi_driver_h 	= axi_driver::type_id::create("axi_driver_h",this);
		end
	endfunction 

	function void connect_phase(uvm_phase phase);
		if(axi_cfg.is_active == UVM_ACTIVE) begin 
			axi_driver_h.seq_item_port.connect(axi_seqr_h.seq_item_export);
		end
	endfunction
endclass 

//---------------- AHB_AGENT --------------------
class ahb_agent extends uvm_agent; 
    `uvm_component_utils(ahb_agent)
	`NEW_COMP

	ahb_agent_cfg ahb_cfg; 

	ahb_seqr 		ahb_seqr_h; 
	ahb_driver 		ahb_driver_h; 
	ahb_monitor 	ahb_monitor_h; 

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		
		if(!uvm_config_db #(ahb_agent_cfg)::get(this,"","ahb_agent_cfg",ahb_cfg))
			`uvm_fatal(get_type_name(),"Failed to get ahb cfg from ENV in AHB AGENT")

		ahb_monitor_h 	= ahb_monitor::type_id::create("ahb_monitor_h",this);

		if(ahb_cfg.is_active == UVM_ACTIVE) begin 
			ahb_seqr_h 		= ahb_seqr::type_id::create("ahb_seqr_h",this);
			ahb_driver_h 	= ahb_driver::type_id::create("ahb_driver_h",this);
		end
	endfunction 

	function void connect_phase(uvm_phase phase);
		if(ahb_cfg.is_active == UVM_ACTIVE) begin 
			ahb_driver_h.seq_item_port.connect(ahb_seqr_h.seq_item_export);
		end
	endfunction
endclass 

//xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx AGENT TOPS xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
//---------------------------------------- AXI_AGENT_TOP -------------------------------------------
class axi_agent_top extends uvm_agent; 
    `uvm_component_utils(axi_agent_top)
	`NEW_COMP

	axi_agent 		axi_agent_h;
	axi_rst_agent 	axi_rst_agent_h;

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		
		axi_rst_agent_h  	= axi_rst_agent::type_id::create("axi_rst_agent_h",this);
		axi_agent_h  		= axi_agent::type_id::create("axi_agent_h",this);
	endfunction 
endclass 

//---------------------------------------- AHB_AGENT_TOP -------------------------------------------
class ahb_agent_top extends uvm_agent; 
    `uvm_component_utils(ahb_agent_top)
	`NEW_COMP

	ahb_agent 		ahb_agent_h;
	ahb_rst_agent 	ahb_rst_agent_h;

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		ahb_agent_h 		= ahb_agent::type_id::create("ahb_agent_h",this);
		ahb_rst_agent_h 	= ahb_rst_agent::type_id::create("ahb_rst_agent_h",this);
	endfunction 
endclass 

//---------------------------------------- SB -------------------------------------------
class sb extends uvm_scoreboard; 
	`uvm_component_utils(sb)


	// Coverage purpose
	uvm_tlm_analysis_fifo #(axi_rst_xtn) fifo_axi_rst_h;
	uvm_tlm_analysis_fifo #(axi_xtn) fifo_axi_ctrl_h; // write address, write resp and read_address receiver port 

	uvm_tlm_analysis_fifo #(ahb_rst_xtn) fifo_ahb_rst_h;
	uvm_tlm_analysis_fifo #(ahb_xtn) fifo_ahb_data_h;

	// comparision purpose
	uvm_tlm_analysis_fifo #(axi_xtn) fifo_axi_rdata_h;
	uvm_tlm_analysis_fifo #(axi_xtn) fifo_axi_wdata_h;

	axi_xtn axi_wdata_q[$], axi_rdata_q[$]; // whatever data axi_monitor samples that will be stored here after fifo_data ports receives it.
	
	axi_rst_xtn axi_rst_xtn_h;
	axi_rst_xtn axi_rst_cov_xtn_h;
	ahb_rst_xtn ahb_rst_xtn_h;
	ahb_rst_xtn ahb_rst_cov_xtn_h;

	axi_xtn axi_xtn_h, axi_xtn_wdata_h, axi_xtn_rdata_h;
	axi_xtn axi_xtn_cov_h; 

	ahb_xtn ahb_xtn_h; 
	ahb_xtn ahb_xtn_cov_h; 

	env_cfg env_cfg_h; 

	covergroup axi_rst_cg; 
		AXI_RST : coverpoint axi_rst_cov_xtn_h.aresetn{bins axi_rst = {0,1};}
	endgroup

	covergroup ahb_rst_cg; 
		AHB_RST : coverpoint ahb_rst_cov_xtn_h.hresetn{bins ahb_rst = {0,1};}
	endgroup

	covergroup axi_cg; 
		option.per_instance = 1;
		// Write address channel 
		CP_AXI_AWID : coverpoint axi_xtn_cov_h.awid{bins low = {[0:$]};}

		CP_AXI_AWADDR : coverpoint axi_xtn_cov_h.awaddr{	bins slave1 = {[32'h0000_0000 : 32'h4444_4444]};
															bins slave2 = {[32'h4444_4445 : 32'h8888_8888]};
															bins slave3 = {[32'h8888_8889 : 32'hcccc_cccc]};
															bins slave4 = {[32'hcccc_cccd : 32'hffff_ffff]};
														}

		CP_AXI_AWBURST : coverpoint axi_xtn_cov_h.awburst{bins awburst = {0,1,2};}	// awburst is [1:0]
		CP_AXI_AWSIZE  : coverpoint axi_xtn_cov_h.awsize {bins awsize  = {0,1,2,3};} // awsize is [1:0]
		CP_AXI_AWLEN   : coverpoint axi_xtn_cov_h.awlen  {bins awlen   = {[0:15]};} // awlen in axi3 is [3:0]

		// Write channel 
		CP_AXI_WID	   : coverpoint axi_xtn_cov_h.wid{bins wid = {[0:$]};}
		CP_AXI_WLAST   : coverpoint axi_xtn_cov_h.wlast{bins wlast = {0,1};}

		// Response channel 
		CP_AXI_BID	   : coverpoint axi_xtn_cov_h.bid{bins bid = {[0:$]};}
		CP_AXI_BREST   : coverpoint axi_xtn_cov_h.bresp{bins bresp = {0,1};}

		// Read address channel 
		CP_AXI_ARID	   : coverpoint axi_xtn_cov_h.arid{bins arid = {[0:$]};}

		CP_AXI_ARADDR : coverpoint axi_xtn_cov_h.awaddr{bins slave1 = {[32'h0000_0000 : 32'hffff_ffff]};} // read address can be random, but we can mimic what we wrote in awaddr 

		CP_AXI_ARBURST : coverpoint axi_xtn_cov_h.arburst{bins arburst = {0,1,2};}	// awburst is [1:0]
		CP_AXI_ARSIZE  : coverpoint axi_xtn_cov_h.arsize {bins arsize  = {0,1,2,3};} // awsize is [1:0]
		CP_AXI_ARLEN   : coverpoint axi_xtn_cov_h.arlen  {bins arlen   = {[0:15]};} // awlen in axi3 is [3:0]

		// Read channel
		CP_AXI_RID	   : coverpoint axi_xtn_cov_h.rid{bins rid = {[0:$]};}
		CP_AXI_RLAST   : coverpoint axi_xtn_cov_h.rlast{bins rlast = {0,1};}
	endgroup

	// write and read data
	covergroup axi_wdata_cg with function sample(int i); // we are checking depth using i, because wdata and rdata uses i. 
		CG_AXI_WDATA : coverpoint axi_xtn_cov_h.wdata[i]{bins wdata = {[64'h0000_0000_0000_0000 : 64'hffff_ffff_ffff_ffff]};}

		CG_AXI_WSTRB : coverpoint axi_xtn_cov_h.wstrb[i]{bins wstrb[] = {1,2,4,8,16,32,64,128,3,12,15,49,192,240,255};}
	endgroup 

	covergroup axi_rdata_cg with function sample(int i); 
		CG_AXI_RDATA : coverpoint axi_xtn_cov_h.rdata[i]{bins rdata = {[64'h0000_0000_0000_0000 : 64'hffff_ffff_ffff_ffff]};}

		CG_AXI_RRESP : coverpoint axi_xtn_cov_h.rresp[i]{bins rstrb[] = {0};}
	endgroup 

	// Ahb slave coverage
	covergroup ahb_cg; 
		CP_AHB_HADDR : coverpoint ahb_xtn_cov_h.haddr	{	bins slave1 = {[32'h0000_0000 : 32'h4444_4444]};
															bins slave2 = {[32'h4444_4445 : 32'h8888_8888]};
															bins slave3 = {[32'h8888_8889 : 32'hcccc_cccc]};
															bins slave4 = {[32'hcccc_cccd : 32'hffff_ffff]};
														}
		CP_AHB_HBURST : coverpoint ahb_xtn_cov_h.hburst {bins hburst = {[2:0]};}
		CP_AHB_HSIZE  : coverpoint ahb_xtn_cov_h.hsize  {bins hsize  = {0,1,2,3};}
		CP_AHB_HWRITE : coverpoint ahb_xtn_cov_h.hwrite {bins hwrite = {0,1};}
		CP_AHB_HRESP  : coverpoint ahb_xtn_cov_h.hburst {bins hburst = {0,1};}
		CP_AHB_HREADY : coverpoint ahb_xtn_cov_h.hready {bins hready = {1};}

		CP_AHB_HWDATA : coverpoint ahb_xtn_cov_h.hwdata {bins hwdata = {[64'h0000_0000_0000_0000 : 64'hffff_ffff_ffff_ffff]};}
		CP_AHB_HRDATA : coverpoint ahb_xtn_cov_h.hrdata {bins hrdata = {[64'h0000_0000_0000_0000 : 64'hffff_ffff_ffff_ffff]};}
	endgroup 

	function new(string name="sb",uvm_component parent); 
		super.new(name,parent);

		axi_rst_cg 	= new(); 
		ahb_rst_cg 	= new(); 
		axi_cg		= new(); 
		ahb_cg		= new(); 
		axi_wdata_cg = new(); 
		axi_rdata_cg = new(); 
	endfunction 

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		fifo_axi_rst_h		= new("fifo_axi_rst_h",this);
		fifo_ahb_rst_h		= new("fifo_ahb_rst_h",this);
		fifo_axi_ctrl_h 	= new("fifo_axi_ctrl_h",this);
		fifo_ahb_data_h 	= new("fifo_ahb_data_h",this);
		fifo_axi_wdata_h	= new("fifo_axi_wdata_h",this);
		fifo_axi_rdata_h	= new("fifo_axi_rdata_h",this);
		// foreach(fifo_axi_rdata_h
		// 	fifo_axi_rdata_h[i] = new($sformatf("fifo_axi_rdata_h[%0d]",i),this);
		// foreach(fifo_axi_wdata_h[i])
		// 	fifo_axi_wdata_h[i] = new($sformatf("fifo_axi_wdata_h[%0d]",i),this);
	endfunction 

	task run_phase(uvm_phase phase);
		fork
			begin : get_axi_rst_data
				forever begin
					fifo_axi_rst_h.get(axi_rst_xtn_h);
					axi_rst_check(axi_rst_xtn_h);
					axi_rst_cov_xtn_h = axi_rst_xtn_h;
					axi_rst_cg.sample(); 
				end
			end

			begin : get_ahb_rst_data
				forever begin
					fifo_ahb_rst_h.get(ahb_rst_xtn_h);
					ahb_rst_check(ahb_rst_xtn_h);
					ahb_rst_cov_xtn_h = ahb_rst_xtn_h;
					ahb_rst_cg.sample(); 
				end
			end

			begin : get_axi_ctrl_data
				forever begin
					fifo_axi_ctrl_h.get(axi_xtn_h);
					axi_xtn_cov_h = axi_xtn_h;
					axi_cg.sample(); 
		
					foreach(axi_xtn_cov_h.wdata[i])
						axi_wdata_cg.sample(i); 
					foreach(axi_xtn_cov_h.rdata[i])
						axi_rdata_cg.sample(i);
				end
			end

			begin : get_ahb_data
				forever begin
					fifo_ahb_data_h.get(ahb_xtn_h);
					ahb_xtn_cov_h = ahb_xtn_h;
					axi_ahb_data_compare(ahb_xtn_h);
					ahb_cg.sample(); 
				end
			end

			begin : get_axi_wdata
				forever begin
						fifo_axi_wdata_h.get(axi_xtn_wdata_h);

					axi_wdata_q.push_back(axi_xtn_wdata_h);
					//axi_xtn_cov_h = axi_xtn_wdata_h; // since we assign wdata_h to cov_h - cov has access to axi_xtn

					// foreach(axi_xtn_cov_h.temp_wdata[i])
					// 	axi_wdata_cg.sample(i); 
				end
			end

			begin : get_axi_rdata
				forever begin
					//foreach(fifo_axi_rdata_h[i])
					//fifo_axi_rdata_h[i].get(axi_xtn_rdata_h);
					fifo_axi_rdata_h.get(axi_xtn_rdata_h);
					axi_rdata_q.push_back(axi_xtn_rdata_h);
					//axi_xtn_cov_h = axi_xtn_rdata_h;

					// foreach(axi_xtn_cov_h.temp_rdata[i])
					// axi_rdata_cg.sample(i); 
				end
			end
		join
	endtask

	task axi_rst_check(axi_rst_xtn rst_xtn); 
		if(rst_xtn.aresetn == 1'b0) begin 
			if(rst_xtn.bvalid == 0 && rst_xtn.rvalid == 0) // how valid 0 ? it should be 1 right ?
				`uvm_info(get_type_name(),$sformatf("Axi Slave Reset Successful"),UVM_LOW)
			else 
				`uvm_error(get_type_name(),$sformatf("Axi Slave Reset Failed"))
				
		end
	endtask 

	task ahb_rst_check(ahb_rst_xtn rst_xtn); 
		if(rst_xtn.hresetn == 1'b0) begin 
			if(rst_xtn.htrans == 2'b00) // If htrans becomes IDLE after reset then only RESET PASS
				`uvm_info(get_type_name(),$sformatf("Ahb Master Reset Successful"),UVM_LOW)
			else 
				`uvm_error(get_type_name(),$sformatf("Ahb Master Reset Failed"))
				
		end
	endtask 

	task axi_ahb_data_compare(ahb_xtn ahb_xtn); // we can give the same handle name as type 

		axi_xtn axi_xtn_h;

		if(ahb_xtn.hwrite == 1) begin // if master writing to slave
			wait(axi_wdata_q.size() != 0)

			axi_xtn_h = axi_wdata_q.pop_front();

			if(axi_xtn_h.temp_wdata == ahb_xtn.hwdata) // we can directly pop here, but then we can't print it as once pop it will be removed from queue
				`uvm_info(	get_type_name(),
							$sformatf("Data Match Successful :\nAXI Write data = %0d\nAHB Write data = %0d",axi_xtn_h.temp_wdata, ahb_xtn.hwdata),
							UVM_LOW)
			else 
				`uvm_error(	get_type_name(),
							$sformatf("Data Mismatch!\nAXI Write data = %0d\nAHB Write data = %0d",axi_xtn_h.temp_wdata, ahb_xtn.hwdata))
		end

		else begin 
			wait(axi_wdata_q.size() != 0)

			axi_xtn_h = axi_rdata_q.pop_front();

			if(axi_xtn_h.temp_rdata == ahb_xtn.hrdata) // we can directly pop here, but then we can't print it as once pop it will be removed from queue
				`uvm_info(	get_type_name(),
							$sformatf("Data Match Successful :\nAXI Read data = %0d\nAHB Read data = %0d",axi_xtn_h.temp_wdata, ahb_xtn.hwdata),
							UVM_LOW)
			else 
				`uvm_error(	get_type_name(),
							$sformatf("Data Mismatch!\nAXI Read data = %0d\nAHB Read data = %0d",axi_xtn_h.temp_wdata, ahb_xtn.hwdata))
		end
	endtask
endclass 

//---------------------------------------- ENV -------------------------------------------
class env extends uvm_env; 
    `uvm_component_utils(env)
	`NEW_COMP

	ahb_agent_top 	ahb_agent_top_h[];
	axi_agent_top 	axi_agent_top_h[];
	sb 				sbh[];
	
	env_cfg 		env_cfg_h; 

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		if(!uvm_config_db #(env_cfg)::get(this,"","env_cfg",env_cfg_h))
			`uvm_fatal(get_type_name(),"Failed to get env_cfg from TEST in ENV")

		create_comps(); 

	endfunction 

	function void create_comps(); 	
		if(env_cfg_h.has_axi_agent) begin 
			axi_agent_top_h = new[env_cfg_h.no_of_duts];

			foreach(axi_agent_top_h[i]) begin 
				axi_agent_top_h[i] = axi_agent_top::type_id::create($sformatf("axi_agent_top_h[%0d]",i),this); 
				uvm_config_db #(axi_agent_cfg)::set(this,"*","axi_agent_cfg",env_cfg_h.axi_cfg[i]); // set lower configs to pass vif and is-active
				uvm_config_db #(axi_rst_agent_cfg)::set(this,"*","axi_rst_agent_cfg",env_cfg_h.axi_rst_cfg[i]);
			end
		end

		if(env_cfg_h.has_ahb_agent) begin 
			ahb_agent_top_h = new[env_cfg_h.no_of_duts];

			foreach(ahb_agent_top_h[i]) begin 
				ahb_agent_top_h[i] = ahb_agent_top::type_id::create($sformatf("ahb_agent_top_h[%0d]",i),this); 
				uvm_config_db #(ahb_agent_cfg)::set(this,"*","ahb_agent_cfg",env_cfg_h.ahb_cfg[i]);
				uvm_config_db #(ahb_rst_agent_cfg)::set(this,"*","ahb_rst_agent_cfg",env_cfg_h.ahb_rst_cfg[i]);
			end
		end
		
		if(env_cfg_h.has_sb) begin 
			sbh = new[env_cfg_h.no_of_duts];

			foreach(sbh[i]) begin 
				sbh[i] = sb::type_id::create($sformatf("sbh[%0d]",i),this); 
			end
		end
	endfunction 

	function void connect_phase(uvm_phase phase); 
		foreach(axi_agent_top_h[i]) begin 

			// Axi agents 
			axi_agent_top_h[i].axi_agent_h.axi_monitor_h.axi_mon_port.connect(sbh[i].fifo_axi_ctrl_h.analysis_export);
			axi_agent_top_h[i].axi_agent_h.axi_monitor_h.axi_wdata_mon_port.connect(sbh[i].fifo_axi_wdata_h.analysis_export);
			axi_agent_top_h[i].axi_agent_h.axi_monitor_h.axi_rdata_mon_port.connect(sbh[i].fifo_axi_rdata_h.analysis_export);

			// Reset agents 
			axi_agent_top_h[i].axi_rst_agent_h.axi_rst_monitor_h.axi_rst_mon_port.connect(sbh[i].fifo_axi_rst_h.analysis_export);
		end

		foreach(ahb_agent_top_h[i]) begin
			ahb_agent_top_h[i].ahb_agent_h.ahb_monitor_h.ahb_mon_port.connect(sbh[i].fifo_ahb_data_h.analysis_export);
			ahb_agent_top_h[i].ahb_rst_agent_h.ahb_rst_monitor_h.ahb_rst_mon_port.connect(sbh[i].fifo_ahb_rst_h.analysis_export);
		end
	endfunction 
endclass 

//---------------------------------------- TEST -------------------------------------------
class base_test extends uvm_test; 
    `uvm_component_utils(base_test)
	`NEW_COMP

	env_cfg env_cfg_h; 
	env envh; 

	int has_axi_agent = 1; 
	int has_ahb_agent = 1; 
	int has_axi_rst_agent = 1; 
	int has_ahb_rst_agent = 1; 
	int has_sb = 1;

	int no_of_duts = 1; 

	axi_agent_cfg axi_cfg[];
	ahb_agent_cfg ahb_cfg[];

	axi_rst_agent_cfg axi_rst_cfg[];
	ahb_rst_agent_cfg ahb_rst_cfg[];

	//--------------------------------------------------------------------
 	    rand int length[]; // For setting the length for the transactions
 	    int no_of_transactions;
	
 	    constraint transaction_len {
 	        foreach(length[i])
 	            length[i] inside {[1:15]};
 	    }
 	//--------------------------------------------------------------------


	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		
		env_cfg_h = env_cfg::type_id::create("env_cfg_h");

		if(has_axi_agent) begin 
			env_cfg_h.axi_cfg = new[no_of_duts];
		end

		if(has_ahb_agent) begin 
			env_cfg_h.ahb_cfg = new[no_of_duts];
		end

		// Reset agents 
		if(has_axi_rst_agent) begin 
			env_cfg_h.axi_rst_cfg = new[no_of_duts];
		end

		if(has_ahb_rst_agent) begin 
			env_cfg_h.ahb_rst_cfg = new[no_of_duts];
		end

		create_config(); 

		uvm_config_db #(env_cfg)::set(this,"*","env_cfg",env_cfg_h);

		envh = env::type_id::create("envh",this);
		//uvm_top.print_topology();	// build phase top down approach, and end of elaboration runs after all the components are created so topology we print in elaboration
	endfunction

	function void create_config();
		if(has_axi_agent) begin 
			axi_cfg = new[no_of_duts];
			foreach(axi_cfg[i]) begin 
				axi_cfg[i] = axi_agent_cfg::type_id::create($sformatf("axi_cfg[%0d]",i));
			end

			foreach(axi_cfg[i]) begin 
				if(!uvm_config_db #(virtual axi_if)::get(this,"",$sformatf("axi_IF[%0d]",i),axi_cfg[i].vif))
					`uvm_fatal(get_type_name(),$sformatf("Failed to get axi_IF[%0d] from TOP in TEST",i))

				axi_cfg[i].is_active = UVM_ACTIVE; 
				env_cfg_h.axi_cfg[i] = axi_cfg[i]; 
			end
		end

		if(has_axi_rst_agent) begin 
			axi_rst_cfg = new[no_of_duts];
			foreach(axi_rst_cfg[i]) begin 
				axi_rst_cfg[i] = axi_rst_agent_cfg::type_id::create($sformatf("axi_rst_cfg[%0d]",i));
			end

			foreach(axi_rst_cfg[i]) begin 
				if(!uvm_config_db #(virtual axi_rst_if)::get(this,"",$sformatf("axi_rst_IF[%0d]",i),axi_rst_cfg[i].vif))
					`uvm_fatal(get_type_name(),$sformatf("Failed to get axi_rst_IF[%0d] from TOP in TEST",i))

				axi_rst_cfg[i].is_active = UVM_ACTIVE; 
				env_cfg_h.axi_rst_cfg[i] = axi_rst_cfg[i]; 
			end
		end

		// AHB ---------------------------
		if(has_ahb_agent) begin 
			ahb_cfg = new[no_of_duts];
			foreach(ahb_cfg[i]) begin 
				ahb_cfg[i] = ahb_agent_cfg::type_id::create($sformatf("ahb_cfg[%0d]",i));
			end

			foreach(ahb_cfg[i]) begin 
				if(!uvm_config_db #(virtual ahb_if)::get(this,"",$sformatf("ahb_IF[%0d]",i),ahb_cfg[i].vif))
					`uvm_fatal(get_type_name(),$sformatf("Failed to get ahb_IF[%0d] from TOP in TEST",i))

				ahb_cfg[i].is_active = UVM_ACTIVE; 
				env_cfg_h.ahb_cfg[i] = ahb_cfg[i]; 
			end
		end

		if(has_ahb_rst_agent) begin 
			ahb_rst_cfg = new[no_of_duts];
			foreach(ahb_rst_cfg[i]) begin 
				ahb_rst_cfg[i] = ahb_rst_agent_cfg::type_id::create($sformatf("ahb_rst_cfg[%0d]",i));
			end

			foreach(ahb_rst_cfg[i]) begin 
				if(!uvm_config_db #(virtual ahb_rst_if)::get(this,"",$sformatf("ahb_rst_IF[%0d]",i),ahb_rst_cfg[i].vif))
					`uvm_fatal(get_type_name(),$sformatf("Failed to get ahb_rst_IF[%0d] from TOP in TEST",i))

				ahb_rst_cfg[i].is_active = UVM_ACTIVE; 
				env_cfg_h.ahb_rst_cfg[i] = ahb_rst_cfg[i]; 
			end
		end

	//----------------------------------- Length randomization logic ------------------------------------
	    // We are randomizing the length variable which is inside the test and here we set the length size using no of trans
	    this.randomize() with {length.size() == no_of_transactions;}; // How it is working ?? 
  
        foreach(length[i]) begin
            env_cfg_h.ahb_length.push_back(length[i]);
            env_cfg_h.axi_length.push_back(length[i]);
        end
    //---------------------------------------------------------------------------------------------------



		env_cfg_h.has_axi_agent 		= has_axi_agent; 
		env_cfg_h.has_ahb_agent 		= has_ahb_agent; 
		env_cfg_h.has_axi_rst_agent 	= has_axi_rst_agent; 
		env_cfg_h.has_ahb_rst_agent 	= has_ahb_rst_agent; 
		env_cfg_h.has_sb				= has_sb; 

		env_cfg_h.no_of_duts 			= no_of_duts; 

	endfunction 

	function void end_of_elaboration_phase(uvm_phase phase);
		uvm_top.print_topology();	
	endfunction
endclass 


class axi2ahb_reset extends base_test; 
	`uvm_component_utils(axi2ahb_reset)
	`NEW_COMP

	axi_rst_seq	axi_rst_seqh; 
	ahb_rst_seq ahb_rst_seqh; 

	function void build_phase(uvm_phase phase);
		super.build_phase(phase); 

	endfunction 	

	task run_phase(uvm_phase phase); 
		axi_rst_seqh	= axi_rst_seq::type_id::create("axi_rst_seqh");
		ahb_rst_seqh	= ahb_rst_seq::type_id::create("ahb_rst_seqh");

		foreach(envh.axi_agent_top_h[i])
			axi_rst_seqh.start(envh.axi_agent_top_h[i].axi_rst_agent_h.axi_rst_seqr_h);
			
		foreach(envh.ahb_agent_top_h[i])
			ahb_rst_seqh.start(envh.ahb_agent_top_h[i].ahb_rst_agent_h.ahb_rst_seqr_h);
	endtask 
endclass

class master_write_test extends base_test; 
	`uvm_component_utils(master_write_test)
	`NEW_COMP

	axi_wr_burst_seq	axi_wr_burst_seqh; 
	ahb_seq 			ahb_seqh; 

	function void build_phase(uvm_phase phase);
		super.build_phase(phase); 

	endfunction 	

	task run_phase(uvm_phase phase); 
		axi_wr_burst_seqh	= axi_wr_burst_seq::type_id::create("axi_wr_burst_seqh");
		ahb_seqh			= ahb_seq::type_id::create("ahb_seqh");

		foreach(envh.axi_agent_top_h[i])
			axi_wr_burst_seqh.start(envh.axi_agent_top_h[i].axi_agent_h.axi_seqr_h);
			
		foreach(envh.ahb_agent_top_h[i])
			ahb_seqh.start(envh.ahb_agent_top_h[i].ahb_agent_h.ahb_seqr_h);
	endtask 
endclass 

//---------------------------------------- TOP -------------------------------------------
module axi2ahb; 
	bit clk; 

	always #5 clk = ~clk; 

	axi_if axi_IF(clk);
	axi_rst_if axi_rst_IF(clk);
	ahb_if ahb_IF(clk);
	ahb_rst_if ahb_rst_IF(clk);
	

    initial begin 
		uvm_config_db #(virtual axi_if)::set(null,"*","axi_IF[0]",axi_IF);
		uvm_config_db #(virtual axi_rst_if)::set(null,"*","axi_rst_IF[0]",axi_rst_IF);
		uvm_config_db #(virtual ahb_if)::set(null,"*","ahb_IF[0]",ahb_IF);
		uvm_config_db #(virtual ahb_rst_if)::set(null,"*","ahb_rst_IF[0]",ahb_rst_IF);
        run_test("base_test");
    end
endmodule 
