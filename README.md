<p align="center">
  <img src="assets/logo.svg" alt="llama-classify" width="480">
</p>

<p align="center">
  <a href="https://github.com/volkanunsal-scale/llama-classify/actions/workflows/test.yml"><img src="https://github.com/volkanunsal-scale/llama-classify/actions/workflows/test.yml/badge.svg" alt="test"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue" alt="License: MIT"></a>
  <img src="https://img.shields.io/badge/python-3.9%2B-3776AB?logo=python&logoColor=white" alt="Python 3.9+">
  <img src="https://img.shields.io/badge/platform-macOS%20%7C%20Linux-lightgrey" alt="Platform: macOS and Linux">
  <img src="https://img.shields.io/badge/dependencies-none-brightgreen" alt="No dependencies">
  <img src="https://img.shields.io/badge/llama.cpp-%E2%89%A5%200.6.0-orange" alt="llama.cpp 0.6.0 or later">
  <img src="https://img.shields.io/badge/repo-private-red" alt="Private repository">
</p>

# llama-classify

`classify` is a command-line tool that labels text with a small local decision model running on llama.cpp. It sends questions to the llama.cpp router's `/v1/systemone` endpoint and prints the answers as JSON. It makes no calls to a hosted model and spends no tokens.

```console
$ classify -q @examples/triage.json --text "Customers cannot log in since the 2pm deploy."
{"state": {"text": "Customers cannot log in since the 2pm deploy."}, "answers": {"urgency": "high", "defect": true}}
```

## Documentation

| Document | Read it to |
|---|---|
| [Tutorial: classify your first messages](docs/tutorials/first-classification.md) | Install the tool and run it end to end. |
| [How to classify a batch of items](docs/how-to/classify-a-batch.md) | Label many lines from a file or a pipe. |
| [How to switch the decision model](docs/how-to/switch-the-model.md) | Use a different model than the default. |
| [How to call classify from pi and harness](docs/how-to/use-from-pi-and-harness.md) | Reach the same model through codemode. |
| [How to fix common errors](docs/how-to/fix-common-errors.md) | Resolve connection, model, and input failures. |
| [Command reference](docs/reference/command-line.md) | Look up every option, input form, and exit code. |
| [Question format reference](docs/reference/questions.md) | Look up the question types and their fields. |
| [Output format reference](docs/reference/output.md) | Look up the JSON that `classify` prints. |
| [Why a decision model, and why llama.cpp](docs/explanation/design.md) | Understand how the tool works and what it trades away. |

## Requirements

- macOS or Linux with Python 3.9 or later.
- `make` and `curl`.
- llama.cpp 0.6.0 or later, which provides the `llama` command. Version 1.1.0 is the one tested. `make setup` installs it if it is missing.
- A decision model in the Hugging Face cache. The default is `ggml-org/Kev-4B-GGUF:Q4_K_M`, about 3 GB. `make setup` downloads it.

## Install

```bash
git clone https://github.com/volkanunsal-scale/llama-classify.git ~/w/code/llama-classify
cd ~/w/code/llama-classify
make setup
```

`make setup` installs llama.cpp if it is missing, links `classify` into `~/.local/bin`, and downloads the default model. The tool has no Python dependencies beyond the standard library.

Check that it works:

```bash
make demo
```

## Make commands

Run `make` with no target to list them.

| Command | What it does |
|---|---|
| `make setup` | Install llama.cpp if missing, link `classify` onto your path, and download the model. |
| `make install-llama` | Install llama.cpp if the `llama` command is missing. |
| `make check` | Verify that `python3` and `llama` are available. |
| `make install` | Link `bin/classify` into `~/.local/bin`. |
| `make uninstall` | Remove that link. |
| `make model` | Download the model into the Hugging Face cache. |
| `make serve` | Start the llama.cpp router in the background if it is not running. |
| `make stop` | Stop the router. |
| `make status` | Show router health and the models it lists. |
| `make service-install` | Start the router at login and restart it if it exits (launchd on macOS, systemd on Linux). |
| `make service-uninstall` | Remove that login service. |
| `make test` | Run the unit tests. |
| `make demo` | Classify the example messages. |

Override a variable on the command line, for example `make model MODEL=ggml-org/OpenJev-GGUF:Q4_K_M` or `make install BINDIR=/usr/local/bin`. See the [command reference](docs/reference/command-line.md#makefile-variables) for every variable.

## Test

```bash
make test
```

The tests cover question translation and answer formatting. They do not need a running router.
