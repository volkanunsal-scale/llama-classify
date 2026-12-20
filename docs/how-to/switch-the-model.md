# How to switch the decision model

Use this guide to run `classify` against a model other than the default, `ggml-org/Kev-4B-GGUF:Q4_K_M`.

## Download the model

Download it into the Hugging Face cache with its repository and quantization:

```bash
make model MODEL=ggml-org/OpenJev-GGUF:Q4_K_M
```

The suffix after the colon selects the quantization. Without it, `llama` downloads `Q4_K_M`.

## Restart the router

The router discovers models only when it starts. Stop it and start it again:

```bash
make stop
make serve
```

## Confirm the router lists the model

```bash
make status
```

Each line shows the model ID, its output modality, and its load state. A decision model shows `decisions` as its output modality. The model ID is the name you pass to `classify`.

## Use it for one command

```bash
classify -m ggml-org/OpenJev-GGUF:Q4_K_M -q @questions.json --text "Checkout is down."
```

## Use it for every command

Set `CLASSIFY_MODEL` in your shell profile:

```bash
export CLASSIFY_MODEL=ggml-org/OpenJev-GGUF:Q4_K_M
```

The `-m` option overrides this variable.

## Choose a model that fits your memory

Larger models give better answers and need more memory. Sizes of the files in the `ggml-org` decision-model collection at `Q4_K_M`:

| Model | Approximate size |
|---|---|
| Laya | 0.5 GB (`Q8_0`) |
| Kev-4B | 3 GB |
| OpenJev | 19 GB |

The collection is at <https://huggingface.co/collections/ggml-org/decision-models-6abf80cca3c83f127060a769>.

## Related

- [Command reference](../reference/command-line.md) lists `-m` and `CLASSIFY_MODEL`.
- [How to fix common errors](fix-common-errors.md) covers `model not found`.
