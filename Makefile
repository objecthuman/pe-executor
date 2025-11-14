# PE-Executor Makefile
# Simple Wine-like PE executor for Linux

# Compiler and flags
CC := gcc
CFLAGS := -Wall -Wextra -Werror -std=c11
INCLUDES := -Iinclude
LDFLAGS :=
LIBS :=

# Directories
SRC_DIR := src
INC_DIR := include
BUILD_DIR := build
BIN_DIR := bin

# Project name
TARGET := pe-executor

# Source files
SRCS := $(wildcard $(SRC_DIR)/*.c)
OBJS := $(SRCS:$(SRC_DIR)/%.c=$(BUILD_DIR)/%.o)
DEPS := $(OBJS:.o=.d)

# Build modes
DEBUG_FLAGS := -g -O0 -DDEBUG -fsanitize=address,undefined
RELEASE_FLAGS := -O2 -DNDEBUG -s

# Default build (debug)
BUILD_TYPE ?= debug

ifeq ($(BUILD_TYPE),release)
    CFLAGS += $(RELEASE_FLAGS)
else
    CFLAGS += $(DEBUG_FLAGS)
    LDFLAGS += -fsanitize=address,undefined
endif

# Colors for pretty output
COLOR_RESET := \033[0m
COLOR_BOLD := \033[1m
COLOR_GREEN := \033[32m
COLOR_BLUE := \033[34m
COLOR_YELLOW := \033[33m

# Phony targets
.PHONY: all clean debug release run test compile_commands help

# Default target
all: $(BIN_DIR)/$(TARGET)

# Debug build
debug:
	@$(MAKE) BUILD_TYPE=debug all

# Release build
release:
	@$(MAKE) BUILD_TYPE=release all

# Link executable
$(BIN_DIR)/$(TARGET): $(OBJS) | $(BIN_DIR)
	@echo "$(COLOR_BOLD)$(COLOR_GREEN)[LINK]$(COLOR_RESET) $@"
	@$(CC) $(LDFLAGS) -o $@ $^ $(LIBS)
	@echo "$(COLOR_BOLD)$(COLOR_BLUE)[BUILD COMPLETE]$(COLOR_RESET) $(BUILD_TYPE) mode"

# Compile source files
$(BUILD_DIR)/%.o: $(SRC_DIR)/%.c | $(BUILD_DIR)
	@echo "$(COLOR_BOLD)$(COLOR_YELLOW)[CC]$(COLOR_RESET) $<"
	@$(CC) $(CFLAGS) $(INCLUDES) -MMD -MP -c $< -o $@

# Create directories
$(BUILD_DIR):
	@mkdir -p $(BUILD_DIR)

$(BIN_DIR):
	@mkdir -p $(BIN_DIR)

# Include dependency files
-include $(DEPS)

# Generate compile_commands.json for clangd LSP
compile_commands:
	@echo "$(COLOR_BOLD)$(COLOR_BLUE)[GEN]$(COLOR_RESET) compile_commands.json"
	@echo '[' > compile_commands.json
	@first=true; \
	for src in $(SRCS); do \
		if [ "$$first" = true ]; then \
			first=false; \
		else \
			echo ',' >> compile_commands.json; \
		fi; \
		echo '  {' >> compile_commands.json; \
		echo '    "directory": "$(shell pwd)",' >> compile_commands.json; \
		echo '    "command": "$(CC) $(CFLAGS) $(INCLUDES) -c $$src",' >> compile_commands.json; \
		echo '    "file": "$$src"' >> compile_commands.json; \
		echo -n '  }' >> compile_commands.json; \
	done
	@echo '' >> compile_commands.json
	@echo ']' >> compile_commands.json
	@echo "$(COLOR_BOLD)$(COLOR_GREEN)[DONE]$(COLOR_RESET) compile_commands.json generated for clangd"

# Run the program
run: $(BIN_DIR)/$(TARGET)
	@echo "$(COLOR_BOLD)$(COLOR_BLUE)[RUN]$(COLOR_RESET) $(BIN_DIR)/$(TARGET)"
	@./$(BIN_DIR)/$(TARGET)

# Run with test PE file
test: $(BIN_DIR)/$(TARGET)
	@echo "$(COLOR_BOLD)$(COLOR_BLUE)[TEST]$(COLOR_RESET) Running with win_exp.exe"
	@./$(BIN_DIR)/$(TARGET) $(BIN_DIR)/win_exp.exe

# Clean build artifacts
clean:
	@echo "$(COLOR_BOLD)$(COLOR_YELLOW)[CLEAN]$(COLOR_RESET) Removing build artifacts"
	@rm -rf $(BUILD_DIR) $(BIN_DIR)/$(TARGET) compile_commands.json

# Clean everything including binaries
distclean: clean
	@echo "$(COLOR_BOLD)$(COLOR_YELLOW)[DISTCLEAN]$(COLOR_RESET) Removing all generated files"
	@rm -rf $(BIN_DIR)

# Format code using clang-format
format:
	@echo "$(COLOR_BOLD)$(COLOR_BLUE)[FORMAT]$(COLOR_RESET) Formatting source files"
	@clang-format -i $(SRC_DIR)/*.c $(INC_DIR)/*.h 2>/dev/null || echo "clang-format not installed"

# Run static analysis with clang-tidy
lint:
	@echo "$(COLOR_BOLD)$(COLOR_BLUE)[LINT]$(COLOR_RESET) Running clang-tidy"
	@clang-tidy $(SRCS) -- $(CFLAGS) $(INCLUDES) 2>/dev/null || echo "clang-tidy not installed"

# Help target
help:
	@echo "$(COLOR_BOLD)PE-Executor Makefile$(COLOR_RESET)"
	@echo ""
	@echo "$(COLOR_BOLD)Targets:$(COLOR_RESET)"
	@echo "  $(COLOR_GREEN)all$(COLOR_RESET)              - Build the project (default: debug mode)"
	@echo "  $(COLOR_GREEN)debug$(COLOR_RESET)            - Build with debug symbols and sanitizers"
	@echo "  $(COLOR_GREEN)release$(COLOR_RESET)          - Build optimized release version"
	@echo "  $(COLOR_GREEN)run$(COLOR_RESET)              - Build and run the executable"
	@echo "  $(COLOR_GREEN)test$(COLOR_RESET)             - Build and run with bin/win_exp.exe"
	@echo "  $(COLOR_GREEN)compile_commands$(COLOR_RESET) - Generate compile_commands.json for LSP"
	@echo "  $(COLOR_GREEN)format$(COLOR_RESET)           - Format code with clang-format"
	@echo "  $(COLOR_GREEN)lint$(COLOR_RESET)             - Run static analysis with clang-tidy"
	@echo "  $(COLOR_GREEN)clean$(COLOR_RESET)            - Remove build artifacts"
	@echo "  $(COLOR_GREEN)distclean$(COLOR_RESET)        - Remove all generated files"
	@echo "  $(COLOR_GREEN)help$(COLOR_RESET)             - Show this help message"
	@echo ""
	@echo "$(COLOR_BOLD)Usage:$(COLOR_RESET)"
	@echo "  make              # Build debug version"
	@echo "  make release      # Build release version"
	@echo "  make run          # Build and run"
	@echo "  make test         # Test with win_exp.exe"
