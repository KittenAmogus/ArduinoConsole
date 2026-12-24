.section .text.main, "ax", %progbits
.global main

.include "defines.inc"

main:

  // Copy data
  ldi r25, hi8(_sidata) // Src
  ldi r24, lo8(_sidata)
  ldi r23, hi8(_sdata)  // Dest
  ldi r22, lo8(_sdata)
  ldi r21, hi8(_edata)  // Limit
  ldi r20, lo8(_edata)
  rcall memcpyf

  // Clear bss
  clr r25             // Byte = 0
  clr r24
  ldi r23, hi8(_sbss) // Dest
  ldi r22, lo8(_sbss)
  ldi r21, hi8(_ebss) // Limit
  ldi r20, lo8(_ebss)
  rcall memset

  // USART init (Divisor 8, 57600 on 8MHz, 115200 on 16MHz)
  clr r25
  ldi r24, 8
  rcall usart_init

  // Hello World from FLASH
  ldi r25, hi8(hello_stringf)
  ldi r24, lo8(hello_stringf)
  call usart_putsf

  // Set D13(LED) to output
  sbi DDRB, D13   // Set Data Direction = Output(1)
  sbi PORTB, D13  // Set Value = High(1)
1:
  sbi PINB, D13   // Hardware XOR (Toggle D13)

  // Delay 1000ms
  ldi r25, hi8(1000)
  ldi r24, lo8(1000)
  rcall delay
  rjmp 1b

memset:
// Move dest
  movw ZL, r22
1:
  cp  ZL, r20
  cpc ZH, r21
  brsh 2f
  st  Z+, r24
  rjmp 1b
2:
  ret

memcpyf:
// Move dest, src
  movw ZL, r24
  movw XL, r22
1:
  cp  XL, r20
  cpc XH, r21
  brsh 2f
  lpm r18, Z+
  st  X+, r18
  rjmp 1b
2:
  ret

delay:
  // 1ms delay
  ldi r27, hi8(1999)
  ldi r26, lo8(1999)
3:
  // ticks loop
  sbiw r26, 1
  brne 3b
  // milliseconds loop
  sbiw r24, 1
  brne delay
// After delay
  ret


.section .rodata.main, "a", %progbits
hello_stringf:
  .asciz "Hello, World!"

