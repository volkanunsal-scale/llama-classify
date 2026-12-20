# Output format

`classify` prints JSON to stdout, one document per classified item.

## Compact form

The default. One line per item:

```json
{"state": {"text": "Checkout is down."}, "answers": {"urgency": "high", "defect": true}}
```

| Field | Type | Description |
|---|---|---|
| `state` | object | The state that was classified. |
| `answers` | object | Answers by question ID. |

Each answer by question type:

| Question type | Compact answer |
|---|---|
| `choice` | the chosen label, a string |
| `bool` | `true` if the probability of `true` is 0.5 or higher, otherwise `false` |
| `score` | the expected level, rounded to two decimals |

## Full form

With `--full`, each answer is an object, and a single result is printed with two-space indentation. With `--each`, each result is still one line.

```json
{
  "state": {"text": "Typo on the pricing page."},
  "answers": {
    "urgency": {
      "type": "choice",
      "choice": "medium",
      "probabilities": {"low": 0.317, "medium": 0.412, "high": 0.270},
      "confidence": 0.119
    },
    "defect": {"type": "bool", "probability": 0.434}
  }
}
```

### choice answer

| Field | Type | Description |
|---|---|---|
| `type` | string | `choice`. |
| `choice` | string | The label with the highest probability. |
| `probabilities` | object | Probability of each label. The values sum to 1. |
| `confidence` | number | `(n * peak - 1) / (n - 1)`, where `n` is the number of labels and `peak` is the highest probability. It is 0 when all labels are equally likely and 1 when one label has all the probability. |

### bool answer

| Field | Type | Description |
|---|---|---|
| `type` | string | `bool`. |
| `probability` | number | Probability that the answer is `true`. |

### score answer

| Field | Type | Description |
|---|---|---|
| `type` | string | `score`. |
| `score` | number | Expected level, from `0` to `len(criteria) - 1`. |
| `legend` | object | Maps each level index to its description. |
| `probabilities` | object | Probability of each level. |
| `confidence` | number | As for `choice`. |

## Error form

An item that fails has an `error` field instead of `answers`, and the exit status is 1:

```json
{"state": {"text": "hi"}, "error": "{\"error\":{\"code\":400,\"message\":\"model 'nope/x' not found\",\"type\":\"invalid_request_error\"}}"}
```

| Field | Type | Description |
|---|---|---|
| `state` | object | The state that failed. |
| `error` | string | The response body from the router, truncated to 500 characters. |
