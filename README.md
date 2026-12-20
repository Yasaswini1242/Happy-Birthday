# Happy Birthday Design Problem

A synchronous Verilog-2001 design operating on a **10 kHz** clock that generates sequential 10-bit words (`0`–`1023`), transmits them LSB-first, detects an overlapping 9-bit birthday pattern (**August 15** = `9'b100001111`), and displays the per-second hit count on a **3-digit active-high 7-segment display**.



## Files

| File                      | Description                                             |
| :------------------------ | :------------------------------------------------------ |
| `happy_birthday_top.v`    | Top-level integration of TX, RX, BCD, and 7-seg blocks  |
| `transmitter.v`           | 10-bit counter generator and LSB-first serializer       |
| `receiver.v`              | Overlapping 9-bit shift-register detector & 1 s counter |
| `bin_to_bcd.v`            | Combinational converter                                 |
| `seven_seg_decoder.v`     | Active-high 7-segment display encoder                   |
| `tb_happy_birthday_top.v` | top module testbench                                    |
| `tb_transmitter.v`        | Unit testbench                                          |
| `tb_receiver.v`           | Unit testbench                                          |

