# AHB to APB Bridge
AHB to APB is a bridge design that converts high-performance AHB transactions into simpler APB transfers. It enables communication between high-speed AHB masters and low-power APB peripherals by handling address, data, control, and protocol conversion.
## About the AMBA Buses
AMBA (Advanced Microcontroller Bus Architecture) is a bus communication standard developed by Arm to enable efficient communication between different components within a System-on-Chip (SoC). It provides a standardized way for processors, memory, and peripheral devices to exchange data, making SoC design simpler, faster,    and more reliable. 
In our daily lives, AMBA is present in almost every smart electronic device, even though we do not see it directly. Smartphones, laptops, smart TVs, and IoT devices all use AMBA-based interconnects to allow processors to communicate efficiently with memories, sensors, displays, USB controllers, and other peripherals. AMBA consists of several bus protocols designed for different performance requirements. 
The major AMBA protocols are: 
  • AXI (Advanced eXtensible Interface): Used for high-performance, highbandwidth communication.  
  •  AHB (Advanced High-performance Bus): Used for high-speed data transfer between processors, memory, and high-performance peripherals.  
  • APB (Advanced Peripheral Bus): Used for low-power, low-bandwidth peripherals such as UART, GPIO, Timers, SPI, and I²C. 
In this project, the focus is on the AHB to APB Bridge, which connects the highspeed AHB bus with the low-power APB bus, enabling efficient communication between the processor and peripheral devices within an SoC.
There are three common AMBA – based architectures:-

 **AMBA system architecture**
 
 <img width="803" height="335" alt="image" src="https://github.com/user-attachments/assets/d82a82ce-2c79-4cd5-88de-4aca774dc11f" />

### Older SoC (AMBA2)

   <img width="1536" height="1024" alt="a" src="https://github.com/user-attachments/assets/660c94ac-b78e-444c-a1cf-0eef0b4d0f85" />
   
  ✓ High speed devices use AHB  
  ✓ Low speed peripherals use APB  
  ✓ The bridge is AHB to APB

### Modern SoC(AMBA 3/4/5)

  <img width="1536" height="1024" alt="c" src="https://github.com/user-attachments/assets/f652dc9b-e4db-4c8b-b70a-ea219d17901f" />

  ✓ No AHB bus here  
  ✓ AXI has largely replaced AHB as the high performance bus  
  ✓ AXI is the main interconnect  
  ✓ APB is still used for slow peripherals  
  ✓ The bridge is AXI to APB , not AHB to APB 

### Hybrid SoCs 
  <img width="1536" height="1024" alt="f" src="https://github.com/user-attachments/assets/eadc7a7c-5877-426a-8b8a-c10cd98d92b9" />

  ✓ AXI is the main system bus  
  ✓ AHB is used for some subsystems  
  ✓ APB connects low speed peripherals 

##
Present our project is based on older SoC , where the AHB  to APB bridge is an AHB slave and the only APB master which provides an interface between the highspeed AHB and low power APB . Read and write transfer on the AHB are converted into equivalent transfers on the APB. 
The block diagram of AHB to APB bridge –

Now let us know more about the signals -
### 1. AHB slave inputs

<img width="1536" height="1024" alt="1" src="https://github.com/user-attachments/assets/732ad8a1-cb3b-4e36-b26b-3b5a9900b2c1" />

  - **HCLK** → Clock Source → This clock times all bus transfers all signal timings are related to the rising edge of HCLK . 
  - **HRESETn**→ Reset controller → The bus reset signal is active low and is used to reset the system and the bus . This is the only active low signal . 
  - **HADDER[31:0]** → Master → The 32 bit system address bus .
  - **HTRANS[1:0]** → Master → indicates the type of the current transfer , which can be non sequential , sequential, idle or busy. 
  - **HWRITE** → Master → when high this signal indicates a write transfer and when low a read transfer . 
  - **HSIZE[2:0]** → Master → indicates the size of transfer , which is typically byte(8bit), halfword(16-bit),word(32-bit). The protocol allows for larger             transfer sizes up to a max of 1024 bits . 
  - **HBURST[2:0]** → Master → indicates if the transfer forms part of a burst four, eight and sixteen beat bursts are supported and the burst may neither         
    incrementing or wrapping . 
  - **HPROT[3:0]** → Master → The protection control signals provide additional information about a bus access and are primarily intended for use by any module         that wishes to implement some level of protection . This is optional . 
  - **HWDATA[31:0]** → Master → The write data bus is used to transfer data from the master to bus slaves during write operation . A minimum data bus width 32          bits . 
  - **HSELx** → Decoder → Each AHB slave has its own slave select signal and this signal indicates that the current transfer is intended for selected slave . This      signal  is simply a combinational decode of address bus. 
  - **HRDATA[31:0]** → Slave → The read data bus is used to transfer data from bus slaves to bus master during read operation , A minimum data bus width 32 bits. 
  - **HREADY** → Slave → When high the HREADY signal indicates that a transfer has finished on the bus , the signal may be driven low to extend a transfer . 
  - **HRESP[1:0]** → Slave → The transfer response provides additional information on the status of a transfer , four different responses are provided OKAY,            ERROR, RETRY and SPLIT.
    
 **NOTE**:- Slaves on the bus require HREADY as both an input and an output signal. 

 <img width="1624" height="968" alt="25" src="https://github.com/user-attachments/assets/992996f2-5d8e-406f-89b2-87a95440b8b7" />

