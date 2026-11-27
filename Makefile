.DEFAULT_GOAL := help

# Local developer shortcuts for TradeTide's CMake and Python workflows.
# Override defaults as needed, for example: make PYTHON=python3.13 quick
PYTHON ?= .venv/bin/python
BUILD_DIR ?= build
DOCS_BUILD_DIR ?= docs/_build
DOCS_PYTHONPATH ?= ../MartinPdeS-docs
ROOT_DIR := $(CURDIR)
PYBIND11_DIR = $(shell $(PYTHON) -m pybind11 --cmakedir)
TAG_VERSION ?= $(or $(VERSION),$(filter v%,$(MAKECMDGOALS)))
RELEASE_KIND := $(filter major minor patch,$(MAKECMDGOALS))

.PHONY: help bootstrap configure build install uninstall quick rebuild editable quality test docs check release-check tag release major minor patch clean

ifneq ($(filter tag,$(MAKECMDGOALS)),)
ifneq ($(strip $(TAG_VERSION)),)
.PHONY: $(TAG_VERSION)
$(TAG_VERSION):
	@:
endif
endif

help:
	@echo "TradeTide development commands"
	@echo ""
	@echo "  make editable              Build and install an editable package"
	@echo "  make test                  Run the test suite"
	@echo "  make quality               Run static checks"
	@echo "  make check                 Run quality and tests"
	@echo "  make release-check         Check version metadata consistency"
	@echo "  make tag VERSION=vX.Y.Z    Create a release commit and annotated tag"
	@echo "  make release patch         Create the next patch release and tag"
	@echo "  make release minor         Create the next minor release and tag"
	@echo "  make release major         Create the next major release and tag"

bootstrap:
	$(PYTHON) -m pip install --upgrade pip
	$(PYTHON) -m pip install --upgrade "scikit-build-core>=0.3.3" pybind11

quality:
	$(PYTHON) -m ruff check TradeTide tests
	$(PYTHON) -m mypy TradeTide/execution.py TradeTide/performance.py TradeTide/validation.py

test:
	MPLBACKEND=Agg $(PYTHON) -m pytest --config-file=pytest.ini

docs:
	PYTHONPATH="$(DOCS_PYTHONPATH)" $(PYTHON) -m sphinx -M html docs/source $(DOCS_BUILD_DIR)

check: quality test

release-check:
	$(PYTHON) -m martinpdes_maintenance.cli check $(if $(VERSION),--version $(VERSION),)

tag:
	$(PYTHON) -m martinpdes_maintenance.cli tag "$(TAG_VERSION)"

release:
	@test "$(words $(RELEASE_KIND))" -eq 1 || { echo "usage: make release [patch|minor|major]" >&2; exit 2; }
	@set -eu; release_tag="$$($(PYTHON) -m martinpdes_maintenance.cli next $(RELEASE_KIND))"; \
	$(PYTHON) -m martinpdes_maintenance.cli tag "$$release_tag"; \
	git push origin HEAD "refs/tags/$$release_tag"

major minor patch:
	@:

configure:
	cmake -S . -B $(BUILD_DIR) \
		-Dpybind11_DIR="$(PYBIND11_DIR)" \
		-DPython_EXECUTABLE="$$(which $(PYTHON))" \
		-DCMAKE_INSTALL_PREFIX="$(ROOT_DIR)"

build:
	cmake --build $(BUILD_DIR) -j

install:
	cmake --install $(BUILD_DIR)

uninstall:
	$(PYTHON) -m pip uninstall -y TradeTide

quick: configure build install

rebuild: configure build install

editable: bootstrap
	$(PYTHON) -m pip install --no-build-isolation -Cbuild-dir=$(BUILD_DIR) -Ceditable.rebuild=false -Ceditable.mode=inplace -e .

clean:
	@echo "Removing TradeTide build products"
	rm -rf $(BUILD_DIR) .skbuild
	rm -f TradeTide/*.so TradeTide/*.a
	rm -rf .pytest_cache htmlcov .coverage

# Install the generator with: python -m pip install --group readme
.PHONY: readme
readme:
	$(PYTHON) -m martinpdes_maintenance.cli readme
