COBC     ?= cobc
COBFLAGS ?= -Wall -O2 -x -free
BINDIR   := bin
TARGET   := $(BINDIR)/cobrix-claims-batch
SOURCES  := src/provision-check.cob src/reprice-plugin.cob
COPYBOOKS := src/copybooks/runtime.cpy

.PHONY: all clean run test

all: $(TARGET)

$(BINDIR):
	mkdir -p $(BINDIR)

$(TARGET): $(SOURCES) $(COPYBOOKS) | $(BINDIR)
	$(COBC) $(COBFLAGS) -I src/copybooks -o $@ $(SOURCES)

clean:
	rm -rf $(BINDIR)

run: $(TARGET)
	LEGACY_BATCH_KEY=demo-batch-key $(TARGET) authorize CLM-1001 night-shift

test: $(TARGET)
	sh tests/smoke.sh
