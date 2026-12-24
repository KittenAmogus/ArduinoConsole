CC = avr-gcc
SIZE = avr-size
OBJCOPY = avr-objcopy
AVRDUDE = avrdude

PORT ?= /dev/ttyUSB0
DEBUG ?= 0
BAUDRATE ?= 115200

ifeq ($(DEBUG), 1)
	OPT_FLAGS = -O0 -g3 -DDEBUG
else
	OPT_FLAGS = -Os -DNDEBUG
endif

CFLAGS = -mmcu=atmega328p -ffreestanding \
				 -fno-builtin -fno-common -ffunction-sections \
				 -fdata-sections -fno-tree-loop-distribute-patterns \
				 -Iinclude -Wall -Wextra \
				 $(OPT_FLAGS)

LDFLAGS = -mmcu=atmega328p -nostdlib -nostartfiles \
					-Wl,-T,memmap.ld \
					-Wl,--gc-sections \
					-Wl,-Map=build/firmware.map

CSOURCES = $(shell find src -name '*.c')
SSOURCES = $(shell find src -name '*.S')
SOURCES = $(CSOURCES) $(SSOURCES)
OBJECTS = $(patsubst src/%,build/%.o,$(SOURCES))

TARGET = build/firmware

.PHONY: all clean flash screen

all: $(TARGET).hex

screen:
	@echo ">> Running screen on $(PORT), baud $(BAUDRATE)"
	screen $(PORT) $(BAUDRATE)

flash: $(TARGET).hex
	@mkdir -p $(dir $@)
	@echo ">> Flashing $<"
	$(AVRDUDE) -c arduino -p m328p \
		-P $(PORT) -b $(BAUDRATE) \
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

build/%.o: src/%
	@mkdir -p $(dir $@)
	@echo ">> Compiling $<"
	$(CC) $(CFLAGS) -o $@ -c $<

clean:
	@echo ">> Cleaning up"
	@rm -rf build

