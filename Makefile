SHELL := /bin/bash
.SHELLFLAGS := -eo pipefail -c
.DEFAULT_GOAL := build
.PHONY: build test reference reports learn45 optional graphs cjpm

build:
	bash tools/build.sh

reference:
	python3 tools/verify.py reference

test: build
	mkdir -p logs
	python3 tools/verify.py all | tee logs/verification.txt
	python3 tests/frontend.py --verbose | tee logs/frontend.txt
	python3 tests/semantics_extra.py ./sysyc | tee logs/semantics.txt
	python3 tests/test_ir.py | tee logs/typed-ir.txt
	python3 tests/guide19.py | tee logs/guide19.txt
	python3 tools/check_official_runtime.py | tee logs/official-runtime.txt

learn45:
	python3 tools/learn45.py

graphs: build
	python3 tools/graphs.py draw testbench/testcases/student/price.sy --out logs/optional/graphs

cjpm: build
	bash tools/cjpm_build.sh

optional: test
	mkdir -p logs/optional
	python3 tests/backend45.py | tee logs/optional/backend.txt
	python3 tests/rv_abi.py | tee logs/optional/abi.txt
	python3 tests/regalloc.py | tee logs/optional/regalloc.txt
	python3 tests/diagnostics_extra.py ./sysyc | tee logs/optional/diagnostics.txt
	python3 tests/cfg_graphs.py | tee logs/optional/cfg.txt
	python3 tests/c0_extra.py --rv | tee logs/optional/c0.txt
	python3 tests/tensor_extra.py --official | tee logs/optional/tensor.txt
	bash tools/cjpm_build.sh

reports: optional learn45
	python3 tools/reports.py