### 2. Interface between AHB slave and APB controller

  - **Valid** → Indicates that a valid AHB transfer has been accepted and the APB controller can begin the APB transaction 
  - **Haddr1[31:0]** → Stores the current AHB address. It is mainly used during write transactions because AHB uses pipelined transfers. 
  - **Haddr2[31:0]** → Stores the previous or delayed address so the APB controller can use the correct address during the enable phase. 
  - **Hwdata1[31:0]** → Stores the write data captured from the AHB bus. It is forwarded to the APB controller for write operations. 
  - **Hwdata2[31:0]** → A delayed version of the write data used when timing requires an additional register stage before sending data to the APB bus. 
  - **Hwritereg** → Registered version of the HWRITE signal. It indicates whether the current transfer is a read (0) or write (1). 
  - **tempselx[2:0]** → Temporary APB slave select signal generated by decoding the AHB address. The APB controller later drives this value to PSELx to select the      appropriate peripheral. 
  - **Hreadyout** → Indicates whether the APB transfer has completed. When HREADYOUT = 0, the AHB master must wait. When HREADYOUT = 1, the bridge is ready for         the next transfer.

### 3. APB controller signals 

  - **PCLK** → Clock source → The rising edge of PCLK is used to time all transfers on the APB  
  - **PRESETn** → Reset controller → The APB bus reset signal is active low and this signal will normally be connected directly to the system bus reset signal  
  - **PADDR[31:0]** → Master → This is the APB address bus , which may be up to 32– bit wide and is driven by the peripheral bus bridge unit. 
  - **PSELx** → Decoder → A signal form the secondary decoder , within the peripherals bus bridge unit, to each peripheral bus slave x, this signal indicates that     the slave device is selected and a data transfer is required, there is a PSELx signal for each bus slave . 
  - **PENABLE** → Master → This strobe signal is used to time all accesses on the peripheral bus , the enable signal is used to indicate the second cycle of an        APB transfer , the rising edge of PENABLE occurs in the middle of the APB transfer  
  - **PWRITE** → Master → When high this signal indicates an APB write access and when low a read access 
  - **PRDATA[31:0]** → Slave → The read data bus is driven by the selected slave during read cycles (when PWRITE is low) the read data bus can by up to 32-bit         wide. 
  - **PWDATA[31:0]** → Master → The write data bus is driven by the peripheral bus bridge unit during write cycles (when PWRITE is HIGH) the write data bus can be     up to 32- bit wide.

## Block Flow 

<img width="1693" height="929" alt="e" src="https://github.com/user-attachments/assets/9529827d-ae09-4939-b2fb-86c2fd782452" />

The AHB to APB Bridge acts as a protocol converter between the high-speed AHB bus and the low-power APB bus. The bridge receives transactions from the AHB master, processes them through different functional blocks, and generates the corresponding APB transactions to communicate with peripheral devices. The complete operation is divided among five major modules. 
### 1. AHB Master  
The AHB Master is the source of all bus transactions. It may be a processor, DMA controller, or any master device connected to the AHB bus. Whenever the processor needs to access a peripheral connected to the APB bus, it initiates either a read or write transaction by placing the address, control information, and write data (for write operations) onto the AHB bus. 
The master generates signals such as HADDR, HWRITE, HTRANS, HSIZE, and HWDATA. It also waits for the HREADYOUT signal from the bridge before completing the -transaction. If the bridge is busy performing an APB transfer, the master automatically waits until the bridge indicates that the transfer has completed. 
  - Initiates AHB read/write transfers.  
  - Generates address and control signals.  
  - Sends write data during write operations.  
  - Receives read data during read operations.  
  - Waits for transfer completion using HREADYOUT 

