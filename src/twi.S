.section .text.twi, "ax", %progbits

.global twi_init
.global twi_start
.global twi_write
.global twi_stop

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

.equ TWI_STANDART_F, 100000
.equ TWI_FASTMODE_F, 400000
.equ TWI_333KHZ_F,   333333

.equ TWBR_STANDART, (((F_CPU / TWI_STANDART_F) - 16) / 2)
.equ TWBR_FASTMODE, (((F_CPU / TWI_FASTMODE_F) - 16) / 2)
.equ TWBR_333KHZ,   (((F_CPU / TWI_333KHZ_F) - 16) / 2)

.equ TWI_USE_FASTMODE,     1  ; Use to increase TWI speed 4x
.equ TWI_USE_333_OVERRIDE, 0  ; Use if FASTMODE is not stable (3.3x instead)

; twi_init()
twi_init:
  ; Clear prescaler
  sts TWSR, r1

  ; Set bitrate
  .if TWI_USE_333_OVERRIDE == 1
    ldi r18, TWBR_333KHZ    ; 333kHz
  .elif TWBR_FASTMODE == 1
    ldi r18, TWBR_FASTMODE  ; 400kHz
  .else
    ldi r18, TWBR_STANDART  ; 100kHz
  .endif

  sts TWBR, r18

  ; Enable TWI
  ldi r18, (1 << TWEN)
  sts TWCR, r18
  ret

; twi_start(r24=slave_addr)
twi_start:
  ; Wait for TWSTO clear
1:
  lds r18, TWCR
  sbrc r18, TWSTO
  rjmp 1b

  ; Send START condition
  ldi r18, ((1 << TWINT) | (1 << TWSTA) | (1 << TWEN))
  sts TWCR, r18

  ; Wait for TWINT flag
1:
  lds r18, TWCR
  sbrs r18, TWINT
  rjmp 1b

  lsl r24 ; Write SLA+W in twi_write

; twi_write(r24=byte)
twi_write:
  ; Write byte
  sts TWDR, r24

  ; Clear TWINT
  ldi r18, ((1 << TWINT) | (1 << TWEN))
  sts TWCR, r18

  ; Wait for TWINT flag
1:
  lds r18, TWCR
  sbrs r18, TWINT
  rjmp 1b
  ret

; twi_stop()
twi_stop:
  ldi r18, ((1 << TWINT) | (1 << TWSTO) | (1 << TWEN))
  sts TWCR, r18
  ret

