CXX      ?= g++
CXXFLAGS ?= -std=c++17 -O2 -Wall
PYTHON   ?= python3
JAVA     ?= java
ENTRADA  ?= exemplos/entrada.txt

BINS = bin/high_level_filter bin/output_comparator

.PHONY: all run check clean

all: $(BINS)

bin/high_level_filter: src/high_level_filter.cpp | bin
	$(CXX) $(CXXFLAGS) $< -o $@

bin/output_comparator: scripts/output_comparator.cpp | bin
	$(CXX) $(CXXFLAGS) $< -o $@

bin data:
	mkdir -p $@

# Abre a interface gráfica
run: all
	$(PYTHON) main.py

# Roda o pipeline inteiro sem interface e compara as saídas
check: all | data
	cp $(ENTRADA) data/input_raw.txt
	$(PYTHON) scripts/text_normalizer.py
	./bin/high_level_filter
	$(JAVA) -jar rars.jar nc src/low_level_filter.asm
	./bin/output_comparator

clean:
	rm -rf bin data
