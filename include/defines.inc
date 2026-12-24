/* ====================
 * GPIOs D0-D13 + A0-A5
 * ==================== */

/* D0 - D7 */
.equ PIND,  0x09
.equ DDRD,  0x0A
.equ PORTD, 0x0B

.irp pinD, 0,1,2,3,4,5,6,7
  .equ D\pinD, (\pinD - 0)
.endr

/* D8 - D13 */
.equ PINB,  0x03
.equ DDRB,  0x04
.equ PORTB, 0x05

.irp pinB, 8,9,10,11,12,13
  .equ D\pinB, (\pinB - 8)
.endr

/* A0 - A5 */
.equ PINC,  0x06
.equ DDRC,  0x07
.equ PORTC, 0x08

.irp pinA, 0,1,2,3,4,5
  .equ A\pinA, (\pinA - 0)
.endr

