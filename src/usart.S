.section .text.usart, "ax", %progbits

.global usart_init
.global usart_flush
.global usart_tx
.global usart_rx

.equ UCSR0A, 0xc0
.equ UCSR0B, 0xc1
.equ UCSR0C, 0xc2
.equ UBRR0L, 0xc4
.equ UBRR0H, 0xc5
.equ UDR0,   0xc6

.equ TXEN0, 3
.equ RXEN0, 4
.equ UDRE0, 5
.equ TXC0, 6
.equ RXC0, 7
.equ U2X0, 1
.equ UCSZ00, 1
.equ UCSZ01, 2

; Baudrate = 57600, error -0.8%
.equ UBRR0_VAL, 34
.equ USE_U2X0, 1

; usart_init()
usart_init:
  ; Set baudrate
  ldi r18, hi8(UBRR0_VAL)
  sts UBRR0H, r18
  ldi r18, lo8(UBRR0_VAL)
  sts UBRR0L, r18

  ; Set frame format 8N1
  ldi r18, ((1 << UCSZ00) | (1 << UCSZ01))
  sts UCSR0C, r18

  ; Set U2X0
  .if (USE_U2X0 == 1)
    ldi r18, (1 << U2X0)
  .else
    clr r18
  .endif
  sts UCSR0A, r18

  ; Enable receiver, transmitter
  ldi r18, ((1 << RXEN0) | (1 << TXEN0))
  sts UCSR0B, r18

  ret

; usart_tx(r24=byte) -> byte
usart_tx:
  ; Wait for empty TX buffer
  lds r18, UCSR0A
  sbrs r18, UDRE0
  rjmp usart_tx

  ; Put data into TX buffer
  sts UDR0, r24
  ret

; usart_rx() -> byte
usart_rx:
  ; Wait for data in RX buffer
  lds r18, UCSR0A
  sbrs r18, RXC0
  rjmp usart_rx

  ; Get data from RX buffer
  lds r24, UDR0
  ret

; usart_flush()
usart_flush:
  ; Skip return while RX buffer has data
  lds r18, UCSR0A
  sbrs r18, RXC0
  ret

  ; Read RX buffer
  lds r18, UDR0
  rjmp usart_flush

