; =====================================
; OTHER (SP, WDT, MEMOP, DISPLAY)
; =====================================

.equ SPL, 0x3d
.equ SPH, 0x3e

.equ MCUSR, 0x34
.equ WDRF, 3

.equ WDTCSR, 0x60
.equ WDE, 3
.equ WDCE, 4

.equ BIT_OP_OR, 0
.equ BIT_OP_AND, 1
.equ BIT_OP_XOR, 2
.equ BIT_INVERT, 3
.equ BIT_FLASH, 4

.equ BLACK, 0
.equ WHITE, 1
.equ INVERT, 2

; =====================================
; TWI
; =====================================

.equ TWBR, 0xb8
.equ TWSR, 0xb9
.equ TWAR, 0xba
.equ TWDR, 0xbb
.equ TWCR, 0xbc
.equ TWAMR, 0xbd

.equ TWIE, 0
.equ TWEN, 2
.equ TWSTO, 4
.equ TWSTA, 5
.equ TWEA, 6
.equ TWINT, 7

; =====================================
; USART0
; =====================================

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

; =====================================
; GPIO D0-D13, A0-A3
; =====================================

; D8-D13
.equ PINB, 0x03
.equ DDRB, 0x04
.equ PORTB, 0x05

.irp pinB, 8,9,10,11,12,13
  .equ D\pinB, (\pinB - 8)
.endr

; A0-A3
.equ PINC, 0x06
.equ DDRC, 0x07
.equ PORTC, 0x08

.irp pinA, 0,1,2,3
  .equ A\pinA, (\pinA - 0)
.endr

; D0-D7
.equ PIND, 0x09
.equ DDRD, 0x0a
.equ PORTD, 0x0b

.irp pinD, 0,1,2,3,4,5,6,7
  .equ D\pinD, (\pinD - 0)
.endr

