# provost

[![CI](https://github.com/MartinGallagher-code/provost/actions/workflows/ci.yml/badge.svg)](https://github.com/MartinGallagher-code/provost/actions/workflows/ci.yml)
[![PyPI](https://img.shields.io/pypi/v/provost)](https://pypi.org/project/provost/)
[![License: GPL-3.0-or-later](https://img.shields.io/badge/license-GPL--3.0--or--later-blue.svg)](https://www.gnu.org/licenses/gpl-3.0.html)
[![REUSE status](https://api.reuse.software/badge/github.com/MartinGallagher-code/provost)](https://api.reuse.software/info/github.com/MartinGallagher-code/provost)

**Turn command output into data.** Run a command, and provost captures its
output, auto-detects the format, and files it as a tidy, one-row-per-record
dataset in a git-backed store — every capture a commit, every row traceable to
its source.

> Beta. provost is the simplified, single-tool successor to the three-binary
> Envoy suite — see
> [docs/0001-rename-and-simplification.md](docs/0001-rename-and-simplification.md).

## Install

```bash
pip install provost
```

The PyPI package (`provost`) bundles the
complete tool — the `provost` entry point plus its extract/analyze/transform
engines — and a thin Python launcher execs it in place. Requires bash and git.

```bash
pip install provost[lm]
```

This adds a better reader for `--model`: a tiny pretrained language model
fine-tuned on provost's own labels. It comes as the
[`provost-model`](https://github.com/MartinGallagher-code/provost_model)
package (85 MB) and runs on numpy, with no torch or GPU. Without it,
`--model` uses the small decision trees provost ships. When it is installed
(or `PROVOST_LAYOUT_LM` names one) but does not load, provost warns once and
the trees label; `--strict-model` makes that an error.

```bash
pip install provost[pandas]
```

This adds pandas, for `provost_data.load_df` (below). `provost_data.load`
needs only the standard library.

**No network?** Each release from 2.6.0 on has an offline bundle attached to
its [GitHub release](https://github.com/MartinGallagher-code/provost/releases):
the wheel, the sdist, a CycloneDX SBOM, `SHA256SUMS` and a Sigstore signature
for every file, for an air-gapped host. Verify it, carry it across, then
`pip install --no-index --find-links . provost`. The steps:
[docs/offline-install.md](docs/offline-install.md).

## Quick start

```bash
provost doctor                   # check engines + store

free -m | provost                # capture stdin → auto-detect → tidy dataset 'free'
provost run df -h                # capture a command's output → dataset 'df'
provost ls                       # list datasets (ls -l: their columns, and how many are typed)
provost show df                  # present a dataset (leading #N = row index)
provost show df --types          # each column's type, recorded at capture
provost source 5                 # the original input behind row #5
provost stats df                 # statistics on the dataset
```

## From Python and Jupyter

The package also reads datasets back into Python, through
`provost show NAME --tsv`, so a dataset reads the same as in the shell:

```python
import provost_data

rows = provost_data.load("ior")          # a list of dicts, one per row
rows[2]["access"], rows[2]["bw_mib_s"]   # ('remove', None): a blank cell is None

df = provost_data.load_df("ior")         # a pandas DataFrame (pip install provost[pandas])
df.groupby(["capture", "access"])["bw_mib_s"].mean()
df[df.access != "remove"][["bw_mib_s", "iops", "latency_s"]].corr()
```

- `load(name, store=None, capture=None)` gives every value as the string
  provost stored, or `None` for a blank cell. `load_df` takes the same
  arguments: a blank cell is `NaN`, and each column's dtype follows the type
  provost recorded for it at capture (`provost show NAME --types`): an
  integer or decimal column becomes numeric, and a column of any other type
  keeps its strings, even when every value it holds looks like a number. A
  column with no type recorded (`#`, `capture`, or a dataset filed before
  2.24.0) becomes numeric when every non-blank value is a number. A blank is
  never read as 0.
- The columns are those of `provost show`: `#` (the row's number, which
  `provost source` takes), `capture`, `n`, then the data.
- `store=` is a store directory or a controlled directory (its `.provost` is
  used). By default it is the store `provost` would use where Python is
  running: `PROVOST_WORKSPACE`, then a controlled directory, then the global
  store.
- `capture=` keeps only the rows one capture filed: `"c0007"`, `7`, or
  `"latest"` (the newest capture; `"latest~1"` the one before it).
- When provost refuses (no such dataset, no such store, a bad name),
  `provost_data.ProvostError` carries its message and exit status. Without
  pandas, `load_df` raises `ImportError` with the install command.

Through `provost` a load costs about 40 ms more than reading the dataset's
file would, and about 7% more at a million rows (`tests/perf/load-time.py`).

## Getting data out

`provost show NAME --format csv|json|ndjson|md|tsv|table` writes a dataset for
another tool; the names and shapes are quarterdeck's `qd show --format` ones.
JSON is an array of objects (NDJSON one a line) with a blank cell as `null`,
never `""` or 0; values are strings until column types land (PV-040). CSV is
RFC 4180. `latest` is the newest capture and `latest~N` the Nth before it,
wherever a capture ID is taken (`show --capture`, `source`, `diff`, `annotate`,
`rm --capture`, ...), so a script never reads `provost log` for an id. The
store's `datasets/NAME.tsv` is a [specified format](docs/store-format.md) that
DuckDB and Miller read in place, and quarterdeck's `qd` filters, exports and
views any dataset as `ds:NAME`. The details, and what differs from qd, are in
[docs/usage.md, Getting data out](docs/usage.md#getting-data-out).

```bash
provost show df --capture latest --format csv > df.csv      # the last capture's rows
provost show df --format json | jq -r '.[] | select(.Size == "50G") | .Mounted_on'
provost show df --format md                                 # a Markdown table
python3 -c 'import provost_data; print(len(provost_data.load("df")))'
duckdb -c "SELECT Mounted_on, Avail FROM read_csv('~/.provost/datasets/df.tsv', delim='\t', quote='', escape='')"
mlr --itsv --opprint sort -f Mounted_on ~/.provost/datasets/df.tsv
qd show ds:df --where 'Use%>80' --format csv
qd export ds:df --format openmetrics --labels capture,Mounted_on   # or --format hec (Splunk)
qd web                                                      # interactive: in a browser (qd view: a terminal)
```

## What it does

```
run/inject  →  auto-detect (generic parsers + hint rules)  →  tidy melt  →  git-backed store
```

- **Auto-capture format** — ~118 generic format parsers (delimited and
  structured), a declarative hints table, and ~155 tool-specific strategies
  recognise JSON, tables, logs, and system-tool output (`df`, `ps aux`,
  `free`, `mount`, `docker`, …), HPC benchmark and fabric output (OSU, IOR,
  mdtest, HPL, HPCG, STREAM, fio, iperf3, lnet_selftest, ibstat, perfquery),
  Slurm (`sacct`, `sacct -p`, `sinfo`, `squeue`), ReFrame perflogs and JUnit
  XML.
- **Named datasets** — `provost run CMD` files into a dataset named after the
  command (looking through `sudo`, `env`, `timeout`, …); piped input is named
  after the parser that recognised it; `--name NAME` overrides either.
- **Present a dataset** — a wide `entry<N>.field` extract is melted to one row
  per record; same-typed captures reconcile into one table.
- **Git core** — the store is a git repo; every capture is a commit tagged
  `capture-<id>`. `provost log` lists them, `provost restore <id>` brings one back up.
- **Interrupted runs are kept** — Ctrl-C on `provost run ping host` (or a
  SIGTERM at a batch job's walltime, or a SIGHUP) files what the command had
  printed, the summary `ping` prints on Ctrl-C included, marked `interrupted`
  in `meta.tsv` and in `provost log`, and exits 130 (143, 129). Piped input
  does the same. A second Ctrl-C stops at once and files nothing, leaving the
  store as it was. See [Interrupted runs](docs/usage.md#interrupted-runs).
- **Column types** — every capture records each column's type (integer,
  decimal, percent, quantity, time, duration, datetime, address, version,
  hex, path, boolean or text) from the engine's own cell classes, in
  `datasets/types/NAME.tsv`; a column whose cells change kind across captures
  is recorded as `mixed`, never silently retyped. `provost show NAME --types`
  shows them, `provost ls -l` counts them, and `stats` and
  `provost_data.load_df` use them. See [Column types](docs/usage.md#column-types).
- **Units as data** — a unit stays where the tool printed it (the column name,
  the cell, or a `NAME_unit` column); `--units base` adds a `NAME[UNIT]`
  column beside each one in base units (`B`, `B/s`, `bit`, `bit/s`, `s`),
  converted exactly, so `9.4 GB/s` and `9400 MB/s` compare as equal. Off by
  default. See [Units](docs/usage.md#units).
- **Provenance** — every dataset row has a globally-unique visible `#N`;
  `provost source N` shows the exact captured input that produced it.
- **Global or per-directory** — captures go to a global store (`~/.provost`) by
  default; `provost control <dir>` makes a directory its own instance.
- **Portable** — `provost export` bundles the store; `provost import` reopens it
  elsewhere. Datasets, history, and provenance all survive the move.
- **No secrets in the store** — private keys, `Authorization` headers, tokens
  and `password=…` values are replaced by `[REDACTED:kind]` before an input is
  stored, and `meta.tsv` records what was scrubbed (`--no-redact` keeps them).
  Host names and addresses stay, since datasets are keyed on them, until
  `provost export --redact POLICY` writes a copy with each one replaced by a
  stable pseudonym from a key that stays behind, so the copy still joins
  ([docs/usage.md](docs/usage.md#secrets-and-redaction)).
- **Your own parsers** — for output provost reads badly, write a template by
  hand: a small JSON file of regular expressions, one per kind of line. provost
  applies it to every capture it fits, offline, no `--llm` needed;
  `provost template test` tries it on a saved capture and diffs its tables
  against the expected ones. TextFSM templates (ntc-templates) work too, with
  `pip install 'provost[textfsm]'`. See [docs/templates.md](docs/templates.md).
- **Analyze** — `provost stats <dataset>` runs the vendored analyze engine.

## Command reference

| Command | Purpose |
|---|---|
| `provost run [--] <cmd>` | capture a command's output as a commit, into dataset `<cmd>` |
| `<cmd> \| provost` / `provost [FILE]` | inject stdin / a file |
| `provost batch FILE... [--from LIST]` | inject many files as one commit, a capture each, parsed in parallel (`-j N`) |
| `provost listen <cmd>` / `unlisten <cmd>` | capture `<cmd>` every time it runs (output still on screen) |
| `… --name NAME` | file into dataset `NAME` (inject/run) |
| `… --show` | show the output as well as filing it (inject/run) |
| `… --sync` / `--async` | foreground / background capture (default: background only at a terminal) |
| `… --plugin-dir <dir>` | extra strategy dir for this capture (inject/run) |
| `… --context-columns` | each `key=value` in a `#%` prologue becomes a column on every row (inject/batch) |
| `… --env` | record where the capture was taken (host, kernel, OS, modules, Slurm job, user, allow-listed variables) in its `#%` prologue (`--env=modules`: and the kernel modules) |
| `… --units base` | add a `NAME[UNIT]` column in base units after each column with a readable unit (inject/run/batch; [Units](docs/usage.md#units)) |
| `provost ls` / `show <name>` / `stats <name>` | datasets (`show --capture ID`: one capture's rows; `--at ID`: as it stood then; `--format csv\|json\|ndjson\|md\|tsv\|table`: for another tool, [Getting data out](#getting-data-out); `--tsv`: the same as `--format tsv`) |
| `provost ls -l` / `show <name> --types` | each dataset's columns and how many are typed; one dataset's column types, recorded at capture ([Column types](docs/usage.md#column-types)) |
| `provost search <pattern> [name...]` | `git grep` over the rows (`--output`: raw outputs; `--files`: run files; `--at ID`) |
| `provost source <#N \| ID>` | original source behind a dataset row, or a capture |
| `provost check-manifest [ID\|NAME...]` | which captures lack required run-manifest keys (`--post`, `--strict`, `--profile P`) |
| `provost annotate ID KEY=VALUE...` | add post-run keys (reviewer, disposition) to a capture |
| `provost diff [name] [A [B]]` | rows and run files that changed between two captures |
| `provost log [--failed]` / `restore <id\|latest>` / `prev` / `next` | capture history / move the store to a capture and back |
| `provost control [<dir>]` / `uncontrol` / `instances` | per-directory capture instances (each run keeps the directory's files) |
| `provost files [ID] [path] [--to dir]` | a controlled directory's files as a capture kept them |
| `provost export [--redact POLICY] [<file>]` / `import <file> [<dest>]` | portable store bundle; `--redact`: host names and addresses pseudonymised |
| `provost triage` | low-confidence / unmatched bucket |
| `provost doctor` | engine + store check (object format, operator, signing) |
| `provost init [--object-format sha256]` | make the store now; `sha256`: in git's SHA-256 object format (git 2.29+); never converts one |
| `provost verify [--capture ID] [--require-signed] [--allowed-signers FILE]` | store integrity: `git fsck`, each capture's output against its recorded sha256, tags, id gaps, signatures |
| `provost store check [DIR]` | check a store against the [store format](docs/store-format.md); reads only |
| `provost store format [DIR]` | the format a store records, as one number |
| `provost store upgrade [--dry-run] [DIR]` | upgrade an older store's format now, in one commit (the first write still does it by itself) |
| `provost prune --policy FILE [--yes]` | dispose of captures a retention policy no longer keeps (a dry run without `--yes`); each disposal logged in `disposals.tsv` |
| `provost archive --to DIR --before DATE [--purge --yes]` / `archive verify DIR` / `archive import DIR [DEST]` | a verifiable (and, with `PROVOST_SIGN`, signed) archive of older captures; re-imported read-only |
| `provost template test T CAPTURE [EXPECTED.tsv]` | try parsing template `T` on a saved capture: its tables, coverage and unread lines; with `EXPECTED`, a diff (exit 1 on a difference; `--tables` prints what `EXPECTED` holds; [docs/templates.md](docs/templates.md)) |
| `… --no-templates` | don't apply a parsing template for this tool (inject/run/batch; on by default) |
| `provost help` / `help advanced` / `<command> --help` | short help / full reference / one command's usage |

Every dataset row carries `#` (its number in the store), `capture` (the
capture it came from, e.g. `c0007`) and, for records, `n` (its place in that
capture). A tool's own column named `#` (zypper's repo number, a template's
row index) is filed as `#_2`, so it never shares a name with the store's, and
the capture's `meta.tsv` says so (`renamed_columns  NAME:#=#_2`).

## Layout

```
provost/
├── provost               # the single entry point
├── extract/            # extract engine, 274 strategies (~118 generic), hints.tsv
├── analyze/            # analyze engine
├── transform/          # tidy-melt transform
├── lib/                # shared suite libraries
├── completions/, man/  # bash completion, man page
└── tests/              # smoke + unit tests
```

## Standalone repository

This tree is fully self-contained: `provost` resolves its engines from its own
directory, so it runs with no external dependencies. The `extract/`, `analyze/`,
`transform/`, and `lib/` trees were originally imported from the Envoy suite but
are now **first-party provost code, maintained here directly** — there is no live
tie to upstream Envoy. Add extract strategies under `extract/strategies/` and
edit the engines in place; run each tree's own test suite to keep it green.

## Integrating from another tool

**Running provost from a test framework?** [docs/integrations/index.md](docs/integrations/index.md)
has worked recipes, each run in CI: a generic `provost-wrap -- CMD` wrapper
for any harness, a ReFrame mixin and perflog filing, a pytest plugin and the
JUnit XML route, and a GitLab CI job. Each files the run's context (test,
system, job id, exit status) as columns on every row.

Wrappers that pipe into provost (e.g. deframe) get these hooks:

- **`--plugin-dir <dir>`** (or `PROVOST_PLUGIN_DIR`): an extra strategy directory
  that competes in format detection for that capture — no symlink into the
  engine's `${XDG_CONFIG_HOME:-~/.config}/provost/strategies` user dir needed. The winning plugin dir is
  recorded in the capture's metadata.
- **`#%` metadata prologue**: a leading run of `#%` lines on injected input is
  capture context, not data. It is peeled off before detection (so it can never
  corrupt the generic parsers), stored with the capture as `context.txt`, and
  `provost source` still shows the original input verbatim. A `#%` line after the
  first data line is data and passes through untouched — so context no longer
  has to travel out-of-band in a run manifest. With **`--context-columns`**
  (or `PROVOST_CONTEXT_COLUMNS=1`) each `key=value` word in it is also put on
  every row the capture files, after `#` and `capture`: `#% host=web03
  rack=r2` gives each row `host` and `rack` columns. A data column of the same
  name keeps it and the context one becomes `_host` (the rule `capture` already
  follows), and the capture's `meta.tsv` records which columns came from the
  context (`context_columns  host=_host,rack=rack`); a capture held in
  `unsorted` is kept as it came.
- **Run manifest**: agreed `#%` key names (`req`, `test`, `test.version`,
  `build.commit`, `sut`, ... in `extract/manifests/default.tsv`) and a check.
  `provost check-manifest` lists the captures missing a required key;
  `--manifest FILE` prepends and checks one at capture time
  (`--strict-manifest` refuses to file without it); `provost annotate`
  adds the post-run `reviewer` and `disposition`. See `docs/usage.md`.
- **Environment capture (`--env`)**, off unless asked for: the capture's
  prologue gains `env.host`, `env.kernel`, `env.arch`, `env.os`,
  `env.modules` (Lmod's `$LOADEDMODULES`), `env.user`, and inside a Slurm job
  its id (as the manifest's `sched.job`), node list, cluster and partition.
  Environment variables only from the allow-list `PROVOST_ENV_VARS` (default
  `OMP_* MPI_* OMPI_MCA_* I_MPI_* MPICH_* UCX_* CUDA_* NCCL_*`), never all of
  them, and never one whose name or value looks like a secret
  (`extract/secrets.tsv`): that one is named in `env.withheld` instead.
  `--env=modules` adds the kernel modules. See `docs/usage.md`.
- **`provost batch FILE... [--from LIST]`**: many inputs, one commit. Each file
  is a capture of its own — its own id, its own `provost source`, its own
  `capture-<id>` tag — but they are parsed in parallel (`-j N`, default the
  CPUs, at most 16) and filed under one hold of the store lock, so capturing
  a 50-host fleet costs one commit rather than fifty serialised ones. Ids
  follow the order the files were named. `--name NAME` applies to the files
  after it; `--from LIST` reads `PATH` or `NAME<TAB>PATH` lines. A fleet
  wrapper writes one file per host opening with `#% host=NAME` and passes
  `--context-columns`, and every row says which host it came from.

The store itself is plain files (TSV datasets, per-capture `meta.tsv` +
`output.txt`, `provenance.tsv`), so other tools can browse it read-only without
provost installed. [Meridian Commander](https://github.com/MartinGallagher-code/meridian_commander)
ships a **Provost data** plug-in that does exactly that: datasets as scrollable
tables, the capture log, and each row's original input via its `#N` provenance
index — including stores on remote (SFTP/SSH) hosts.

## Environment

| Variable | Default | Meaning |
|---|---|---|
| `PROVOST_HOME` | `~/.provost` | global store directory |
| `PROVOST_WORKSPACE` | — | explicit store override (wins) |
| `PROVOST_MIN_CONFIDENCE` | `50` | commit threshold (0–100) |
| `PROVOST_PLUGIN_DIR` | — | extra strategy dir for detection (same as `--plugin-dir`) |
| `PROVOST_ASYNC` | unset | `1` always background, `0` always foreground; unset = background only at a terminal |
| `PROVOST_MULTI` | `0` | file every dataset an input holds (same as `--multi`) |
| `PROVOST_CONTEXT_COLUMNS` | `0` | `1` = each `key=value` word of a `#%` prologue becomes a column on the capture's rows (same as `--context-columns`) |
| `PROVOST_UNITS` | `off` | `base` = after each column whose unit can be read, a `NAME[UNIT]` column of the same values in base units, exactly; the original is kept (same as `--units base`) |
| `PROVOST_MANIFEST_PROFILE` | unset | run-manifest profile (NAME or `.tsv`); when set, every capture is checked |
| `PROVOST_MANIFEST_STRICT` | `0` | `1` = refuse a capture lacking a required manifest key (`--strict-manifest`) |
| `PROVOST_ENV` | `0` | `1` = record where each capture was taken in its prologue (`--env`); `modules` = and the kernel modules (`--env=modules`) |
| `PROVOST_ENV_VARS` | `OMP_* MPI_* OMPI_MCA_* I_MPI_* MPICH_* UCX_* CUDA_* NCCL_*` | the variables `--env` records: names or glob patterns, space- or comma-separated; set but empty = none |
| `PROVOST_AUTO_MULTI` | `1` | segment a parse the quality gate would hold, when the parts are clearly better (`0` = hold it; same as `--no-auto-multi`) |
| `PROVOST_MODEL` | `0` | `1` = when the gate would still hold a parse, try the learned layout model and file its table if it passes the same gate (needs `python3`; same as `--model`) |
| `PROVOST_MODEL_STRICT` | `0` | `1` = when the layout LM asked for (`PROVOST_LAYOUT_LM`, or `provost-model` installed) does not load, fail with exit 4 and file nothing instead of letting the trees label (same as `--strict-model`, so it turns the model on too); `0` = warn once and use the trees |
| `PROVOST_LAYOUT_LM` | unset | the tiny LM `--model` labels with: a model directory, or unset for the installed `provost-model` package (`pip install provost[lm]`); `0` = the trees only |
| `PROVOST_PYTHON` | `python3` | the interpreter that runs the layout model and the templates (the pip launcher sets it to its own, where `pip install 'provost[textfsm]'` puts textfsm) |
| `PROVOST_TEMPLATES` | `1` | apply a parsing template that fits (one you wrote, one Claude wrote, or one shipped: [docs/templates.md](docs/templates.md)) before a generic parse is trusted or a capture held; nothing is sent anywhere. `0` = don't (same as `--no-templates`) |
| `PROVOST_TEMPLATE_DIRS` | — | colon-separated directories of your own templates, looked in after the store's `llm-templates/` and before the ones shipped with provost |
| `PROVOST_TEMPLATE_TIMEOUT` | `10` | seconds one template may take on one capture (a regular expression that backtracks); past it, the template is declined and `meta.tsv` says why |
| `PROVOST_LLM` | `0` | `1` = when no template fits (regexes, or a small boxed Python parser for records that span lines; stored in the store's `llm-templates/`, or shipped) and an API key is set, ask Claude to write one. Writing one sends the capture to the Anthropic API, once per tool; lines a template sets aside that still carry a word or a number (titles, version banners, summary counts, errors) are filed beside its datasets as `NAME.notes`, never dropped; later captures of the tool are parsed offline, except one that shows a kind of line the template has not met, which (with a key) is sent once with the template's earlier captures so Claude can extend it (repair; kept only if it still reads every capture it was written from). A skipped line that carries a word or a number counts as covered only once Claude has judged its kind decoration (the skip audit: a count and a sample, shown once); each template's captures are recorded in `llm-templates/NAME.seen.tsv` (same as `--llm`) |
| `PROVOST_LLM_MODEL` | `claude-opus-5-5` | the model that writes templates |
| `PROVOST_LLM_JUDGE` | `1` | after Claude writes or extends a template, one more call reviews the tables it makes of the capture and answers PASS or up to five structural fixes (a parent the rows do not keep, a record split across tables, a header half applied, a line kind misread), fed back to the writer once; the revision is kept only if it reads at least as well and passes the gate. The verdict is stored in the template. `0` = no review |
| `PROVOST_LLM_API` | `anthropic` | the API `--llm` speaks: `anthropic` (the Messages API) or `openai` (Chat Completions, for OpenAI-compatible and local servers: vLLM, llama.cpp's server, Ollama, an Azure deployment). The prompt is the same either way, and every template passes the same gate before it is kept |
| `PROVOST_LLM_API_KEY` | — | API key for `--llm` (for `anthropic`, else `ANTHROPIC_API_KEY`; prefer this one where `ANTHROPIC_API_KEY` is taken, e.g. in a Claude Code environment, which keeps that name for its own sign-in). For `openai` only this one is used (any value for a server that takes no key): `ANTHROPIC_API_KEY` is never sent to another server |
| `PROVOST_LLM_BASE_URL` | `https://api.anthropic.com` | API base URL; `openai` needs one (e.g. `http://127.0.0.1:8000/v1`) |
| `PROVOST_LLM_OFFLINE` | `0` | `1` = `--llm` never opens a network connection, whatever key or URL is set: stored templates are used, nothing is sent to be written or extended, and the note says offline mode stopped it. A file named `llm-offline` at the top of a store does the same for that store (committed with the next capture; no environment turns it off) |
| `PROVOST_LLM_ALLOW_HOSTS` | — | the only hosts `--llm` may send to (comma-separated); a base URL on any other host is refused before anything is sent |
| `PROVOST_LLM_TEMPLATE_DIRS` | — | the older name of `PROVOST_TEMPLATE_DIRS` (both are read) |
| `PROVOST_LLM_LOG` | — | a file to append one JSON line per API reply to (purpose, tool, API, model, token usage), to add up what `--llm` cost |
| `PROVOST_MAX_INPUT` | `10485760` | max input bytes parsed (inject and `run`); a larger input is kept whole, outside git, by hash |
| `PROVOST_OVERSIZE` | `keep` | `refuse` = refuse an input over the cap, as before 2.15.0 (same as `--refuse-oversize`) |
| `PROVOST_ARTIFACT_DIR` | `<store>.artifacts` | where inputs over the cap are kept (never inside the store) |
| `PROVOST_LOCK_TIMEOUT` | `30` | seconds to wait for the store lock |
| `PROVOST_INTERRUPT_GRACE` | `2` | seconds an interrupted command has to finish (`ping`'s summary) before what it printed is filed; `0` = none |
| `PROVOST_LOCK_MAX_AGE` | `3600` | seconds after which a lock is presumed stale |
| `PROVOST_RECONCILE_OVERLAP` | `60` | % column overlap to union vs split a variant |
| `PROVOST_QUIET` | `0` | `1` suppresses progress/ok messages (same as `--silent`) |
| `PROVOST_REDACT` | `1` | `0` = store inputs as they come, secrets and all (same as `--no-redact`) |
| `PROVOST_OPERATOR` | `user@host` | who makes the captures, in every commit's `Operator:` trailer |
| `PROVOST_SIGN` | `off` | `ssh` or `gpg` = sign every commit and make each `capture-ID` tag a signed annotated tag; a capture that cannot be signed is not captured |
| `PROVOST_SIGNING_KEY` | git's `user.signingkey` | ssh: a key file with no passphrase, or a `.pub` / `key::...` ssh-agent holds; gpg: a key id |
| `PROVOST_ALLOWED_SIGNERS` | | the SSH allowed-signers file `verify` checks signatures against |
| `PROVOST_OBJECT_FORMAT` | `sha1` | `sha256` = a new store is made in git's SHA-256 object format |

## Tests

```bash
bash tests/smoke.sh                  # end-to-end
bash transform/tests/test_melt.sh    # transform unit tests
bash transform/tests/test_units.sh   # --units: the conversion table and rules
bash transform/tests/test_types.sh   # column types: each kind, the joins, a frozen corpus sample
bash extract/tests/run_tests.sh      # extract strategies + engine
bash analyze/tests/run_tests.sh      # analyze engine
bash tests/corpus/run.sh --golden    # tidy output of ~3,500 real tools vs goldens
python -m pytest                     # PyPI launcher and Python API (100% coverage enforced; needs pandas)
bash tests/check_version.sh          # the version agrees everywhere (see below)
```

All eight run in CI (`.github/workflows/ci.yml`).

## Versioning and support

provost follows semantic versioning from 2.4.0 on, MAJOR.MINOR.PATCH, and every
change moves the version: each pull request merged into `main` carries a new
number and its own `CHANGELOG.md` section, however small the change (patch for
fixes, docs, tests and CI; minor for anything new; major only for a break of
what the promise below covers). Publishing to PyPI is a separate step, so not
every number reaches PyPI.

- **Covered by the promise** (a break needs a new major): the commands and their
  options; exit statuses; the `PROVOST_*` environment variables; the store format,
  as [docs/store-format.md](docs/store-format.md) specifies it; the dataset layout
  (`#`, `capture`, `n`, then the data columns) and `provost export` bundles.
- **The store format.** Every provost reads every older store format. A new
  format bumps the number in the store's `.store_format` and ships a migration,
  as formats 2, 3 and 4 did; only a command that writes runs it, in a commit of
  its own, and a command that only reads never changes a store on disk, so a
  read-only or signed evidence store can be read by any later release.
  `provost store check` validates a store against the spec, and CI opens a store
  written by the last release of every earlier format.
- **Not covered**: the exact tidy output provost gives for a particular tool's
  output. Parsers improve in minor releases, so a re-capture can file a better
  table than before; captures already filed never change. Help wording, and
  files inside the store that are not documented, are not covered either.
- **Deprecation**: a name or option is removed only in a major release, after at
  least one minor release that still accepts it and warns. (Before 2.4 this was
  not so: the legacy `ENVOY_*`/`MFE_*` names were dropped in 2.2.0.)
- **Support**: the latest release only. Fixes ship in the next release; there are
  no backports to older minors or majors, and no long-term-support branch: since
  every release reads every older store, the current one is the one to use.

## Contributing

Contributions are welcome. So that they can be offered under both the
GPL and commercial licences, each pull request needs its author's agreement
to the
[contributor licence agreement](https://github.com/MartinGallagher-code/provost/blob/main/CLA.md);
you keep the copyright in your work.
[CONTRIBUTING.md](https://github.com/MartinGallagher-code/provost/blob/main/CONTRIBUTING.md)
says how.

## License

Copyright (C) 2026 Martin J. Gallagher

This program is free software: you can redistribute it and/or modify it under
the terms of the GNU General Public License as published by the Free Software
Foundation, either version 3 of the License, or (at your option) any later
version.

This program is distributed in the hope that it will be useful, but WITHOUT ANY
WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A
PARTICULAR PURPOSE. See the GNU General Public License for more details.

You should have received a copy of the GNU General Public License along with
this program. If not, see <https://www.gnu.org/licenses/>.

Full text: the `LICENSE` file at the repository root, or
<https://www.gnu.org/licenses/gpl-3.0.html> — SPDX identifier
`GPL-3.0-or-later`. This repository follows the
[REUSE Specification](https://reuse.software/): source files carry SPDX
copyright and licence headers, and the licence text lives in `LICENSES/`.
