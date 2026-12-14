"""Read-only classification checks before spending time on FPGA tools."""
from __future__ import annotations

from collections import Counter
from dataclasses import dataclass
from hashlib import sha256
import json
import math
from pathlib import Path

from .dataset import CSV_SHA256, SPLIT_SHA256, benchmark, standardized
from .model import HardwareConfig, quantize
from .reference import evaluate_float, evaluate_integer, quantize_input
from .verification import boundary_vectors, vector_hex, vector_receipt


@dataclass
class ValidationSet:
    inputs: list[list[float]]
    labels: list[int]
    source_rows: list[int]
    identity: dict
    distinct_unseen: list[int] | None = None

    def vectors(self, config: HardwareConfig) -> list[list[int]]:
        return [quantize_input(row, config) for row in self.inputs]


def load_validation(model, root, path=None) -> ValidationSet:
    """One snapshot for software scoring and the actual RTL testbench."""
    width = model["input_size"]
    classes = len(next(layer["bias"] for layer in reversed(model["layers"]) if layer["op"] == "dense"))
    if path is not None:
        payload = Path(path).read_bytes()
        data = json.loads(payload)
        if not isinstance(data, dict) or data.get("split", "validation") != "validation":
            raise ValueError("Use a validation object with standardized inputs and integer labels")
        inputs, labels = data.get("inputs"), data.get("labels")
        if not isinstance(inputs, list) or not isinstance(labels, list) or not inputs or len(inputs) != len(labels):
            raise ValueError("Validation inputs/labels must be nonempty lists of equal length")
        for index, (row, label) in enumerate(zip(inputs, labels, strict=True)):
            if (not isinstance(row, list) or len(row) != width
                    or any(type(v) not in (int, float) or not math.isfinite(v) for v in row)):
                raise ValueError(f"Validation row {index} needs {width} finite numbers")
            if type(label) is not int or not 0 <= label < classes:
                raise ValueError(f"Validation label {index} must be an integer in [0, {classes})")
        return ValidationSet(inputs, labels, list(range(len(inputs))), {
            "kind": "user-supplied validation", "file_sha256": sha256(payload).hexdigest(),
            "scope": "Standardization and split independence declared by the caller.",
        })

    if (width, classes) != (4, 2):
        raise ValueError("Packaged validation requires four inputs and two scores. Supply --validation-data.")
    rows, manifest = benchmark(root, model)
    splits = manifest["split_indices"]
    inputs, labels = standardized(rows, manifest, "validation")
    # Use only raw features, before quantization. Never use test rows or labels
    # to curate this sensitivity subset. Keep the first validation occurrence.
    seen = {tuple(rows[i][:4]) for i in splits["train"]}
    novel = []
    for position, index in enumerate(splits["validation"]):
        key = tuple(rows[index][:4])
        if key not in seen:
            novel.append(position)
            seen.add(key)
    return ValidationSet(inputs, labels, splits["validation"], {
        "kind": "UCI Banknote Authentication validation", "csv_sha256": CSV_SHA256,
        "split_sha256": SPLIT_SHA256,
        "scope": "Fixed row split. The source supplies no independent specimen IDs.",
    }, novel)


def _input_limit(vectors, labels):
    """Any deterministic classifier must give the same result for equal codes."""
    counts = {}
    first = {}
    witness = None
    for i, (values, label) in enumerate(zip(vectors, labels, strict=True)):
        key = tuple(values)
        if key not in counts:
            first[key] = i
            counts[key] = Counter()
        earlier = first[key]
        if witness is None and labels[earlier] != label:
            witness = {"validation_indices": [earlier, i], "labels": [labels[earlier], label],
                       "integer_inputs": values}
        counts[key][label] += 1
    maximum = sum(max(group.values()) for group in counts.values())
    return {
        "distinct_codes": len(counts), "conflicting_codes": sum(len(g) > 1 for g in counts.values()),
        "maximum_correct": maximum, "minimum_errors": len(labels) - maximum,
        "first_conflict": witness,
        "scope": "Finite supplied rows only. Each integer input code can predict at most one class.",
    }


def diagnose(model, config, data: ValidationSet, row: int | None = None) -> dict:
    """Find a replayable discrepancy without fitting, routing or scoring test data."""
    count = len(data.labels)
    if row is not None and not 0 <= row < count:
        raise ValueError(f"--row is a zero-based validation position in [0, {count})")
    quantized = quantize(model, config)
    vectors = data.vectors(config)
    expected = [evaluate_integer(quantized, v) for v in vectors]
    correct = []
    float_correct = changes = ties = 0
    first_change = None
    for i, (scores, label) in enumerate(zip(expected, data.labels, strict=True)):
        floating = evaluate_float(model, data.inputs[i])
        if not all(math.isfinite(score) for score in floating):
            raise ValueError(f"Nonfinite float output for validation row {i}")
        before = floating.index(max(floating))
        after = scores.index(max(scores))
        float_correct += before == label
        correct.append(after == label)
        ties += scores.count(scores[after]) > 1
        if before != after:
            changes += 1
            if first_change is None:
                first_change = i
    if row is None:
        row = first_change if first_change is not None else 0
    first = len(boundary_vectors(model["input_size"], config.bits))
    report = {
        "schema": "siliconpilot-validation-1",
        "scope": "Software reference only. No RTL or FPGA run. Equal top scores choose the lowest class index.",
        "model_sha256": sha256(json.dumps(model, sort_keys=True, separators=(",", ":")).encode()).hexdigest(),
        "config": config.to_dict(), "validation": data.identity, "samples": count,
        "float_correct": float_correct, "integer_correct": sum(correct), "accuracy": sum(correct) / count,
        "changed_decisions": changes, "integer_top_ties": ties, "input_limit": _input_limit(vectors, data.labels),
        "supplied_vectors": vector_receipt(vectors, expected, config.bits, first),
        "row": {
            "validation_index": row, "source_row": data.source_rows[row], "label": data.labels[row],
            "standardized_inputs": data.inputs[row], "integer_inputs": vectors[row],
            "float_scores": evaluate_float(model, data.inputs[row]), "integer_scores": expected[row],
            "vector_index": first + row, "input_hex": vector_hex(vectors[row], config.bits),
            "expected_hex": vector_hex(expected[row], config.bits),
        },
    }
    if data.distinct_unseen is not None:
        ids = data.distinct_unseen
        report["sensitivity"] = {
            "scope": "One validation row per exact raw feature tuple absent from training. Same fitted model.",
            "samples": len(ids), "integer_correct": sum(correct[i] for i in ids),
        }
    return report
