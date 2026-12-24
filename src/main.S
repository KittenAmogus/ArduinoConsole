.section .text.main, "ax", %progbits
.global main

#define PIN(x)  ((x * 3) + 0)
#define DDR(x)  (PIN(x) + 1)
#define PORT(x) (PIN(x) + 2)

.equ PINB, PIN(1)
.equ PINC, PIN(2)
.equ PIND, PIN(3)
.equ DDRB, DDR(1)
.equ DDRC, DDR(2)
.equ DDRD, DDR(3)
.equ PORTB, PORT(1)
.equ PORTC, PORT(2)
.equ PORTD, PORT(3)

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

  // String F
  ldi r25, hi8(stringf)
  ldi r24, lo8(stringf)
  call usart_putsf

  // String R
  ldi r25, hi8(stringr)
  ldi r24, lo8(stringr)
  call usart_puts

  // String B
  ldi r25, hi8(stringb)
  ldi r24, lo8(stringb)
  call usart_puts

  // Blink
  sbi DDRB, 5
  sbi PORTB, 5
.led_loop:

  rcall usart_rx
  rcall usart_tx
  rjmp .led_loop

  // Toggle D13
  sbi PINB, 5

  // Delay 1s
  ldi r26, lo8(1000)
  ldi r27, hi8(1000)
.delay_1s:
  // Delay 1ms
  ldi r24, lo8(1999)
  ldi r25, hi8(1999)
.delay_1ms:
  sbiw r24, 1
  brne .delay_1ms
.delay_1ms_end:
  sbiw r26, 1
  brne .delay_1s
.delay_1s_end:

  rjmp .led_loop

  // Return
  ret


memset:
// 25:24 = 0x0000BYTE
// 23:22 = dest
// 21:20 = limit

  // Move dest
  movw ZL, r22

1:
  // if (dest >= limit) return;
  cp  ZL, r20
  cpc ZH, r21
  brsh 2f

  // *dest++ = byte
  st  Z+, r24
  rjmp 1b

2:
  ret

memcpyf:
// 25:24 = src
// 23:22 = dest
// 21:20 = limit (src + size)

  // Move dest, src
  movw ZL, r24
  movw XL, r22

1:
  // if (dest >= limit) return;
  cp  XL, r20
  cpc XH, r21
  brsh 2f

  // *dest++ = load_from_flash(src++);
  lpm r18, Z+
  st  X+, r18
  rjmp 1b

2:
  ret


.section .rodata.main, "a", %progbits
stringf:
  .asciz "Hello, FLASH!"

.section .data.main, "aw", %progbits
stringr:
  .asciz "Hello, SRAM!"

.section .bss.main, "aw", %nobits
stringb:
  .skip 512

