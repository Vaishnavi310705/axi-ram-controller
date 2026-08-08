# AXI-Style RAM Controller

A Verilog-based memory controller project that demonstrates how a master can communicate with RAM through a structured AXI-style interface.

This project was developed to understand RTL design, memory interfacing, FSM-based control, VALID/READY handshaking, and simulation-based verification.

> **Note:** This is an AXI-style educational implementation and is not intended to be a fully AXI4 or AXI4-Lite compliant protocol implementation.

> ## Project Overview
This project contains a parameterized RAM and a controller that manages read and write operations between a master and the memory.
The controller receives addresses and data, manages each transaction using FSMs, performs the required RAM operation, and generates responses.
The design uses VALID/READY handshaking to demonstrate how two hardware blocks coordinate data transfers.

Main Features
 Parameterized Verilog RAM 
 32-bit data width 
 4-bit address width 
 16 memory locations 
 Separate read and write handling 
 FSM-based control 
 VALID/READY handshaking 
 Write response generation 
 Read response generation 
 Self-checking testbench 
 Icarus Verilog simulation
 GTKWave waveform analysis 
 
Project Files
axi_top_ram.v
The main controller that connects the AXI-style interface to the RAM.
It manages:
 Write address handling 
 Write data handling 
 Write responses 
 Read address handling 
 Read data handling 
 FSM-based transaction control 

ram_design.v
The parameterized RAM module used to store and retrieve data.
The default configuration provides:



Data width  = 32 bits
Address     = 4 bits
Memory      = 16 locations

tb_axi_top_ram.v
The testbench acts as the master and generates clock, reset, read transactions, write transactions, VALID signals, and READY checking.
It also checks whether the data written into RAM can be correctly read back.

How It Works
1.Write Operation
The master provides a write address and write data.
The controller:
: Accepts the write address.
: Accepts the write data.
: Writes the data into the selected RAM location.
: Generates a write response.

Example:

Address = 3
Data    = AABBCCDD

The expected memory content becomes:

RAM[3] = AABBCCDD
Read Operation

The master provides a read address.

The controller:

: Accepts the read address.
: Sends the address to the RAM.
: Waits for the RAM read operation.
: Returns the stored data to the master.
: Generates a read response.

For example, reading address 3 should return:

RDATA = AABBCCDD

VALID/READY Handshaking

: The project demonstrates the basic VALID/READY communication mechanism.
: A transfer occurs when both VALID and READY are HIGH on the same clock edge.

Write Address
AWVALID && AWREADY
indicates a successful write-address transfer.

Write Data
WVALID && WREADY
indicates a successful write-data transfer.

Read Address
ARVALID && ARREADY
indicates a successful read-address transfer.

Read Data
RVALID && RREADY
indicates a successful read-data transfer.

FSM Control
The write controller uses three states:

WR_IDLE
   |
   v
WR_DATA
   |
   v
WR_RESP

The read controller uses four states:

RD_IDLE
   |
   v
RD_ADDR
   |
   v
RD_WAIT
   |
   v
RD_DATA

These FSMs control the sequence of read and write transactions.


Verification
The testbench verifies the main transaction flow:
Reset
Write address transfer
Write data transfer
Write response
Read address transfer
Read data transfer
Read-data comparison
Transaction completion

The design was debugged by observing simulation signals and waveforms.

Simulation
The project was developed and simulated using Icarus Verilog.

Compile
iverilog -o sim tb_axi_top_ram.v axi_top_ram.v ram_design.v

Run Simulation
vvp sim
View Waveform
If the testbench generates waveform.vcd:
gtkwave waveform.vcd

Important Simulation Signals
The following signals can be observed during simulation:

AWVALID
AWREADY
WVALID
WREADY
BVALID
BREADY
BRESP

ARVALID
ARREADY
RVALID
RREADY
RDATA
RRESP

These signals help verify whether the master, controller, and RAM are communicating correctly.

Tools Used
Verilog HDL
Icarus Verilog
VS Code
GTKWave

What I Learned
This project provided practical experience with:
RTL design
Verilog FSM design
RAM design
Memory read/write operations
VALID/READY handshaking
Synchronous digital logic
Reset handling
Testbench development
Self-checking verification
Simulation debugging
Waveform analysis

The project also helped me understand how a controller connects a memory block to a structured hardware communication interface.

Limitations
This project is an AXI-style educational implementation and is not a complete AXI4 or AXI4-Lite implementation.
It does not currently implement features such as:

Burst transactions
AXI IDs
Multiple outstanding transactions
Byte strobes
Full AXI ordering rules
AXI protection and cache attributes
Future Improvements

Possible future improvements include:

Full AXI4-Lite compliance
Burst transaction support
Byte-enable/write-strobe support
Protocol assertions
More extensive randomized testing
Automated simulation
Verilator-based verification
Repository Structure
axi-style-ram-controller/
│
├── README.md
├── axi_top_ram.v
├── ram_design.v
├── tb_axi_top_ram.v
└── waveform.vcd

The compiled simulation executable sim is generated locally during simulation and does not need to be stored in the repository.
Author

Vaishnavi Patil
Electronics & Telecommunication Engineering
Interested in VLSI, RTL Design, Digital Design and Embedded Systems.
