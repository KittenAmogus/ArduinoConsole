.section .text.usart, "ax", %progbits
.global usart_init
.global usart_tx
.global usart_rx
.global usart_putstrf
.global usart_putsf
.global usart_putstr
.global usart_puts

.equ UCSR0A, 0xc0
.equ UCSR0B, 0xc1
.equ UCSR0C, 0xc2
.equ UBRR0L, 0xc4
.equ UBRR0H, 0xc5
.equ UDR0, 0xc6

.equ UCSZ00, 1
.equ UCSZ01, 2
.equ RXEN0, 3
.equ TXEN0, 4
.equ UDRE0, 5
.equ RXC0, 7

usart_init:
  // Reset double speed
  sts UCSR0A, r1

  // Divisor
  sts UBRR0H, r25
  sts UBRR0L, r24

  // Receiver & transmitter
  ldi r24, ((1 << RXEN0) | (1 << TXEN0))
  sts UCSR0B, r24

  // Frame format 8N1
  ldi r24, ((1 << UCSZ00) | (1 << UCSZ01))
  sts UCSR0C, r24

  ret

usart_tx:
  lds r18, UCSR0A
  sbrs r18, UDRE0
  rjmp usart_tx
  sts UDR0, r24
  ret

usart_rx:
  lds r18, UCSR0A
  sbrs r18, RXC0
  rjmp usart_rx
  lds r24, UDR0
  clr r25
  ret

usart_putstrf:
  movw r30, r24
1:
  lpm r24, Z+
  tst r24
  breq 2f
  call usart_tx
  rjmp 1b
2:
  ret

usart_putsf:
  call usart_putstrf
  clr r25
  ldi r24, '\r'
  call usart_tx
  ldi r24, '\n'
  call usart_tx
  ret

usart_putstr:
  movw r30, r24
1:
  ld r24, Z+
  tst r24
  breq 2f
  call usart_tx
  rjmp 1b
2:
  ret

usart_puts:
  call usart_putstr
  clr r25
  ldi r24, '\r'
  call usart_tx
  ldi r24, '\n'
  call usart_tx
  ret

