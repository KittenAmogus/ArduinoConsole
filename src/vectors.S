.section .vectors, "ax", %progbits

.global vector_table

vector_table:
  ; Reset handler, ISR0
  jmp reset_handler

  ; ISR1-ISR25
  .irp num, 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25
    jmp isr_\num
  .endr

