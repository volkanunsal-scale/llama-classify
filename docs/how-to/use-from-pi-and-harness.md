# How to call classify from pi and harness

Use this guide to reach the same local model from a pi session, where a chat model decides what to classify.

For direct use from a shell or a script, `classify` is faster and spends no chat-model tokens. Use pi only when a model needs to choose the inputs or questions.

## Connect pi to the router

1. Start the router:

   ```bash
   make serve
   ```

   To keep the router running across logins, use `make service-install` instead.

2. In pi, run:

   ```text
   /login llama.cpp
   ```

   Accept the default URL, `http://127.0.0.1:9931`.

## Call the model from codemode

Start pi with codemode enabled:

```bash
pi --tools +codemode
```

To enable it by default, add `"defaultTools": ["+codemode"]` to pi's settings.

Ask the session to classify with `models.classify`. The model ID is the same one `classify` uses, and the provider is `llama.cpp`:

```js
const kev = await models.getModelOfType("classifier", "llama.cpp", "ggml-org/Kev-4B-GGUF:Q4_K_M");
const r = await models.classify(kev, {
  state: { message: "Customers cannot log in since the 2pm deploy." },
  questions: {
    urgency: {
      type: "choice",
      instructions: "How urgent is this message?",
      criteria: { low: "can wait", medium: "fix this week", high: "fix now" },
    },
    defect: {
      type: "bool",
      instructions: "Does this describe a defect?",
      criteria: { true: "something is broken", false: "not a defect" },
    },
  },
});
```

## Run it from harness

Add a profile to `~/.config/harness/config.toml` that starts pi with codemode:

```toml
[profiles.pi-classify]
harness = "pi"
model = "<provider>/<model-id>"
args = ["--tools", "+codemode"]
description = "Pi with codemode, for the local llama.cpp classifier"
```

Replace `model` with a chat model that your pi installation can reach, and copy the `usage` field from your other profiles if your harness configuration uses one. Then run it in the background:

```bash
harness exec -P pi-classify 'Using codemode, classify state {message:"Checkout is down."} with the llama.cpp classifier ggml-org/Kev-4B-GGUF:Q4_K_M. Ask one choice question (low/medium/high urgency). Print only the answer as JSON.'
```

`harness exec` prints a JSON line that includes a `log` path. Read the answer from that log after about 30 seconds.

## Why harness ask does not work

`harness ask` runs pi with a fixed read-only tool list that does not include codemode, and it ignores a profile's `args`. Use `harness exec` or `harness open`.

## Related

- [Question format reference](../reference/questions.md) describes the same question types that `models.classify` accepts.
- [Why a decision model, and why llama.cpp](../explanation/design.md) explains why `classify` calls the router directly.
