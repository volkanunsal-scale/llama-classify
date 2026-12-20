import importlib.machinery
import importlib.util
import pathlib
import unittest

path = pathlib.Path(__file__).resolve().parents[1] / "bin" / "classify"
loader = importlib.machinery.SourceFileLoader("classify_mod", str(path))
spec = importlib.util.spec_from_loader("classify_mod", loader)
mod = importlib.util.module_from_spec(spec)
loader.exec_module(mod)

BOOL_Q = {
    "type": "bool",
    "instructions": "Is it broken?",
    "criteria": {"true": "broken", "false": "fine"},
}
CHOICE_Q = {
    "type": "choice",
    "instructions": "Urgency?",
    "criteria": {"low": "later", "high": "now"},
}


class ToWire(unittest.TestCase):
    def test_bool_becomes_true_false_choice(self):
        wire = mod.to_wire({"q": BOOL_Q})["q"]
        self.assertEqual(wire["type"], "choice")
        self.assertEqual(wire["criteria"], {"true": "broken", "false": "fine"})

    def test_bool_without_criteria_gets_defaults(self):
        wire = mod.to_wire({"q": {"type": "bool", "instructions": "x"}})["q"]
        self.assertEqual(wire["criteria"], {"true": "yes", "false": "no"})

    def test_choice_passes_through(self):
        self.assertEqual(mod.to_wire({"q": CHOICE_Q})["q"], CHOICE_Q)


class FromWire(unittest.TestCase):
    def test_bool_answer_uses_true_probability(self):
        answers = {"q": {"type": "choice", "choice": "true", "probabilities": {"true": 0.8, "false": 0.2}}}
        self.assertEqual(mod.from_wire({"q": BOOL_Q}, answers), {"q": {"type": "bool", "probability": 0.8}})

    def test_choice_answer_unchanged(self):
        answers = {"q": {"type": "choice", "choice": "high", "probabilities": {"low": 0.1, "high": 0.9}}}
        self.assertEqual(mod.from_wire({"q": CHOICE_Q}, answers), answers)


class Compact(unittest.TestCase):
    def test_compact_forms(self):
        answers = {
            "c": {"type": "choice", "choice": "high"},
            "b": {"type": "bool", "probability": 0.4},
            "s": {"type": "score", "score": 1.2345},
        }
        self.assertEqual(mod.compact(answers), {"c": "high", "b": False, "s": 1.23})


if __name__ == "__main__":
    unittest.main()
