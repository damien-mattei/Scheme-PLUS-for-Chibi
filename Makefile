# Makefile of Scheme+ for Chibi (Chibi 0.12)
# author: Damien Mattei

# make           : writes the memory images lib/scheme+.img (the libraries of a program) and lib/parser.img (the converters) , that make
#                  a program start in 0.03 s (Chibi has no compiled file)
#                  make CHIBI=/path/bin/chibi-scheme the first time when it is not in the PATH (the path is kept in .chibi)
# make check     : loads every library of Scheme+ alone and tells the ones that Chibi can not load
# make test      : the tests (tests/run-tests.sh , tests/annotation.sh , tests/errors.sh , the test suite of the sweet-expressions)
# make examples  : converts the examples (examples/Makefile)
# to remove what make writes : the directory lib/ , the file .chibi and the directories output_files_directory of examples/

SHELL := /bin/bash

.DELETE_ON_ERROR:

CHIBI := $(or $(CHIBI),$(shell cat .chibi 2>/dev/null),chibi-scheme)

LIBRARIES := $(wildcard Scheme+/*.sld SRFI-105/*.sld SRFI-110/*.sld)

# the standard libraries that are in the images
STANDARD := scheme.base scheme.case-lambda scheme.char scheme.complex scheme.cxr scheme.eval scheme.file scheme.inexact scheme.lazy \
	scheme.load scheme.process-context scheme.read scheme.repl scheme.time scheme.write srfi.1 srfi.69 srfi.130 srfi.151

all: lib/scheme+.img lib/parser.img

.chibi:
	@$(CHIBI) -V | grep -q "0\.12" || { echo "Chibi 0.12 is required"; exit 1; }
	@echo "$(CHIBI)" > .chibi

lib/scheme+.img: Scheme+.sld $(LIBRARIES) | .chibi
	@mkdir -p lib; rm -f $@
	@$(CHIBI) -I . $(STANDARD:%=-m%) -mScheme+ -d $@ 2>&1 | { grep -v "already defined binding" || true; }
	@[ -e $@ ] && echo "$@ : the libraries of a program"

lib/parser.img: Scheme+.sld $(LIBRARIES) | .chibi
	@mkdir -p lib; rm -f $@
	@$(CHIBI) -I . $(STANDARD:%=-m%) -mSRFI-105.SRFI-105-curly-infix -mSRFI-105.annot+ -mSRFI-105.parser-common -mSRFI-105.chibi-writer \
		-mSRFI-110.kernel -mScheme+.care-of-quotes -d $@ 2>&1 | { grep -v "already defined binding" || true; }
	@[ -e $@ ] && echo "$@ : the converters"

check: .chibi
	tools/check-libraries.sh

test: all
	tests/annotation.sh
	tests/errors.sh
	tests/run-tests.sh
	cd tests && ../tools/run-program.sh run-sweet-testsuite.scm

examples: all
	$(MAKE) -C examples

.PHONY: all check test examples
