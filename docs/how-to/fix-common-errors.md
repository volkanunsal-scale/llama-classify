# How to fix common errors

Use this guide to resolve a failing `classify` command.

## classify: router did not come up

The message is `classify: router did not come up at http://127.0.0.1:9931; see /tmp/llama/serve.log`.

1. Read the log:

   ```bash
   tail -20 /tmp/llama/serve.log
   ```

2. If the log shows the port is already in use, another process holds port 9931. Find it:

   ```bash
   lsof -nP -iTCP:9931 -sTCP:LISTEN
   ```

3. If `llama` is not found, set its path:

   ```bash
   export LLAMA_BIN=$(command -v llama)
   ```

4. If the router runs on a different port, point `classify` at it:

   ```bash
   export LLAMA_BASE_URL=http://127.0.0.1:9000
   ```

## model '...' not found

The router does not list the model you named.

1. List what the router sees:

   ```bash
   make status
   ```

2. If the model is missing and you downloaded it after the router started, restart it with `make stop` and `make serve`.

3. If the model was never downloaded, download it:

   ```bash
   make model
   ```

4. Pass the ID exactly as listed, including the quantization suffix.

## "type" must be one of: choice, score

The router rejected a question type. `classify` sends `bool` questions as a two-option choice, so you see this only for a type the tool does not recognize, such as a misspelling. Use `choice`, `score`, or `bool`. See the [question format reference](../reference/questions.md).

## --questions is not valid JSON

The `-q` value is not valid JSON. Pass a file with `@`, or quote the inline JSON so the shell does not strip the double quotes:

```bash
classify -q '{"ok":{"type":"bool","instructions":"Is it ok?"}}' --text "fine"
```

## cannot read FILE

`-q @FILE` named a file that does not exist or cannot be read. Check the path. A relative path resolves from the current directory.

## no input on stdin

You gave no `--text` or `--state` and stdin was empty. Pipe text in, or pass `--text`:

```bash
echo "Checkout is down." | classify -q @questions.json
```

## Answers have low confidence

A `confidence` near 0 means the probability is spread across the options. Reword the `criteria` so each label describes a distinct case, or use a larger model. See [How to switch the decision model](switch-the-model.md).

## Related

- [Command reference](../reference/command-line.md) lists exit codes and environment variables.
