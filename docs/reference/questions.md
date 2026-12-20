# Question format

The `-q` option takes a JSON object. Each key is a question ID that appears in the output. Each value is a question object. The format matches the `questions` field of pi's `models.classify`.

```json
{
  "urgency": {
    "type": "choice",
    "instructions": "How urgent is this message?",
    "criteria": { "low": "can wait", "medium": "fix this week", "high": "fix now" }
  }
}
```

## Common fields

| Field | Type | Required | Description |
|---|---|---|---|
| `type` | string | yes | One of `choice`, `score`, `bool`. |
| `instructions` | string | yes | The question put to the model. |
| `criteria` | object or array | by type | What each answer means. See below. |

## choice

Pick one label.

| Field | Type | Description |
|---|---|---|
| `criteria` | object | Maps each label to a description of when it applies. At least two labels. |

Answer: the chosen label and the probability of every label.

## score

Rate on an ordered scale.

| Field | Type | Description |
|---|---|---|
| `criteria` | array of strings | One description per level, lowest first. The level index is the position in the array. |

Answer: the expected level, from `0` to `len(criteria) - 1`.

## bool

Answer yes or no.

| Field | Type | Description |
|---|---|---|
| `criteria` | object | `{"true": <description>, "false": <description>}`. Optional. If omitted, the descriptions are `yes` and `no`. |

Answer: the probability that the answer is `true`.

`classify` sends a `bool` question to the router as a `choice` question with the labels `true` and `false`, because the router's `/v1/systemone` endpoint accepts only `choice` and `score`. pi's `models.classify` accepts `bool` directly.

## State

The state is the data the questions are about. It is a JSON object. See [Input](command-line.md#input) for how each input option builds it. Instructions written inside the state may be followed by small models, so do not classify untrusted text where that matters.

## Example

[`examples/triage.json`](../../examples/triage.json) holds one `choice` question and one `bool` question.
