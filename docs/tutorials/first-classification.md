# Tutorial: classify your first messages

In this tutorial we will install `classify` with `make setup`, download a small decision model, and sort four support messages by urgency and by whether they describe a defect. When we finish, we will have a working local classifier and a command we can point at any text.

We need about 3 GB of free disk space, `make`, and a few minutes. We do not need an account or an API key.

## Step 1: Get the tool

We clone the repository:

```bash
git clone https://github.com/volkanunsal-scale/llama-classify.git ~/w/code/llama-classify
cd ~/w/code/llama-classify
```

We list the commands the Makefile offers:

```bash
make
```

We should see a list of targets, starting with `help` and `setup`.

## Step 2: Run setup

One command installs llama.cpp if it is missing, links `classify` onto our path, and downloads the 3 GB Kev-4B decision model:

```bash
make setup
```

The download takes a few minutes. When it finishes, the last line printed is the path of the model file under `~/.cache/huggingface/hub`.

## Step 3: Check the installation

We check that the command runs:

```bash
classify --help
```

We should see a usage message that begins with `usage: classify`. If the shell says `command not found`, `~/.local/bin` is not on our `PATH`. We add it and open a new terminal.

## Step 4: Classify one message

We look at the questions we will ask. Open `examples/triage.json`. It holds two questions: how urgent the message is, and whether it describes a defect.

Now we run the classifier:

```bash
classify -q @examples/triage.json --text "Customers cannot log in since the 2pm deploy."
```

The first run takes longer than the rest, because `classify` starts the llama.cpp router and the router loads the model. We should see:

```json
{"state": {"text": "Customers cannot log in since the 2pm deploy."}, "answers": {"urgency": "high", "defect": true}}
```

The model has judged the message as high urgency and as a defect.

## Step 5: Classify a message that is not a defect

We run a message that asks for a feature instead:

```bash
classify -q @examples/triage.json --text "Please add dark mode to the settings page."
```

We should see:

```json
{"state": {"text": "Please add dark mode to the settings page."}, "answers": {"urgency": "low", "defect": false}}
```

This time urgency is `low` and `defect` is `false`. The same questions gave different answers for different text.

## Step 6: Classify a file of messages

The repository includes four messages in `examples/messages.txt`. We classify all of them at once:

```bash
classify -q @examples/triage.json --each < examples/messages.txt
```

We should see four lines of JSON, one per message, in the same order as the input:

```json
{"state": {"text": "Customers cannot log in since the 2pm deploy."}, "answers": {"urgency": "high", "defect": true}}
{"state": {"text": "Please add dark mode to the settings page."}, "answers": {"urgency": "low", "defect": false}}
{"state": {"text": "Checkout returns 500 for all EU users."}, "answers": {"urgency": "high", "defect": true}}
{"state": {"text": "How do I rotate my API key?"}, "answers": {"urgency": "low", "defect": false}}
```

## Step 7: See how sure the model is

We add `--full` to print the probabilities behind an answer:

```bash
classify -q @examples/triage.json --text "Typo on the pricing page." --full
```

We should see the probability the model gave each option, and a `confidence` value for each choice. Our output will differ slightly in the decimals, but `urgency` should be spread across the options rather than concentrated on one:

```json
{
  "state": {
    "text": "Typo on the pricing page."
  },
  "answers": {
    "urgency": {
      "type": "choice",
      "choice": "medium",
      "probabilities": {
        "low": 0.3171646146510529,
        "medium": 0.4123491880107518,
        "high": 0.27048619733819523
      },
      "confidence": 0.11852378201612775
    },
    "defect": {
      "type": "bool",
      "probability": 0.43444929885297356
    }
  }
}
```

The low confidence of about 0.12 tells us the model found this message ambiguous.

## What we built

We now have a local classifier that sorts text against questions we define. We installed the tool, downloaded a model, classified one message, classified a batch, and read the probabilities behind an answer.

## Next steps

- To label your own file of items, follow [How to classify a batch of items](../how-to/classify-a-batch.md).
- To write your own questions, see the [question format reference](../reference/questions.md).
- To learn why the tool is built this way, read [Why a decision model, and why llama.cpp](../explanation/design.md).
