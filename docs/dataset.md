# Camera-feature classifier and data protocol

The demonstration uses [Volker Lohweg's Banknote Authentication dataset](https://archive.ics.uci.edu/dataset/267/banknote+authentication), UCI DOI [10.24432/C55P57](https://doi.org/10.24432/C55P57), licensed [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The source consists of 1,372 rows of industrial-camera image features and binary class labels. It contains no raw images or specimen identities.

The four circuit inputs are wavelet variance, wavelet skewness, wavelet curtosis, and image entropy. Host software applies `(raw_feature - mean) / scale`, with mean and scale saved in `models/dataset_manifest.json`. Scale is twice each training feature's standard deviation. The FPGA circuit starts at these standardized features; camera acquisition, wavelet extraction and standardization are outside the generated circuit.

## Split and training

The fixed seed is `20261025`. Stratified splitting reserves 275 rows for final test, 275 for validation and 822 for training. All row indices are saved. Training rows alone fit preprocessing, weights and activation rescaling. Search uses validation accuracy. Final test accuracy should be reported after selecting hardware, separately from validation and float-model accuracy.

`src/siliconpilot/dataset.py` trains a one-hidden-layer ReLU MLP using scikit-learn's L-BFGS solver and a fixed weight-decay coefficient of 0.1. It exports plain model JSON with dense weights, biases and metadata. Widths 4 and 12 are provided for hardware-cost generalization tests; width 8 is the main demonstration. Hidden units and binary output logits are positively rescaled to reduce fixed-point saturation while preserving the float classifier. The two scores correspond to class indices 0 and 1; score ties resolve to class 0.

Reproduce from the repository root after installing the pinned environment:

```sh
python -m siliconpilot.dataset train --root .
```

This reads the included, hash-checked source CSV and regenerates three model files and the dataset manifest. The manifest includes data/model hashes, package versions, split indices, training loss and float accuracies. Generated canonical model files are the benchmark inputs; exact retraining hashes can depend on numerical-library versions and platform.

## Observed validation results

These are **integer-reference classification results**, before RTL verification. The release's circuit verification evidence determines whether generated hardware matches the reference. Each entry uses 275 validation rows, signed activations and weights, floor-after-accumulation rounding, saturation, and a 24-bit accumulator.

| Hidden units | Float | 4 bits, F=1 | 6 bits, F=3 | 8 bits, F=5 | 10 bits, F=7 |
| --- | ---: | ---: | ---: | ---: | ---: |
| 4 | 99.27% | 91.64% | 99.27% | 99.27% | 99.27% |
| 8 | 100.00% | 93.45% | 98.55% | 100.00% | 100.00% |
| 12 | 99.27% | 84.00% | 100.00% | 100.00% | 99.27% |

`F` is the number of fractional bits. More precision need not monotonically improve accuracy: quantization can move a score across a classification boundary. Full counts and tie counts are in `models/validation_accuracy.json`.

## Follow a prediction to the testbench

With the 4 → 8 → 2 model and a 24-bit accumulator, the same 275 validation
rows produce these software results. The floating model classifies all
275 correctly. Equal highest scores choose the lowest class index.

| Bits | Fractional bits | Distinct input words | Words with conflicting labels | Most possible correct | Integer correct | Changed decisions | Top-score ties | Distinct unseen features |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 4 | 1 | 82 | 2 | 271 | 257 | 18 | 9 | 254 / 269 |
| 6 | 3 | 238 | 0 | 275 | 271 | 4 | 0 | 265 / 269 |
| 8 | 5 | 272 | 0 | 275 | 275 | 0 | 0 | 269 / 269 |
| 10 | 7 | 274 | 0 | 275 | 275 | 0 | 0 | 269 / 269 |

The ceiling is a finite-table count. For each quantized input word, take
the number of rows with its most common label, then sum across words.
Every deterministic function of those inputs produces a single class per
word. This bounds the number it can get right on this table. No assumption
about weight precision or scheduling is necessary. A particular model
may miss additional cases. For a complementary workflow,
[hls4ml profiling](https://fastmachinelearning.org/hls4ml/advanced/profiling.html)
examines weight and activation ranges across layers.

```sh
model=models/banknote_4x8x2.json
siliconpilot validate "$model" --bits 4 --fractional-bits 1 --row 16
siliconpilot verify "$model" --bits 4 --fractional-bits 1 --dataset --out work/four-bit
```

The first command needs only Python. The second uses Icarus Verilog.
Positions and vector indices are zero-based. With no `--row`, the first
changed class is selected, or row zero if none change. In the default
testbench, 78 boundary and random vectors precede this model's validation
rows. Feature and score zero occupy the lowest bits of each hex word.

| Validation index | CSV row | Label | Testbench index | `inputs.hex` | `expected.hex` | Integer class |
|---:|---:|---:|---:|---|---|---:|
| 16 | 107 | 0 | 94 | `0f1f` | `1e` | 1 |
| 133 | 691 | 0 | 211 | `0000` | `f1` | 0 |
| 168 | 831 | 1 | 246 | `0000` | `f1` | 0 |

For index 16 the input is `[-1, 1, -1, 0]`, and the two scores are
`[-2, 1]`. The next two rows shown have different standardized inputs,
but exactly the same 4-bit representation. Recheck either with `--row`.
A bit-exact testbench can correctly reproduce a classification error.

Compare `supplied_vectors` from `validate` with the same field in
`verification.json`. SHA-256 covers the validation suffix of each file,
including its final LF. Use `first_vector_index` to skip generated stress
vectors. The software diagnostic describes expected words. Only an
actual simulation can establish that the RTL produced them.

### Find the error on both waveforms

Open `work/four-bit/waveform.vcd` for the packed core or
`work/four-bit/streaming.vcd` for the serial shell. In the testbench
scope, use rising clock edges with `active=1` and `rst=0`. Count a
transfer only when its valid and ready signals are both high. Track
input and output transfers separately. At zero-based vector 94 the core
accepts `0f1f` and returns `1e`. The shell accepts four nibbles in
order, `f 1 f 0`, and returns `e 1`. Held data across a stall counts once.

The example run captured all 353 inputs and outputs on both interfaces
in 12,020 core and 12,030 shell testbench cycles. Each VCD records
at most 16,384 active cycles plus reset setup. Check `trace_cycles`
and `trace_complete` under each interface in `verification.json`.
A longer simulation still checks every listed sample. Its waveform may
end early. Historical VCDs can stop after 2,500 cycles.

## Row overlap and sensitivity

The source has 1,372 rows but 1,348 distinct four-feature tuples.
Nine exact tuples span more than one split. Labels play no role in
the matching rule. Of the 275 validation rows, five have a feature tuple
present in training. Dropping those and the later occurrence of one
other duplicate leaves 269 rows. The last column above uses this subset
of the original validation set, with the original fitted weights.
The 275-row protocol remains the search objective. The subset is a
sensitivity check and has no independent test-set status.

The loader checks the source CSV digest, saved row partition and
[training-only normalization](https://scikit-learn.org/stable/common_pitfalls.html).
A new protocol could use [nonoverlapping groups](https://scikit-learn.org/stable/modules/generated/sklearn.model_selection.StratifiedGroupKFold.html)
if reliable group identities were available. The source supplies no
specimen IDs, and exact feature matching cannot recover those identities.

## Use your own rows

Pass a file to `--validation-data` on `validate`, `verify`, `build`, or
`search`. Use standardized, finite features in model order and one
zero-based integer class label per row. For the small two-input example
in the README, a minimal input file is

```json
{"split":"validation","inputs":[[-1.0,0.5],[0.75,-1.0]],"labels":[1,0]}
```

The optional split name must be `validation`. You are responsible for
the declared split and preprocessing. No additional normalization runs.
For verification and builds, choose either this input or `--dataset`
for the packaged workload. Keep reports and hex files local if the
values are sensitive. The diagnostic prints one example row and may
show a pair of conflicting labels.

## Limits

This small demonstration establishes a reproducible compiler workload, not a deployed authentication system. A stratified row split does not prove robustness to new specimen populations, camera changes, image manipulation or fraud. Dataset labels are used exactly as supplied, without inventing names for their numeric meanings. Physical camera/FPGA measurements are not included unless a separate hardware report explicitly records them.

The source archive is retained as `data/banknote-authentication.zip`; the original member is renamed `data/banknote.csv` without numeric changes. `data/provenance.json` records URLs, archive and CSV SHA-256 digests and attribution. No data is downloaded during normal CLI execution or import.
