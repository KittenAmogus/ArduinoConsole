OUTPUT_FORMAT("elf32-avr")
OUTPUT_ARCH(avr:5)
ENTRY(vector_table)

MEMORY
{
  FLASH   (rx)    : ORIGIN = 0x00000000, LENGTH = 30K
  SYSRAM  (rw!x)  : ORIGIN = 0x00800100, LENGTH = 512
  GAMERAM (rw!x)  : ORIGIN = 0x00800300, LENGTH = 1536  /* 512 + 1024 */
}

SECTIONS
{
  .text :
  {
    KEEP(*(.vectors))
    *(.text*)
    *(.rodata*)
    . = ALIGN(2);
  } > FLASH

  .data :
  {
    _sdata = .;
    *(.data*)
    . = ALIGN(2);
    _edata = .;
  } > SYSRAM AT> FLASH
  _sidata = LOADADDR(.data);

  _edataflash = LOADADDR(.data) + SIZEOF(.data);
  _ = ASSERT(_edataflash <= 0x1700, "ERROR: Kernel exceeded 6K-256!");

  .jmptable (0x1700) :
  {
    KEEP(*(.jmptable))
  } > FLASH

  .gameflash (0x1800): {
    _sgameflash = .;
    KEEP(*(.gameflash*))
    . = ALIGN(0x80);
    _egameflash = .;
  } > FLASH

  .bss (NOLOAD) :
  {
    _sbss = .;
    *(.bss*)
    *(COMMON)
    . = ALIGN(2);
    _ebss = .;
  } > SYSRAM

  _sstack = .;
  _estack = ORIGIN(SYSRAM) + LENGTH(SYSRAM) - 1;
  _ = ASSERT((_estack - _sstack) >= 256, "ERROR: Stack is less than 256 bytes!");

  _sgameram = ORIGIN(GAMERAM);
  _egameram = _sgameram + LENGTH(GAMERAM);
}


