BUILD_DIR ?= build
CMAKE ?= cmake
CTEST ?= ctest
CPPCHECK ?= cppcheck

.PHONY: all configure build test lint check clean

all: build

configure:
	$(CMAKE) -S . -B $(BUILD_DIR) -DCMAKE_EXPORT_COMPILE_COMMANDS=ON

build: configure
	$(CMAKE) --build $(BUILD_DIR) --parallel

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
		--error-exitcode=0 \
		--language=c++ \
		--suppress=syntaxError \
		-I include/ $$(find include -name "*.h" -o -name "*.hpp")

check: test lint

clean:
	rm -rf $(BUILD_DIR)
