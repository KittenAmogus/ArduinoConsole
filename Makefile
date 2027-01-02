PREFIX = avr-
CC = $(PREFIX)gcc
SIZE = $(PREFIX)size
OBJCOPY = $(PREFIX)objcopy
AVRDUDE = avrdude

ARDUINO_PORT ?= /dev/ttyUSB0
FLASH_BAUDRATE ?= 115200

USE_SSD1306_CMDS ?= 0
DISPLAY_TWI_ADDR ?= 0x3c
DISPLAY_OFFSET ?= 2
DISPLAY_CONTRAST ?= 0xcf
UART_BAUDRATE = 57600
F_CPU ?= 8000000

ifneq ($(filter sim,$(MAKECMDGOALS)),)
	USE_SSD1306_CMDS = 1
	DISPLAY_OFFSET = 0
	F_CPU = 16000000
endif

CFLAGS = -mmcu=atmega328p -ffreestanding \
				 -fno-builtin -fno-common -ffunction-sections \
				 -fdata-sections -fno-tree-loop-distribute-patterns \
				 -Iinclude -Wall -Wextra \
				 $(OPT_FLAGS)

CFLAGS += -DDISPLAY_OFFSET=$(DISPLAY_OFFSET) \
					-DDISPLAY_CONTRAST=$(DISPLAY_CONTRAST) \
					-DDISPLAY_TWI_ADDR=$(DISPLAY_TWI_ADDR) \
					-DUSE_SSD1306_CMDS=$(USE_SSD1306_CMDS) \
					-DF_CPU=$(F_CPU) \
					-DUART_BAUDRATE=$(UART_BAUDRATE)

LDFLAGS = -mmcu=atmega328p -nostdlib -nostartfiles \
					-Wl,-T,memmap.ld \
					-Wl,--gc-sections \
					-Wl,-Map=build/firmware.map

SOURCES = $(shell find src -name '*.S')
OBJECTS = $(patsubst src/%.S,build/%.o,$(SOURCES))

TARGET = build/firmware

.PHONY: sim all clean flash screen

sim: all
all: $(TARGET).hex

screen:
	@echo ">> Running screen on $(PORT), baud $(BAUDRATE)"
	screen $(ARDUINO_PORT) $(UART_BAUDRATE)

flash: $(TARGET).hex
	@mkdir -p $(dir $@)
	@echo ">> Flashing $<"
	$(AVRDUDE) -c arduino -p m328p \
		-P $(ARDUINO_PORT) -b $(FLASH_BAUDRATE) \
		-U flash:w:$<:i

$(TARGET).hex: $(TARGET).elf
	@mkdir -p $(dir $@)
	@echo ">> Copying $@"
	$(OBJCOPY) -O ihex -R .eeprom $< $@

$(TARGET).elf: $(OBJECTS)
	@mkdir -p $(dir $@)
	@echo "Linking $@"
	$(CC) $(LDFLAGS) -o $@ $(OBJECTS)
	@echo ">> Calculating size"
	$(SIZE) $@
	@echo ">> Constants:"
	@echo "   F_CPU=$(F_CPU)"
	@echo "   UART_BAUDRATE=$(UART_BAUDRATE)"
	@echo "   DISPLAY_OFFSET=$(DISPLAY_OFFSET)"
	@echo "   DISPLAY_CONTRAST=$(DISPLAY_CONTRAST)"
	@echo "   DISPLAY_TWI_ADDR=$(DISPLAY_TWI_ADDR)"
	@echo "   USE_SSD1306_CMDS=$(USE_SSD1306_CMDS)"

build/%.o: src/%.S
	@mkdir -p $(dir $@)
	@echo ">> Compiling $<"
	$(CC) $(CFLAGS) -o $@ -c $<

clean:
	@echo ">> Cleaning up"
	@rm -rf build

