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
## Older SoC (AMBA2)

  ✓ High speed devices use AHB  
  ✓ Low speed peripherals use APB  
  ✓ The bridge is AHB to APB
