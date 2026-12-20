# Command reference

## Synopsis

```text
classify -q QUESTIONS [-m MODEL] [--text TEXT | --state STATE | --each] [--full] [-j JOBS]
```

## Options

| Option | Argument | Default | Description |
|---|---|---|---|
| `-q`, `--questions` | JSON object or `@FILE` | required | The questions to ask. See [Question format](questions.md). A value that starts with `@` names a file to read. |
| `-m`, `--model` | model ID | `$CLASSIFY_MODEL`, else `ggml-org/Kev-4B-GGUF:Q4_K_M` | The model that answers. |
| `--text` | string | none | Classify the state `{"text": <string>}`. |
| `--state` | JSON object | none | Classify this object as the state. |
| `--each` | none | off | Read stdin, treat each non-empty line as one item, and print one result line per item. |
| `--full` | none | off | Print the full answer objects with probabilities. |
| `-j`, `--jobs` | integer | `2` | Number of requests in flight with `--each`. |
| `-h`, `--help` | none | none | Print usage and exit. |

`--text`, `--state`, and `--each` are mutually exclusive.

## Input

| Form | State sent to the model |
|---|---|
| `--text STRING` | `{"text": STRING}` |
| `--state JSON` | the JSON object |
| stdin, no input option | `{"text": <all of stdin, trimmed>}` |
| `--each`, line is a JSON object | that object |
| `--each`, any other line | `{"text": <line>}` |

## Output

One JSON document per result on stdout. See [Output format](output.md).

## Exit status

| Code | Meaning |
|---|---|
| 0 | Every item was classified. |
| 1 | An item failed, the input was empty, or `-q` could not be read or parsed. |
| 2 | An unrecognized option or a missing required option. |

## Environment variables

| Variable | Default | Description |
|---|---|---|
| `CLASSIFY_MODEL` | `ggml-org/Kev-4B-GGUF:Q4_K_M` | Default for `-m`. |
| `LLAMA_BASE_URL` | `http://127.0.0.1:9931` | Router URL. |
| `LLAMA_BIN` | `/opt/homebrew/bin/llama` | Path to the `llama` command, used to start the router. |
| `CLASSIFY_SERVER_LOG` | `/tmp/llama/serve.log` | Log file for a router that `classify` starts. |

## Router startup

Before each run, `classify` requests `GET /health` on the router. If the request fails, `classify` starts `llama serve` in a detached process, appends its output to `CLASSIFY_SERVER_LOG`, and polls `/health` once per second for up to 60 seconds. If the router is still down, `classify` exits with status 1.

## Makefile targets

| Target | Description |
|---|---|
| `help` | List the targets. This is the default. |
| `setup` | Run `install-llama`, `check`, `install`, and `model`. |
| `install-llama` | Install llama.cpp with Homebrew on macOS, or with the llama.app installer elsewhere, if `llama` is missing. |
| `check` | Verify that `python3` and `llama` exist. |
| `install` | Symlink `bin/classify` into `BINDIR`. |
| `uninstall` | Remove that symlink. |
| `model` | Download `MODEL` into the Hugging Face cache. |
| `serve` | Start the router in the background if it is not running. |
| `stop` | Stop the router. |
| `status` | Print router health and the models it lists. |
| `service-install` | Install a launchd agent (macOS) or systemd user unit (Linux) that starts the router at login and restarts it if it exits. |
| `service-uninstall` | Remove that service. |
| `test` | Run the unit tests. |
| `demo` | Classify `examples/messages.txt`. |

## Makefile variables

| Variable | Default | Description |
|---|---|---|
| `PREFIX` | `$HOME/.local` | Install prefix. |
| `BINDIR` | `$(PREFIX)/bin` | Directory for the symlink. |
| `MODEL` | `ggml-org/Kev-4B-GGUF:Q4_K_M` | Model for `make model`. |
| `LLAMA` | `llama` from `PATH`, else `/opt/homebrew/bin/llama` | Path to the `llama` command. |
| `PORT` | `9931` | Router port for `serve`, `status`, and `service-install`. |
| `URL` | `http://127.0.0.1:$(PORT)` | Router URL used by `serve` and `status`. |
| `LOG` | `/tmp/llama/serve.log` | Router log file. |
| `LABEL` | `com.llama-classify.router` | launchd label (macOS). |
| `PLIST` | `~/Library/LaunchAgents/$(LABEL).plist` | launchd file (macOS). |
| `UNIT` | `~/.config/systemd/user/llama-classify.service` | systemd unit file (Linux). |

Set a variable on the command line: `make install BINDIR=/usr/local/bin`.
