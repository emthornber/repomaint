################################################################################
# Makefile for installing scripts to ~/bin
#
#	17 February, 2026 - E M Thornber
#	Created
#
################################################################################

DEST = $(HOME)/bin

SOURCES = \
	add_debian_package.bash \
	delunref_debian_package.bash \
	remove_debian_package.bash

SCRIPTS = $(SOURCES:%.bash=$(DEST)/%)

all: clean install

.PHONY: clean install

clean:
	rm -f $(SCRIPTS)

install: bindir $(SCRIPTS)

$(SCRIPTS): $(DEST)/%: %.bash
	cp $< $@
	chmod +x $@

bindir: $(DEST)

$(DEST):
	mkdir -p $(DEST)