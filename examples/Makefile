# Makefile of the examples of Scheme+ for Chibi
# author: Damien Mattei

# make : converts the Scheme+ files of this directory (*+.scm) in output_files_directory/ (the files *-sweet+.scm , written
#        in sweet-expressions (SRFI 110) , with sweet-infix2prefix4chibi , the other ones with curly-infix2prefix4chibi) : a
#        program NAME+.scm gives output_files_directory/NAME.scm , the library matrix-by-vectors+.scm gives
#        output_files_directory/lib/matrix-by-vectors.sld
# make sssdyna : runs the program SssDyna (the subset sum problem)
# make sweet   : runs the program example-sweet (written in sweet-expressions , SRFI 110)
# make retro   : runs the program of the back propagation v3 (by vectors , translated from Scheme+ for Racket , the library
#                of matrices (matrix-by-vectors) , a record , a fixed seed)
# make must have been run first in the directory SCHEME_PLUS_FOR_CHIBI :
#   make SCHEME_PLUS_FOR_CHIBI=/path/to/Scheme+/for/Chibi
# The benchmarks are in benchmarks/ (benchmarks/run-benchmarks.sh).

SHELL := /bin/bash

# the directory of Scheme+ for Chibi
SCHEME_PLUS_FOR_CHIBI = ..
SP := $(abspath $(SCHEME_PLUS_FOR_CHIBI))

PARSER = $(SP)/curly-infix2prefix4chibi
SWEET_PARSER = $(SP)/sweet-infix2prefix4chibi

# sub directory where the converted files are written
OUT = output_files_directory

PROGRAMS = SssDyna example-sweet exo_retropropagationNhidden_layers_matrix_v3_by_vectors4chibi
RETRO = exo_retropropagationNhidden_layers_matrix_v3_by_vectors4chibi
LIBRARY = matrix-by-vectors

all: $(OUT)/lib/$(LIBRARY).sld $(addprefix $(OUT)/,$(addsuffix .scm,$(PROGRAMS)))

# the converted files are kept , an empty file after an error is not
.SECONDARY:
.DELETE_ON_ERROR:

$(OUT)/lib:
	mkdir -p $@

# a file in sweet-expressions (the rule with the shorter stem is chosen by make)
$(OUT)/%-sweet.scm: %-sweet+.scm | $(OUT)/lib
	@echo CONVERTING $< :
	$(SWEET_PARSER) $< > $@

$(OUT)/%.scm: %+.scm | $(OUT)/lib
	@echo CONVERTING $< :
	$(PARSER) $< > $@

$(OUT)/lib/%.sld: %+.scm | $(OUT)/lib
	@echo CONVERTING $< :
	$(PARSER) $< > $@

# Chibi finds the libraries of Scheme+ (its memory image , tools/run-program.sh) and the library of matrices (-I $(OUT)/lib)
RUN = $(SP)/tools/run-program.sh -I $(OUT)/lib $<

sssdyna: $(OUT)/SssDyna.scm
	$(RUN)

sweet: $(OUT)/example-sweet.scm
	$(RUN)

retro: $(OUT)/$(RETRO).scm $(OUT)/lib/$(LIBRARY).sld
	$(RUN)

.PHONY: all sssdyna sweet retro
