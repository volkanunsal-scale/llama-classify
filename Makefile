PREFIX ?= $(HOME)/.local
BINDIR ?= $(PREFIX)/bin
MODEL ?= ggml-org/Kev-4B-GGUF:Q4_K_M
LLAMA ?= $(shell command -v llama 2>/dev/null || echo /opt/homebrew/bin/llama)
PORT ?= 9931
URL ?= http://127.0.0.1:$(PORT)
LOG ?= /tmp/llama/serve.log
LABEL ?= com.llama-classify.router
OS := $(shell uname -s)
PLIST ?= $(HOME)/Library/LaunchAgents/$(LABEL).plist
UNIT ?= $(HOME)/.config/systemd/user/llama-classify.service

.DEFAULT_GOAL := help
.PHONY: help setup install-llama check install uninstall model serve stop status service-install service-uninstall test demo

help: ## List the available targets
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z_-]+:.*## / {printf "  %-17s %s\n", $$1, $$2}' $(MAKEFILE_LIST)
	@echo
	@echo "Variables: PREFIX=$(PREFIX) BINDIR=$(BINDIR) MODEL=$(MODEL)"

setup: install-llama check install model ## Install llama.cpp if missing, then the command and the model

install-llama: ## Install llama.cpp if the llama command is missing
	@if test -x "$(LLAMA)"; then echo "llama already installed: $(LLAMA)"; \
	elif [ "$(OS)" = Darwin ] && command -v brew >/dev/null; then brew install llama.cpp; \
	else curl -LsSf https://llama.app/install.sh | sh; fi

check: ## Verify that python3 and llama are available
	@command -v python3 >/dev/null || { echo "python3 not found"; exit 1; }
	@test -x "$(LLAMA)" || { echo "llama not found; install llama.cpp (brew install llama.cpp)"; exit 1; }
	@echo "python3: $$(python3 --version)"
	@echo "llama:   $$($(LLAMA) --version 2>&1 | head -1)"

install: ## Symlink bin/classify into BINDIR
	@mkdir -p "$(BINDIR)"
	ln -sf "$(CURDIR)/bin/classify" "$(BINDIR)/classify"
	@echo "Installed $(BINDIR)/classify"
	@case ":$$PATH:" in *":$(BINDIR):"*) ;; *) echo "Note: $(BINDIR) is not on your PATH";; esac

uninstall: ## Remove the symlink from BINDIR
	rm -f "$(BINDIR)/classify"

model: ## Download MODEL into the Hugging Face cache
	"$(LLAMA)" download -hf "$(MODEL)"

serve: ## Start the llama.cpp router in the background if it is not running
	@if curl -sf "$(URL)/health" >/dev/null; then echo "Router already running at $(URL)"; \
	else mkdir -p "$(dir $(LOG))"; nohup "$(LLAMA)" serve >> "$(LOG)" 2>&1 & \
	for i in $$(seq 1 60); do curl -sf "$(URL)/health" >/dev/null && echo "Router started at $(URL)" && exit 0; sleep 1; done; \
	echo "Router did not start; see $(LOG)"; exit 1; fi

stop: ## Stop the llama.cpp router
	-pkill -f "llama serve"

status: ## Show router health and the models it lists
	@curl -sf "$(URL)/health" >/dev/null || { echo "Router is not running at $(URL)"; exit 1; }
	@curl -s "$(URL)/v1/models" | python3 -c 'import json,sys; [print(m["id"], ",".join(m["architecture"]["output_modalities"]), m["status"]["value"]) for m in json.load(sys.stdin)["data"]]'

service-install: ## Run the router at login and restart it if it exits (launchd or systemd)
	@test -x "$(LLAMA)" || { echo "llama not found; run make install-llama"; exit 1; }
	@mkdir -p "$(dir $(LOG))"
ifeq ($(OS),Darwin)
	@mkdir -p "$(dir $(PLIST))"
	sed -e 's|@LABEL@|$(LABEL)|g' -e 's|@LLAMA@|$(LLAMA)|g' -e 's|@PORT@|$(PORT)|g' -e 's|@LOG@|$(LOG)|g' service/llama-classify.plist.in > "$(PLIST)"
	-launchctl bootout gui/$$(id -u) "$(PLIST)" 2>/dev/null
	launchctl bootstrap gui/$$(id -u) "$(PLIST)"
	@echo "Installed $(PLIST)"
else
	@mkdir -p "$(dir $(UNIT))"
	sed -e 's|@LLAMA@|$(LLAMA)|g' -e 's|@PORT@|$(PORT)|g' -e 's|@LOG@|$(LOG)|g' service/llama-classify.service.in > "$(UNIT)"
	systemctl --user daemon-reload
	systemctl --user enable --now llama-classify.service
	@echo "Installed $(UNIT)"
endif

service-uninstall: ## Remove the login service
ifeq ($(OS),Darwin)
	-launchctl bootout gui/$$(id -u) "$(PLIST)" 2>/dev/null
	rm -f "$(PLIST)"
else
	-systemctl --user disable --now llama-classify.service
	rm -f "$(UNIT)"
	-systemctl --user daemon-reload
endif

test: ## Run the unit tests
	python3 -m unittest discover -s tests -v

demo: ## Classify the example messages
	./bin/classify -q @examples/triage.json --each < examples/messages.txt
