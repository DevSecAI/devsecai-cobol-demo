COBC     ?= cobc
COBFLAGS ?= -Wall -O2 -x -free
BINDIR   := bin
TARGET   := $(BINDIR)/devsecai-provision-check
SRC      := src/provision-check.cob

.PHONY: all clean run

all: $(TARGET)

$(BINDIR):
	mkdir -p $(BINDIR)

$(TARGET): $(SRC) | $(BINDIR)
	$(COBC) $(COBFLAGS) -o $@ $(SRC)

clean:
	rm -rf $(BINDIR)

run: $(TARGET)
	DEVSECAI_API_KEY=demo-key-12345 $(TARGET) RING-001
