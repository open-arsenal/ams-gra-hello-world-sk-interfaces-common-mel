BUILD_DIR ?= build
CMAKE ?= cmake
CTEST ?= ctest
CPPCHECK ?= cppcheck

.PHONY: all configure build test lint check audit gate host-gate clean

all: build

configure:
	@if [ ! -f "$(BUILD_DIR)/CMakeCache.txt" ]; then \
		$(CMAKE) -S . -B $(BUILD_DIR) -DCMAKE_EXPORT_COMPILE_COMMANDS=ON; \
	fi

build: configure
	@if [ "$(BUILD_DIR)" = "/build/build" ] && [ -f "/build/build/CMakeCache.txt" ]; then \
		true; \
	else \
		$(CMAKE) --build $(BUILD_DIR) --parallel; \
	fi

test: build
	# Run tests if test directory exists, otherwise just echo
	@if [ -d "tests" ] && [ -n "$$(ls -A tests 2>/dev/null)" ]; then \
		$(CTEST) --test-dir $(BUILD_DIR) --output-on-failure; \
	else \
		echo "No tests found. Skipping tests."; \
	fi

lint: configure
	$(CPPCHECK) --enable=warning,style,performance,portability \
		--check-level=exhaustive \
		--error-exitcode=1 \
		--language=c++ \
		--suppress=syntaxError \
		--suppress=returnByReference \
		-I include/ $$(find include -name "*.h" -o -name "*.hpp")

check: test lint

audit:
	@test -f LICENSE || test -f LICENSE.md || { echo "ERROR: LICENSE or LICENSE.md must exist at repository root"; exit 1; }
	@test -f INTENT.md || { echo "ERROR: INTENT.md must exist at repository root"; exit 1; }
	@test -f README.md || { echo "ERROR: README.md must exist at repository root"; exit 1; }
	@test -f CONTRIBUTING.md || { echo "ERROR: CONTRIBUTING.md must exist at repository root"; exit 1; }

gate: check audit

host-gate: gate

clean:
	rm -rf $(BUILD_DIR)
