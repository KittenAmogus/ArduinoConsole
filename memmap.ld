OUTPUT_FORMAT("elf32-avr")
OUTPUT_ARCH(avr:5)
ENTRY(RESET_Handler)

MEMORY
{
  FLASH   (rx)    : ORIGIN = 0x00000000, LENGTH = 30K /* RO-data, code, game data */
  SYSRAM  (rw!x)  : ORIGIN = 0x00800100, LENGTH = 1K  /* VRAM, System variables and stack */
  GAMERAM (rw!x)  : ORIGIN = 0x00800500, LENGTH = 1K  /* 1K of Game RAM */
}

SECTIONS
{
  /* FLASH-only data, code */
  .text : {
    KEEP(*(.vectors))
    *(.text*)
    *(.rodata*)
    . = ALIGN(2);
  } > FLASH

  /* Initialized data */
  .data : {
    _sdata = .;
    *(.data*)
    . = ALIGN(2);
    _edata = .;
  } > SYSRAM AT> FLASH
  _sidata = LOADADDR(.data);

  _edataflash = LOADADDR(.data) + SIZEOF(.data);
  _ = ASSERT(_edataflash <= 0x1800, "ERROR: Kernel exceeded 6K");

  /* Games data in FLASH (6K - 30K) */
  .gameflash (0x1800): {
    _sgameflash = .;
    KEEP(*(.gameflash*))
    . = ALIGN(0x80);
    _egameflash = .;
  } > FLASH

  /* Uninitialized data */
  .bss (NOLOAD) : {
    _sbss = .;
    *(.bss*)
    *(COMMON)
    . = ALIGN(2);
    _ebss = .;
  } > SYSRAM

  /* Stack */
  _sstack = .;
  _estack = ORIGIN(SYSRAM) + LENGTH(SYSRAM) - 1;
  _ = ASSERT((_estack - _sstack) >= 256, "ERROR: Stack is less than 256 bytes");

  /* 1KB of game space in RAM */
  .gameram (NOLOAD) : {
    . = ORIGIN(GAMERAM);
    _sgameram = .;
    . = ORIGIN(GAMERAM) + LENGTH(GAMERAM);
    _egameram = .;
  } > GAMERAM
}