### 2. AHB Slave Interface 
The AHB Slave Interface acts as the receiving end of the bridge on the AHB side. It continuously monitors the AHB bus for valid transactions. When a valid transfer is detected, it captures the address, write data, and control signals from the AHB master. Since AHB is a pipelined protocol, the address and data phases occur in different clock cycles. Therefore, the slave interface stores the address and write data in internal registers (Haddr1, Haddr2, Hwdata1, and Hwdata2) to synchronize them before passing the information to the APB Controller. The interface also generates internal control signals such as valid, Hwritereg, and tempselx, which are required for protocol conversion. 

  - Detects valid AHB transfers.  
  - Captures address and write data.  
  - Registers pipelined signals.  
  - Generates internal control signals. 
  - Transfers information to the APB Controller.

#### **Simulation result**

<img width="1260" height="667" alt="image" src="https://github.com/user-attachments/assets/f1c92347-5e03-4b04-8a25-587c38ef7712" />

### 3. APB Controller 

<img width="883" height="602" alt="image" src="https://github.com/user-attachments/assets/1c0bb91b-726a-43da-9869-7280e366c48c" />

The APB Controller is the heart of the bridge. It receives the internal signals from the AHB Slave Interface and converts the AHB transaction into the APB protocol. The controller uses a Finite State Machine (FSM) to control the sequence of APB operations. Depending on whether the transaction is a read or write, the controller generates APB control signals such as PSELx, PENABLE, PWRITE, PADDR, and PWDATA. During a write transaction, the controller transfers the write data to the selected APB peripheral. During a read transaction, it waits for the peripheral to return PRDATA, which is then forwarded back to the AHB Slave Interface. The controller also generates the HREADYOUT signal to indicate when the APB transfer has completed. 
  - Performs AHB-to-APB protocol conversion.  
  - Controls APB transfer sequence using FSM.  
  - Generates APB control signals.  
  - Decodes peripheral addresses.  
  - Returns transfer completion status.

#### **Simulation result**

<img width="1527" height="803" alt="image" src="https://github.com/user-attachments/assets/460cb3c6-9a86-4751-a21c-258c14806235" />

### 4. APB Interface 
The APB Interface connects the bridge to the APB peripherals. It receives the APB control signals generated by the APB Controller and forwards them to the selected peripheral device. For write operations, it transfers PWDATA to the peripheral. For read operations, it receives PRDATA from the peripheral and forwards it back to the APB Controller. 
Since APB is a simple non-pipelined protocol, the interface mainly acts as a communication path between the controller and peripheral devices while ensuring proper timing of the APB signals. 

  - Sends APB control signals to peripherals.  
  - Transfers write data.  
  - Receives read data.  
  - Communicates with APB slave devices.  
  - Supports low-power peripheral communication.

### 5. Bridge Top 
The Bridge Top is the top-level module that integrates all the individual blocks of the AHB to APB bridge. It instantiates the AHB Master, AHB Slave Interface, APB Controller, and APB Interface, and establishes communication among them. During operation, the AHB Master initiates a transfer. The AHB Slave Interface captures and registers the transaction details, which are then sent to the APB Controller. The APB Controller converts the transaction into the APB protocol and sends the appropriate signals to the APB Interface. Finally, the APB Interface communicates with the selected APB peripheral and returns the response through the controller and slave interface back to the AHB Master. 
Thus, the Bridge Top ensures seamless protocol conversion between the highspeed AHB bus and the low-power APB bus while maintaining proper synchronization and timing. 

  - Integrates all bridge modules.  
  - Coordinates data flow between AHB and APB.    
  - Performs complete protocol conversion.  
  - Maintains synchronization between buses.  
  - Provides a single interface for SoC integration.

---

**Synthesis of bridge top :-**

<img width="1407" height="707" alt="image" src="https://github.com/user-attachments/assets/7f2efb1d-f4c4-4d77-9a3e-7a842b378a80" />

---

**Simulation Results of bridge top :-**

<img width="1097" height="698" alt="image" src="https://github.com/user-attachments/assets/8370bb74-5182-4043-9c8a-1306fbb69ce2" />

<img width="1102" height="587" alt="image" src="https://github.com/user-attachments/assets/731fc4e6-d5ee-4f43-9b27-3cee3a06b9a6" />

