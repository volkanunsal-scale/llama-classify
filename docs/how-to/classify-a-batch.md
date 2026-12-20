# How to classify a batch of items

Use this guide to label many items in one command, from a text file, a pipe, or JSON records.

It assumes `classify` is installed and a decision model is downloaded. If not, follow the [tutorial](../tutorials/first-classification.md) first.

## Classify a file with one item per line

```bash
classify -q @questions.json --each < items.txt > results.jsonl
```

`classify` reads each non-empty line as one item and prints one JSON line per item, in input order. Redirecting stdout to `results.jsonl` gives a file you can process line by line.

## Classify the output of another command

```bash
gh issue list --json title --jq '.[].title' | classify -q @questions.json --each
```

## Classify structured records

Give each line as a JSON object. The object becomes the state the model reads, so it can carry several fields:

```bash
printf '%s\n' \
  '{"title":"500 on checkout","body":"EU only"}' \
  '{"title":"Add dark mode","body":"Settings page"}' \
  | classify -q @questions.json --each
```

A line that is not a JSON object is wrapped as `{"text": "<line>"}`. You can mix both forms in one input.

## Keep only the answers

Pipe the result through `jq` to drop the echoed state:

```bash
classify -q @questions.json --each < items.txt | jq -c .answers
```

## Filter on an answer

Select the items judged high urgency:

```bash
classify -q @questions.json --each < items.txt \
  | jq -r 'select(.answers.urgency == "high") | .state.text'
```

## Keep only confident answers

Print probabilities with `--full`, then filter on `confidence`:

```bash
classify -q @questions.json --each --full < items.txt \
  | jq -c 'select(.answers.urgency.confidence >= 0.5)'
```

With `--full` and `--each`, each result is still one JSON line.

## Handle failures

`classify` exits with status 1 if any item failed, and it still prints a line for every item. A failed item has an `error` field instead of `answers`. List the failures:

```bash
classify -q @questions.json --each < items.txt | jq -c 'select(.error)'
```

## Change the parallelism

`-j` sets how many requests run at once. It defaults to 2:

```bash
classify -q @questions.json --each -j 4 < items.txt
```

The router serves one loaded model, so higher values mostly queue requests. Raise `-j` only if the router has spare capacity, for example when it was started with several slots.

## Related

- [Command reference](../reference/command-line.md) lists every option.
- [Output format reference](../reference/output.md) describes each field you can filter on.
