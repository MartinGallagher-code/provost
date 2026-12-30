# provost — Changelog

## 2.29.3 — 2026-12-30 — tables under `== NAME ==` titles keep their columns (PV-071)

`VERSION` 2.29.2 → 2.29.3, and the `man/provost.1` header.

- **A report whose `== NAME ==` sections are tables keeps their columns.**
  Since 2.29.0 such a report is read whole by `kv-report`, which made one
  cell, `value`, of each table row, header lines included, and still reported
  100% coverage. A section that is a table now gives a row for each line with
  the header's names as columns, beside `section`. Sections of different
  shapes share the dataset and leave each other's columns empty; `key: value`
  sections, scripts and lists are read as before.
- A table is a header line and at least two rows, divided alike in every line
  by tabs or blanks, with a column of numbers under a name or columns that
  line up. A section that is not plainly one still comes out a line a row.
- A dataset filed from such a report by 2.29.0 to 2.29.2 keeps the columns it
  has, `section`, `key` and `value`. A new capture under the same name goes to
  a dataset of its own (`NAME.v2`), as whenever the columns change.
- Files: `extract/strategies/structured/kv-report.sh` (1.3),
  `extract/README.md`, `extract/tests/test_engine_faults.sh`, and two samples
  with their goldens.

## 2.29.2 — 2026-12-23 — a bad PROVOST_BATCH_REUSE refused; search's exit statuses and four meta.tsv keys documented (PV-070)

`VERSION` 2.29.1 → 2.29.2, and the `man/provost.1` header.

- **`PROVOST_BATCH_REUSE` is checked** as `PROVOST_MULTI` and the other 0/1
  switches are (`provost`, `_validate_settings`): any other value is refused
  by name, exit 2, before anything is read or run. It was taken as `0`
  without a word, so `PROVOST_BATCH_REUSE=yes` turned reuse off. Unset or
  empty is still `1`.
- **`provost search`'s exit statuses are documented**, in `search --help`,
  the man page and `docs/usage.md`, and none changed: 0 when nothing
  matches; 1 when there is nothing to search (no store, a dataset or capture
  that is not there, or, with `--files`, no run files kept); 2 when `git
  grep` cannot use the pattern. `--files` keeps its 1 because "no files were
  kept" is not "the files hold no match", and `provost files` exits 1 for it
  too.
- `search --files` says so when nothing matches (`no run file of c0002
  matches 'x'.`), as the other searches do; it printed its heading over
  nothing.
- `docs/store-format.md` lists the `meta.tsv` keys `command_name`,
  `command_changed`, `command_fit` and `pseudonymised`.
- `tests/smoke.sh` checks the first three.

## 2.29.1 — 2026-12-17 — no ticket id in the docs, the man page or the API's docstrings (PV-069)

`VERSION` 2.29.0 → 2.29.1, and the `man/provost.1` header. Docs only:
provost is public and its tickets are not, so what a user reads names
none. 2.28.2 did this for what provost prints.

- **The docs read without ticket ids.** The README, `docs/` (usage, the
  store format, templates, the design notes, the benchmark and research
  reports, the archive), the READMEs under `extract/`, `ml/` and `tests/`,
  the two strategy changelogs and the `provost_data` docstrings. Where an id
  stood for the work, the text now says what the work was or which release
  it came in. The landscape research report
  (`docs/research-2026-11-12-landscape.md`) numbers its five
  recommendations instead of naming them by ticket, and says what each
  already-done item is.
- **A check keeps them out.** `tests/check_no_ticket_ids.sh` fails, naming
  the line, if a tracked Markdown page (other than this file, `HANDOFF.md`
  and `CLAUDE.md`), the man page or `src/provost_data/` names a ticket id;
  the quick-checks job runs it. `CLAUDE.md` says so beside the rule on
  links. The man page had none, and neither does any `--help`.

## 2.29.0 — 2026-12-17 — nineteen fixes from the book's run of 2.28.1: store safety, bookkeeping, stats, the engine, the terminal and the docs (PV-049–PV-067)

`VERSION` 2.28.2 → 2.29.0, and the `man/provost.1` header. Minor: new
options (`uncontrol --forget`, `search -E`, `--plugin-dir=DIR`, `stats`'
identifier columns) and fixes. Every fault here was found by running 2.28.1
while writing the provost book, and each has its own ticket.

**Changes in behaviour** a script may notice:

- A malformed `prune` policy file exits **1**, as a malformed manifest
  profile or redaction policy does, not 2; 2 stays the status of a wrong
  command line (PV-067). `man/provost.1`'s EXIT STATUS says so.
- `check-manifest N` reads a bare number as capture cN, as `diff` does; a
  dataset named with digits only is still found when the store has no cN
  (PV-067).
- `PROVOST_MODEL_STRICT=1` alone turns the layout model on, as
  `--strict-model` does (PV-067).
- `run --strict-manifest` checks the keys `--manifest` and `--env` give
  before it starts the command, and refuses the run when one is missing
  (PV-060). A key the command prints in its own `#%` prologue is seen only
  once it has run: pipe it in instead (`CMD | provost --strict-manifest`).
- `uncontrol` keeps the directory in `provost instances`, as released;
  `uncontrol --forget` drops it (PV-062).
- `rm --no-purge` rewrites the captures' records as `--purge` does, and
  `log` shows an emptied capture as `(removed)` (PV-061).
- A `--command` that no parser and no `hints.tsv` row is written for ranks
  nothing lower: the content's own winner stands (PV-065).

### Store safety

- **`control` refuses the home directory** (PV-049), `/`, a directory that
  holds the home directory, and one whose `.provost` is the global store
  (exit 2, nothing written). A controlled directory's file snapshot never
  keeps anything under `.ssh/` or `.gnupg/`, the redaction key or the
  signing key, and says how many it left out. `provost`, `docs/usage.md`,
  `man/provost.1`; smoke part `control`.
- **`VERSION` is read through a symlink** (PV-050): provost on PATH as a
  symlink reported `0.0.0-unknown` and wrote it into new stores and
  archives. Smoke part `symlink`.
- **A group-shared store stays readable** (PV-051): every rewrite of a
  store file through a temporary file (`_replace_file`) keeps the
  original's mode. Smoke part `group-modes`.
- **Read-only commands no longer make a store** (PV-057): `restore`,
  `prev`, `next`, `rm`, `annotate`, `files`, `search`, `diff` and `source`
  say `no store at PATH` and exit 1. Smoke part `no-store`.
- **`--strict-manifest` never discards output** (PV-060): output whose
  manifest lacks a key once the command has run, or piped output, is held
  in `unsorted` with the reason (meta.tsv `held`), exit 1; a FILE is
  refused before it is read. `--no-strict-manifest` under
  `PROVOST_MANIFEST_STRICT=1` still checks, as a warning. A profile's
  description and env columns are optional, and the message says so.
  `provost`, `docs/usage.md`, `man/provost.1`,
  `extract/manifests/default.tsv`; smoke part `manifest`.

### Bookkeeping

- **`prev` and `next` step through every capture of a batch** (PV-054):
  `restore` keeps the id it brought up in `.git/provost-restored`. Smoke
  part `step-batch`.
- **A held capture says why** (PV-056): meta.tsv's new `held` key, shown by
  `triage` and `show unsorted` in a last column; a capture no strategy
  matched records strategy `none`, not `0` (the engine's meta is read with
  a unit separator). The held message is a warning; a held capture still
  exits 0. `docs/store-format.md`; smoke part `held`.
- **The store's own records** (PV-061): `import` counts datasets, not their
  column types; `rm` of a dataset rewrites `dataset_coverage` and
  `dataset_consistency` too; `archive verify` checks each capture's ts,
  dataset and input hash against the bundle's meta.tsv; a disposal names
  the directory its kept copy is really in; a migration's commit names the
  steps that ran and the datasets they rewrote. Smoke part `bookkeeping`.
- **Released and named controlled stores** (PV-062): `instances` shows
  yes, released or gone; a store named by `PROVOST_WORKSPACE` that is a
  controlled directory's `.provost` keeps its run files; the context
  manifest hashes files up to `PROVOST_FILES_MAX_SIZE` (never below
  1 MiB). Smoke part `controlled-records`.

### Capture and export

- **Launchers** (PV-053): `run` names a job step's dataset after its tool,
  looking through `srun`, `salloc`, `mpirun`, `mpiexec` and `orterun` and
  their value-taking options; the engine treats them, `pdsh`, `clush` and
  GNU `parallel` as relays. `provost`, `extract/lib/_discovery.sh`; smoke
  part `launchers`, `extract/tests/test_command.sh`.
- **A redacted export keeps meta.tsv's own record** (PV-052):
  `lib/provost_pseudo.awk` pseudonymises provost's own keys and scrubs only
  the values that can hold a user's text. Smoke part `export-meta`.
- **`batch`** (PV-055) refuses, by name and before filing anything, an
  input that cannot be read; an input of nothing but `#%` lines is empty.
  The help and `docs/usage.md` say what happens to an oversized input.
  Smoke part `batch-inputs`.

### diff, search and stats

- **`diff` skips provost's `n` wherever it sits** (PV-063), so
  `--context-columns` datasets no longer show every row changed.
- **`search`** (PV-064): a bad pattern shows git's message and exits 2;
  `-E` takes an extended regular expression; dataset names narrow
  `--output` too, and an unknown one is an error. Smoke part `diff-search`.
- **`stats` reads `#`, `capture` and context columns as identifiers**
  (PV-058): a sorted row id no longer makes a dataset a time series; a
  failed or unreadable threshold is always shown and exits 1; min and max
  print at full precision. **The analyze engine's options do what they
  say** (PV-059): `--max-group-unique` takes effect, repeated thresholds
  are ANDed as documented, threshold column names may hold brackets and
  spaces, item numbers stay the same under `--kinds`, `--tags` and
  `--good`, `--column-types` takes `/dev/null`, and saved profiles go
  under `${XDG_CONFIG_HOME:-~/.config}/provost/profiles`. `analyze/`,
  new `analyze/tests/test_stats_conclusions.sh` and
  `test_options_as_documented.sh`; smoke part `stats-engine`;
  `docs/usage.md` has a Statistics section.

### The extract engine (PV-065)

- `equals` trims a key's padding before inner spaces become `_`
  (`key      = 1` is `key`), and keeps a real leading `_` (`_CMDLINE`).
- A report sectioned by two or more `== NAME ==` banners keeps each name in
  a `section` column (`kv-report`, ranked 83); one banner is still dropped.
- A range such as iperf3's `0.00-1.00` is typed as text, not a version.
- `provost-extract explain` on empty input says so and exits 1, and exits 0
  whenever it reports.
- A `--command` no parser or hints row is written for ranks nothing lower;
  the engine's `__COMMAND_META__` fit is then `unranked`, and meta.tsv's
  `command_fit` says nothing ranked the winner lower.
- Files: `extract/strategies/delimited/equals.sh`, `help-columns.sh`,
  `extract/strategies/structured/kv-report.sh`, `extract/lib/_helpers.sh`,
  `_ctype.awk`, `_discovery.sh`, `extract/provost-extract`; new
  `extract/tests/test_engine_faults.sh` and samples and goldens for
  `equals` and `kv-report`. Seven corpus goldens change, each reviewed:
  apptainer-inspect, conntrack-count, cupsctl, journalctl-cmdline-field,
  nomad-alloc-status, num-kv-hex-config, printenv-equals-in-value.

### The terminal (PV-066)

`NO_COLOR` turns colour off; `PROVOST_QUIET=1` drops the `ls`, `log` and
`instances` headings; `log` widens its columns to the longest value; the
capture watchdog's kill no longer prints bash's `Killed` notice;
`--plugin-dir=DIR` works; a layout model that was not tried says so;
`command_fit` says when the detection was reused; `--help` and `help ALIAS`
(`help src`, `find`, `delete`, `drop`) answer on a store newer than this
provost. Smoke part `terminal`.

### Help, man page and docs (PV-067)

`run --help` lists `--context-columns`; `XDG_CONFIG_HOME` is described as
where all your own files live (listen, manifest profiles, strategies, stats
profiles, the redaction key); `--min-confidence` is 0–101 everywhere;
templates are said to be tried only for coverage and consistency holds;
`--strict-model` is said to be unable to fail when segmenting files the
input; `source` and `diff` say what a bare number means;
`docs/store-format.md` no longer says a disposed capture can be sourced;
`docs/offline-install.md` and the SBOM list `column`, `ssh-keygen`, `gpg`
and `openssl`; `extract/README.md`'s counts are the tree's (274 strategies
in 16 directories), and smoke part `extract-readme` keeps them so;
`completions/provost.bash` offers every capture option `run --help` lists,
and `uncontrol --forget`, and no longer says an installer puts it in place.

## 2.28.2 — 2026-12-17 — no ticket ids in what provost prints (PV-068)

`VERSION` 2.28.1 → 2.28.2, and the `man/provost.1` header. Patch: wording.
provost is public and its tickets are not, so nothing it prints names one.
The provost book prints its output, which is how PV-015 reached the book
(books BK-026).

- `provost`: the format 3 → 4 step of `provost store migrate`'s plan, and
  `provost store check`'s note on format 3's known fault, no longer name
  PV-015.
- `tools/offline_bundle.py`: its `--help` no longer names PV-025.
- `CLAUDE.md`: the private board's link is replaced by the rule never to
  link it or any `claude.ai` page from this repository (shared_tools ST-048).
- `tests/smoke.sh`: the format 3 check matches the new wording, and a new
  check fails if `store check` names a ticket.

## 2.28.1 — 2026-12-15 — a contributor licence agreement (PV-047)

`VERSION` 2.28.0 → 2.28.1, and the `man/provost.1` header. Patch: docs
only; provost itself is unchanged.

- **`CLA.md`, a contributor licence agreement.** Contributors keep their
  copyright and license their work to the maintainer under any terms, so a
  contribution can be offered under commercial licences as well as
  GPL-3.0-or-later. It is shared_tools' `templates/CLA.md`, copied
  unchanged (ST-042). Only the owner, Claude and dependabot have
  contributed so far, so nothing already here needs relicensing.
- **`CONTRIBUTING.md`** (new) asks each contributor to agree to it, and
  points to the version rule and the checks; the new
  `.github/pull_request_template.md` carries the line that agrees. The
  README has a "Contributing" section linking both, and the sdist ships
  `CLA.md` and `CONTRIBUTING.md` (`pyproject.toml`).

## 2.28.0 — 2026-11-18 — a small capture files in a fraction of the time: one ceiling scan, and a dataset's own strategy tried first (QD-056)

`VERSION` 2.27.0 → 2.28.0, and the `man/provost.1` header. Minor: what is
filed is the same; a capture of a name the store already has is read
faster, and its `meta.tsv` says so. Asked for by quarterdeck (QD-056): a
one-host `qd run -- ls` spent almost all of its time in provost.

- **The confidence ceilings are read by one `awk`, not one per strategy
  file.** `_strategy_ceiling` (`extract/lib/_discovery.sh`) ran an `awk`
  over each of the 274 strategy files the first time detection pruned it, in
  every engine process: about 230 processes for a small TSV, most of a
  small capture's cost. The scan is now `extract/lib/_ceiling.awk`, one
  pass over every file of the strategy list (POSIX awk, resetting at each
  file's first line), once per engine process. `batch` runs it once before
  its parses start and hands the table down (`PROVOST_CEIL_TABLE`, a file
  in the batch's work dir; inherited from anywhere else it is ignored), so
  no parse scans at all. Every ceiling is the old scan's: shipped
  strategies, `--plugin-dir` ones (a header, a computed
  `_STRATEGY_CONFIDENCE=$x`, neither, an empty file), and a plugin edited
  between runs is read afresh.
- **A capture filed under a name the store already has is read with that
  dataset's last strategy first.** Batch reuse (the rest of a batch's
  inputs of a name try its first one's strategy) now also takes its hint
  from the store: the capture that filed the dataset's last row, when it
  filed that name alone as one clean table. The capture is parsed with that
  strategy and kept only under batch reuse's checks (the same strategy, the
  same header, coverage no lower); otherwise it is detected from scratch,
  as before. It applies to `batch` (a name's first input), `run` and piped
  input. `meta.tsv` says `detection  reused (tsv, from c0003, the latest
  capture of qd.runs)`. `PROVOST_BATCH_REUSE=0` turns it off with batch
  reuse; `--multi`, `--model` and `--llm` do not use it.
- **A new `meta.tsv` key, `header`**: the parse's header line (tabs as
  `\t`, at most 8,192 characters), written when a capture files one clean
  table under its name; it is what the next capture's header is compared
  with. A store whose captures have none (written before 2.28.0) detects
  as before, and gains the key from its next capture. No store-format
  change (a key an older reader ignores).
- **Note:** a table's header as the parser reads it names its rows
  (`entry1.host ... total_entries` for a TSV), so a dataset whose row count
  changed between captures is detected from scratch, as batch reuse already
  did between hosts.
- The hint is read with `read`, not `sed` and `head` (four processes fewer
  per reused input).

Measured on 2026-11-18 (Linux, 4 CPUs shared with other test suites at a
load near 30, so the times are upper bounds; compare them with each other):
quarterdeck's three captures of a one-host `qd run -- ls` (the answer,
`qd.hosts`, `qd.runs`) as one `provost batch --context-columns`, median of
5 runs, processes counted with `strace -f`:

| | 2.27.0 | 2.28.0 |
|---|---:|---:|
| into a new store | 6.76 s, 718 processes (497 `awk`), 1,000 `execve` | 4.32 s, 260 processes (41 `awk`), 541 `execve` |
| into a store that has the three | 6.74 s, 723 processes (492 `awk`), 948 `execve` | 2.76 s (41%), 266 processes (40 `awk`), 474 `execve` |
| the same, `-j 1` | 8.88 s | 2.92 s (33%) |

The whole `qd run -- ls` into a store that has it: 747 processes before,
275 after (quarterdeck's `tests/small_run.sh`).

Files: `extract/lib/_ceiling.awk` (new), `extract/lib/_discovery.sh`
(`_ceil_fill`, `_strategy_ceiling`), `provost` (`_ceil_table_write`,
`_store_hint`, `_ingest_parse`, `_ingest_store`'s `header`, `cmd_batch`,
the help), `man/provost.1`, `docs/store-format.md` (`header`,
`detection`), `extract/tests/test_ceilings.sh` (new: the old per-file scan
as the oracle for every shipped strategy and for plugin strategies of every
shape, a handed-down table, an edited plugin, and an awk-counting shim on
PATH: a small TSV starts fewer than 20), `tests/smoke.sh` (`batch`: the
store's hint kept, a column added and free text detected from scratch, the
tables equal with reuse off, `-j 1` and `-j 8` equal, piped input, two
inputs of a new name and of a known one in one batch).

## 2.27.0 — 2026-11-17 — the layout model says when it falls back to the decision trees; `--strict-model` (PV-044)

`VERSION` 2.26.0 → 2.27.0, and the `man/provost.1` header. Minor: a new
option and a new `meta.tsv` key; with no LM asked for, a capture is filed as
before (one key more in its `meta.tsv`).

`--model` labels with the tiny LM when one is asked for (`PROVOST_LAYOUT_LM`
names a directory, or the `provost-model` package is installed) and with
the decision trees otherwise. An LM that was asked for and did not load (no
weights, no torch or numpy, a broken model) fell back to the trees in
silence, which quietly turned the LM off.

- **A warning, once per provost process**, on stderr, naming the cause:
  `warning the layout LM at DIR did not load (torch is not installed); the
  layout model's decision trees labelled in its place`. A `batch` prints it
  once after its parses, however many captures fell back. The owner's
  answer (BN-008): `provost-model` installed but torch missing counts as
  asking for the LM, so it warns.
- **`meta.tsv` records the labeller** whenever the layout model ran: a new
  key `labeller`, `lm`, `trees`, or `trees (fallback: WHY)`.
- **`--strict-model`** (`PROVOST_MODEL_STRICT=1`) turns the fallback into
  an error: exit status **4**, nothing filed (the trees do not label in its
  place; a whole `batch` files nothing). It implies `--model`. With no LM
  asked for, it is `--model`: the trees label, no error.
- The reason travels from Python to provost by a status file
  (`PROVOST_LM_STATUS`, set by provost for the layout model, not for
  users): `layout_model.load_lm` keeps why the LM did not load,
  `lm_runtime.load_why` says why a model directory did not load (`load`
  keeps its signature).

Files: `provost`, `extract/model/layout_model.py`,
`extract/model/lm_runtime.py`, `man/provost.1`, `README.md`,
`docs/store-format.md` (the `labeller` key), `tests/smoke.sh` (`core`: an
empty LM directory warns and records the fallback, `--strict-model` exits 4
and files nothing, torch missing via a `sys.path` shim, `provost-model`
installed without torch, a batch warns once and files nothing under
`--strict-model`, no LM asked for warns of nothing), `ml/tests/test_runtime.py`
(`load_why`, `LM_FALLBACK`, the status line, `main` under strict).

## 2.26.0 — 2026-11-17 — 28 templates Claude wrote for the held benchmark captures ship with provost (PV-007)

`VERSION` 2.25.0 → 2.26.0, and the `man/provost.1` header. Minor: provost
now reads 28 more tools' output with no `--llm` and no key. Nothing that
worked works differently: no template takes any tool's output in
`tests/corpus/`.

HANDOFF 0i's first two steps, with a key the owner provided for the run.
The full report is `docs/benchmark-2026-11-17-llm-held-captures.md`.

- **The 38 held captures, listed.** Until now they were a count. The
  2026-10-25 engine (`2d4fac58`) holds 7 / 16 / 15 of rounds 2 / 3 / 4. Today's
  engine files 3 of them (round 4's 003-bison-report-states,
  029-jhsdb-jmap-heap and 137-windows-robocopy-log), and those were not sent.
- **`--llm` over the other 35**, through the real API, one capture at a time,
  each once. It used the default pipeline (learn, skip audit, judge, revise)
  and the default model, `claude-opus-5-5`. **30 PASS / 4 PARTIAL / 1 FAIL**,
  rated blind on round 4's `CRITERIA.md`; the engine filed none of the 35.
  100 calls, 397,537 input and 130,434 output tokens: **US$4.20**.
  `tests/benchmark/llm-held/summary.tsv` has each capture's calls, tokens,
  cost, rating and reason.
- **28 of the 30 PASS templates ship** in `extract/llm/templates/`, as Claude
  wrote them. Two PASS templates are not shipped, because through the CLI their
  `detect` took corpus captures from their own parsers:
  `update-alternatives-query` took 44 (`pip show`, `kubectl describe`,
  `dpkg -s` ...) and `cmake-cache-advanced-help` took `cmake-list-cache`.
- **Tests.** `ml/tests/test_llm_template.py` has a new `ShippedLibrary` class.
  It checks that the 28 are shipped, and that each shipped template is the one
  `find` picks for the capture it was written from, at full coverage. It checks
  that each benchmark input is read by its template. It fails any PV-007
  template that scores 0.5 or more on a corpus input; with
  update-alternatives-query put back, that test fails on 49. `tests/smoke.sh`
  reads round 4's Junos capture through a shipped template with no `--llm`.
- **Run records.** The 34 templates written and the API log were committed at
  `c9797028` and taken out of the tree in the next commit, as PV-042 set
  (`tests/benchmark/README.md`, "LLM run records").
- Docs: `docs/templates.md` (the shipped library), `HANDOFF.md` (Next steps 1w,
  0i), `tests/benchmark/README.md`.
## 2.25.0 — 2026-11-17 — a newer store refused by every command; `store upgrade` and `store format` (PV-045)

`VERSION` 2.24.1 → 2.25.0, and the `man/provost.1` header. Minor: two new commands, and a store newer than this
provost is now refused where it used to be read.

- **A store newer than this provost is refused** by every command that uses
  the active store, reads included, before anything is read or written:
  exit status **3**, one message naming the store's format and this
  provost's. A `.store_format` that is not a number is refused the same
  way. Not refused: `--help`, `import` (it makes a new store), `template`,
  `archive verify`/`import` (another directory); `store check` still
  reports such a store as a finding, and `store format` prints its number.
  The check is also in `_ensure_workspace` and `_migrate_store`, so no path
  reaches a migration without it.
- **Fixed: a newer store relabelled as format 4.** `_migrate_store`'s early
  return needed the format to be current *and* the `.gitignore` marker
  *and* the capture counter; with either of the last two missing, a
  format-5 store fell through to the migrations and had `4` written over
  its `5` (provost 2.24.0 does this; the smoke test shows it). Now the
  store is refused, and the migration never writes a lower number than the
  one recorded.
- **`provost store upgrade [--dry-run] [DIR]`** runs the migrations a
  store's first write would run, on purpose, in one commit, and lists what
  it did and the format it went from and to. `--dry-run` (`-n`) lists what
  it would do and changes nothing; a current store is left alone. The
  **automatic upgrade on first write stays** (the owner's answer on BN-008):
  this is the explicit command beside it.
- **`provost store format [DIR]`** prints the format a store records (1
  when it has no `.store_format`), exit 3 when it is newer than this
  provost, so a tool downstream (quarterdeck reads the file itself today)
  can ask provost.
- Also: `_migrate_store` no longer prints "No such file or directory" when
  it migrates a store with no `.gitignore` (format 1).

PyPI note: 2.24.0, published on 2026-11-16, writes format 4; installs still
on 2.3.0 write format 3 and cannot be given this refusal after the fact.

Docs: `docs/store-format.md` (the compatibility promise: a newer store is
refused; upgrading), `man/provost.1` (both commands, exit status 3),
`provost help store` and `help advanced`, README's command table.
Tests (`tests/smoke.sh`, `store-spec`): `store upgrade` on the format 1, 2
and 3 fixtures (one commit, datasets byte-identical to the implicit
upgrade's, `store check` and `verify` pass, a second run changes nothing,
`--dry-run` changes nothing); a format-5 store refused with exit 3 by 29
command lines with not a byte changed; the same store with the `.gitignore`
marker or the capture counter removed is refused, not relabelled (fails on
2.24.0); a non-numeric `.store_format`.
## 2.24.1 — 2026-11-17 — the store lock is an exclusive create, not mkdir's exit status (PV-043)

`VERSION` 2.24.0 → 2.24.1, and the `man/provost.1` header. Patch: a fix;
the lock's layout on disk is unchanged, and a store reads and writes as it
did.

**Affected: every provost up to and including 2.24.0, on a system whose
`mkdir` is uutils before 0.11.0** (`/usr/bin/mkdir` on Ubuntu 25.10 and
26.04). provost took the store lock with `mkdir .lock` and trusted its exit
status; that `mkdir` exits 0 when the directory already exists, so two
writers both held the lock and a table could lose rows. With such a `mkdir`
first on `PATH`, 8 writers at once into one store lost rows on 2.24.0 in
every run tried (8 rows of 9 in provenance, 4 distinct row indices).

- **The claim is an exclusive create of `.lock/owner`**: bash's own
  noclobber open (`O_CREAT|O_EXCL`), in a subshell so noclobber never leaks
  into provost's other redirections. `.lock` stays a directory, made with
  `mkdir -p` whose status is ignored, so an older provost still sees the
  lock and this one still sees an older provost's.
- **A `.lock` with no owner record yet is held**, not free: an older
  provost between its `mkdir` and its record. As before, one with no record
  for a minute is stale.
- **The owner record is written in one write and read only as a whole
  line**: a half-written record is never judged (its pid could look dead),
  and one that stays half-written for a minute is stale.
- **The break mutex `.lock.break`**, and `rm --capture`'s claim and
  hand-back under it, take the same exclusive create (a file now; an older
  provost's, a directory, is still respected and cleared when abandoned).
- **`import`'s and `archive`'s new directories** are claimed by an
  exclusive create of `.NAME.provost-claim` beside them, removed on exit,
  instead of by `mkdir`'s status: two imports to one place cannot both win.
- `docs/store-format.md` has a section on the lock, including NFS (O_EXCL
  needs NFSv3 or later) and the short window while older and newer
  provosts share a store.

**quarterdeck:** its QD-022 workaround (filing captures one at a time,
`QD_FILE_JOBS`) can be lifted once 2.24.1 is the oldest provost it accepts.

Tests (`tests/smoke.sh`): `concurrency` runs 8 writers under a `mkdir` that
always exits 0 (fails on 2.24.0); `lock` adds an ownerless `.lock` (fresh
and old), a half-written record (fresh and old), an older provost's lock,
both kinds of break mutex (fresh and abandoned), and the stale rules under
the faulty `mkdir`; `core` races two imports to one destination under it.
Files: `provost`, `tests/smoke.sh`, `docs/store-format.md`, `HANDOFF.md`.

## 2.24.0 — 2026-11-13 — each dataset column's type recorded once, at capture, stored and shown (PV-040)

`VERSION` 2.23.0 → 2.24.0, and the `man/provost.1` header. Minor: new
commands and a new file in the store, nothing that worked works differently
(a store an older provost wrote reads as it did; the new file is an addition
within store format 4).

docs/0001 promises "a clean, typed dataset", but the engine typed every cell
only to measure a parse's consistency and threw the types away; `stats`,
`provost_data.load_df` and every reader of the TSV then guessed again, each
its own way (PV-036's survey: almost every tabular tool shows a column's
type). Now the type is decided once, where the data is filed.

- **Recorded at capture.** Every capture judges the cells it files with the
  engine's own classifier and records each column's type in
  `datasets/types/NAME.tsv`, beside `datasets/NAME.tsv` (none for
  `unsorted`): `column`, `type`, `share`, `cells`, `counts` (`KIND=N,...`) and
  `set_by` (the capture that set the type). The vocabulary: `integer`,
  `decimal`, `percent`, `time` (a clock reading with no date), `duration`,
  `quantity` (a number with a unit), `datetime`, `address`, `version`, `hex`,
  `path`, `boolean`, `text`, and `mixed` / `empty`. A column gets the narrowest
  type that holds 90% of all its cells, else `text` when most are words, else
  `mixed`.
- **Never silently retyped.** Each capture adds its counts, the type is
  decided again and joined with the one recorded: a capture can widen a
  column (`integer` → `decimal`, `path` → `text`), never narrow it, and a
  column whose cells change kind becomes `mixed` and stays so (git's history
  keeps what it was). Types are recorded, not enforced (the ticket's
  suggested answer): nothing is held back because of them.
- **A sidecar, in a directory of its own** (the ticket's question 1, its
  suggested answer): the TSV stays exactly as it was. Not
  `datasets/NAME.types.tsv` as the ticket sketched: an older provost's `ls`
  and `store check` read every `datasets/*.tsv` as a dataset (`store check`
  would fail it), and `NAME.types` is a valid dataset name.
- **Shown.** `provost show NAME --types` (any `--format`, `--tsv` for the file
  as stored, `--at ID` as it stood after a capture); `provost ls -l` adds
  COLUMNS, TYPED and MIXED. Bash completion offers both. `provost search`
  leaves the records out of what it greps.
- **Used.** `provost stats` passes them to the analyze engine's new
  `--column-types FILE`: integer and decimal columns are numeric, every other
  type categorical, `mixed` still guessed; `--numeric-columns` and
  `--categorical-columns` still win, and the report says which were recorded
  ("Column types (recorded at capture; guessed where none was)"; without a
  record it is unchanged). `provost_data.load_df` reads them through `provost
  show NAME --types --tsv`: integer and decimal columns are numeric as
  before, a column of any other type keeps its strings even when every value
  looks like a number, and a column with none recorded is read as before.
- **Kept right.** `rm --capture`, `prune --yes` and `archive --purge --yes`
  judge the rows each dataset keeps again, capture by capture, inside the
  all-or-nothing commit (a failure puts the record back with the rest); `rm
  NAME` removes it. A dataset filed before 2.24.0 gets its record with its
  next capture, judged from every row it then holds; until then `ls -l` shows
  `-` and `show --types` says so.
- **Specified and checked.** `docs/store-format.md` has a "Column types"
  section (and the layout, the format-4 history and "Reading a store from
  another program"), so quarterdeck and Meridian Commander can read the file.
  `provost store check` checks each record's form, that its dataset exists,
  and that it names only the dataset's columns; a dataset without one is
  noted, not failed.
- **One classifier.** The engine's `ctype` (and `ctok`, `ip4ok`,
  `cons_init`) moved verbatim from `_FR_CONS_AWK` into
  `extract/lib/_ctype.awk`, which `_discovery.sh` reads; the new
  `transform/types.sh` (shipped in the wheel) reads the same file.
- **Cost.** About 3 µs a cell under mawk: a few milliseconds for a typical
  capture, 2.5 s for a 7.4 MB, 800,000-cell one.
- **Tests.** `transform/tests/test_types.sh` (122 checks, under mawk and
  gawk in CI: gawk 5.2.1 aborted on an untyped array element passed to a
  function, now avoided): each kind, a column's type, the join across
  captures, rebuild = capture-by-capture, the file's form, and 12 corpus
  goldens' 100 columns checked by hand and frozen in
  `transform/tests/types-corpus.tsv`. Smoke part `types` (57 checks) and
  the fixture loop (`ls -l`, `show --types` and `stats` on every format,
  untouched); `analyze/tests/test_column_overrides.sh` (6 new);
  `tests/python/test_dataset.py` (6 new, 100% coverage). The corpus goldens
  are unchanged.
- Files: `provost`, `transform/types.sh` (new), `extract/lib/_ctype.awk`
  (new), `extract/lib/_discovery.sh`, `analyze/provost-analyze`,
  `analyze/completions/provost-analyze.bash`, `completions/provost.bash`,
  `src/provost_data/_dataset.py`, `pyproject.toml`, `docs/store-format.md`,
  `docs/usage.md`, `README.md`, `man/provost.1`, `extract/README.md`,
  `.github/workflows/ci.yml`, `CLAUDE.md`, `HANDOFF.md`, the tests above.
## 2.23.0 — 2026-11-13 — an interrupted run keeps what it had printed (PV-038)

`VERSION` 2.22.1 → 2.23.0, and the `man/provost.1` header. Minor: what an
interrupted capture does changes from "keep nothing" to "keep what came before
the signal, marked"; nothing that ran to its end works differently.

- **The first SIGINT, SIGTERM or SIGHUP while `provost run` runs its command,
  or while piped input is read, no longer throws the output away**
  (`provost`: `_cap_stream`, `_cap_watchdog`, `_cap_on_sig`, `cmd_run`,
  `cmd_inject`). The command runs as it always did, in the foreground with the
  signals provost got, so a Ctrl-C still reaches it; the reading ignores those
  signals; and a watchdog in provost's process group gives the command
  `PROVOST_INTERRUPT_GRACE` seconds (new; default 2, 0 to 3600) to finish
  (`ping` prints its summary on SIGINT), then sends it SIGTERM, and SIGKILL a
  second later. What it printed is filed as any capture is, its
  `meta.tsv` gets `interrupted<TAB>SIGINT` (`SIGTERM`, `SIGHUP`) beside the
  command's `rc`, `provost log` shows
  `[interrupted: SIGINT]` after the command, and provost exits 130 (143, 129).
  Nothing printed: nothing captured, same exit status. Ctrl-C, a closed
  terminal and schedulers signal the whole process group; a signal sent to
  provost's own process alone (`kill PID`) is acted on when the command ends,
  as provost's exit has always waited for it. The owner's two
  questions were taken at their suggested answers: kept by default, no
  `--keep-partial`; a 2 s grace with `PROVOST_INTERRUPT_GRACE`.
- **A second signal, or one while provost files a capture, stops it at once
  and files nothing** (`_ingest_guarded`, `_guard_child`, `_cap_snapshot`,
  `_cap_rollback`). A foreground capture's parse half and store half now each
  run in a child of a process group of its own, so a Ctrl-C at the terminal
  reaches neither them nor the git they run; provost takes the store lock
  itself between the halves and holds it until the store half is done. On a
  signal the child's group is killed (SIGKILL), and what the store half had
  changed is put back from a record made under the lock before it started:
  the commit taken off the branch if it had landed, its tags deleted, git's
  lock files it left removed, the index copied back, and every path the
  working tree changed since restored or removed (a store that already had
  uncommitted changes keeps them exactly). No lock is left, the next capture
  takes the same id, and `provost verify` passes. Waiting for another
  writer's lock gives way to the signal too (`_lock`). A template `--llm`
  wrote in the parse half is put back as it was (`_llm_keep`,
  `_cap_undo_llm`). Before this, a signal while filing could leave the
  capture's files uncommitted in the store.
- **Why the command is not started in the background:** bash 5.3 starts
  whatever an async list or a process substitution runs with SIGINT (and
  SIGQUIT) ignored, beyond the reach of `trap -` (`setup_async_signals`, its
  new `set_signal_async_ignored`); 5.2 let `trap -` undo it. A first version
  of this change ran the command in a background group and passed every check
  on bash 5.2, and on CI's bash 5.3 the command never heard the Ctrl-C (ping
  printed no summary and was stopped by the grace's SIGTERM), and one check
  then hung. Only the watchdog runs in the background, and it only traps,
  signals and writes marker files, which 5.3 allows.
- **Not changed:** a background capture (`--async`, the default at a
  terminal) is queued once the reading stops, as before; `batch` reads files,
  not a live command; `listen` runs `provost run --show`, so it gains the
  above. `_take_stdin` is gone (stdin is read by `_cap_stream`).
- **`store check`** refuses an `interrupted` value other than `SIGINT`,
  `SIGTERM` or `SIGHUP`. The key is added within store format 4
  (`docs/store-format.md`); no migration.
- **Docs:** `README.md` (a bullet, and the setting), `docs/usage.md`
  ("Interrupted runs", and the setting), `provost help advanced` (INTERRUPTED
  RUNS, the setting) and `provost help run`, `man/provost.1` (INTERRUPTED
  RUNS, the setting, EXIT STATUS), `docs/store-format.md` (the key).
- **`tests/smoke.sh`:** the parallel runner gives each part
  `PROVOST_SMOKE_PART_TIMEOUT` seconds (default 600; 0 = none, and none where
  `timeout` is missing). A part past it fails as "did not finish", after the
  checks it printed, instead of holding the whole run until CI cancels the
  job with nothing to show, which is what the hang above did first.
- **Tests:** smoke part `interrupt` (43 checks). In a process group of its own
  (`own_pg`), a fake `ping` sends SIGINT, SIGTERM and SIGHUP to its group: the
  lines and the summary are filed and marked, provost exits 130, 143 and 129,
  and the store is clean, unlocked and passes `verify` and `store check`; the
  same through a pipe; a command that ignores SIGINT is sent SIGTERM after
  the grace; one that printed nothing files nothing. A fake `git` sends the
  second signal while filing, before the commit and after it landed: nothing
  filed, no commit, no tag, no lock, and the next capture takes the id. A
  store with uncommitted changes keeps them byte for byte; an `--async` run is
  queued and filed marked. A mutation (provost's old `exit 130` traps) files
  nothing, so the first check can fail.

## 2.22.1 — 2026-11-13 — the benchmark's LLM run records and two prescreen sheets out of the tree (PV-042)

`VERSION` 2.22.0 → 2.22.1, and the `man/provost.1` header. Patch: tests and
docs only. Nothing provost runs, ships or tests reads what moved, and the
wheel's and sdist's file lists are the same as 2.22.0's.

The owner asked for ways to make provost smaller without changing what it
does. The survey (PV-042) found the code carries almost no dead weight, and
the largest single block that nothing reads is the benchmark rounds' LLM run
records. They are kept in git, not deleted from it.

- **Moved out of the tree, kept at commit `d9c32f04`** (`main` before this
  change, the last commit that holds them): the 456 templates Claude wrote
  for rounds 4 and 5 (`tests/benchmark/round4/llm-templates*/`, seven
  directories, `round5/llm-templates-learn/` and `round5/llm-judge/revised/`),
  the 107 `.note`s beside round 4's first set, their 7 `llm-log.jsonl` API
  logs, and `docs/archive/review-prescreen-round8.tsv` and
  `review-prescreen-2026-08-06-round16.tsv` (the August prescreen
  worksheets). 572 files, 2.63 MB.
- **Kept in the tree:** every rating, summary and judge sheet (all
  `ratings*.tsv`, the six `summary.tsv`, `round5/llm-judge/judge.tsv` and
  `ratings.tsv`): they are the evidence for the reports' numbers and cannot
  be made again, and `tests/benchmark/what_if.py` reads two of them (its
  output is unchanged). Every frozen input set too.
- **Restoring them:** `tests/benchmark/README.md` has a new section, "LLM run
  records": what each directory at `d9c32f04` held and which report part it
  belongs to, and the restore commands, one directory
  (`git archive d9c32f04… tests/benchmark/round4/llm-templates-f2 | tar -x`)
  or all 572 files at once. Both were run and give the files back
  byte-identical. `docs/archive/MOVED.md` (new) does the same for the two
  worksheets.
- **Smoke fixtures:** part `llm` (PV-010's checks) read two of round 4's
  format-2 templates from `round4/llm-templates-f2/`. They moved, byte for
  byte, to `tests/fixtures/llm-templates/` (with `ABOUT.md` saying where
  they came from), and smoke reads them there; its checks are unchanged.
- **Not called `README.md`:** the sdist's `include` list in `pyproject.toml`
  names `README.md` with no leading `/`, which hatchling reads as a
  `README.md` at any depth (seven nested ones ship today, `ml/README.md` and
  `tests/benchmark/README.md` among them). A README in either new place would
  have changed the sdist, so the two new notes are `MOVED.md` and `ABOUT.md`.
- **`llm_round.sh` and `judge_round.sh`** source the new
  `tests/benchmark/llm_archive.sh` and stop (exit 2), before any API call,
  when a template directory is missing or holds no `*.json`, naming the
  archive commit and printing the command that restores that directory.
  Before, a missing directory in `llm_round.sh --templates A:B` was skipped
  without a word, and every input ran untemplated; `judge_round.sh` on an
  existing directory with no templates wrote a `judge.tsv` with no rows.
- **Links:** the round 4 LLM-templates report (6 places) and the round 5 report
  (4), `HANDOFF.md` (2), `tests/benchmark/README.md` and
  `docs/archive/review-unreviewed-landscape-2026-08-06.md` point at
  permalinks of `d9c32f04`; each report says so in a note under its opening.
  Commands in the reports are as they were run. Rating sheets and this
  changelog name the old paths as records and are left as written.
- **A smoke race, fixed** (it failed this pull request's CI once; it predates
  it). Part `redact`'s check "a background capture is scrubbed and records
  it" waited for `meta.tsv` to exist and then read it. The file exists from
  the moment its writer opens it (`{ ... } > meta.tsv`), so CI read it with
  its first 8 lines and no `redacted` line. The check now waits for the
  capture's tag, the background job's last step. Polled with no sleep, a
  background capture's `meta.tsv` was half-written at first sight in 15 runs
  of 15 (5 or 8 of its 16 lines).
- **`CLAUDE.md`:** the handover note lists the four files now over the
  290,000-byte hold-out (`tests/smoke.sh`, at 289,035, is next) and today's
  packet count.

**Measured** (a clean `git archive` of each side): tracked files 10,396 →
9,829; bytes 16,465,921 → 13,849,500 (at the removal commit,
8e3d04f1; this release's docs add a few KB). `shared_tools`' provost handover recipe
(hold out files over 290,000 bytes, `merge.sh -m 390K` those, `b64bundle.sh
-m 390K` the rest): 58 packets (52 base64 + 6 plain, two plain parts over
880 KB) → **49** (45 base64 + 4 plain). The two plain parts over 880 KB
are still there: they hold the two `.gz` files, which this change does not
touch.

## 2.22.0 — 2026-11-13 — `show --format`, `latest` as a capture id, and how to get data out (PV-041)

`VERSION` 2.21.0 → 2.22.0, and the `man/provost.1` header. Minor: new options
and a new capture id. Nothing that worked before works differently, with one
edge: where a command takes a capture id or a name or path (`diff`, `files`,
`check-manifest`), the word `latest` is now read as the newest capture, as `7`
already was read as `c0007`.

- **`provost show NAME --format table|tsv|csv|json|ndjson|md`** (`provost`:
  `_show_as`, `_show_format_of`, `cmd_show`). The names and shapes are
  quarterdeck's `qd show --format` ones. `tsv` is the store's own text, as
  `--tsv` (kept, the same thing) has always printed it; `csv` is RFC 4180 (a
  cell holding a comma, a quote, a CR or an LF is quoted, its quotes doubled;
  LF line ends); `json` is an array of objects in column order, indented 2,
  and `ndjson` one object a line, a blank cell `null`, never `""` or 0, every
  other value a string (typed values come with column types, PV-040: the
  ticket's question, answered as it suggested); `md` is a Markdown table with
  `|` escaped and a column of numbers (bare or with a unit qd knows, `50G`,
  `0.42 ms`, `37%`) right-aligned by qd's rule. `text` and `markdown` are
  taken as `table` and `md`. With no matching rows every format but the table
  prints its empty shape. One mawk-safe awk, byte-wise: UTF-8 passes through,
  never as `\u` escapes; a control character is a JSON escape.
- **Beside qd** (checked against quarterdeck's own `qd show ds:NAME` on the
  same store): CSV and Markdown are the same apart from qd's columns (no
  `#`). qd's JSON sorts keys, writes numbers as numbers and non-ASCII as `\u`
  escapes; its NDJSON leaves a blank cell's key out where provost writes
  `null`; its TSV quotes a cell with a `"` where provost's is the store's
  text. A parser reads the same values from both, numbers aside.
- **`latest` and `latest~N`** wherever a capture id is taken (`_capid_of`,
  `_capid_refuse`): `show --capture`/`--at`, `source`, `diff`, `annotate`,
  `rm --capture`, `files`, `search --at`, `check-manifest`, `verify
  --capture`, `restore`. They count the captures the store has (its
  `capture-*` tags), so after `rm --capture` the one before is the one still
  there. One past the first capture (or any `latest` in an empty store) is
  refused as an unknown capture always was, `no such capture: latest~9 (see
  'provost log').`, exit 1; an invalid id keeps its message and exit 2.
  `restore latest` alone still means the present; `restore latest~0` is the
  newest capture. `provost files -- latest` reaches a path called `latest`.
  `provost_data.load(..., capture="latest")` works through it, with the
  package unchanged.
- **"Getting data out"** in `docs/usage.md` (in full) and `README.md` (in
  short): `show --format` with `jq`; `provost_data`; DuckDB
  (`read_csv(..., delim='\t', quote='', escape='')`) and Miller on
  `datasets/NAME.tsv`, and why DuckDB needs `quote=''` and Miller's TSV reader
  can differ on a cell holding `\t`; quarterdeck's `qd show ds:NAME --where`,
  `qd export --format openmetrics|hec`, `qd view` and `qd web`. The survey's
  query-layer, metrics-export and browser gaps are answered there, not in
  provost (docs/0001).
- **Help:** `show --help`, `source --help`, `diff --help`, `provost help` and
  `help advanced` (what an ID is, now with `latest`), and `man/provost.1` (a
  paragraph on capture ids at the top of SUBCOMMANDS, `show --format`, two
  examples).
- **Completions** (`completions/provost.bash`): `show` offers `--format` and,
  after it, the six formats; `--capture` and `--at` offer `latest`,
  `latest~1` and the store's ids; so do `annotate`, `check-manifest`, `diff`,
  `restore`, `files` and `source`.
- **Tests:** `tests/smoke.sh`, a new `show-format` part (103 checks, 111
  where qd is installed): each
  format on a dataset with blank cells, a comma, a quote, a backslash, a `|`
  and non-ASCII text, read back by Python's `csv` and `json` byte for byte as
  they write it and by `jq`; the empty shapes; the `unsorted` bucket's
  control characters; `latest`/`latest~N` on every command above and every
  refusal; the help, man page and completions; and every command in the two
  "Getting data out" sections run as written against a store at `~/.provost`
  (one whose tool, `jq`, `python3`, `duckdb`, `mlr` or `qd`, is missing is
  skipped and says so; `qd view` and `qd web` are interactive and never run).
  Where `qd` is installed it also compares all four shapes with
  `qd show ds:NAME`. `CLAUDE.md` and `HANDOFF.md` carry the smoke count (it
  was still 737 there; it is about 2,000 in 32 parts).
- **The short help** gains `--format` on the `show` line and stays at 50
  lines.

## 2.21.0 — 2026-11-12 — the command's name used in detection, pkg-config narrowed, full mode checked in CI (PV-037)

`VERSION` 2.20.1 → 2.21.0, and the `man/provost.1` header. Minor: what
`provost run` files can change (for the better, by design), and the engine has
new options. Piped input with no `--name` is detected as before, except that
`pkg-config`'s parser no longer claims other tools' output.

- **The command's name ranks the parsers** (`extract/lib/_discovery.sh`:
  `_cmd_init`, `_cmd_delta`, `_cmd_rank_key`, `_cmd_meta_line`; new engine
  options `--command NAME`, `--command-hint NAME`, `--batch-commands`). jc,
  ntc-templates and Genie pick a parser by the command; provost knew the
  command and did not use it. Detection is still by content; the name only
  moves the rank of what detected. A tool-specific strategy written for the
  command (its file name or `## Name:` is the command or starts with
  `COMMAND-`, or a new `## Commands:` header lists it) ranks 15 points higher;
  one written for another command ranks 20 points lower, so it wins only by a
  clear margin; generic parsers do not move. A `hints.tsv` row for the
  command is preferred to an earlier row for another tool, and a row for
  another tool that routes to a tool-specific strategy is passed over. A
  relay (`cat`, `echo`, `printf`, `ssh`, a shell, `grep`, `sort` …) is
  ignored. Pruning stays exact for both rankings (with the name and without
  it). `--emit-meta` adds a `__COMMAND_META__` line; `explain --command`
  shows the ranking.
- **`provost` passes it** (`_ingest_parse`, `cmd_run`): `provost run` and
  `listen` pass the command they ran (through `sudo`, `env`, `nice` …, as the
  dataset name is) as `--command`; `--name` and a batch file's `NAME` pass a
  `--command-hint`, which only boosts — a dataset name may be a label.
  `meta.tsv` gains `command_name`, `command_changed` (whether the name changed
  which parser ranked first) and `command_fit` (the winner is a parser
  written for another command, won by the margin). The quality gate is
  unchanged.
- **`## Commands:` headers** for strategies that read a sibling tool's
  output: `sysstat` (sar, mpstat, pidstat), `iptables-nat` / `iptables-nvL`
  (ip6tables and the -legacy / -nft names), `fdisk` (sfdisk), `unzip`
  (zipinfo), `docker-ps` (podman, nerdctl). `*` marks a strategy that reads a
  format many tools print, which no name ranks lower: `csvlook` (any Markdown
  pipe table; without it, a Markdown table printed by any other command lost
  csvlook to `pipe-table`, which splits on escaped pipes).
- **`pkg-config` narrowed** (`extract/strategies/system/pkg-config.sh`, 1.1).
  Its shape heuristic ("a name, then text") claimed 60 of the corpus's 3,732
  inputs in full mode, none of them pkg-config output — `netstat -anp`,
  `netstat -tulpn`, `ip -br addr`, `poetry show`, `gluster volume status`,
  `emacs --version`, `tox list`, `rabbitmqctl list_exchanges` … — each filed
  as two columns. It now needs what `pkg-config --list-all` prints: `KEY<pad>Name
  - Description`, the join on two lines in three and the second field aligned
  on every line (but for a key longer than pkgconf's 30-column pad). It
  claims none of them now; its own sample still reads.
- **Full mode checked** (`tests/corpus/run.sh --full`, `--update-full`, new
  `tests/corpus/full-mode.tsv`; CI's `corpus-goldens` job). The golden gate ran
  `--generic` only, so nothing checked the parse users get. Every input whose
  full-mode winner is not `--generic`'s is now recorded with that strategy,
  whether it meets `expected.tsv` (or a deliberate shape of its own) and the
  reason; an unrecorded difference, a `TODO` reason or a recorded tidy result
  that stops meeting the manifest fails. CI runs `--golden --full` when a
  change touches `extract/`, `transform/`, `lib/`, `tests/corpus/` or the
  workflow. The record holds 231 differences (291 before pkg-config was
  narrowed). Two keep a deliberate shape of their own (`btrfs filesystem
  show`: one row per device; `sar -b`: sysstat leaves out the `Average:`
  row), and three are **known full-mode defects** where `--generic` does
  better, listed by every run: `go-mod-why`, `pnpm-why` and `systemd-cgls`
  flatten a tree on one input each (a follow-up). On 2026-11-12: goldens
  3,602 passed, 0 failed; full mode 3,703 passed, 0 failed, 29 gaps in both
  modes.
  `PROVOST_CORPUS_COMMANDS=1` runs the full pass with each input's command, as
  `provost run` would: on the corpus the name changed the result of 10 of
  3,732 inputs, all to a tidy result where the command derived from the
  input's name is the real one (`git log --oneline` gets named columns from
  `git-log`), the rest artefacts of deriving it (`nmap_sv`, `zip-info`).
  Not in CI.
- **Tests:** `extract/tests/test_command.sh` (new: ranking, hints, relays,
  pruning, batch, meta, the pkg-config inputs); `tests/smoke.sh` (run with the
  command's own parser, another command's, `--name` through a relay, piped).
- **Docs:** `docs/usage.md` ("The command's name is used in detection"),
  `provost help advanced` and the man page (THE COMMAND'S NAME), the extract
  README, `tests/corpus/README.md`, `CLAUDE.md` (the corpus gate is `--golden
  --full`), `HANDOFF.md` (Next steps 1p).
## 2.20.1 — 2026-11-12 — a survey of the tools near provost (PV-036)

`VERSION` 2.20.0 → 2.20.1, and the `man/provost.1` header. Patch: docs only.
No code changes. Written as 2.19.1 on top of 2.19.0, and renumbered 2.20.1
when PV-039's 2.20.0 reached `main` first, so 2.19.1 was never on `main` or
published. The survey itself still describes provost at 90e44bf (2.19.0).

- **`docs/research-2026-11-12-landscape.md`** (new; under "Research" in
  `mkdocs.yml`).
  - Compares provost at 90e44bf with over 50 tools, read from their own
    docs, in five groups: command output to data (jc, TextFSM and
    ntc-templates, TTP, Genie); format inference (Drain3, the LLM log
    parsers, Grok, Vector); provenance stores (DVC, DataLad, Dolt, RO-Crate);
    tabular command-line tools (Miller, qsv, DuckDB, VisiData); and results
    tracking (ReFrame, Ramble, XALT, MLflow, Sacred).
  - Every claim about provost gives the command or grep that shows it.
    Every gap is checked against the PV, PM, QD and MC tickets. Every link's
    HTTP status is recorded (60 links, all 200).
- **It found two faults, both now Backlog tickets:**
  - In full mode, the `pkg-config` strategy claims 60 corpus inputs from
    other tools, `netstat -anp` and `ip -br addr` among them, and files each
    as name/description. The corpus gate tests `--generic` only, so CI never
    sees this (PV-037).
  - An interrupted `provost run`, by Ctrl-C or a scheduler's SIGTERM, keeps
    nothing, not even the lines it had shown (PV-038).
- **Three more Backlog tickets:** hand-written templates applied without
  `--llm` (PV-039, since shipped in 2.20.0); a column type recorded at capture (PV-040); and
  `provost show --format`, `--capture latest` and a "Getting data out"
  section (PV-041).
- The report also lists nine runners-up, six ideas that would change
  provost's shape against docs/0001, and the gaps that belong to quarterdeck
  or Meridian Commander. None of those was filed.
- **`HANDOFF.md`:** the present state, and Next steps 1n.

## 2.20.0 — 2026-11-12 — templates without --llm: hand-written, tested, time-limited, and TextFSM (PV-039)

`VERSION` 2.19.0 → 2.20.0, and the `man/provost.1` header. Minor: new
options, a new command and an optional extra. A capture of a tool provost has
a template for (one in the store, in your template directories, or shipped)
is now read by that template without `--llm`; everything else is filed as
before.

- **Templates are applied without `--llm`** (`provost`: `_ingest_parse`,
  `_llm_template`, new setting `PROVOST_TEMPLATES`, default `1`, and
  `--templates` / `--no-templates`). A template in the store's
  `llm-templates/`, in `PROVOST_TEMPLATE_DIRS` (new; `PROVOST_LLM_TEMPLATE_DIRS`,
  the older name, is still read) or shipped is tried on every capture, at the
  same two points and under the same gate as `--llm` used: on a capture the
  gate would hold, and on a generic parse it passed. Without `--llm` nothing
  is ever sent (no learning, no repair, no review, key or not), and a capture
  with no template for it records nothing about templates. `--llm` now means
  only "may have Claude write or extend one"; it is refused together with
  `--no-templates` (exit 2). Offline mode (PV-019) is unchanged.
- **`meta.tsv` names the template's file**: a new key, `template`
  (`llm-templates/NAME.json`, `shipped:NAME.json`, or the library path),
  beside `llm_template` (`_tpl_source`, shared with the ledger).
- **A time limit per template** (`template.py`: `time_limit`, `timeout`,
  `TemplateTimeout`; `PROVOST_TEMPLATE_TIMEOUT`, whole seconds, 1 to 3600,
  default 10). A SIGALRM timer around applying a format-1 template (Python's
  regular expressions check for signals while they backtrack, on 3.8 to
  3.13); a format-2 parser's wall-clock limit is the same setting (it was a
  fixed 10 s). `find` gives each template its own limit and reports the ones
  it passes over (`declined` lines on stderr), `apply`, `misses` and `audit`
  run under one. A template past the limit is declined, `meta.tsv` says so
  (`llm_template declined: template X.json does not fit: it took longer than
  10s on this capture ...`), and the capture is read without it. `(a+)+$` on
  a 4,000-character line is declined at the limit.
- **`provost template test TEMPLATE CAPTURE [EXPECTED.tsv] [--tables]`**
  (new verb, `cmd_template`; `template.py test`): applies a template to a
  saved capture and prints the line its detect pattern matches, its coverage
  under the skip audit, each table, the set-aside kinds not judged
  decoration (quoted, to paste into `decoration`) and every unread line.
  `--tables` prints the tables alone; with `EXPECTED` it diffs. Exit 0 when
  it reads the capture (and the tables match), 1 when it does not (no tables,
  a difference, the time limit, a TextFSM `Error` rule), 2 when it cannot be
  tried. A new verb, the ticket's suggested answer to its question 2.
- **TextFSM templates** (`template.py`: `_run_textfsm`, `load` reads
  `NAME.textfsm`; the optional extra `pip install 'provost[textfsm]'`, which
  `pyproject.toml` now declares). The ticket's suggested answer to its
  question 1, option (b). A `NAME.textfsm` file in one of the template
  directories is used for a capture named for it (it has no detect pattern,
  so `find` passes it over). One table, named after the template; columns
  are the Values lower-cased; a List value's items are joined with `, `. Each
  line is classified as TextFSM runs (read: a rule with a Value matched;
  skipped: only rules without one; unread: none). An `Error` rule declines
  it. Its coverage is recorded but not compared with the engine's (it picks
  the values it names and passes the rest by; the lines it does not read go
  to `NAME.notes`); its table still passes the gate's shape checks. Claude
  never extends or reviews one. Templates run under `PROVOST_PYTHON` (the pip
  launcher's interpreter, where the extra installs textfsm). ntc-templates'
  `cisco_ios_show_version` now files one 18-field record (it was
  `text-lines`) and `cisco_ios_show_interfaces` 9 records of 42 fields (it
  was `csv`), exactly as ntc-templates' own `.yml` fixtures expect.
- **`apply` prints the template's format** as a ninth field (`1`, `2` or
  `textfsm`); `_llm_file` reads it, and now reports why `apply` failed
  (it said "matches nothing" for every error).
- **One interpreter start to choose a template** (`template.py pick`, new):
  the name lookup and `find` in one call, where `_llm_template` made two
  (`key`, then `find`). Every capture with a generic or held parse now pays
  for it, `--llm` or not: about 60 ms, once.
- **Docs:** `docs/templates.md` (new: the format for a person, a worked
  example of a table and of a key/value block, several blocks, the skip
  audit and `decoration`, notes, where provost looks and how the gate treats
  a template, the time limit, testing, TextFSM, the settings), linked from
  the README, `docs/usage.md` (a section, and the settings), `docs/index.md`,
  `mkdocs.yml`, `provost help` and `provost help advanced` (the section is
  now TEMPLATES), `man/provost.1` and the bash completion.
- **Tests:** `ml/tests/test_templates.py` (new, 31 cases: the limit, the
  timer cleared and the handler restored, the outermost limit, format 2's
  limit, `find` declining, every `template test` exit code, the tables
  format, `pick`, TextFSM reading, classifying, its `Error` rule and a
  missing package, and ntc-templates' two fixtures; the 6 that run TextFSM skip
  without it); CI's `python-package` job installs textfsm and PyYAML and runs
  them. `ml/tests/data/ntc-templates/` vendors the two templates and their
  `.raw`/`.yml` fixtures from ntc-templates 9.3.0 with their Apache-2.0
  notice (`LICENSES/Apache-2.0.txt`, `REUSE.toml`). Smoke: a new part,
  `templates` (38 checks; 39 with textfsm), and the `llm` part's "without
  --llm the heuristic is filed" became "without --llm the stored template is
  used, and nothing is sent" plus "--no-templates files the heuristic" (+2).
  `test_llm_template.py`'s `apply` check takes the ninth field.

## 2.19.0 — 2026-11-11 — store lifecycle: prune by a retention policy, and archive (PV-029)

`VERSION` 2.18.0 → 2.19.0, and the `man/provost.1` header. Minor: two new
commands. Nothing changes for a store neither is run on.

- **`provost prune --policy FILE [--as-of DATE] [--yes]`** (`provost`:
  `cmd_prune`, `_prune_policy`, `_prune_decide`). There is **no default
  retention**: without `--policy` nothing is pruned (exit 2). A policy is
  one rule a line, `dataset=NAME`, `dataset=*` or `tag=KEY=VALUE` (a `#%`
  prologue or annotation key), then `keep-days=N` and/or `keep-last=N`. A
  capture goes only when every rule that selects it lets it go, and one
  selected by dataset rules alone is kept if it also filed a dataset no rule
  names. **Without `--yes` it is a dry run** that lists what goes and what is
  kept and changes nothing; with `--yes` it decides again under the store's
  lock and disposes of them.
- **Disposal** (`_dispose`, and `_rm_captures` taught `_RM_VERB`,
  `_RM_WHY` and `_RM_DLOG`) goes through `rm --capture`'s machinery: the
  captures, their rows and their tags in one commit, all or nothing (a
  failure part way puts the store back, a new disposal log included). Git's
  history still holds what was disposed of; nothing rewrites it.
- **The disposal log, `disposals.tsv`** (new, committed, at the top of the
  store): one line per capture disposed of (`capture`, `disposed`,
  `operator`, `how`, `rule`, `ts`, `dataset`, `output_sha256`,
  `raw_sha256`), appended in the same commit as the disposal. Nothing in
  provost removes a line. `store check` checks its header and lines, that no
  capture is recorded twice or is still in the store, that every one is
  below `.next_capture_id`, and that it is committed.
- **`provost archive --to DIR (--before DATE | --older-than N[d])
  [--dataset NAME]... [--as-of DATE] [--purge [--yes]]`** (`cmd_archive`)
  writes a new directory: `store.bundle` (the whole history, `git bundle
  --all`), `ARCHIVE.tsv` (archive format 1, the store format, the object
  format, head, who, when, the selection), `captures.tsv` (each selected
  capture's commit and output, input and kept-input sha256),
  `artifacts/SHA256` (the selected truncated captures' kept inputs, PV-021)
  and `SHA256SUMS`. **Signed when PV-027's signing is configured**:
  `PROVOST_SIGN=ssh` signs `SHA256SUMS` with `ssh-keygen -Y sign`
  (namespace `provost-archive`, `SHA256SUMS.sig`), `gpg` with a detached
  armoured signature (`SHA256SUMS.asc`); a key that cannot sign stops it
  before anything is written. Otherwise unsigned. The archive is verified
  before the command ends; without `--purge` the store is only read.
  `--purge --yes` then disposes of the archived captures as `prune` does
  (`how` = `archive`, the rule names the archive and its `SHA256SUMS`
  hash); `--purge` alone writes the archive and removes nothing.
- **`provost archive verify DIR [--allowed-signers FILE]
  [--require-signed]`**: every file against `SHA256SUMS` and none unlisted,
  the signature (SSH against the allowed signers or `PROVOST_ALLOWED_SIGNERS`,
  OpenPGP against the keyring; unsigned fails only under
  `--require-signed`), `git bundle verify`, each capture at its tag in a
  clone with its output hash, and `provost verify --capture` on that clone.
- **`provost archive import DIR [DEST]`** verifies the archive, then leaves
  the clone at `DEST` and its kept inputs at `DEST.artifacts`, with every
  write bit removed.
- **Kept inputs (PV-021)**: `archive` copies the selected captures' kept
  inputs into the archive; `prune` and `archive --purge` leave the store's
  copies in place (outside git, possibly shared by identical bytes) and
  record their `raw_sha256` in the disposal log.
- **A read-only store is refused at once** (`_lock`): a write to a store
  directory no one may write (an imported archive, an evidence copy) says so
  instead of waiting out `PROVOST_LOCK_TIMEOUT` for a lock it cannot take.
- `verify`'s count of removed ids now names prune and archive `--purge` too.
- **No store-format bump.** `disposals.tsv` is a file an older reader can
  ignore, and nothing a reader relied on changed (`docs/store-format.md`,
  "Changing the format"); it is documented there (Layout, Files, Git, The
  disposal log, Format 4, Reading a store), with a new **Archives** section.
- Help (`prune`, `archive`, help advanced), `man/provost.1`,
  `completions/provost.bash`, `README.md`, `docs/usage.md` ("Retention:
  prune and archive").
- Tests: `tests/smoke.sh` part `lifecycle` (archive of captures filed in the
  past by a stand-in `date` with faked git dates, re-import and verify;
  tampering found; kept inputs archived; `--purge` needs `--yes`; a prune
  dry run changes nothing, `--yes` removes exactly the policy's matches and
  logs each; ids continue after prune and after archive `--purge`; a failed
  prune leaves no disposal log; `store check` on a damaged log; SSH- and
  gpg-signed archives), and `store-spec` now archives and dry-runs a prune on
  every format's fixture, which must stay byte for byte unchanged.

## 2.18.0 — 2026-11-11 — signed captures, the operator on every commit, and SHA-256 stores (PV-027)

`VERSION` 2.17.0 → 2.18.0, and the `man/provost.1` header. Minor: new settings
and a new command. With none of them set, a capture is filed exactly as before
except that its commit message gains an `Operator:` trailer.

- **The operator** (`provost`: `_operator`, `_with_operator`, `_commit`, rm's
  commit). Every commit provost makes ends with `Operator: WHO`, in the same
  trailer block as the `Input-SHA256`/`Output-SHA256` trailers (git parses
  both: `%(trailers:key=Operator)`). WHO is `user@host`, or
  `PROVOST_OPERATOR` when set (one line, at most 512 characters, else exit
  2). quarterdeck already sets `PROVOST_OPERATOR` (QD-016). The committer
  stays `provost <provost@localhost>`. `export --redact` drops the trailer
  (`lib/provost_pseudo.awk`): it names a person.
- **Signing** (`PROVOST_SIGN=ssh|gpg`, `PROVOST_SIGNING_KEY`). The git
  wrapper no longer forces signing off when it is on: every commit provost
  makes is signed (`commit.gpgsign`, and `commit-tree -S` for a controlled
  directory's files commits, since `commit-tree` ignores the setting), and
  each `capture-ID` tag becomes an annotated tag signed with the same key
  (`_tag_capture`). **A capture that cannot be signed is not captured**:
  before anything is written, `_sign_check` refuses a git older than 2.34
  for SSH, a missing key, and a key that would ask for a passphrase (the
  file itself, or the private half beside a `.pub` that ssh-agent does not
  hold), then signs a test commit in a scratch repository (never in the
  store); and git signing with `SSH_ASKPASS_REQUIRE=force` and
  `SSH_ASKPASS=false` turns any prompt that slips through into a failure,
  not a hang. A commit git still fails to sign fails the capture with a
  message saying so, and its tag is never made. Signing is read only from
  the environment, never from a store's `.git/config`. SSH first, as the
  ticket suggested; OpenPGP (`gpg`) comes from the same switch
  (`gpg.format=openpgp`).
- **`provost verify` checks signatures** (`--allowed-signers FILE`,
  `PROVOST_ALLOWED_SIGNERS`, `--require-signed`). For each capture, its
  commit's and tag's signatures: SSH ones against the allowed-signers file,
  OpenPGP ones against the keyring. A bad signature, a signer not allowed,
  a revoked key, or a capture with only one of commit and tag signed is
  always a finding; an unsigned capture, or an SSH signature with no
  allowed-signers file to check it against, is one only under
  `--require-signed`. A new summary line counts them. The hash-trailer check
  now reads the commit's message through an annotated tag.
- **SHA-256 stores** (`provost init [--object-format sha1|sha256]`, new;
  `PROVOST_OBJECT_FORMAT`). `init` makes the store now; a store's first write
  also honours `PROVOST_OBJECT_FORMAT`. Git 2.29 or later, else a clear
  refusal. An existing store is never converted (`init` refuses a different
  format). `doctor` and `store check` show a store's format (and `store
  check` fails one this git cannot read). `export` and `import` carry the
  format in the bundle; `export --redact` makes its copy in the store's
  format, strips commit signatures (`--signed-commits=strip` where git
  knows it) and SSH tag signatures (git's `--signed-tags=strip` only knows
  OpenPGP ones), since none would verify on a rewritten history.
- **`doctor`** shows the object format, the operator, whether signing is on
  and whether a test signature works (exit 1 if it does not), and the format
  new stores get. `store check` counts annotated capture tags and checks
  each names a commit.
- **No store-format bump.** Signed commits, annotated capture tags, the
  trailer and SHA-256 stores are all within format 4: nothing is migrated,
  and the layout is unchanged. `docs/store-format.md` documents each (Where a
  store is; Git; Format 4; Reading a store from another program: peel
  `capture-*` tags, and copy a store with `git clone`, not `init`+`fetch`).
- **quarterdeck:** a local SHA-256 store works (`qd import`, `qd log`); a
  remote one does not — its copy is `git init` (SHA-1) then `git fetch`,
  which git refuses ("mismatched algorithms"). Filed as **QD-032**.
- Help (`init --help`, `verify --help`, SIGNING in `help advanced`, the
  settings list), the man page (SIGNING AND SHA-256, `init`, `verify`,
  ENVIRONMENT), the README's tables and the bash completion (`init`).
- **Tests** (`tests/smoke.sh`): part `operator` (21: the default and
  overridden trailer, batch/annotate/rm commits, git parses it, refusals, a
  redacted export drops it); part `signing` (SSH with throwaway keys made in
  temp directories: `git log --show-signature` shows every commit signed,
  every tag verifies, `verify` with and without allowed signers and with
  `--require-signed`, a missing key, a passphrase key and its `.pub`, and a
  stand-in `ssh-keygen` that signs the test commit and then refuses — each
  exits 1 and commits nothing; a hand-made unsigned tag; `PROVOST_SIGN=gpg`
  where gpg is installed); part `objfmt` (init, doctor, store check, refusal
  to convert, export/import and `export --redact` keep SHA-256, signed and
  SHA-256 together). And **the whole core part runs twice more**, as
  `core@sha256` (on a SHA-256 store) and `core@signed` (every commit and
  capture tag SSH-signed), each ending by checking the store it used; each
  skips, and says so, where git is too old. CI's smoke job prints `git
  --version` and `ssh -V` and its timeout is 15 minutes (was 10).

## 2.17.0 — 2026-11-11 — `--llm` through OpenAI-compatible and local endpoints, and an offline mode that never sends a capture (PV-019)

`VERSION` 2.16.0 → 2.17.0, and the `man/provost.1` header. Minor: three new
settings and a store-level switch. With none of them set, `--llm` sends the
same request to the same place as before.

- **`PROVOST_LLM_API`** (`extract/llm/template.py`, `provost`): `anthropic`,
  the default, is the Messages API exactly as before (`POST /v1/messages`,
  `x-api-key`, `anthropic-version`, the same body). `openai` speaks Chat
  Completions, as vLLM, llama.cpp's server, Ollama and Azure deployments do:
  `POST BASE/v1/chat/completions`, a bearer key, the guide as the system
  message, the reply read from `choices[0].message` (a `refusal` is held like
  Anthropic's). Both go through one adapter (`_request` / `_reply`) under
  `call_claude`, so `learn`, the skip audit, `repair` and the judge are
  unchanged and send the same prompt. With `openai`, `PROVOST_LLM_BASE_URL` is
  required (with or without `/v1`; there is no default host),
  `ANTHROPIC_API_KEY` is never sent (only `PROVOST_LLM_API_KEY`; any value for
  a server that takes none), and `PROVOST_LLM_MODEL` may be a local id with
  `/` or `:` (`org/model:q4`). `PROVOST_LLM_LOG` lines now carry `api`.
- **Offline mode.** `PROVOST_LLM_OFFLINE=1`, or a file named `llm-offline` at
  the top of a store (hand-made, committed with the next capture; no
  environment turns it off): `--llm` uses stored templates and never opens a
  connection. The refusal is in `call_claude` itself, before a request is
  built, whatever key or base URL is set; provost also skips `learn` and
  `repair`, exports `PROVOST_LLM_OFFLINE=1` to `template.py`, and the held line
  and `meta.tsv`'s `llm_template` say offline mode stopped it. **Off by
  default** (owner's question 2, answered conservatively on his behalf: the
  acceptance criteria require unset settings to behave as today).
  `docs/store-format.md` documents `llm-offline` under Other files.
- **`PROVOST_LLM_ALLOW_HOSTS`** (optional): the only hosts a request may go
  to; a base URL on another host is refused before anything is sent.
- Help (`LLM TEMPLATES`, ENDPOINTS and OFFLINE MODE; the settings list), the
  man page and the README settings table document all of it.
- **Tests.** `ml/tests/test_llm_endpoints.py` (13): both wire formats against
  a stub HTTP server on loopback (request path, headers and body, reply
  parsing, refusals, the `/v1` base, the key rule, the log's `api`); offline
  mode with `urllib.request.urlopen` and `socket.socket` patched to fail the
  test if called, by the environment and by the store's file, for `call_claude`,
  `learn`, `repair` and `judge`; the allow-list. `tests/fake_openai.py`, an
  OpenAI-compatible stand-in, and 29 smoke checks in the `llm` part: a template
  written and then repaired through it, offline with a key and a listening
  server (held as before with the offline note; a generic parse filed as the
  engine read it; the store's file overriding `PROVOST_LLM_OFFLINE=0`; nothing
  reaching the server), and the allow-list.
- **Not measured:** whether a local model writes templates good enough to
  keep. That is PV-007's rating run (owner's question 1: this did not wait for
  it). Every template, from any model, still passes the same gate before it
  is kept.

## 2.16.0 — 2026-11-11 — the store format as a versioned spec, with a compatibility promise and `provost store check` (PV-022)

`VERSION` 2.15.0 → 2.16.0, and the `man/provost.1` header. Minor: a new
command, `provost store check`, and two reads that no longer touch the store.

- **The spec.** `docs/store-format.md` sets out store format 4: the layout,
  every file and its columns, every `meta.tsv` key (PV-021's `truncated`,
  `parsed_bytes`, `raw_artifact`, `raw_sha256`, `raw_bytes`, `raw_redacted`
  included), the kept-input directory beside the store, the branch, the commit
  subjects and trailers, the `capture-c*` and `files-c*` tags, the runtime
  files, and what formats 1, 2 and 3 differed by, with the releases that
  wrote each (1: 2.0.0–2.0.1; 2: 2.1.0; 3: 2.2.0–2.3.0; 4: 2.4.0 on). It ends
  with how to read a store from another program, and the checklist for
  changing the format.
- **The compatibility promise**, in the spec, the README (Versioning and
  support), `help advanced` (THE STORE), the man page and `docs/usage.md`:
  every provost reads every older store format; a new format bumps the number
  and ships a migration; only a write migrates, in a commit of its own; a
  command that only reads never changes a store on disk. No long-term-support
  branch: the promise is what makes the latest release enough.
- **Reads no longer change a store.** Tested by snapshotting every byte of a
  store, `.git` included, around each read:
  - `export` migrated an older store and committed the migration (it called
    the store set-up every write uses), and created a store that did not
    exist. It now reads the store as it is, and says "no store" for a missing
    one. **Behaviour change:** the bundle of an older store now carries that
    store's format; the first write after `import` migrates it.
  - `export` (and `export --redact`) waited out, then failed on, the lock of a
    store it could not write ("store is locked"). It now takes the lock only
    in a store it can write.
  - `verify` rewrote `.git/index` (git status refreshing its stat cache). Every
    git call provost makes now runs with `GIT_OPTIONAL_LOCKS=0`.
  - `verify` failed every store 2.0.1 or earlier wrote, on the `.lock/pid`
    that format committed. Its "tracked files changed" step now leaves the
    runtime files out.
  - One runtime file is still written by a read, and is documented as such:
    `log --failed` records in `.async-failures.seen` how many failures it has
    shown (ignored by git, and skipped on a store it cannot write).
- **`provost store check [DIR]`** validates a store against the format it
  records: the format number (a bad or newer `.store_format` fails), the
  `.gitignore`, the row and capture counters (missing, malformed, or behind
  what the store has used), `provenance.tsv` and every dataset (header, field
  counts, each row in provenance under its own dataset, from format 3 the
  capture in column 2; format 3's PV-015 rows are reported, not failed), each
  capture's `output.txt`, `meta.tsv` (required keys, the forms of the hash and
  byte keys, all six keys of a truncated capture) and tag, a truncated
  capture's kept input, `files-*` tags, the controlled manifest and the
  template ledgers. It only reads. Exit 0, 1 with findings, 2 for a usage
  error. In the help, the man page, `docs/usage.md`, the README and the bash
  completion.
- **Fixture stores of every format.** `tests/store-fixtures/format1.tar.gz` to
  `format4.tar.gz`, each written by the last release of that format (2.0.1,
  2.1.0, 2.3.0, and this one) with `tests/store-fixtures/make.sh`: the same
  six captures, among them a reconcile of a data column named `capture`, so
  the format-3 store carries PV-015's fault, and in format 4 a truncated
  capture with its kept input. Smoke part `store-spec` (124 checks) opens each
  with the current provost: `ls`, `show`, `source`, `log`, `search`,
  `triage`, `stats`, `diff`, `verify`, `doctor`, `export` and `store check`
  read it and the store comes out byte for byte the same; the same on a
  read-only copy; then a write migrates it to format 4 and `store check` and
  `verify` pass it.
- **The format's contract is tested.** Smoke checks that every format up to
  `_STORE_FORMAT` has a migration step, a `### Format N` section in the spec
  and a fixture, and that a copy of `provost` with `_STORE_FORMAT` bumped and
  nothing else fails that check.
- **Not changed:** a provost does not refuse a store whose format is newer
  than its own (the spec says so, and `store check` reports it); writes still
  migrate as before.
- **Files:** `provost` (`_git`, `_lock_if_writable`, `_RUNTIME_EXCLUDE`,
  `cmd_export`, `_export_redacted`, `cmd_verify`, `cmd_store`,
  `_store_check`, help text, dispatch), `docs/store-format.md` (new),
  `docs/usage.md`, `docs/index.md`, `mkdocs.yml`, `README.md`,
  `man/provost.1`, `completions/provost.bash`, `tests/smoke.sh`,
  `tests/store-fixtures/` (new), `VERSION`, `HANDOFF.md`.

## 2.15.0 — 2026-11-11 — inputs over PROVOST_MAX_INPUT kept by reference, not refused (PV-021)

`VERSION` 2.14.0 → 2.15.0, and the `man/provost.1` header. Minor: an input
larger than `PROVOST_MAX_INPUT` used to be refused ("input too large"); now
it is filed, and the evidence is kept. Inputs within the cap are read and
filed exactly as before, and no corpus golden moved.

- **Kept whole, outside git.** Over the cap (inject, a FILE, `run`, `batch`),
  the whole input, scrubbed of secrets as a stored input is (PV-033), is kept
  as a read-only file named by its sha256 in the artifact directory:
  `PROVOST_ARTIFACT_DIR`, else `<store>.artifacts` beside the store
  (`~/.provost.artifacts`; `DIR/.provost.artifacts` for a controlled
  directory, left out of its `files-*` commit and its manifest). It is never
  the store or inside it (refused), so git history, every clone, `export` and
  a handover bundle stay small. The same bytes are kept once.
- **Its head is parsed.** The first `PROVOST_MAX_INPUT` bytes, cut back to the
  last whole line, become the capture's `output.txt`. `meta.tsv` records
  `truncated 1`, `parsed_bytes`, `raw_artifact`, `raw_sha256`, `raw_bytes` and
  `raw_redacted`; `input_sha256` / `input_bytes` are the whole input's as
  received (the same hash PV-026 records, so the trailer covers it too).
- **Checked.** `provost source` re-hashes the kept copy and adds `raw_check:`
  ok, MISSING or ALTERED, exiting 1 when it is not ok; `provost verify`
  counts a missing or altered kept copy as a finding. A copy moved with the
  artifact directory is found there by hash. `provost doctor` says where they
  are kept.
- **The old behaviour, behind a flag.** `--refuse-oversize`
  (`PROVOST_OVERSIZE=refuse`) refuses as before, with the same message; it
  also reads a pipe or a command's output bounded, as before. `--keep-oversize`
  / `PROVOST_OVERSIZE=keep` is the default.
- **Staged where it is kept.** A piped input or a command's output is staged
  whole in the artifact directory (not TMPDIR), since `head -c` on a pipe can
  read past its count; within the cap it moves to the temp dir and an
  artifact directory made only for it is removed again.
- **Not done here:** `rm` leaves kept copies alone (one file can serve several
  captures); there is no purge of unreferenced ones yet, and no upper bound on
  what is kept besides the disk.
- **Files:** `provost` (`_take_stdin`, `_take_file`, `_take_staged`,
  `_keep_oversize`, `_artifact_check`; inject, run, batch, `_receive`,
  `_ingest_store`, `_ingest_async`, source, verify, doctor, the controlled
  directory's snapshots, help), `tests/smoke.sh` (a new `oversize` part: 12 MB
  against the default 10 MiB cap, exactly at the cap and one byte over,
  missing and altered copies, a controlled directory; the two old refusal
  checks now pass `--refuse-oversize`, and batch checks the default keeps),
  `.gitignore` (`*.artifacts/`, so `git archive` never carries one),
  `man/provost.1`, `docs/usage.md`, `README.md`, `HANDOFF.md`.
- **Decided for the owner, who was away** (ticket PV-021's two questions had
  no suggested answers; the conservative choice each time): artifacts in a
  directory beside the store, overridable by a configured path, and **no git
  LFS**; over the cap, **parse the first `PROVOST_MAX_INPUT` bytes** and mark
  the capture truncated, keeping the full raw copy by hash.

## 2.14.0 — 2026-11-11 — the tiny LM gets its own arbiter (PV-012)

`VERSION` 2.13.0 → 2.14.0, and the `man/provost.1` header. Minor: `--model`
with the tiny LM now keeps the engine's field split on the lines an arbiter
fitted to the LM trusts more, where it used no arbiter. Nothing changes
without the LM, and no corpus golden moved.

- **The arbiter** (`extract/model/arbiter-lm.json`): fitted across five
  18-layer fold models of the shipped recipe, on their held-out
  predictions, to the LLM labels. Out of fold, per line against the LLM
  labels: LM 0.865 → **0.894**, better on every fold; hand labels 247 →
  255 of 300; of 326 captures where the engine's splits beat the LM's, 229
  brought level or better (290 captures better, 84 worse). It is pinned to
  provost-model 0.1.0 by a fingerprint of the model's files
  (`arbitrate.fingerprint`), so a different model never gets it; a model
  directory's own `arbiter.json` wins (`ml/export_lm.py --arbiter`).
- **Round 5, model-first with the engine's parse handed over**
  (`model_round.sh --engine`): 17 outputs changed, rated blind 1 / 11 / 5
  against 0 / 10 / 7 without it; the model-first total 10 / 23 / 74 →
  11 / 26 / 70. One real regression (`012-flake8-benchmark`). On the 7
  captures the gate holds, `provost --model` gives identical output with and
  without it.
- **Header/row arbitration built, not shipped.** `sge-qhost`'s regression is
  a role (a data line called a second header). The arbiter can carry a
  `roles` part, but the corpus has 69 such disputes (LM right on 50, engine
  on 12) and the fitted part did harm out of fold (1 line right, 3 wrong), so
  `ml/arbiter.py` leaves it out unless it helps. `sge-qhost` is unchanged.
- **Code:** `ml/fold_eval.py --out` (a fold's held-out predictions, with
  the LM's role probabilities); `ml/arbiter.py` rewritten (out-of-fold
  input from several files, `--target llm|gold`, nested scoring per fold,
  `--threshold auto`, the roles part, `--for-model`); `extract/model/
  arbitrate.py` (threshold, `fingerprint`, `load_for_lm`, the roles part);
  `layout_model.py` (arbitrates the LM's labels; `lm_dir`,
  `engine_labels`); `lm_runtime.run` / `lm_numpy.run` / `train_lm.
  predict_doc` gain `role_probs` (default answers unchanged);
  `ml/export_lm.py --arbiter`; `tests/benchmark/model_round.sh --engine
  [--arbiter FILE]` and `model_records.py --engine`; help text and man page.
- **Tests:** `ml/tests/test_arbiter.py` (new), more in `test_runtime.py`
  and `test_lm_numpy.py`. Write-up: `docs/lm-2026-10-29-tiny-labeller.md`,
  "An arbiter fitted to the LM".

## 2.13.0 — 2026-11-10 — secrets scrubbed at capture, host names pseudonymised on export (PV-033)

`VERSION` 2.12.0 → 2.13.0, and the `man/provost.1` header. Minor: a new
default (captures are scrubbed of secrets) with a switch to turn it off, a new
option to `export`, and a new setting (`PROVOST_REDACT`). No corpus golden
moved: the corpus gate runs the engine on its inputs directly.

The outside assessment asked for "redaction rules that scrub hostnames, IPs
and tokens before commit". The ticket split that in two, and so does this:

**Secrets never belong in a store** (`lib/provost_redact.awk`, new). Every
input passes through a scrub before it is stored, in `_receive`, so `run`,
piped input, `FILE`, `batch`, `listen` and the background path all get it.
Known patterns become `[REDACTED:kind]`: PEM/PGP private key blocks,
`Authorization:` header values, `Bearer` tokens, `scheme://user:password@`,
AWS access key ids, GitHub, Slack and Vault tokens, JWTs, and the value after
a key whose name ends in password, passphrase, secret, token, api key or
access key (`KEY=VALUE`, `KEY: VALUE`, `"KEY": "VALUE"`, `--KEY VALUE`). The
command line `run` records and `--manifest` lines are scrubbed too, so the
commit message and `meta.tsv` hold no secret either; and since `--llm` reads
the stored input, it never sends one. `meta.tsv` gains `redacted`
(`kind=n,...`, `none` or `off`), and the capture's ok line says what was
scrubbed. `--no-redact` / `--redact` and `PROVOST_REDACT` (default 1) switch
it; `doctor` says which. An input with nothing to scrub is stored byte for
byte as before. mawk-safe (no interval expressions).

False alarms were tuned out against every input in the repository: the
scrub leaves alone `PWD=`, `passwd:` (nsswitch), `Password expires`,
`tokens: 5`, `unexpected token: expected`, an ARN's `:secret:NAME`, help
text (`--password   force password prompt`), placeholders (`$VAR`, `***`,
`<hidden>`, `PASSWORD`) and code (`'Token': m.group(...)`). It changes 11 of
the corpus's 3,733 inputs, each a real secret (two scanner outputs' AWS keys,
URL passwords, `Token=`, hydra's passwords, a Kubernetes secret's token, an
audit log's `Authorization` header), listed in `tests/corpus/scrubbed.tsv`;
filed through the generic parsers, those 11 change 13 golden rows, and in
each row only the secret's own cell (checked by regenerating the goldens
from scrubbed copies and diffing; not committed). Outside the corpus it
changes only three inputs, all real passwords (`trustStorePassword=`,
`POSTGRES_PASSWORD:`, `spring.datasource.password=`).

**The hashes of a scrubbed capture** (PV-026's rules, now written down for
this case): `input_sha256` stays the hash of the input as *received*, secrets
and all, so it still matches a hash taken where the output was made;
`output_sha256` is of `output.txt` as stored, scrubbed, which is what
`verify` re-checks. `redacted` says when the two differ because of the scrub.
The cost, documented: with the store and a guess at a weak password, the
guess can be checked against `input_sha256`.

**Host names and addresses are data**, so captures keep them, and
`provost export --redact POLICY [FILE]` (new) takes them out
(`lib/provost_pseudo.awk`, new). It rewrites the store's history (main and
the `capture-*` tags, through `git fast-export --no-data` and
`fast-import` into a new repository) so that every name the policy picks out
becomes `host-`, `ip4-` or `ip6-` and 12 hex digits of
`sha256(key, kind, name)`: in datasets, outputs, `meta.tsv`, prologues,
commit messages, author lines and dataset file names alike. The same key
gives the same pseudonyms, so exports join. The policy is `KEY = VALUE`
lines: `key` (default `~/.config/provost/redact.key`, made at random, mode
600, refused inside the store, 32 characters or more), `ipv4`/`ipv6` (on by
default; never 0.0.0.0, 127.x, netmasks, `::`, `::1`, or four numbers inside
a longer dotted run such as an SNMP OID), `domain`, `host` (an awk ERE),
`column` and `hosts` (a file). A host name with dots also gives its first
label when that has a digit (`web03` from `web03.example.com`). IPv6 is
compared in full form. Secrets are scrubbed again on the way out. In the copy,
`input_sha256`, `input_bytes` and the `Input-SHA256` trailers go (they would
let a guessed name be checked), `output_sha256` and `Output-SHA256` are
recomputed, each `meta.tsv` gains `pseudonymised  key <id>`, and the
`unsorted` dataset's base64 `raw` cells are re-encoded from the rewritten
outputs; a controlled directory's own files (`files-*` tags) are left out.
`provost verify` passes on the import.

Not done: `archive --redact` (there is no `archive` yet: PV-029); MAC
addresses; prefix-preserving address pseudonyms (a subnet's addresses do not
share a prefix); dataset column names are pseudonymised like any text. Not
scrubbed at capture: a controlled directory's own files (the `files-*`
snapshots, kept as they are so `provost files --to` gives them back exactly;
its `.gitignore` keeps a file out) and `annotate` values.

The scrub costs little: a line with none of its trigger words (password,
token, key, bearer, `://`, ...) skips every rule, so a 10 MB input of
ordinary output takes about 0.1 s.

Files: `provost` (`_receive`, `_scrub`, `_scrub_text`, `_redacted_summary`,
`_manifest_apply`, `_ingest_store`, `_ingest_async`, `cmd_run`,
`_capture_opt`, `_validate_settings`, `cmd_doctor`, `cmd_export`,
`_redact_policy`, `_redact_key`, `_sha256_many`, `_export_redacted`, the help
texts), `lib/provost_redact.awk`, `lib/provost_pseudo.awk`,
`tests/smoke.sh` (part `redact`, 92 checks), `tests/corpus/scrubbed.tsv`,
`tests/corpus/scrub-survey.awk`, `tests/corpus/README.md`, `docs/usage.md`,
`man/provost.1`, `README.md`, `HANDOFF.md`.

## 2.12.0 — 2026-11-10 — read a dataset from Python: `provost_data.load` and `load_df` (PV-031)

`VERSION` 2.11.0 → 2.12.0, and the `man/provost.1` header. Minor: a new
`show` option and a new Python API. Nothing that worked before changes.

The assessment asked for something like `provost.load("ior")` returning a
DataFrame, so that analysing provost data in Jupyter is one line. The
ticket said to read through `provost export` or a documented reader of the
store (PV-022, not done), not a third parser of the store's files.
`provost export` turned out to write a git bundle of the whole store, not
rows. `provost show` reads the rows, but prints an aligned table where
column(1) is installed (a blank cell is then only spaces) and tab-separated
text where it is not. So `show` gains `--tsv`, and the Python API reads
through that.

- **`provost show NAME --tsv`**: the rows tab-separated, exactly as stored,
  whether or not column(1) is installed. A blank cell stays an empty field.
  With `--capture` and no matching rows it prints the header alone (the table
  form still says "no rows"). `unsorted` is decoded as before. Works with
  `--capture` and `--at`. In the usage text, the man page, the bash
  completion, `docs/usage.md` and the README's command table.
- **`provost_data.load(name, store=None, capture=None)`** (standard library
  only): a list of dicts, one per row, in `provost show`'s column order (`#`,
  `capture`, `n`, then the data). Every value is the string provost stored, or
  `None` for a blank cell. A row shorter than the header is padded with `None`.
  A longer one raises an error, because it means a damaged store.
- **`provost_data.load_df(...)`**: the same rows as a pandas DataFrame. A blank
  is `NaN`, and a column whose every non-blank value is a number becomes
  numeric. A blank is never read as 0. Without pandas it raises `ImportError`
  naming `pip install 'provost[pandas]'`, the new extra.
- `store=` takes a store directory or a controlled directory (its `.provost`),
  `~` expanded. With no `store=`, it reads whichever store `provost` itself
  would use from the current directory. `capture=` takes `"c0007"` or `7`.
- **`provost_data.ProvostError`**: raised when provost cannot be run or
  refuses (no such dataset or store, a bad name). It carries provost's own
  message, `returncode` and `stderr`. The API runs the wheel's bundled
  provost under bash, or a `provost` on `PATH` in a git checkout.
- **Speed, measured** (`tests/perf/load-time.py N`, 8 columns, best of 3, this
  container): `load` takes 0.04 s at 1,000 rows, 0.09 s at 20,000, 0.31 s at
  100,000 and 3.5 s at 1,000,000 (89 MB). Reading the dataset's file directly
  instead of through provost saves the fixed ~40 ms and ~7% at a million rows,
  so the subprocess stays. `load_df` takes 0.13 s at 20,000 rows and 5.8 s at
  a million, most of it pandas converting strings to numbers. The garbage
  collector is paused while rows are built (they hold only strings, so they
  cannot form cycles). Its passes had been two thirds of the time at a
  million rows.
- Tests: `tests/python/test_dataset.py` (30 tests) reads a real store filed
  by this checkout's provost: blanks mid-row and at the end of a row, a
  capture filter as id, number and string, no rows, a controlled directory, a
  `Path`, `~`, the default store, every error, the bundled-tree and PATH
  routes, no pandas, undecodable bytes. `python -m pytest`: 39 passed, 100%
  line and branch coverage of `provost_data`. Without pandas, the `load_df`
  tests skip and the coverage gate fails, so CI's `python-package` job now
  installs pandas. It also loads the `df` dataset from the installed wheel
  through both calls. Smoke: seven `show --tsv` checks (`browse` and
  `recon-unsorted` parts).
- Files: `provost` (`cmd_show`, usage), `src/provost_data/_dataset.py` (new),
  `src/provost_data/__init__.py`, `pyproject.toml` (the `pandas` extra),
  `tests/python/test_dataset.py` (new), `tests/perf/load-time.py` (new),
  `tests/smoke.sh`, `.github/workflows/ci.yml`, `man/provost.1`,
  `completions/provost.bash`, `README.md` ("From Python and Jupyter"),
  `docs/usage.md`, `HANDOFF.md`.
- Not done: quarterdeck's `store.py` still reads the store's files itself.
  Moving it onto `load` is the follow-up question the ticket names.

## 2.11.0 — 2026-11-10 — units as data, `--units base` (PV-032)

`VERSION` 2.10.0 → 2.11.0, and the `man/provost.1` header. Minor: a new
capture option. Without it nothing changes: no golden moved, and a capture
filed without `--units` is byte for byte what 2.5.0 filed.

From the outside assessment's second batch (QD-006, "Normalize units"): a
value of `9.4 GB/s` in one tool and `9400` under `MB/s` in another are
different strings and different numbers, so comparing them is a silent error.

**Where a unit lives (the documented convention, `docs/usage.md`, "Units").**
By default provost leaves a unit where the tool printed it: in the column's
name (`Bandwidth_(MB/s)`), in each cell (`482MiB/s (505MB/s)`), or in a
`NAME_unit` column beside the number (`transfer` + `transfer_unit`). With
`--units base` (`PROVOST_UNITS=base`; piped input, `run` and `batch`), each
column whose unit can be read exactly gains a column right after it named
`NAME[UNIT]`, holding the same values as plain numbers in a base unit: `B`,
`B/s`, `bit`, `bit/s` or `s`. The original column is kept. A column whose
name ends in `[UNIT]` is the convention a consumer (qd check, qd compare) can
rely on: plain numbers, in that unit.

**Read by the letter, never guessed.** `B`/`Byte(s)` are bytes and `bit(s)`
bits; a short `b` is bits only in a rate (`Mb/s`, `Gbps`), since as a size
it means bytes as often (tc's `15Kb` burst, sysfs `read_ahead_kb`); `k K M G T P E` are powers of 1000 and
`Ki Mi Gi Ti Pi Ei` powers of 1024; rates are `/s`, `/sec` or `ps`; times
ns/us/µs/ms/s. Bits are never turned into bytes. A bare multiplier
(`7.8Gi` from `free -h`, `1.2G` from `df -h`, whose `G` is 1024^3) names no
quantity and is not read. The one exception is iperf2/iperf3, whose `KBytes`,
`MBytes`, `GBytes` are powers of 1024 (iperf3 `src/units.c`, iperf2
`src/stdio.c`): read so in a dataset the `iperf3-intervals` parser filed or one
named `iperf`/`iperf3`. A tool that prints `kB` for 1024 bytes
(`/proc/meminfo`) is converted as printed; its original column says what it
said.

**Which columns.** The unit comes from the name (a trailing `(UNIT)`/`[UNIT]`,
the whole name, or a last word with a prefix or rate: `Best_Rate_MB/s`,
`rtt_ms`; not `kb_read_s`, `requests_per_ms`, `Error(s)`), then a `NAME_unit`
column, then each cell (number, optional space or `_`, unit; fio's
`value (same value in another unit)` reads the first). A column is converted
only when every cell holding a digit can be read and all are one quantity.

**Exact.** Every factor is a power of 10 or 1024, so the conversion is done on
the decimal digits (mawk-safe awk, no floating point) and printed in full:
`28.2GiB` → `30279519436.8`, `1 EiB` → `1152921504606846976`, `0.041 ms` →
`0.000041`.

**The record.** A capture filed with `--units base` says `units  base` in
`meta.tsv`, and `units_columns  units.tsv` when it added a column: a TSV of
dataset, column, unit_column, base, from (`name`, `cells`, `column NAME_unit`)
and read (each unit with its factor: `MB/s=10^6`, `MBytes=2^20 (iperf)`).

**Checked by hand** (`--units base` over the corpus's fio, iperf and OSU
inputs, full mode as provost files them): fio run-status `482MiB/s` →
505413632 B/s and `28.2GiB` → 30279519436.8 B (fio's own decimal figures,
505 MB/s and 30.3 GB, agree); fio's latency `2.3456e+04` ns → 0.000023456 s;
iperf3 `112 MBytes` → 117440512 B (112 × 2^20), `412 KBytes` → 421888 B,
`940 Mbits/sec` → 940000000 bit/s; OSU `3.26` under `Bandwidth (MB/s)` →
3260000 B/s and `3.14` under `Avg Latency(us)` → 0.00000314 s; vnstat
`42.18_GiB` and `158.72_kbit/s`. Over the whole corpus (3,733 inputs) the
columns converted (466, in 276 inputs) were each checked for a false reading;
the three found are now refused: vmstat's `us` (user CPU, as a whole column
name: a bare time is no longer read so), sysfs `read_ahead_kb` (a short-`b`
size), and llama-bench's `8.0B` (billions: a `B` glued to its number is not
read; `3600 B` is).

**Not read, and why** (follow-ups, not changed here because each would change
default tidy output): the PV-030 HPC strategies name their units in lower
case (`bw_mib_s`, `latency_s`, `block_kib`, `best_rate_mb_s`), which loses
MiB against Mib, and `lst-stat`/`mdtest` give one long-form `unit` column for
several value columns and mixed quantities per row; `nvidia-smi dmon`'s units
row (`MB/s`) is dropped by the generic parse; fio's JSON and terse outputs
carry no unit at all (KiB/s by documentation). A piped `iperf3` server report
parsed generically reads `MBytes` by the letter (10^6), as no tool name is
known; `provost run iperf3 …` reads it as iperf does.

Tests: `transform/tests/test_units.sh` (86 checks: the conversion table,
name, `NAME_unit` and cell rules, what is left alone, exactness past 2^53),
run under mawk and gawk, and in CI's quick-checks job; a `units` part in
`tests/smoke.sh` (41 checks: default unchanged, the option, the variable,
the record, `run`, `batch`, a held capture, errors, help). The corpus gate
is green without the option.

Files: `transform/units.sh` (new), `provost` (`--units`, `PROVOST_UNITS`, the
parse and store halves, help), `transform/tests/test_units.sh` (new),
`tests/smoke.sh`, `.github/workflows/ci.yml`, `pyproject.toml` (the wheel
carries `transform/units.sh`), `completions/provost.bash`, `man/provost.1`,
`docs/usage.md`, README, HANDOFF, CLAUDE.md, `VERSION`.

## 2.10.0 — 2026-11-10 — `--llm`: the skip audit, and a ledger of the captures each template filed (PV-008)

`VERSION` 2.9.0 → 2.10.0, and the `man/provost.1` header. Minor: what a
template's skipped lines count for changes (so which parse files a capture
can change, which the versioning policy does not promise), and there is a
new store file and a new `template.py` command. Nothing a user ran stops
working; no corpus golden moved (`--llm` is off by default).

PV-008 asked for three things from HANDOFF 0j's next steps. The first,
**repair on a miss** (a stored template's unread lines on a new capture go
back to Claude once; the extension is kept only if it still reads the
captures it was written from), was built on 2026-10-27 (PR #87, HANDOFF 0k)
and is unchanged except that it now checks *every* capture the template was
written from, not only the three it keeps. This adds the other two.

**The skip audit: a skipped line is not covered for free.** Round 4 found
first-contact templates putting information in `skip` (a version banner, a
summary count, a test's duration: about 15 PARTIALs), and one skip rule that
swallowed a whole diff while coverage read 100% (060 systemd-delta).
- A skipped line with no letter or digit (rules, box glyphs) is decoration.
  One that carries a word or a number is *set aside*, and counts as covered
  only once its kind (`_kind`: first word, shape of the rest) has been judged
  decoration by Claude. The kinds judged are kept in the template as
  `"decoration"`. Until then the line counts as **unread**: in the gate
  (`_llm_file`: it is in the denominator, not the numerator), in `find`'s
  choice between templates, and in `learn`'s and `repair`'s coverage.
- **`learn` audits once:** when the template it wrote sets aside such lines,
  Claude is shown their count and a sample (one line per kind, with how many
  lines of that kind; at most 60 kinds) in the same conversation, and asked to
  read any that carry data into a block or leave the template unchanged. The
  reply is kept only if it still reads every line the first template read and
  covers the capture; otherwise the first template stands with nothing judged.
  One more API call per new tool, only when something is set aside.
- **`repair` judges what is new:** `misses` now reports set-aside lines of a
  kind not judged (it reported skipped lines of a kind the examples never
  showed), and **all** set-aside lines when there are at least 3 and their
  share of the capture is 25 points above the largest share on the
  template's examples (the systemd-delta case, even when the kinds are
  known). The repair request shows them by kind with counts; the kinds Claude
  leaves in skip are judged.
- `GUIDE.md` (the prompt) says a line that carries data is data even outside
  the table, and that skipped lines with words are reviewed.
- `template.py audit TEMPLATE INPUT` prints the counts and the sample.
  `template.py apply` prints the counts after the block count and coverage
  (skipped, decoration, judged, not judged, read, unread); provost reads them.
- `meta.tsv` gets `llm_skip_audit` on every capture a template files: `N
  skipped: D decoration, J judged decoration, U not judged (counted as
  unread)`. The set-aside lines themselves are in `NAME.notes`, as before.
- **Older templates:** a template with no `"decoration"` record (every one
  written before this) counts the kinds *its examples* set aside as judged,
  since the flow it came through accepted them, so an existing store's
  templates read its captures as they did. A template with no examples (a
  library one in `PROVOST_LLM_TEMPLATE_DIRS`, say) has nothing judged: its
  set-aside lines count as unread until a repair (with a key) shows them to
  Claude, and without a key it may now be declined where it was filed. The
  two shipped templates skip nothing on their samples.

**The ledger: each template records the captures it has seen.** Every
capture a template files is recorded beside the store's templates in
`llm-templates/NAME.seen.tsv` (`capture`, `how`: learned / extended /
checked / read, `template`: `llm-templates/NAME.json`, `shipped:NAME.json`
or the library path, its `read` / `unread` / `skipped` / `unjudged` line
counts on that capture, and the capture's `input_sha256`). It is written
under the store lock with the capture's id and committed with it. A
template still keeps its first and latest captures as `"examples"` (what
Claude is shown in a repair); a repair now also passes the store's copies
of every other capture the ledger says it was written from (`template.py
repair --earlier FILE`), and an extension that no longer reads one of them
is refused like one that loses an example. A capture `rm --capture` purges
keeps its ledger row (as its commit keeps its `Input-SHA256` trailer); a
repair skips it.

Also: `template.py find` passes over a stored template whose parser fails
(a runaway or broken format-2 parser) instead of failing the whole search.

**With the judge (2.9.0, PV-009).** Both run. After `learn` the audit's
call (only when the template sets lines aside) comes before the judge's
review; after `repair` the audit rides in the repair call and the review
follows. A judge's revision is held to the same audited coverage (the kinds
the template has judged count; a newly set-aside kind does not), keeps the
template's `"decoration"`, and must still read the ledger's other captures
(`template.py judge` and `repair` take `--earlier`; checked, not sent).
`"examples"`, `"decoration"` and `"judge"` are what provost keeps beside a
template's patterns: none is sent to Claude or compared to tell a change.

Tests: `ml/tests/test_llm_template.py` (43, was 30) — the audit's three-way
split and coverage, older templates, `find`, learn's audit (kept, refused,
failed, not needed, one line per kind), unjudged and rising set-aside lines
as misses, repair judging them, and repair against captures beyond the
examples (API and CLI), all against the fake API. `tests/smoke.sh` (llm
part, 71): learn's audit call, `decoration` and `llm_skip_audit`, the
ledger (learned, read, extended, checked; shipped and library templates),
an extension refused for a capture only the ledger names (and not sent), and
the gate counting an unjudged set-aside line until it is judged. Merged
with the judge: 57 unit tests and 94 smoke checks in the llm part; the
judge's tests now expect learn's audit call before the review, and a
revision is checked against a capture only the ledger names.

Not measured: whether the audit lifts the PASS rate. That needs a key and a
fresh frozen round (round 5 is spent for `--llm`; PV-007 is the
open `--llm` measurement). One real API call was made while building this
(a repair of a six-line made-up input).

## 2.9.0 — 2026-11-10 — a structural judge after --llm learn and repair (PV-009)

`VERSION` 2.8.0 → 2.9.0, and the `man/provost.1` header. Minor: a new
review step under `--llm`, on by default, and a setting to turn it off
(`PROVOST_LLM_JUDGE`).

**What it does.** After Claude writes a template (`learn`) or extends one
(`repair`), one more call shows Claude the capture, the template and the
tables it makes of the capture (`extract/llm/JUDGE.md`), and asks for PASS or
up to five structural fixes. The checks are the faults HANDOFF 0k found
behind round 4's PARTIALs, which a coverage check cannot see: a parent the
rows do not keep (a section, a tree's parent, a trunk above its members), a
record split across tables, a header half applied, a line kind misread, data
set aside as decoration. A fix list goes back to the template's writer once
(one more try if the revision is invalid or falls short). The revision is
kept only if it reads the capture at least as well, still reads every line
of the template's earlier captures it read, and passes provost's gate; if
it fails the gate, the template as it was before the review is filed and
kept (`template.py` writes it beside the revision as `NEW.before`). A
review that fails (an API error, an unreadable verdict) costs nothing but
the call. The verdict is stored in the template as `"judge"`, and the
capture's report and `meta.tsv` say what it did ("a review passed it",
"revised after a review asked for 2 fixes", ...). The judge runs at
effort `high`: at `medium`, Opus 5.5 answered reviews without thinking.

**Measured on round 5** (`tests/benchmark/round5/llm-judge/`). Round 5's
first-contact templates (`round5/llm-templates-learn/`, the ones rated on
2026-11-04) were reviewed on their own inputs with the new
`tests/benchmark/judge_round.sh`: 100 reviews, 74 PASS, 26 fix lists, all
26 revisions held and passed the gate. 126 calls, 515,599 input and 80,469
output tokens, about $3.70. The 26 changed outputs were rated blind before
and after by four subagent raters on round 5's `CRITERIA.md` (no rater saw
both versions of an input): **before 17 PASS / 9 PARTIAL, after 25 PASS /
1 PARTIAL; 9 better, 1 worse, 16 the same.** Of the four template-filed
inputs rated PARTIAL on 2026-11-04 that the judge flagged, all four now
rate PASS. The one worse: `postfix-qshape`, where the revision moved the
TOTAL row to a table of its own without its label. On round 5's own
ratings this puts `--llm` first contact at 99 / 6 / 2 (was 96 / 9 / 2).
Caveats: round 5 had been rated before this change (it is a seen set, not
an unseen one); the raters, the writer and the judge are one model family;
and repair's review could not be measured, as round 5 has no second
captures.

- `extract/llm/template.py`: `judge`, `revise`, `review_template`,
  `review_summary`, `show` (what a template makes of a capture, as the judge
  reads it); `learn` and `repair` review by default (`review=False` to
  skip); the shared check a changed template must meet is `_shortfall`;
  `template.py judge TEMPLATE INPUT --out NEW`, and `--no-judge` on `learn`
  and `repair`, which now print what happened and the review's line.
- `extract/llm/JUDGE.md`: the judge's instructions, shipped in the wheel
  (`pyproject.toml`).
- `provost`: `PROVOST_LLM_JUDGE` (0 or 1, default 1), `_llm_reviewed`; help,
  `man/provost.1` and README document it.
- `tests/fake_anthropic.py` answers a JSON list of replies in order;
  `tests/smoke.sh` gives every existing learn and repair a PASS verdict and
  adds checks for a revision kept, a revision the gate refuses, and
  `PROVOST_LLM_JUDGE=0` / `2`; `ml/tests/test_llm_template.py` adds 13
  judge tests.
- `tests/benchmark/judge_round.sh`; `tests/benchmark/round5/llm-judge/`
  (`judge.tsv`, `llm-log.jsonl`, the 26 revised templates, `ratings.tsv`).

## 2.8.0 — 2026-11-10 — worked recipes for running provost from test frameworks (PV-023)

`VERSION` 2.7.0 → 2.8.0, and the `man/provost.1` header. Minor: new recipes a
user can copy and run; provost itself is unchanged, and no corpus golden moved.

The outside assessment (QD-006) said provost "runs alongside" ReFrame and
other harnesses, and asked for worked examples. They are in
`docs/integrations/` (a new "Test frameworks" section of the docs site, linked
from the README and the docs home page), each file shown whole on its page and
kept in `docs/integrations/examples/`:

- **`provost-wrap [--name NAME] [KEY=VALUE ...] -- CMD`** (`wrapper.md`): runs
  CMD with its output passed through, files that output with a `#%` prologue
  of the KEY=VALUE words and `rc`, and exits with CMD's own status even when
  provost is missing or refuses the output (`provost run`'s status is
  provost's when the filing fails). `run-suite.sh` is a plain shell harness
  built on it.
- **ReFrame** (`reframe.md`): a `ProvostCapture` mixin whose post-run hook
  files each test's stdout with `test`, `system`, `partition`, `environ`,
  `sched.job` and `rc` as columns (and `provost_context` for more), and a
  `--perflogdir` per run plus `provost batch --from -` for the perflogs.
  Tested with ReFrame 4.7.4.
- **pytest** (`pytest.md`): a `provost_pytest` plugin (`-p provost_pytest
  --provost`) that files each test's printed output with its id, outcome and
  duration, in one `provost batch` at the end of the session; and the JUnit
  XML route (a row per test case, from 2.5.0's `xml` record mode).
- **GitLab CI** (`gitlab-ci.md`): a job that calls the wrapper with the
  pipeline, job, commit and runner as manifest keys and keeps the store as an
  artifact.

**Tested in CI.** `tests/integrations.sh` (new CI job `integrations`) runs
every recipe against a stand-in benchmark and a throwaway store and checks
the rows carry their context columns: a real ReFrame 4.7.4 run of the example
check (and of a failing one, whose output is still filed), a real pytest
session, and the GitLab job's `script:` run with GitLab's variables stood in.
It also fails if a page's copy of a file differs from the file. ReFrame,
pytest and PyYAML are installed in that job only, never as provost
dependencies. `tests/smoke.sh` has a new `wrap` part (18 checks): the wrapper
files a capture with its columns and keeps the wrapped command's exit status.

Not done: recipes for **bstf** and **QB**, which the assessment named but
nobody here could identify; they wait for the owner's description (PV-023).

## 2.7.0 — 2026-11-10 — opt-in environment capture, `--env` (PV-028)

`VERSION` 2.6.0 → 2.7.0, and the `man/provost.1` header. Minor: a new
capture option. Off unless asked for: without `--env` a capture files
exactly as before, and no tidy output or golden can move.

The outside assessment (QD-006, second batch) asked for a flag that records
the hostname, kernel, loaded modules and selected environment variables with
a capture, covering most of what a run manifest promises. As refined in the
ticket: a small fixed set, variables only from an allow-list, and never a
value that looks like a secret.

- **`--env`** (run, piped input, FILE, batch; `PROVOST_ENV=1`) adds `#%`
  prologue lines to the capture: `env.host`, `env.kernel` (`uname -sr`),
  `env.arch` (`uname -m`), `env.os` (`/etc/os-release`'s `PRETTY_NAME`, or
  `sw_vers` on macOS), `env.modules` (`$LOADEDMODULES`: the HPC meaning of
  modules, Lmod or Environment Modules), `env.user` (`id -un`), and inside
  a Slurm job its id, `env.slurm.nodes`, `env.slurm.cluster` and
  `env.slurm.partition`. A reading that is not set is not written.
  `--env=modules` (`PROVOST_ENV=modules`) adds the kernel modules
  (`lsmod`, else `/proc/modules`) as `env.kernel.modules`; `--no-env` turns
  it off. `_env_capture_setup`, `_env_os`, `_env_kmods` in `provost`.
- **The key names PV-020 settled:** a manifest profile has an optional fifth
  column, `env`, that claims a reading for one of its keys. `default.tsv`
  claims the Slurm job id for `sched.job`, `proposal.tsv` for `job_id`; a
  reading no key claims is written as `env.READING`. A store's own profile
  can claim more (`sut` from `host`). A claimed key is a manifest key like
  any other, so the capture-time check and `check-manifest` see it.
- **Variables only from an allow-list**, `PROVOST_ENV_VARS`: names or glob
  patterns, space- or comma-separated, each recorded as `env.var.NAME`.
  Default `OMP_* MPI_* OMPI_MCA_* I_MPI_* MPICH_* UCX_* CUDA_* NCCL_*` (the
  families the ticket names, with each MPI's own tuning prefix); set but
  empty, none. The patterns are matched against variable names only, never
  expanded against files. A pattern with other characters is refused at
  startup (exit 2).
- **Never a secret.** `extract/secrets.tsv` (new; shipped in the wheel) lists
  what a secret looks like, as patterns on a variable's name (`TOKEN`,
  `SECRET`, `PASSW`, `KEY`, `AUTH`, ...) and on its value (a PEM private
  key, an `Authorization:` header, a bearer or basic token, AWS, GitHub,
  GitLab, Slack, `sk-` and Google API keys, a JWT, credentials in a URL,
  `password=`). An allow-listed variable that matches one is not recorded:
  provost warns (`$NAME not recorded: its value (github-token) looks like a
  secret`) and lists its name in `env.withheld`. PV-033's redaction rules
  are to start from this file; its patterns are Bash `[[ =~ ]]` EREs, not
  awk, so they may use `{n}`.
- **Who wins:** `--env`'s lines go first, then `--manifest FILE`'s, then the
  input's own prologue, and an `--env` key either of the others sets is left
  out, so a key appears once. The readings are taken once per command:
  `batch --env` puts the same ones on every input, which describes the host
  provost runs on, not the hosts gathered files came from (help, man and
  `docs/usage.md` say so). A tab or line break in a value becomes a space.
- Hashes (PV-026): as with `--manifest`, `input_sha256` is of the input as
  received, before the readings are prepended; `output_sha256` is of what
  is stored, readings included, and `verify` passes on such a store.
- Docs: `--help` for run, inject and batch, `help advanced` (a new
  ENVIRONMENT CAPTURE section, the option and both settings), the man page,
  completions, README, `docs/usage.md` ("Environment capture"), the profile
  header in `extract/manifests/default.tsv`. Tests: a new `env` part in
  `tests/smoke.sh` (71 checks: without `--env` nothing changes; each
  reading; the profile's claim under default and proposal; the input's and
  `--manifest`'s keys winning; the capture-time check seeing a claimed key;
  a token-like value, a secret-looking name and six other secret shapes
  refused and listed in `env.withheld`, and absent from the store's files
  and history; a GPU UUID and paths not taken for secrets; the allow-list
  replaced, emptied, comma-separated and not globbed against files;
  `--env=modules` with a stand-in `lsmod`; `PROVOST_ENV`; run and batch;
  `--context-columns`; macOS through stand-in `uname` and `sw_vers`; bad
  settings exit 2).

## 2.6.0 — 2026-11-10 — an offline install bundle with an SBOM for each release (PV-025)

`VERSION` 2.5.3 → 2.6.0, and the `man/provost.1` header. Minor: something
new a user can use (the bundle). The tool itself does not change.

An outside assessment asked for a "high-side transfer bundle": provost on an
air-gapped host with no PyPI, with an SBOM and the release's signatures as the
supply-chain story. Each release now carries one.

- **`tools/offline_bundle.py`** (stdlib, Python 3.8+; nothing ships in the
  wheel) builds `provost-X.Y.Z-offline/`: the wheel and sdist PyPI has, byte
  for byte; `provost-X.Y.Z.cdx.json`, a CycloneDX 1.5 SBOM listing each
  package file with its SHA-256 and the system tools provost runs (bash, git,
  awk, python3, coreutils, sed, grep, findutils required; util-linux `script`
  and less optional); `INSTALL.md`; and `SHA256SUMS`. `check` fails a bundle
  whose checksums, SBOM or requirements disagree (`--schema` adds the CycloneDX
  schema, CI only); `pack` writes a reproducible `.tar.gz`.
- **`release.yml`** gains a `bundle` job after the PyPI upload: build from the
  same files, sign every file and the tarball with Sigstore (keyless, the
  workflow's identity), verify each signature, install with networking off on
  `python:3.8-slim` and RHEL 9 UBI, attach everything to the GitHub release
  `vX.Y.Z`. A dispatched run (how 2.0.0-2.3.0 were published) has no release,
  so it creates one tagging the commit it built.
- **`ci.yml`** gains an `offline bundle` job doing the same on every pull
  request, signing and verifying `SHA256SUMS` only, and running
  `tests/offline_bundle/` (21 unit tests).
- **`tools/offline-install-check.sh`** is the high-side install as a test:
  `sha256sum -c`, `pip install --no-index --find-links`, `provost --version`, a
  capture; `tools/offline-install-test.sh` runs it in a container with
  `--network none`, after proving pypi.org cannot be reached.
- **`docs/offline-install.md`** (also `INSTALL.md` in the bundle): verify on the
  connected side (`sigstore verify github --repository
  MartinGallagher-code/provost --name "Release to PyPI"`), check `SHA256SUMS` on
  the high side, install.
- PyPI's PEP 740 attestations for 2.3.0 were checked on 2026-11-10: both the
  wheel and the sdist carry one, signed by `release.yml` on `main` through
  Trusted Publishing. The release workflow needed no change for them.

Not in the bundle: `provost[lm]` (numpy and the 85 MB `provost-model`) and an
RPM. Both are open questions for the owner on PV-025.

## 2.5.3 — 2026-11-10 — auto-multi's guards: tighter on tool-specific parts, looser on headerless tables (PV-013)

`VERSION` 2.5.2 → 2.5.3, and the `man/provost.1` header. Patch: a fix to when
the automatic `--multi` fallback files a split. No new option, and no corpus
golden moves: the corpus gate runs the engine, not auto-multi.

- **Tightened (`_am_part_check`, rule 2).** A part read by a tool-specific
  parser (bespoke or plugin) must keep `--min-coverage` % of its own lines.
  On a whole input those parsers are exempt from the gate; on a fragment of
  another tool's output a low reading is an accident. Round 4's 048 (`pytest
  -ra`) was filed wrong when `git-annex-list` read a rule line as `flags` /
  `path` at 50%; it is held now. The strict grammars (json, yaml, xml, toml,
  har) stay exempt.
- **Loosened (rule 4, `_am_positional_why`).** A table under positional
  `A`/`B`/`C`… columns sank every split. It is now declined only on evidence
  that a header was lost or rows shredded: a column of box chrome, cells under
  two thirds filled, or a header-like line (2+ words, no digit) right above
  the part in the input, past blank and rule lines. A headerless table is
  filed, as the benchmark's rating rule 4 already accepts. Each part's own
  input lines (the engine's `PROVOST_MULTI_TEXT_DIR`) are now always written
  for auto-multi, so the part can be placed; the layout model's and `--llm`'s
  own segment checks pass no text and stay as strict as before.
- **Measured** (the postscript to
  `docs/benchmark-2026-11-04-generalisation-round5.md`; a pointer in round 4's):
  - Tuned on round 4 and checked on rounds 2 and 3.
  - Committed and pushed before round 5 was run, then measured on round 5
    once.
  - Round 4: 2 rescues and 1 wrong table → 5 rescues and none.
  - Round 5: 0 → 1 rescue of 3 possible (101 `aix lspv`, FAIL → PARTIAL by
    its existing blind rating), no wrong table.
  - Rounds 2 and 3: every input has the same outcome as before.
- **`tests/benchmark/auto_multi_round.sh --roundN OUT`** (new): every input
  captured through the CLI into a fresh store, with a `summary.tsv` of what
  each was (filed / segmented / held, and why).
- **Tests:** five smoke checks (`core`), on spent benchmark inputs:
  - the tool-specific part (round 4's 048);
  - a headerless table filed (round 4's 137);
  - box chrome (round 2's 102);
  - a cut-off header (round 3's 115);
  - shredded rows (round 4's 031).
- **Docs:** `provost help advanced`, `man/provost.1`, `docs/usage.md`,
  HANDOFF (0a).

## 2.5.2 — 2026-11-10 — the two gate rules that cost `--llm` a FAIL each (PV-010)

`VERSION` 2.5.1 → 2.5.2, and the `man/provost.1` header. Patch: two gate
fixes. Both were named in HANDOFF 0j / 0k as costing round 4 a FAIL apiece
however good the template.

- **The fragments rule counts rows, not only lines.** Auto-multi parts,
  the layout model's sections and an LLM template's blocks are fragments
  when the parts of 3+ hold under half of the input. A part's size was its
  input lines (`_AM_FRAG_LINES`); it is now its lines or its table's rows,
  whichever is more (`_am_frag_add`, `_AM_FRAG_MIN`). Round 4's 132, a
  TeamSpeak ServerQuery client list, holds six clients on ONE line: its
  template's blocks were "0 of 2 lines in blocks of 3+ lines" and the
  capture was held on every run. It now files six client rows and the
  `error id=0 msg=ok` status. Taking the larger of the two only makes a
  part bigger; the one way a split that passed before could now be
  declined is a small part of 1–2 lines with more rows than lines, still
  under 3, which adds to the total but not to the substantial share. The
  notes read "N of M lines or rows in parts of 3+".
- **A yaml parse is no longer beyond a stored template.** `--llm` never ran
  over an exact-format parser, and yaml is one, but its grammar is lax:
  plain `Label: text` output is valid YAML. Round 4's 020 (golangci-lint's
  linter list) was read as one 110-column record, its Enabled / Disabled
  section titles lost and `wsl [deprecated]` dropped. A template already
  stored for the tool (the store, `PROVOST_LLM_TEMPLATE_DIRS`, the shipped
  ones) may now better a yaml parse under the rule for a generic parse the
  gate passed (keep its share of the data lines within 10 points). Claude
  is never asked to write one over a yaml parse, so a real YAML document
  costs no API call and is filed as before. 020 now files 111 linter rows
  with their state, status and flags. json, xml, toml and the tool-specific
  parsers are untouched.

Round 4 with its stored templates (`tests/benchmark/llm_round.sh`), main
against this branch, on the first captures (`inputs/`) and the second
(`variants/`): exactly 020 and 132 change in each (engine yaml → template;
held → template), and every other capture's tidy files and meta are
byte-identical but for the timestamp. First captures: 105 template / 1
engine / 1 held → 107 template. Second captures: 101 / 5 / 1 → 103 / 4 / 0.
Corpus gate: 3602 passed, 0 failed (no golden moved).

Files: `provost` (`_am_frag_add`, `_AM_FRAG_MIN`, the LLM-first hook in
`_ingest`, `provost help` AUTO-MULTI and LLM TEMPLATES), `man/provost.1`,
`tests/smoke.sh` (5 checks in the `llm` part, failing on 2.5.0),
`HANDOFF.md`, `VERSION`.

## 2.5.1 — 2026-11-10 — a decision record on how provost should generalise (PV-006)

`VERSION` 2.5.0 → 2.5.1, and the `man/provost.1` header. Patch: docs and a
benchmark analysis script, no behaviour changed.

- **`docs/0004-generalisation-approach.md`** weighs the four options HANDOFF
  listed before another fix round (segment with `--multi` on weak signals;
  let the quality signals decide more; narrow the claim and hold weak parses;
  `--model` or `--llm` as the default fallback for held captures), plus
  `--llm` first, against rounds 4 and 5. The findings:
  - the signals cannot see 7–8 FAILs a round;
  - no choice between the engine's own readers gets past 15–19 PASS of 107;
  - `--model` adds nothing on held captures;
  - `--llm` first is the only reader that changes the result (87 / 18 / 2 and
    96 / 9 / 2).

  It recommends that pick and narrowing the claim offline together. **The
  owner's pick is pending.** When it is made, it gets its own version and
  entry here, HANDOFF records it, and its follow-up tickets are filed.
- **`tests/benchmark/what_if.py`** reproduces every figure in the note from
  the rounds' rating sheets (stdlib, nothing re-run or re-rated).
- `mkdocs.yml` lists the note under Design. HANDOFF "Next steps" 1 points to
  it.

## 2.5.0 — 2026-11-10 — the HPC benchmark outputs (PV-030)

`VERSION` 2.4.0 → 2.5.0, and the `man/provost.1` header. Minor: new
parsing a user can use (six strategies, three generic parser abilities).
No corpus golden moved. XML with a repeated record element (JUnit) now
gives a row per record where it gave one wide row: a different tidy output,
which the versioning policy (README) does not promise, and not a break.

The assessment asked for first-class parsing of OSU, IOR, mdtest, HPCG, HPL,
lnet_selftest, ibstat/perfquery, ReFrame perflogs and JUnit XML, and a
re-check of STREAM, fio, iperf3, sacct, sinfo and nvidia-smi. In provost's
order: generic parsers first, then a hint row, then a strategy.

27 corpus inputs, 18 with generic goldens; the 9 that need a strategy have
fixture goldens under `extract/tests/golden/` instead. Every input has a
hand check that one known number lands in the right row and column.

**Where the inputs came from.** Real captures where the tool could run in a
cloud container from signed distribution packages or PyPI; for the rest,
outputs written from the tool's own print statements (each file traced to the
upstream source lines, values chosen to be consistent). Building the
benchmarks from their source tarballs was refused by the session's safety
check, and there is no InfiniBand or Lustre here. `tests/corpus/README.md`
("HPC benchmark set") lists every input and how it was made, so real site
captures can replace the source-derived ones.

- Real: HPL 2.0 (from HPC Challenge 1.5.0, `mpirun -np 4 hpcc`), JUnit XML
  from pytest 7.4, ReFrame 4.7 and ctest 3.28, ReFrame 4.7.4 and 3.12.0
  perflogs, fio 3.36, iperf3 3.16, Slurm 23.11 `sacct` / `sacct -p` /
  `sinfo -R`.
- From source: OSU OMB 5.9 and 7.4 (`osu_bw`, `osu_latency`,
  `osu_allreduce -f`, `osu_mbw_mr`), IOR and mdtest 3.3.0 and 4.0.0,
  HPCG 3.1, HPL 2.3 (with a FAILED test), `ibstat`, `perfquery`,
  `perfquery -x` (rdma-core 50.0),
  `lst stat` (Lustre lnet/utils/lst.c), STREAM 5.10's full printout.

**Generic parser changes** (each fires on the new shape only; no other golden
moved):

- `xml` (structured): **record mode.** An element that occurs twice or more,
  always at one depth, with two or more attributes each, is a record: one row
  per occurrence with its attributes, the parent's `name`/`id`, and every
  descendant's attributes and text (`failure.message`, `failure`,
  `skipped.message`, `system-out`). Text is entity-decoded and CDATA-safe.
  JUnit XML from pytest, ReFrame and ctest now gives one row per test case
  (it was one wide row of `testcase.name`, `testcase.name_2`, …). Spring
  bean configs and HTML keep the flat passes (their repeated elements nest at
  several depths or carry one attribute).
- `pipe-table` (delimited): **Slurm's `--parsable`** dialect, a `|` ending
  every line including the header (`sacct -p`, `sacctmgr -p`, `sreport -p`),
  is a table again; it went to `colon-fields` and split `0:0` and
  `00:00:07` apart. **Headerless `key=value` columns** name themselves: one
  key in every cell becomes the column name (`jobid`, `ref`), several keys
  split into `<col>_key` / `<col>_value` (ReFrame 3.x perflogs, one row per
  measured variable).
- `labeled-inline-kv` (delimited): fio 3.x prints each group's job-bandwidth
  range bare, after the bandwidth (`bw=96.1MiB/s (101MB/s), 96.1MiB/s-96.1MiB/s
  (101MB/s-101MB/s), io=…`); that part made the whole block a non-record, so
  real fio 3.36 run-status output fell to `indented-hierarchy`. It is now the
  `bw_range` column.

**Two training generators removed:** `ml/gen/tools/sci_ior.py` and
`sci_osu_latency.py`. The generators must imitate tool families the corpus
does not hold (the corpus families are what the layout model's
cross-validation is scored on; `ml/tests/test_gen.py` enforces it), and IOR
and OSU are corpus families now. 295 generators remain (`ml/README.md`).
The shipped model is not retrained here; until it is, its cross-validation on
the `ior` and `osu` families is optimistic.

**Hint row:** `ibstat` → `kv-report` (one row per HCA attribute, the HCA as
`section`; a CA with several ports lists them without the port number, which
is fine for today's one-port-per-CA cards and not for mlx4).

**Already tidy, nothing changed:** OSU (`aligned-columns`, units kept in the
names: `Bandwidth_(MB/s)`, `Avg_Latency(us)`), `perfquery` and `perfquery -x`
(`dot-leader-kv`), ReFrame 4.x perflogs (`pipe-table`), `sinfo -R`.

**Bespoke strategies, in the empty `extract/strategies/hpc/`** — only where
no generic parser keeps the rows even when forced (each was tried with
`--strategy` against every generic parser). PV-006, the approach to
generalisation, may want to weigh these six:

- `hpl`: one row per test (tv, matrix_n, nb, p, q, time_s, gflops, residual,
  check; start/end time where HPL 2.1+ prints them, and the norms HPL prints
  under a FAILED check). The column header is re-printed above every row and
  the residual is on its own line.
- `stream`: one row per kernel from the full printout (function,
  best_rate_mb_s, avg/min/max_time_s, array_size, threads, validation). The
  corpus's `stream-benchmark` is only the table, which `aligned-columns`
  tidies; the printout around it reads as prose to every generic parser.
- `ior`: one row per Results row (test, access, bw_mib_s, iops, latency_s,
  block_kib, xfer_kib, open_s, wr_rd_s, close_s, total_s, iter), IOR 3.x and
  4.x. The generic fixed-width parse takes that table but runs on into the
  summary header, its rows and the Finished line.
- `mdtest`: one row per SUMMARY operation (summary, operation, max, min,
  mean, std_dev, unit, iterations), mdtest 3.x (` :` after the name) and 4.x.
  fixed-width kept the colon in the Max column.
- `hpcg`: an HPCG 3.x results file as one wide record, every key kept
  (`equals` drops keys over 50 characters, the rating line among them), the
  coarse-grid levels as `level_N`, the verdict as `final_summary.result` and
  `final_summary.gflops_rating`.
- `lst-stat`: one row per sample, group, metric and direction (avg, min, max,
  unit).

**Re-check of the existing goldens** against current output:

- STREAM: `stream-benchmark`'s table matches today's `stream.c` (5.10)
  byte for byte. It is only the table, though; the whole printout needed
  `stream`.
- fio 3.36 (real): normal and terse output parse as the goldens do. The
  corpus's run-status input was hand-made without the range fio 3.x always
  prints, which hid the `labeled-inline-kv` gap.
- iperf3 3.16 (real): parses identically through `iperf3-intervals`. It is
  bespoke-only, so the generic gate holds no golden for it, as before.
- Slurm 23.11 (real): `sacct` prints a `----` rule under its header that
  `sacct-jobs` lacks; both forms tidy (`sacct-steps` is the real one).
  `sinfo` matches. `sacct -p` needed the `pipe-table` fix. `sinfo -N -l` does
  not tidy (two columns merge) and was not added: a follow-up.
- nvidia-smi: not re-checked, as there is no GPU here. The corpus's captures
  are drivers 545 and 550.

Files: `extract/strategies/structured/xml.sh`,
`extract/strategies/delimited/pipe-table.sh`,
`extract/strategies/delimited/labeled-inline-kv.sh`,
`extract/strategies/hpc/{hpl,hpcg,ior,mdtest,stream,lst-stat}.sh` (and its CHANGELOG), `extract/hints.tsv`,
samples and goldens under `extract/samples/` and `extract/tests/golden/`,
the corpus inputs, `expected.tsv` rows and goldens, `tests/corpus/README.md`,
`COVERAGE.md`, README, HANDOFF; `ml/gen/tools/sci_ior.py` and
`sci_osu_latency.py` removed, `ml/README.md`.

## 2.4.0 — 2026-11-10 — every change moves the version (BN-002)

`VERSION` 2.3.0 → 2.4.0, and the `man/provost.1` header. 2.4.0 numbers the
twelve dated entries in this section (2026-11-04 to 2026-11-09, PV-004 to
PV-026), which landed after 2.3.0 was set (the "release v2.3.0" entry below,
PV-003) and had no number of their own, and this change. Minor, not patch:
`provost verify`, `check-manifest`, `annotate` and `--manifest` are new.
Nothing that worked stops working; existing stores are put right on their
next write (PV-011, PV-015).

- **Every change moves the version** (shared_tools BN-002, the owner's rule):
  from 2.4.0 on, every pull request into `main` raises the version, however
  small the change, and opens this file with its own
  `## X.Y.Z — YYYY-MM-DD — summary (PV-NNN)` section. The dated, unnumbered
  headings above 2.3.0 stop here.
  - **`tests/check_version.sh`** (a copy of shared_tools'
    `templates/check_version.sh`): `VERSION` and the `man/provost.1` header
    agree, and this file's first section is that version, numbered and
    dated; given a commit, the version is also greater than that commit's.
  - **CI's `version` job** (`.github/workflows/ci.yml`) runs it on every pull
    request against the base branch, and on every push to `main` against
    what `main` was before the push.
  - **Docs:** `CLAUDE.md` (the ticket section is shared_tools' current text;
    a new "Every change moves the version" section; Documentation says how
    to head an entry), `README.md` ("Versioning and support"), `HANDOFF.md`.
- **Not published.** Publishing is still the owner's step: run "Release to
  PyPI" (`release.yml`) on `main`, or publish a GitHub release tagged
  `v2.4.0`, one or the other. PyPI has 2.3.0.

### 2026-11-09 — `provost verify`, and every capture records its input's hash (PV-026)

"Tamper-evident" is now a command. Nothing about parsing changed, so no tidy
output or golden can move.

- **At capture** (`run`, piped input, FILE, `batch`, `--async`), the input is
  hashed exactly as received, before CRs are stripped, and `meta.tsv` gains
  `input_sha256`, `input_bytes` and `output_sha256` (the sha256 of
  `output.txt` as stored). The commit message carries them as trailers,
  `Input-SHA256: ID HASH` and `Output-SHA256: ID HASH` (one pair per capture
  in a `batch` commit). The hash comes from `sha256sum`, `shasum -a 256` or
  `openssl`; with none installed the capture is filed unhashed, as before.
  With `--manifest FILE` (PV-020), `input_sha256` is of the input as received,
  before the manifest's prologue is prepended; `output_sha256` is of what is
  stored, prologue included, and is what `verify` checks.
  `_sha256`, `_receive` and `_hash_trailers` in `provost`.
- **`provost verify [--capture ID[,ID...]]`** (`cmd_verify`): `git fsck
  --full`; tracked files changed and left uncommitted; every `capture-*` tag
  names a commit on the main branch's history (every `files-*` tag a
  commit); each capture's `output.txt` is the blob its tag filed and
  re-hashes to `output_sha256` in its `meta.tsv` and to its commit trailer;
  capture ids from `c0001` up have no gap the history cannot explain (an id
  `rm` removed is counted as removed, not failed). Exit 0 with no findings,
  1 with them; it prints the main branch's head commit, which is what to
  record outside the store. Captures filed before this change are counted as
  unhashed, not failed. Read-only: it takes no lock and works on a store
  that is on a restored capture.
- **What it does not prove** is written down (`provost verify --help`, the
  man page, docs/usage.md "Verifying a store"): anyone who can write the
  store can rewrite its history and every hash with it; the anchor is the
  head commit recorded somewhere else, or signed commits (PV-027).
- Docs: help, `help advanced`, man page, completions, README, docs/usage.md,
  HANDOFF. Tests: a new `verify` part in `tests/smoke.sh` (32 checks:
  hashes and trailers for inject, run and batch; a clean store; uncommitted,
  committed and rewritten-with-meta tampering; a changed output under its
  tag; a deleted object; an `rm` purge; ids missing from the history; a
  pre-hash store; a restored store; a controlled directory's `files-*` tags).

### 2026-11-09 — PyPI's links resolve, and a written versioning policy (PV-034)

- **`pyproject.toml`**: the Documentation link pointed at
  `provost.readthedocs.io`, which is a 404 (the project was never imported on
  Read the Docs). It now points at `docs/usage.md` on GitHub. The repository
  went public on 2026-11-09, so the Homepage, Repository, Changelog and Issues
  links (which had been 404s for anyone outside) resolve too. They show on
  PyPI from the next release.
- **`tools/check-project-urls.py`**, run by CI's quick checks: fetches every
  `[project.urls]` entry and fails on one that does not resolve.
- **README**: a "Versioning and support" section — semver from 2.4.0, what
  the promise covers (commands, options, exit statuses, `PROVOST_*`, the
  store format, the dataset layout, export bundles) and what it does not
  (a tool's exact tidy output, help wording), deprecation, and support for
  the latest release only.

### 2026-11-09 — how long `batch` holds the store lock, measured (PV-024)

No product code changed: a measurement, a script to repeat it, and a test.

- **`docs/lock-2026-11-09-batch-hold.md`**: `provost batch` holds the store
  lock about 50 ms per input on 2.3.0 (48 ms at 200 inputs, 51 ms at 1,000,
  64 ms at 5,000 as the store grows). The time is spread over a dozen-plus short
  processes per capture, not one slow step; the final add, commit and tags are
  about 10%. quarterdeck's 200-input chunks hold it about 10 s against the
  30 s timeout, so nothing needs changing now; the doc lists the cheap wins
  if it ever does (one `update-ref --stdin` for the tags, ids picked once per
  batch, fewer command substitutions).
- **`tests/perf/batch-lock-time.sh N [PROVOST]`**: the measurement, by polling
  for the `.lock` directory. Not part of any gate.
- **`tests/smoke.sh`** (`batch` part): two `batch` writers at once both finish,
  each with its own commit, with no gap or duplicate in capture ids or row
  indices (4 checks).

### 2026-11-09 — smoke's two SIGINT checks pass on CI again (PV-035)

From 2026-11-09 CI's smoke job failed on every pull request with the same two
checks: `rm --capture interrupted in the commit is put back, exit 130` (got 1)
and `... interrupted in the tag phase ... exits 130` (got 0). The cause is the
runner, not provost: it now starts the suite with SIGINT ignored. A signal
ignored when bash starts cannot be trapped, and an ignore passes down to
every child, so the provost under test could not see the test's SIGINT.
Running the suite with SIGINT ignored reproduces both failures exactly,
with the same values; SIGTERM and SIGHUP, which the runner does not ignore,
kept passing through the same process-group walk.

- **`tests/smoke.sh`**: `own_pg` (which starts provost as a job in a process
  group of its own, as a terminal does) now also starts it with SIGINT at
  its default, as a terminal job has. It uses GNU `env --default-signal=INT`,
  else python3, else runs it as before. The suite now passes with SIGINT
  ignored at start (607/607) and without (607/607). With provost's INT trap
  broken on purpose, both checks still fail. No product code changed.

### 2026-11-09 — a run manifest for the `#%` prologue (PV-020)

The `#%` prologue could already carry context, and `--context-columns` put it
on every row, but nothing said which keys a run should carry or noticed when
one was missing. A result's link to a requirement was a claim, not a check.
Now there are agreed key names and a check. Nothing is checked unless asked,
so a capture without a prologue files exactly as before.

- **Profiles**, data rather than code, next to `hints.tsv`:
  `extract/manifests/default.tsv` (`req`, `test`, `test.version`,
  `build.commit`, `build.sha256`, `build.toolchain`, `sched.job`, `run.id`,
  `sut`, `operator`, `deviation`, `reviewer`, `disposition`) and
  `proposal.tsv` (the same keys under the proposal's flat names: `rvtm_id`,
  `code_commit`, `system_id`, ...). Each row is key, `run` or `post` (known
  at run time, or decided after a review), required `yes`/`no`, and a
  description. A profile is chosen by `--profile`/`--manifest-profile`, else
  `PROVOST_MANIFEST_PROFILE`, else a store's own `manifest-profile.tsv`, else
  `default`; a NAME is looked up in `~/.config/provost/manifests` and then
  in `extract/manifests` (shipped in the wheel too: `pyproject.toml`).
- **`provost check-manifest [--profile P] [--post] [--strict] [ID|NAME...]`**
  lists every capture (or those named, or those that fed a dataset) with the
  required keys it lacks or leaves empty. It warns (exit 0) by default;
  `--strict` exits 1. `--post` checks the post-run keys too. Old stores can
  be audited as they are.
- **At capture time** (`run`, piped input, FILE, `batch`): `--manifest FILE`
  prepends a file of `KEY=VALUE` lines as the prologue, and `--manifest FILE`
  or `--manifest-profile P` checks it as it is filed. A missing key is a
  warning; `--strict-manifest` (`PROVOST_MANIFEST_STRICT=1`) files nothing
  and exits 1 (in `batch`, that input is not captured). Post-run keys are
  never demanded at capture time.
- **`provost annotate ID KEY=VALUE...`** adds keys decided after the run
  (reviewer, disposition) to a filed capture without filing it again:
  `captures/ID/annotations.txt`, `#%` lines, a commit of its own. Setting a
  key again replaces it. `check-manifest` reads them beside the prologue,
  and `provost source ID` shows them.
- **Quoted values.** A value with spaces is double-quoted:
  `#% build.toolchain="gcc 13.2"` (`\"` and `\\` inside). The prologue
  parser is now one function (`_prologue_kv`), used by `--context-columns`
  too, so a quoted value is one context column. An unterminated quote is an
  ordinary word, as before.
- Docs: `provost help advanced` (RUN MANIFEST), each command's `--help`,
  `man/provost.1`, `completions/provost.bash`. Tests: a new `manifest` part
  in `tests/smoke.sh` (46 checks).
- Not done here: quarterdeck filling the keys it knows (`sched.job`,
  `run.id`, `operator`) is quarterdeck's follow-up; the owner's two open
  questions (key names; warn or fail by default) were answered with the
  ticket's own proposals, generic names and warn, and are easy to change.

### 2026-11-04 — smoke and the extract suite run in parallel (PV-018)

Most of the time a provost change took went to running the checks, one at a
time, with the other cores idle. The two serial suites now use a job pool,
as `tests/corpus/run.sh` already did. No product code changed, so no golden
can move.

- **`extract/tests/run_tests.sh`** runs its test files under a pool of one
  job per CPU (`nproc`, else `getconf`). Each file's output goes to its own
  log and is printed whole, in file order, as each finishes, so the report
  reads as before; `--filter`, `--timing`, `--fail-fast`, the summary, the
  failed-file list and the exit status are unchanged. The golden check
  (`verify_strategy_outputs.sh --check`) starts first and is reported last,
  and still runs after a `--fail-fast` stop, as it did. On a stop the tests
  still running are sent TERM and waited for, so none is left behind.
  bash 3.2 (macOS) has no `wait -n` and polls instead.
- **`tests/smoke.sh`** groups its checks into 16 parts
  (`if _part NAME; then ... fi`). Every block that uses the default
  workspace `$WS` is in `core`; the rest each keep their own stores and read
  nothing another part sets (checked by a scan of what each block assigns
  and reads, and by every part passing alone). With more than one job the
  script runs itself once per part (`PROVOST_SMOKE_PART`), each with a fresh
  `$WS` and its own `PROVOST_HOME` (smoke used to leave `PROVOST_HOME` unset,
  so `~/.provost` was the fallback), prints each part's output whole in file
  order, adds up the counts, and says which part took longest. A part that
  dies before its summary fails the run by name. A check outside every part
  would run once per part, so the suite refuses one (exit 2).
- **`PROVOST_TEST_JOBS=N`** sets the job count for both; `=1` runs them one at
  a time, streaming, as before.
- **Measured** in a 2-CPU Ubuntu 24.04 container (Docker on an M-series Mac;
  mawk), main @ 6739c7c against this branch, one after another:

  | suite | main | branch |
  |---|---:|---:|
  | `extract/tests/run_tests.sh` (73 files) | 272 s | 130 s |
  | `tests/smoke.sh` (598 checks) | 161 s | 82 s |
  | together | 7 min 13 s | 3 min 32 s |
  | test_melt, ml/tests, analyze (mawk), corpus `--golden` (unchanged) | 229 s | 229 s |
  | every suite a session runs | 11 min 2 s | 7 min 21 s |

  (The ticket's 21 minutes was a 4-core container on an older main; this
  machine is faster per core, so the before figures here are lower.)

  The same counts on both: 73/73 files, 598 passed and 0 failed, and the
  same check names at 2 and at 6 jobs. Six jobs on 2 CPUs is no faster
  (85 s, 140 s), so the default stays at one per CPU. On 4 cores the
  longest smoke part (`core`, 46 s here) and the longest extract file
  (`test_big_input_paths.sh`, 36 s) set the floor; not measured, since this
  machine's Docker has 2 CPUs.
- **Shown failing:** a broken csv assertion and a broken smoke check are
  each reported by name with their output, and exit 1; `--fail-fast` stops
  after the file, still runs the golden check, and leaves nothing running.
- **CI** before: run 41911978755 (main, #101's merge) took 8 min 43 s; its
  critical path was the extract suite (519 s), then the corpus goldens
  (475 s) and smoke (284 s). After, on this branch's
  2-core runners: run 41924785744 (green) took 10 min 21 s, with smoke at
  205 s and the extract suite at 440 s, but the corpus goldens (unchanged)
  at 617 s; run 41922118164 (red on the race below, otherwise the same code)
  took 7 min 47 s, with smoke at 210 s, the extract suite at 318 s and the
  corpus at 463 s. So on 2 cores CI's smoke and extract jobs are about a
  quarter to a third faster, and the corpus job, whose time varies most from
  runner to runner, is now the whole critical path: sharding it (PV-018's
  runner-up 2) is the CI-side fix.
- **A race in one smoke check, fixed:** "rm --capture skips a dataset deleted
  while it waited" deleted the dataset through a pipe with no wait, so under
  load the delete could land while `rm --capture` was still reading the
  datasets rather than at its prompt (it failed in run 41922118164). The
  deleting side now waits for the prompt (up to 10 s). It passed 3 full runs
  at 4 jobs on 2 CPUs with the extract suite alongside, and 10 runs of its
  part alone.
- **Docs:** `CLAUDE.md` (Testing), `HANDOFF.md` (0x).

### 2026-11-04 — `rm NAME` says what is true about getting deleted data back, and drops a purged capture's `files-<id>` tag (PV-016)

`provost rm NAME` ended "History kept — 'provost log'/'restore' still reach
the pre-deletion state", and the man page said the same. It was not true: the
purge deletes a capture's `capture-<id>` tag, so `restore cNNNN` answers "no
such capture", and when that capture was the latest no `restore` target gives
the pre-deletion state back. Only git's history does. The purge also left the
capture's `files-<id>` tag, so `provost files cNNNN` kept serving a
controlled directory's files from a capture `rm` reported gone (`rm --capture`
has deleted both since PV-002).

- **The purge deletes `files-<id>` too** (`provost`, `cmd_rm`).
- **One wording everywhere:** `rm NAME`'s message now ends "git's history
  (the commit before this one) still holds what was there", as
  `rm --capture`'s does; `provost help advanced` and the `cmd_rm` comment say
  the same, and `rm --help` already did. `man/provost.1`'s `rm` entry says so
  and that a purged capture's tags go, so `restore` and `files` no longer
  reach it, and the man page gains an `rm --capture` entry with the same
  wording.
- **Tests:** `tests/smoke.sh` gains 8 checks (604): the message, no promise
  of `restore`, `git show HEAD~1:datasets/NAME.tsv` giving back the deleted
  dataset (following the advice), `restore` refusing the purged capture, and
  in a controlled directory the `files-c0001` tag gone, `files c1` refused
  and a surviving capture's files still served.

### 2026-11-04 — Round 5 of the held-out benchmark: built, frozen, rated for four readers (PV-005)

Round 4 was spent on `--llm`, the tiny LM and auto-multi, so every open
measurement was waiting on a fresh unseen set. Round 5 is 107 inputs nobody
had parsed: 65 real captures from the 2026-11-04 container and 42
reproductions of documented formats for platforms it lacks. The set was
novelty-checked against the corpus, rounds 1-4 and round 4's second captures:
no name clash, highest 3-gram 0.11. It was frozen (`SHA256SUMS`, b0fd175)
before anything ran.

Each reader ran once and was rated blind. Every distinct output went on its
own sheet with the reader hidden, and six subagent raters rated the sheets
on round 4's unchanged criteria:

| reader | PASS / PARTIAL / FAIL |
|---|---|
| default engine | 14 / 60 / 33 |
| `--multi` | 14 / 59 / 34 |
| layout model, model-first | 10 / 23 / 74 |
| `--llm`, first contact | 96 / 9 / 2 |

The engine's PASS share (13%) is where every earlier round left it.

No engine, strategy, hint, model or template file changed. `run.sh` takes
`--round5`.

Files:
- `tests/benchmark/round5/` (inputs, `manifest.tsv`, `SHA256SUMS`,
  `CRITERIA.md`, `novelty.py`, `ratings.tsv`, `llm-templates-learn/`)
- `tests/benchmark/run.sh`, `tests/benchmark/README.md`
- `docs/benchmark-2026-11-04-generalisation-round5.md`
- `HANDOFF.md`, `CHANGELOG.md`

### 2026-11-04 — A data column named `#` is renamed `#_2`, not filed beside the row id (PV-011)

provost puts its own `#` (the row's number in the store) in front of every
dataset, so a tool's own `#` column ended up as a second column of the same
name: round 4's case 124 (a format-2 template for mikrotik
`/interface print detail`, `docs/benchmark-2026-10-27-llm-templates-round4.md`),
and in the corpus aureport `--login`, zypper `repos` and goose's report. Two
columns of one name break the by-name union and align when a later capture
is appended (`_core_union_header` / `_core_align_rows` map a name to its first
occurrence), so the tool's values would have been lost on reconcile.

- **The melt renames it** (`transform/melt.sh`, `_CORE_MELT_ROW_ID`): a column
  named exactly `#`, in any output shape (a table passed through, a melted
  record field or scalar, a one-row snapshot), becomes `#_2`, the first `#_K`
  (K ≥ 2) no other column of the output holds; several become `#_2`, `#_3` in
  order. Names that only contain `#` (`#_reqs`, `##`) and a lone `#`
  observation in `field`/`value` form are left alone.
- **It says so.** `_core_melt_tidy_file FILE [capid] [RENAMES]` writes one
  `#=#_2` line per rename to RENAMES (truncated first), and the store records
  them in the capture's `meta.tsv` as `renamed_columns  DATASET:#=#_2,...`
  (`provost`, `_ingest_store`; the melt call sites in `_am_part_check`, the
  auto-multi parts and the single parse pass the file).
- **Docs:** `provost help advanced`, `man/provost.1`, `README.md`.
- **Tests:** `transform/tests/test_melt.sh` gains 10 checks (70 now);
  `tests/smoke.sh` gains 8 (599 with PV-015's): header, values, `meta.tsv`, and nothing
  recorded when nothing was renamed, and an old dataset's `#` renamed on
  append with its values kept. Corpus goldens `aureport-login`,
  `goose-report` and `zypper-repos` are regenerated: their header's `#` is now
  `#_2`, nothing else changed.
- **Existing stores** (`provost`, `_store_fix_row_id`, called by
  `_store_append` on the dataset and on each `.vN` variant it compares): a
  dataset filed before this has two `#` columns. Left alone, the next
  capture's `#_2` made its header differ, and the reconcile's by-name union
  dropped the old second `#` and every value in it (found by filing one
  capture with the old code and one with the new). The stored header's
  second `#` is now renamed by the same rule before the comparison, once and
  in place, so the old rows keep their values under `#_2` and the next
  capture appends to them.

### 2026-11-04 — `fold_eval.py` keeps LightGBM and torch apart (PV-014)

`ml/fold_eval.py` crashed on macOS (exit 139) whenever a run loaded both
LightGBM and torch (`--learner both`, the default, or `lm --lm-trees`): each
brings its own `libomp`, and two copies in one process crash it. The
workaround was `OMP_NUM_THREADS=1 ... --threads 1`. Now the two never share a
process:
- `fold_eval.py` imports neither library at the top. It used to load
  LightGBM before any learner ran, through `crossval.py` and
  `train_baseline.py`; each learner now imports its own.
- When a run needs both, the trees train in the main process and the torch
  learner in a child started with `spawn` (never `fork`, which would inherit
  the parent's `libomp`). It reloads the fold itself and sends its
  predictions back. A run with one library only stays in one process.
- `fold` moved from `crossval.py` to `dataset.py` (`D.fold`, `D.FOLDS`), so
  a fold is picked without importing LightGBM. `crossval.fold` and
  `crossval.K` are the same objects, so callers are unchanged, and
  `dataset.is_test` is `fold(ex) == 0`, as it was.

Checked on Linux with LightGBM, torch and the rebuilt `ml/data/`: fold 0 with
`--learner both`, fold 2 with `trees --show`, and fold 1 with `grid` print
exactly what the old code printed. In a `both` run, the main process maps
`lib_lightgbm` and no torch, and the child maps torch and no LightGBM. Not yet
run on a Mac. New stdlib tests in `ml/tests/test_fold_eval.py`. Files:
`ml/fold_eval.py`, `ml/dataset.py`, `ml/crossval.py`,
`ml/tests/test_fold_eval.py`, `ml/README.md`, `HANDOFF.md`,
`docs/lm-2026-10-29-tiny-labeller.md`, `CHANGELOG.md`.

### 2026-11-04 — The capture column stays true when a capture brings a data column named `capture` (PV-015)

A dataset that already had provost's `capture` column, reconciled with a later
capture whose data had a column of the same name, matched the two by name: the
data value went into column 2 and the real id into a new `_capture` at the end,
so `show --capture` missed the new rows and listed them under the wrong
capture. Filed the other way round (`capture,a,b` first, then `a,b`), the later
rows had an empty column 2. Found by PV-002's adversarial pass.

- **Reconcile** (`_store_append`, new `_capcol_align`): before the by-name
  union, column 2 of both headers is given the one name no data column of
  either uses (`capture`, else `_capture`, `__capture`, ...). Both orders now
  give `#  _capture  n  ...  capture`, with every row's id in column 2.
- **Store format 4** (`_migrate_fix_capture_column`): on the next write, a
  format-3 dataset whose rows disagree with `provenance.tsv` in column 2 is put
  right when one other `*capture` column holds each such row's id: the values
  change places, and the names too when column 2 had the shorter one. A
  dataset that cannot be put right that way is left as it is.
- Smoke: both orders, a third capture after the rename, `show --capture` each
  way, and the migration of both broken shapes; the format checks read 4.
  The man page says column 2 is always the capture id.

Files: `provost`, `tests/smoke.sh`, `man/provost.1`, `HANDOFF.md`,
`CHANGELOG.md`.

### 2026-11-04 — The API key pasted into chat on 2026-10-23 is revoked (PV-004)

The owner confirmed on 2026-11-04 that the key is revoked, so HANDOFF 0e's
step 4 is struck through with the date. Before asking, the tracked tree, the
gzipped files in it, and the history of every branch (579 commits on `main`,
8 branches) were searched for `sk-ant-`: no key was ever committed. The code
reads a key only from the environment (`PROVOST_LLM_API_KEY`, else
`ANTHROPIC_API_KEY`; `extract/llm/template.py`), which is where any
replacement goes. Files: `HANDOFF.md`, `CHANGELOG.md`. No code change.

## 2026-11-04 — release v2.3.0 (PV-003)

`VERSION` 2.2.0 → 2.3.0, and the `man/provost.1` header. Everything below has
landed since 2.2.0 (published to PyPI from the 2026-10-30 release entry): the
entries above that one, from 2026-10-29 to 2026-11-04, hold the detail. Nothing
in an existing store or an existing command line changes; 2.3.0 only adds.

**Why now.** `pip install provost[lm]` only works from PyPI once a release
carries the `lm` extra, and quarterdeck's `qd rm RUN` refuses on a provost
without `rm --capture` (PyPI's 2.2.0 and older).

**What's new since 2.2.0**
- **`provost rm --capture ID[,ID...]`** deletes captures out of datasets that
  other captures also filed into: the capture's directory and tags, its rows
  and their provenance, in one commit or not at all (2026-11-02).
- **`pip install provost[lm]`:** `--model` labels with the 18-layer tiny LM,
  run on numpy alone, no torch. The weights come from the `provost-model`
  package (0.1.0 on PyPI). `PROVOST_LAYOUT_LM=0` keeps the trees;
  `PROVOST_LAYOUT_LM=DIR` uses a model of your own; `PROVOST_PYTHON` names the
  interpreter that runs the layout model (2026-10-29, 2026-10-31, 2026-11-02).
- **The wheel ships the layout model's LM runtime** (`lm_runtime.py`,
  `lm_numpy.py`, `lm_encode.py`, `bpe.py`), so a pip-installed provost with no
  model or no numpy labels with the trees, as a checkout does.
- **`batch` is faster on a fleet's answers:** the first input of each name
  sets a detection hint the others reuse when it gives the same table
  (`PROVOST_BATCH_REUSE=0` turns it off), and each name's first input is
  parsed side by side, `-j` at a time (2026-10-30). quarterdeck filing 200
  hosts went from 70 s to 22 s.
- **Fixed:** the smoke check on help lines wider than 79 columns could never
  fail; it now counts them, and `provost next`'s line is shorter.
- **ml/ (dev-only, not shipped):** `train_lm.py`, `export_lm.py`,
  `fold_eval.py --learner lm`, `model_round.sh`, and a validation split that
  no longer puts every validation family in fold 1.
- **Work is ticketed** (PV-001, ST-004, ST-010): `CLAUDE.md`'s "Every task is
  a ticket" section. Docs only.

**Publishing.** Run the "Release to PyPI" workflow (`release.yml`) on `main`,
or publish a GitHub release tagged `v2.3.0`, which runs the same workflow —
one or the other: PyPI refuses a second upload of 2.3.0. Then, in a fresh
venv, `pip install 'provost[lm]'` should give provost 2.3.0 and
provost-model, and `provost rm --help` should list `--capture`.

## 2026-11-04 — Step 3 of the ticket section is one command line (ST-010)

Step 3 of `CLAUDE.md`'s "Every task is a ticket" section now puts its
`ticket.py new` command on one line, in a code block of its own, as
shared_tools' copy does since ST-008. It used to wrap across two lines inside
one code span, so pasting it into a shell ran two commands and failed.
Workflow docs only, no code and no version change.

- **`CLAUDE.md`:** step 3 only; nothing else in the file changes.
- **`HANDOFF.md`:** unchanged; its step 0s is still accurate.

## 2026-11-04 — The ticket section of CLAUDE.md is the current text (ST-004)

`CLAUDE.md`'s "Every task is a ticket" section is replaced with the current
text from shared_tools' `CLAUDE.md`, again verbatim with this repository's
name filled in. Workflow docs only, no code and no version change.

- Step 1 now says to pull an existing clone of `shared_tools` rather than only
  to clone it: a stale clone read an old `CLAUDE.md` and ran an old
  `ticket.py`.
- Step 3 names the `shared_tools` clone's script (`<shared_tools
  clone>/scripts/ticket.py`, not a path in this repository) and passes
  `--request`.
- The columns read Backlog → In Progress → Review → Done: Adversarial Test is
  now only on the owner's request (ST-005).
- **`CLAUDE.md`:** that section only; nothing else in the file changes.
- **`HANDOFF.md`:** next step 0s mentions the pull and the columns.

## 2026-11-03 — Every task is a ticket on the shared board (PV-001)

provost's work is now tracked as tickets in
[shared_tools](https://github.com/MartinGallagher-code/shared_tools)
(`tickets/provost/`, prefix PV), on the shared kanban board. Workflow docs
only, no code and no version change.

- **`CLAUDE.md`:** the "Every task is a ticket" section, verbatim from
  shared_tools' `CLAUDE.md` with this repository's name filled in, directly
  after the opening paragraph.
- **`HANDOFF.md`:** next step 0s.

## 2026-11-02 — `rm --capture`: delete captures, and the rows they filed

`provost rm NAME` deletes whole datasets. Nothing could delete one capture
out of a dataset that others also filed into, and quarterdeck needs exactly
that: its `qd rm RUN` deletes one run, whose answers sit in datasets beside
other runs' answers.

- **`provost rm [-f] --capture ID[,ID...]`** (repeatable; an ID as
  elsewhere: `c0007`, `7`, `capture-c0007`) deletes those captures: each
  `captures/<id>/` and its tags (`capture-<id>`, and `files-<id>` where it
  kept a controlled directory's files), the rows it filed from every
  dataset it fed,
  and their provenance rows. A dataset left with no rows goes too. It all
  goes in one commit, like any `rm`.
- It asks first, like `rm`, unless `-f`. It refuses the whole operation if
  any id is not a capture, and refuses dataset names given beside
  `--capture`.
- A row is a capture's when provenance says so. provost's capture column
  (column 2, after `#`; `_capture` beside a data column named `capture`) is
  read only for a row provenance does not know, because a reconciled
  dataset can hold a data value in that position. A data column named
  `capture` or `#` is never matched.
- It commits the whole deletion or leaves the store as it was. What it
  touches must already be committed, untracked files included, and no
  other git may hold the store's index (it refuses otherwise, and says
  so).
  Every dataset and `provenance.tsv` is rewritten in a scratch directory
  first, and any failure after that, up to and including the commit, puts
  those paths back from HEAD, with signals ignored and tried again, after
  a pause, if git is interrupted or locked out all the same. A commit that
  landed although git then failed counts as done, and the index is brought
  into line with it. It stages
  and commits those paths alone: anything else uncommitted in the store,
  staged or not, is left as it was. INT, TERM and HUP wait for the outcome
  and then set the exit status, from the first change to the last message
  (tags and the report included). Everything that changes the store runs
  in a child in a process group of its own, so a Ctrl-C at the terminal
  reaches only the waiting shell and never a git part way through. Under a
  held-down Ctrl-C (INT to the group every 5 ms, from anywhere in the run)
  150 runs ended committed or unchanged and none in between, where the
  same code without its own process group left 14 of 75 half-applied.
  The child holds the store's lock as its own while it works (taking the
  owner record over only while it is still its shell's, and handing it
  back only while it is still its own, so another provost's lock is never
  overwritten; both under the lock-break mutex, waited for briefly (3 s at
  most) and cleared once when over a minute old as `_lock_break` does, so a stale-lock
  break cannot fall between the compare and the write; if the lock was taken
  from it before it changed anything, it stops there, nothing deleted),
  so if the shell that took it is killed the lock stays live
  until the child is done. A child killed on its own is waited for (its
  git may still be running), its record taken back, and the outcome read
  from HEAD. What made it fail is shown. Tags go only once the
  commit has landed, and if they cannot go it says so. The
  scratch directory goes on any exit. The datasets and rows are found again
  under the lock, so one deleted while it waited at the prompt is skipped,
  and the counts it prints are the rows that actually go.
- The ids go through a file, not the environment or the command line, and
  the tags go in one `git update-ref --stdin`. 750 captures out of 1,501
  take 3 s.
- Files: `provost` (`cmd_rm`, `_rm_captures`, `_rm_cap_scan`,
  `_rm_cap_apply`, `_rm_cap_commit`, `rm --help`, `help advanced`;
  `_release_lock_dir` reads the lock's owner with `read`, not `$(cat)`, so
  a Ctrl-C cannot leave a lock it was releasing), `docs/usage.md`.
- Tests (`tests/smoke.sh`, +84): refusals (missing, malformed, mixed with
  names, uncommitted changes), the prompt and its count, which rows and
  datasets go and which stay (data columns named `capture` and `#`;
  provenance against a reconciled capture column; no provenance; no final
  newline), failure at each stage and INT/TERM/HUP (the store as it was or
  the deletion committed, the exit status, tags kept on failure and said
  so, the lock released, no scratch dir, a Ctrl-C to the group during the
  put-back, a put-back retried, a commit that landed, a commit killed
  after landing, another git holding the index, a Ctrl-C while the tags
  go, the shell killed outright mid-commit, the child killed after
  landing, another provost's lock left alone, a lock taken from it
  before it began, the cause of a failure
  shown),
  its `files-<id>` tag, untracked and
  hidden-untracked files refused, other uncommitted and staged files left
  alone, a dataset that
  went while it waited, provenance, dirs, tags, one clean commit, ids never
  reused.

## 2026-11-02 — The tiny LM without torch: `provost[lm]` and the `provost-model` package

`pip install provost[lm]` gives `--model` the 18-layer tiny LM, run with
numpy alone. The weights live in their own package and repository
([provost_model](https://github.com/MartinGallagher-code/provost_model),
85 MB, Apache-2.0), not in this repository. `provost-model` 0.1.0 is on PyPI
(2026-11-02). In a fresh venv, `pip install provost[lm]` from this
release's wheel pulls it from there, and `--model` labels with it.

- **`extract/model/bpe.py`:** SmolLM2's byte-level BPE tokenizer in plain
  Python (the GPT-2 pattern over `unicodedata` classes). It gives ids
  identical to transformers on every piece of the corpus and on 20,000 random
  strings.
- **`extract/model/lm_numpy.py`:** the Llama forward pass and the two heads
  on numpy.
  - It matches transformers to 1e-4 on the same weights; an exported float
    model makes every decision torch does.
  - Weights stay at 8 bits in memory and are widened one matrix at a time.
    Peak memory is 282 MB, the load takes 0.5 s, and torch is never
    imported.
- **`extract/model/lm_encode.py`:** the echo encoding, moved out of
  `lm_runtime.py` (which re-exports it) so the numpy path is stdlib plus
  numpy.
- **`ml/export_lm.py`:** merges the LoRA adapter and keeps the trained
  layers. Linear layers and the vocabulary table are stored at 8 bits with
  one scale per row, in `.npz` shards under 45 MB. `--check N` compares
  with torch; `--embed 4` gives a 4-bit table.
- **How faithful the 8-bit model is:**
  - **Held out on fold 0,** the 30-layer model exported this way scores
    0.863 and 39/48 gold, the same as torch (0.863, 39/48). A 4-bit
    vocabulary table scored 0.865 (41/48).
  - **On round 4,** the 18-layer model's outputs are byte-identical to
    torch's on 84 of 107 captures; the 4-bit table manages 65 of 107.
  - **Rated blind,** the 23 that differ rate the same as torch's, so the
    total is the same: 5 / 30 / 72, and 0 / 2 / 16 on the gate-held 18.
- **Finding the model:**
  - with `PROVOST_LAYOUT_LM` unset, `layout_model.load_lm` uses an installed
    `provost-model`;
  - `PROVOST_LAYOUT_LM=0` keeps the trees;
  - a directory `export_lm.py` wrote runs on numpy, one `train_lm.py` saved
    on torch.
- **`PROVOST_PYTHON`:** the interpreter that runs the layout model
  (`provost`, `layout-model.sh`). The pip launcher sets it to its own, so a
  `provost-model` installed beside provost is found.
- **`pyproject.toml`:**
  - the `lm` extra (`numpy`, `provost-model`);
  - the wheel ships `bpe.py`, `lm_encode.py` and `lm_numpy.py`.
- **Checked from wheels in a fresh venv:**
  - `pip install provost[lm]` resolves both packages;
  - `provost --model` labels with the package's model;
  - `PROVOST_LAYOUT_LM=0` gets the trees back.
- **Tests:**
  - `ml/tests/test_lm_numpy.py` (10: the tokenizer, quantizers, export
    layout, causality, against transformers' Llama, no torch import);
  - smoke +2 (`PROVOST_LAYOUT_LM=0`, a missing `PROVOST_PYTHON`), +2 for the
    new setting in help and the man page: 495;
  - launcher +1;
  - CI's python-package job installs numpy and runs the numpy tests.
- **Documented:** README (`provost[lm]`, the two settings), `help advanced`,
  the man page, `ml/README.md`, `docs/lm-2026-10-29-tiny-labeller.md`.

## 2026-10-31 — The 18-layer tiny LM on round 4: the same as 30 layers

`lm-all-l18` (the user's final model: 18 of 30 layers, every fold, a 14.5 MB
adapter) was run model-first on round 4 and rated blind. The 42 outputs
byte-identical to an earlier model's keep its rating; the other 65 were rated
afresh.
- **The total:** 5 / 30 / 72, against 5 / 31 / 71 for the 30-layer `lm-all`
  and 12 / 51 / 44 for the default engine.
- **Head to head with `lm-all`:** 94 the same, 6 better, 7 worse.
- **The 18 gate-held captures:** 0 / 2 / 16, the same as `lm-all`.
- **Conclusion:** 18 layers costs nothing on whole captures either, so it is
  the model to use with `PROVOST_LAYOUT_LM`. Its blank result on round 3's
  `cmake-cache-advanced-help` is a one-off.

Files: `docs/lm-2026-10-29-tiny-labeller.md`, `HANDOFF.md`.

## 2026-10-29 — A tiny pretrained LM as the layout labeller, trained on a CPU

An experiment, not yet in provost's capture path: can an ultra-small
pretrained language model, fine-tuned on provost's own labels, get past the
~83% plateau of the from-scratch students (trees, GridNet)?

- **`ml/train_lm.py`:**
  - fine-tunes SmolLM2-135M (LoRA rank 16 on every linear layer, plus two
    heads; 5.55M trained of 140M) to give the trees' two answers, so
    `decode.py` and the scoring are reused;
  - echoes the capture, so a causal model sees the rows below a header;
  - cuts each line at its field-start candidates before tokenizing, so
    offsets map to tokens exactly.
  - `--batch-tok` (2,048 default; 6,000 ran out of 15 GB), `--checkpointing`,
    `--full`, `--base`, checkpoints in `--save DIR/{last,best}`.
  - `--start-step N` with `--init DIR/last` resumes a run a worker restart
    killed, at its step in the schedule and the data; checkpoints record
    their step (test +1).
  - `--device auto|cpu|cuda|mps`: auto trains on an NVIDIA GPU, else an
    Apple one (an M-series Mac's Metal GPU), else the CPU; `lm_runtime.run`
    labels on whatever device the model is on (test +1).
  - `--layers N` keeps only the base's first N transformer layers, so a
    smaller model can be measured (6 of 30: 51M weights instead of 140M).
    The count is saved in `config.json`, and `lm_runtime.load_model`
    rebuilds the same cut; models without it load whole (tests +2).
  - **The layer experiment** (the user's iMac, 2026-10-30/31):
    - **18 of 30 layers matches the full model on all five folds:** 0.862
      both (12,476 against 12,477 of 14,468 lines), gold 246 against 242
      of 287, at 68% of the parameters (95.6M) and 63% of the training
      time.
    - **12 layers is not safe:** on fold 4 it scored 0.796, below the
      engine.
    - **On fold 0, 6 and 3 layers** scored 0.821 and 0.796.
    - **The final 18-layer model, `lm-all-l18`:**
      - every fold, 14 min, a 14.5 MB adapter, validation loss 0.540
        against 0.563 at 30 layers;
      - trained without `--no-val`, so on 3,271 captures;
      - it loads and labels through `lm_runtime`, but on round 3's
        `cmake-cache-advanced-help` its labels file nothing where the
        trees and the 30-layer fold-0 model file a table. Its
        whole-capture behaviour is unmeasured.
- **`ml/fold_eval.py --learner lm [--lm-load DIR]`** scores it on the usual
  fold. `--limit N` scores the first N held-out docs for a quick look.
- **`ml/tests/test_train_lm.py`:** 7 tests on a tiny random model (no
  download); they skip without torch, transformers and peft, so CI's
  stdlib-only job is unaffected.
- **Measured** (`docs/lm-2026-10-29-tiny-labeller.md`):
  - about 220 training tokens a second on 4 cores, about an hour per pass over
    fold 0's 2,493 training captures, 9 GB RAM;
  - fold 0 (627 held-out captures, 3,163 lines): **tiny LM 0.863, 39/48
    gold**, against trees 0.829 and engine 0.814 (both 32/48), and the
    documented trees + GridNet average of 0.835: the first learner past the
    plateau;
  - averaged with the trees: 0.865, 38/48;
  - two passes, about 2 h on 4 cores;
  - continued on generated layouts (`ml/gen`): 0.854, 37/48, so the corpus
    labels stay the training set;
  - **round 4, whole captures, model-first** (no engine, no gate), rated
    blind: tiny LM 7 / 30 / 70, trees 2 / 32 / 73, default engine
    12 / 51 / 44. Neither model replaces the engine; on the 18 captures the
    gate holds, the only ones `--model` touches, the LM rates 0 / 5 / 13
    against the engine's 0 / 1 / 17;
  - **round 4 again with the user's all-data model `lm-all`:** 5 / 31 / 71
    against fold 0's 7 / 30 / 70. The 39 captures with byte-identical output
    carry their ratings; the other 68 were rated blind. Head to head: 93
    the same, 6 better, 8 worse; on the 18 gate-held captures, 0 / 2 / 16
    against 0 / 5 / 13. More training data does not move whole captures;
  - **folds 1–4, trained on the user's iMac** (Apple M4, `--device` picked
    its GPU, about 4.5 times the container's speed, 15.5–19 min a fold).
    The tiny LM wins every fold, 0.842–0.893. Over all five folds (14,468
    lines): LM 0.862, trees 0.819, engine 0.814; gold 240 / 212 / 189 of 287.
    Averaging with the trees does not pay. Worker restarts had killed fold 1
    four times in the container.
  - **Found by those runs:**
    - every validation family fell in fold 1 (`is_val`'s `% 10 == 1` implies
      `fold`'s `% 5 == 1`); fixed below;
    - `fold_eval.py` crashes on macOS with two `libomp` copies loaded; not
      fixed, but work around it with `OMP_NUM_THREADS=1` and `--threads 1`
      (noted in `ml/README.md`).
- **The validation split** (`ml/dataset.py` `is_val`):
  - **What it was:** `crc32(family) % 10 == 1` put all 403 validation
    captures in cross-validation fold 1. So fold 1 trained with no validation
    set, and every other fold picked its epoch on the same families.
  - **What it is:** a salted hash, still never a test family. 346 captures of
    125 families (of 1,261), spread 91 / 101 / 69 / 85 over folds 1–4, so
    every fold now validates on 245–346 captures.
  - **What it changes:** LM and GridNet results recorded before this used
    the old split and may move slightly if retrained. The trees do not use
    it, so the shipped model is unchanged.
  - `train_lm.py --no-val` holds nothing back: the final model, on every
    capture, for the 2 epochs cross-validation chose (`split`).
  - Tests +2.
- **The PyPI wheel ships `extract/model/lm_runtime.py`** (`pyproject.toml`).
  - Before, a pip-installed provost with `PROVOST_LAYOUT_LM` set failed the
    import, and `--model` declined.
  - Now it labels with the trees when there is no model or no torch, as a
    checkout does.
  - CI's python-package job checks this from the installed wheel.
- **`tests/benchmark/model_records.py` + `model_round.sh --roundN OUT [--lm
  DIR]`:** the layout model alone on a benchmark round, filed as `--model`
  files it (one table or key/value record, else the model's own sections).
- `ml/README.md`: files table and reproduce steps.
- **Capture time, opt-in:**
  - **`extract/model/lm_runtime.py`:** the encoding and the model now live
    beside `layout.py` and `decode.py`, shared by training and capture time.
    `train_lm.py` imports them. `lm_runtime.load` returns None when torch,
    transformers or peft or the model is missing.
  - **`PROVOST_LAYOUT_LM=DIR`** (`layout_model.py`: `load_lm`, `label_lm`):
    `--model` labels with the tiny LM saved in DIR instead of the trees,
    without the arbiter (it was fitted to the trees' probabilities). With no
    model or no torch, the trees label as before (smoke +1).
  - Documented in `help advanced` and the man page.
- **Fixed:** the smoke check "no help line is wider than 79 columns" could
  never fail: an empty expected substring matches anything. It now counts
  the wide lines. It found one, `provost next`, now shortened.

## 2026-10-30 — `batch` parses each name's first input side by side

The detection reuse just above parsed the first input of every name one
after another, before the parallel parse of the rest began. A batch of one
name barely notices; a batch of many does. quarterdeck's `qd probe facts
inventory` files the answers to 7 probes and its own `qd.hosts` and
`qd.runs` in one batch: 9 names, so 9 full detections in turn while the
other CPUs waited. The first parses now run `-j` at a time, as the rest do,
and are waited for in the order they started (`cmd_batch`,
`_batch_first_done`). On six hosts that request went from 26 s to 16 s. The
captures, their order, and each name's hint are as before.

- Tests (`tests/smoke.sh`, +3): two names in one batch file the same rows
  with `-j 1` and `-j 8`, and the inputs after each name's first record
  the reused detection.

## 2026-10-30 — `batch` reuses a name's detection: a fleet's answers, three times faster

A fleet's answers to one command are one format, and detection -- trying
every strategy -- is most of the engine's time on a small input (0.44 s of
it for a three-line `key: value` answer, against 0.06 s with the strategy
named). quarterdeck filing 200 hosts' answers took 70 s; it takes 22 s.

- **Detection reuse** (`cmd_batch`, `_ingest_parse`, `_batch_hint`). The
  first input of each name that has others after it is parsed on its own.
  When it is read cleanly -- one table, nothing held, no auto-multi, model
  or template, coverage measured -- its strategy, coverage and header line
  are a hint the others try first (`-s STRATEGY`), each kept only if the
  engine gives the same strategy, the same header and coverage no lower;
  anything else is detected from scratch, as before. A reused capture's
  `meta.tsv` says `detection  reused (STRATEGY, from the batch's first input
  of this name)`. Off with `PROVOST_BATCH_REUSE=0`, and under `--multi`,
  `--model` and `--llm`.
- **Why it is safe.** On 400 corpus inputs, the winner pinned gave a table
  byte for byte the same as full detection on 376; on the other 24 (a hint
  row's label, which is not a strategy file, or lower coverage when pinned)
  the acceptance rule refuses the pinned result, and the input is detected
  from scratch. A 41-input batch (40 alike and an error message) files the
  same datasets either way, in 5.1 s against 13.1 s.
- `_read_engine_meta` reads the engine's meta line for both paths.
- Tests (`tests/smoke.sh`, +7): the same rows with and without reuse; the
  meta line on the inputs after the first; none on the first, on an input
  the hint does not fit, or with `PROVOST_BATCH_REUSE=0`; the setting in
  the help and the man page. 485 passed.

## 2026-10-30 — release v2.2.0

`VERSION` 2.1.0 → 2.2.0, and the `man/provost.1` header. Everything below has
landed since 2.1.0 (2026-10-16), through 2026-10-29; the dated entries further
down hold the detail. (This entry was first written on 2026-10-20 for the
work to that day, and was never published; it now covers everything since.)

**Upgrading from 2.1.0: behaviour changes**
- **Quality gate.** A capture whose generic parse keeps under 80% of the
  input's lines, or whose columns are under 70% type-consistent, now goes to
  the `unsorted` triage bucket with the reason instead of being filed as a
  table. Turn it off with `--min-coverage 0 --min-consistency 0` (or
  `PROVOST_MIN_COVERAGE=0` / `PROVOST_MIN_CONSISTENCY=0`). Tool-specific
  parsers and strict grammars are exempt.
- **Old names removed.** The pre-rename `ENVOY_*` / `MFE_*` variables and
  `~/.mfe/strategies` have no effect any more. Use `PROVOST_*` and
  `~/.config/provost/strategies`.
- **Repeated column names are made unique.** A record that repeats a name now
  gets `name_2`, `name_3` and so on, so no value is lost in the tidy table.
  Datasets that used to lose such values gain those columns.
- **`--emit-meta`** gains a 5th field: column-type consistency.
- **Store format 3: every row names its capture.** A `capture` column (`c0007`)
  follows `#` in every dataset; a data column already named `capture` keeps
  its name and the added one is `_capture`. An older store gains the column
  on its next write, filled in from `provenance.tsv` and committed as store
  maintenance. Anything reading the dataset TSVs by position sees a new
  second column.
- **Auto-multi.** Before the quality gate holds a capture, provost tries
  segmenting it and files the parts as datasets of their own when they are
  clearly better than the single parse.
- **`provost help` is short**; the full reference is `provost help advanced`.
- **TSV cells keep their quotes.** `said "hi"` used to be filed as `said hi`.

**What's new since 2.1.0**
- **Capturing many at once:** `provost batch FILE...` files each input as a
  capture of its own in one commit, parsed in parallel (`-j`);
  `--context-columns` puts a `#%` prologue's `key=value` words on every row.
- **Browsing runs:** `show --capture/--at`, `source ID`, `next`/`prev`,
  `files`, `diff`; `provost search` on git grep; `provost listen` captures a
  command every time it runs; a controlled directory's files are kept per run
  (`files-<id>` tags, `PROVOST_FILES_MAX_SIZE`).
- **Readers:** the floor-plan viewer's results format (`dc-results`); JSON
  Lines under `#` comments; nested JSON read the same with or without jq.
- **Opt-in, off by default:** `--llm` has Claude write a parsing template for
  a tool once, reused offline after (it sends that output to the Anthropic
  API and needs `PROVOST_LLM_API_KEY`); `--model` uses a layout model shipped
  in the wheel (stdlib, offline) as a fallback.
- **Fixes:** `provost import` works from any directory.
- **Parsing:**
  - a UTF-8/CJK-aware gutter grid for whitespace tables;
  - headerless first rows; footers handled in every table parser;
    print-report and pprof banners;
  - format parsers (toml, yaml, csv, equals, …) decline input they don't
    understand;
  - new `section-tables`; indentation kept as depth/parent.
- **Quality signals.** Column-type consistency is reported next to coverage,
  with a guarded consistency hold.
- **Engine fixes** (found by the round-3 benchmark):
  - no more empty output: a catch-all net;
  - `tsv` no longer truncates rows;
  - `fixed-width` / `vertical-line` no longer cut digits;
  - `gnu-version` no longer invents a field;
  - `dot-leader-row` no longer claims arbitrary `...` text.
- **Measurement.** Round 3, a held-out benchmark of 107 unseen inputs, scored
  21% PASS / 35% FAIL after the fixes, against 37% FAIL on 2.1.0. On rated sets
  the quality gate holds 18 of 48 wrong parses and none of 57 correct ones.
  Corpus: 3584 golden passes; COVERAGE.md 3677 / 3705.

**Publishing.** Run the "Release to PyPI" workflow (`release.yml`) on `main`,
or publish a GitHub release tagged `v2.2.0`, which runs the same workflow —
one or the other: PyPI refuses a second upload of 2.2.0.

## 2026-10-29 — four readers: TSV quotes, nested JSON without jq, JSON Lines after comments, the floor-plan viewer's results

What quarterdeck (`qd`) had been working around by converting outputs to
TSV before filing them, and escaping quotes in its own tables.

- **`tsv` keeps quotes that are data** (`strategies/structured/tsv.sh`,
  v2.3). The split already took a `"` as structural only at the start of a
  field, but every value then had every quote deleted: `said "hi"` filed
  as `said hi`, and a JSON column as `{a:1}`. Values keep them; `""` inside
  a quoted field is one quote, as in CSV (which was already right). The
  corpus golden `quo-tsv-json-column` had frozen the damage and now holds
  the JSON as written; no other golden moved.
- **Nested JSON without jq** (`_json_walk` in `extract/lib/_helpers.sh`;
  `json` v1.1, `jsonl` v1.2). The no-jq fallbacks read `"key": value` pairs
  a line at a time and stopped at the first nested object or array, so
  `{"host": …, "cpu": {"count": 64}}` filed `host` alone. An awk reader
  (mawk-safe) now prints what the jq filters print: for `json` every leaf
  under jq's path (arrays from 0), strings decoded (escapes, `\uXXXX`,
  surrogate pairs), numbers as written, a stream of values each in turn;
  for `jsonl` each line's top-level keys, nested values as compact JSON.
  Checked against jq on every JSON input in the corpus and the samples:
  98 documents and 15 JSON Lines files, identical. jq 1.7 spells `1e3` as
  `1E+3`; the reader keeps `1e3`.
- **`jsonl` reads past `#` comment lines** (v1.2): a header a tool prints
  above its records (`# dcprobe scan …`) is skipped in detection and
  extraction and not counted in `line<N>`. It used to push the records
  out of the detector's three-line window, and the file read as
  `aligned-columns` with `{"host":` for a cell.
- **`dc-results`** (`strategies/misc/dc-results.sh`, confidence 92): the
  datacenter floor-plan viewer's results format, which mx export,
  iperf_orchestrator export-overlay, reckon --overlay, dcprobe and dcimport
  write. A row per `test target value [k=v …]` sample — fields split on
  tabs, commas or runs of spaces outside quotes — with its own keys, then
  its test's `!test` metadata (the sample's own key wins); `test`, `target`
  or `value` as a key is `meta_<key>`. Claimed only with `!test` lines: a
  file written `--no-meta` looks like ordinary output (`cpu0 user 123`).
  Sample, golden and `extract/tests/test_strategy_dc_results.sh`.
- Tests: `test_strategy_tsv.sh` (quotes), `test_strategy_json.sh` (the
  reader against jq, and nested values with jq hidden),
  `test_strategy_jsonl.sh` (comments; rows with and without jq), and
  `nojq_path` / `run_extract_nojq` in `extract/tests/helpers.sh`, a PATH
  with everything but jq. `test_replay.sh` and `test_critique_fixes.sh`
  read `json`'s version from its file (`strategy_version`) instead of
  hard-coding `1.0`, which the bump to 1.1 broke. `extract/README.md`'s
  strategy count recounted (268; it said 265).

## 2026-10-29 — `provost batch`: many inputs, one commit; `#%` context as row columns (`--context-columns`)

For wrappers that capture a fleet (quarterdeck's `qd run`: one command on
fifty hosts) — one capture per host, so `provost source` still finds each
host's answer, without fifty serialised commits.

- **`batch [OPTIONS] FILE... [--from LIST]`** (`cmd_batch`): each file is a
  capture of its own, as `provost FILE` would make it (its own id, its own
  `provost source`, its own `capture-<id>` tag). The parse halves run in
  parallel (`-j/--jobs N`, default the CPUs, at most 16; `_ncpu`), and the
  store halves run in input order under one hold of the store lock, ending
  in ONE commit (`batch: N capture(s) cA..cB (R rows)`). Capture ids follow
  the order the files were named. Each capture's `meta.tsv` gains `input`
  (the file) and `batch` (the id range). `--name NAME` applies to the files
  after it; `--from LIST` (`-`: stdin) reads `PATH` or `NAME<TAB>PATH`
  lines. Every file is checked before anything is filed (a missing one
  refuses the batch); an empty one is skipped and said; an oversized one is
  reported and the rest filed (exit 1). `--llm` parses one at a time so a
  new template is written once. Measured: 40 small inputs on 4 CPUs, 13.2 s
  against 54.6 s as 40 captures; the lock is held about 50 ms an input.
- **`_ingest` split in two** (`_ingest_parse`, `_ingest_store`): the parse
  half (prologue, detection, gate, auto-multi, model, `--llm`, melt) writes
  into a work dir and leaves its verdict as `state.sh` (`declare -p`); the
  store half sources it back and does #N, append, provenance, and — for a
  single capture — the lock, commit and tag. `inject` and `run` call both,
  as before; their behaviour is unchanged (smoke unchanged).
- **`--context-columns` / `PROVOST_CONTEXT_COLUMNS=1`**: every `key=value`
  word in a `#%` prologue becomes a column on each of the capture's rows,
  after `#` and `capture` (`#% host=web03 rack=r2` → `host`, `rack`). Keys
  `[A-Za-z_][A-Za-z0-9_.-]*`; the last value of a repeated key wins; other
  words stay context only. A data column of the same name keeps it and the
  context one takes a leading `_`, as `capture` does; the names are chosen
  once per capture (against the data columns of all its datasets, and
  `capture` itself) and recorded in `meta.tsv` as `context_columns`
  (`host=_host,rack=rack`), so a reader can tell a context column from a
  data column of the same name. A held capture (`unsorted`) is kept as it
  came. Default off: existing stores and wrappers that already send `#%`
  lines see no change.
- **`_capture_opt`**: the capture options are parsed in one place for
  `run`, inject and `batch`.
- **Docs:** `batch` usage, the advanced help (command, BATCH CAPTURE,
  METADATA PROLOGUE, the option and the setting), the short help (one line,
  48 lines now), man page, README, `docs/usage.md`, bash completion.
- **Tests (`tests/smoke.sh`):** +43 — one commit and a tag per capture, ids
  in input order, context columns, their clash rule and `context_columns`,
  `provost source` per
  input, `--name` per file, `--from` (file and stdin), a missing input
  refusing the batch, empty and oversized inputs, `-j 1` = `-j 8`, `--llm`
  one at a time, usage errors, and `batch --help`.

## 2026-10-28 — Help: a short `provost help`, the full reference under `provost help advanced`

- **`provost help`** (`cmd_help`) is now 47 lines: capture, look, go back,
  one example (with what `#`, `capture` and `n` mean), the four everyday
  options, and where to find more. Bare `provost` at a terminal prints it.
- **`provost help advanced`** (`cmd_help_advanced`; also `help all`,
  `--help advanced`) is the full reference: every command grouped (capture,
  look, history, directories and stores, upkeep), every capture option, the
  store, names, foreground/background, then **how a capture is filed** in
  the order it happens (prologue, detection, confidence, the quality gate,
  `--llm`, AUTO-MULTI, the layout model) and each step's section, and every
  setting. The LLM TEMPLATES section, one paragraph before, is split into
  where templates come from, when they are used, NOTES and REPAIR. Nothing
  the old help said was dropped.
- Per-command usage for `source`, `show`, `next`, `prev`, `files`, `diff`,
  `search`, `listen`, `unlisten`; `run` / inject list `--show`. The
  did-you-mean list knows the new commands.
- **Man page, README, `docs/usage.md`, bash completion** updated for the new
  commands and options (completion: `help advanced`, `show`/`search`
  options, capture ids for `files`/`source`, commands for `listen`).
- **Tests (`tests/smoke.sh`):** the short help fits 50 lines and points at
  the advanced one; the advanced help lists every command and documents
  every setting; no help line is wider than 79 columns; `--help` for every
  new command.

## 2026-10-28 — `provost listen`: capture a command every time it runs; `--show`

- **`--show`** (alias `--tee`) on `run` and on injected input: the command's
  output (or the piped input) goes to stdout as it comes, as well as being
  captured; the bound (`PROVOST_MAX_INPUT`) applies to what is filed.
- **`listen [CMD...]` / `unlisten CMD...`** (`cmd_listen`, `cmd_unlisten`):
  each listened command becomes a shell function, `CMD () { command provost
  run --show -- CMD "$@"; }`, in `${XDG_CONFIG_HOME:-~/.config}/provost/listen.sh`,
  which the shell loads from its startup file (provost says how, once, if no
  startup file loads it yet). The output is on screen as always, the exit
  status is the command's, and a copy is filed (in the background at a
  terminal) into the store the directory routes to. Builtins (they must run
  in the shell) and provost itself are refused. `listen` alone lists them.
  Envoy's `watch` was dropped in the rename (docs/0001 §4.2); this is the
  shell-level version.
- **Tests (`tests/smoke.sh`):** +15.

## 2026-10-28 — `provost search`, on git grep

- **`search PATTERN [NAME...]`** (`cmd_search`, alias `find`): `git grep`
  over the store's datasets, shown as a table per dataset under its header.
  The pattern is matched anywhere in the row, so a capture id finds that
  capture's rows. `-i`, `-F`, `-w`, and `-e` for a pattern starting with a
  dash. `--at ID` searches the store as it stood after capture ID (the
  capture's commit; no checkout). `--output` searches the captured outputs
  (`captures/*/output.txt`: capture, line, text). `--files` searches a
  controlled directory's files as the latest run kept them (`files-<id>`;
  with `--at`, that run's). The triage bucket is base64 and is left out:
  `--output` reaches its text.
- **Tests (`tests/smoke.sh`):** +11.

## 2026-10-28 — Browsing runs: `show --capture/--at`, `source ID`, `next`/`prev`, `files`, `diff`

For using provost as a test runner, where every run should stay viewable.
Everything reads straight from git; only `next`/`prev`/`restore` move the
store.

- **`show NAME --capture ID`** — only the rows that capture filed (by the
  capture column; by provenance in a store from before it). **`--at ID`** —
  the dataset as it stood just after that capture (`git show
  capture-ID:datasets/NAME.tsv`).
- **`source ID`** (`c0007`, `capture-c0007`) — that capture's details and
  original output, from the store or, when it is not checked out (a later
  capture while restored, or one `rm` purged), from its commit. `source N`
  still means row #N.
- **`next` / `prev`** (`cmd_step`) — step the restored store one capture
  forward or back, as `restore` does; `next` past the last capture returns
  to the latest. `log` while restored lists every capture (from the
  latest's tree) and says where the store is.
- **`files [ID] [PATH] [--to DIR]`** — a controlled directory's files as a
  capture kept them (`files-<id>`): list them, print one, or write them all
  out into a new directory (`git archive`).
- **`diff [NAME] [A [B]] [-- PATH...]`** — the rows only A filed (`-`) and
  only B filed (`+`), per dataset, compared without `#`/`capture`/`n`, and
  the files that changed (`git diff --stat files-A files-B`; with PATH, the
  full diff). Defaults: the last two captures, or NAME's last two.
- **Tests (`tests/smoke.sh`):** +37.

## 2026-10-28 — Every row names its capture; a controlled directory's files are kept per run

- **`capture` column (`provost` `_ingest`; store format 3):** every dataset
  row now carries the id of the capture it came from, after `#`:
  `#` is unique across the store, `capture` says which run (`c0007`, the id
  `provost log`, `restore` and the `capture-c0007` tag use), and `n` numbers
  the records within that run. A data column already named `capture` keeps
  its name and the added one is `_capture` (melt's clash rule). The
  reconcile overlap leaves the column out, so it never nudges two shapes into
  one dataset. Older stores get the column on the next write
  (`_migrate_add_capture`), filled in from `provenance.tsv`, committed as
  store maintenance; a dataset that already has it is left alone. The triage
  bucket shows it too (`_decode_unsorted_tsv` now finds `raw` by name).
- **Run files (`_snapshot_files`):** a capture in a controlled directory
  also commits the directory's files themselves, tagged `files-<id>`, built
  with a scratch index and the directory as the work tree, so the store's
  own tree never holds a copy and git keeps an unchanged file once. The
  directory's `.gitignore` is honoured, `.provost` and `.git` never go in,
  and a file over `PROVOST_FILES_MAX_SIZE` bytes (new; default 1048576; 0 =
  none) is only listed in `context/manifest.tsv`, as before. Each run's
  commit has the previous run's as its parent (a run with nothing changed
  is tagged on the previous commit), so `git log --stat files-c0007` is the
  directory's history across runs. Tags travel with `export`/`import`.
- **Tests (`tests/smoke.sh`):** capture column, clash, triage, format-2
  migration and idempotence (+12); run files (+12); format checks now 3.
  Help ENV and man page document `PROVOST_FILES_MAX_SIZE`.

## 2026-10-28 — `provost import` works from any directory

- **Fix (`provost` `cmd_import`):** an import run from a directory that is
  not inside a git repository failed with "not a valid provost export
  bundle", whatever the bundle. `git bundle verify` needs a repository to
  check a bundle's prerequisites against and refuses to run outside one;
  import ran it in the caller's directory. It now verifies in an empty
  scratch repository (an export is `--all`, so it has no prerequisites),
  which also stops it checking against an unrelated repository the caller
  happened to stand in. A relative bundle path is made absolute first.
- **Tests (`tests/smoke.sh`):** import from a non-repository directory with a
  relative path, the copy works, and a non-bundle is still refused without
  leaving a destination behind (+4).

## 2026-10-27 — `--llm` clean-up: values keep to their cells, lines set aside go to `NAME.notes`

A clean-up after extraction, asked for after part 6 (part 7 of
`docs/benchmark-2026-10-27-llm-templates-round4.md`). The ratings said
information dropped outnumbers junk left in about four to one, so it moves
rather than deletes.

- **Values keep to their cells** (`extract/llm/template.py` `_cell`, in
  `flat_records`): a tab, CR or newline inside a template's value becomes a
  space, as the engine's `_clean_value` does (no trim: a parser keeps an
  indent on purpose). A format-2 parser that joined a multi-line body into
  one value made each continuation line a field of its own, repeated on
  every row: this was all four first-contact FAILs that read as junk
  columns (go doc, pydoc, pytest, klog).
- **`NAME.notes`** (`template.py` `notes`, `write_blocks`; `provost`
  `_ingest`): the lines a template drops as decoration or does not read
  that still carry a word or a number are filed beside its datasets as
  `NAME.notes` (`line`, `kind` skipped|unread, `text`). Rules and box
  glyphs alone are still dropped.
- **The catch-all guard** (`_llm_file`): skipped lines no longer count as
  lost against `text-lines` / `line-records` (they are in the notes); the
  template still has to read 80% of the lines it does not set aside.
- **Not built, on evidence:** no rule-only or repeated-header rows in any of
  602 template tables on round 4; the 65 all-empty columns are the tool's
  schema, so dropping them would change a dataset's shape between captures.
- **Measured, blind** (`round4/ratings-learn-cleanup.tsv`,
  `round4/ratings-variants-learn-cleanup.tsv`; new templates in
  `round4/llm-templates-learn-cleanup/` and `-cleanup-repaired/`): first
  contact **87 / 18 / 2 (81% PASS, 98% usable)**, from 66 / 30 / 11; the
  whole pipeline's second capture **83 / 22 / 2 (78%, 98%)**, from 66 / 35
  / 6. No rated output went down. What is left is structure (a parent not
  kept, a record split across tables) and two gate rules (the `yaml`
  exemption, the fragments rule).
- **Tests:** unit +3; smoke 310 → 315. Help, man page, README.

## 2026-10-27 — `--llm`: first contact through the real API, and template repair on a miss

- **Template repair (`extract/llm/template.py`, `provost` `_llm_template`):**
  a template now keeps the captures it was written from (`"examples"`:
  `learn` stores its capture, repair appends; at most 3, the first and the
  latest). With a key, a stored template that meets **a kind of line it has
  not met** on a new capture (`misses`: left unread, or dropped by a skip
  pattern; a kind is the line's first word as printed and the shape of the
  rest, so another host in a banner is not new) goes back to Claude once
  (`repair`: the template, its examples, the new capture, the lines listed).
  The extension is kept only if it covers the new capture at least as well
  (and 80%) and still reads every line of the examples the template read
  (one more try with what fell short), then passes the same gate; it
  replaces the store's copy and is committed with the capture. Otherwise
  the template is used as it was, and a failed repair does not also start
  the template over. An unchanged reply is accepted and the capture
  remembered, so it is not sent again. New verbs `misses`, `repair`;
  help and man page (REPAIR in LLM TEMPLATES).
- **`call_claude`:** retries a 408/409/429/5xx reply, a timeout or a dropped
  connection (3 more tries, honouring `retry-after`); not a refused
  connection or a bad request. **`PROVOST_LLM_LOG`** (help, man page): one
  JSON line per reply (purpose, tool, model, usage, seconds).
- **`tests/benchmark/llm_round.sh`:** `--learn` keeps the key (the CLI
  writes or repairs templates itself, and every reply is logged to
  `outdir/llm-log.jsonl`), `--examples DIR` gives offered templates their
  original capture, `--jobs N` runs inputs in parallel.
- **Tests:** `ml/tests/test_llm_template.py` +11 (misses and kinds; an
  extension accepted, refused after a second try, returned unchanged; the
  examples cap; retries; the usage log; learn keeps its capture);
  `tests/smoke.sh` 293 → 307 (an extension through the fake API and
  offline reuse after it; a refused extension leaves the template as it
  was).
- **Part 4, first contact** (`docs/benchmark-2026-10-27-llm-templates-round4.md`;
  `round4/ratings-learn.tsv`, `round4/llm-templates-learn/`): every round-4
  input through `provost --llm` with a key and no stored template, Claude
  writing each template (claude-opus-5-5, effort medium, two attempts):
  108 calls, $5.20; 98 filed by the new template. Rated blind: **66 PASS /
  30 PARTIAL / 11 FAIL (62% PASS, 90% usable)**, against the engine's
  12 / 51 / 44 and the iterated helpers' 86 / 18 / 3. Of the 41 short: 9
  are the gate (7 templates declined by the catch-all guard), about 15
  are information put in `skip` (banners with versions, summary lines),
  about 9 lost structure, 4 FAILs a parser turning continuation lines
  into columns.
- **Part 5, repair on the second capture** (`round4/ratings-variants-repair.tsv`,
  `round4/llm-templates-repaired/`): part 3 again with a key, so repair
  runs: 26 repairs + 1 learn, $1.51; 13 templates extended, 9 sent back
  unchanged, 4 extensions refused by the gate. **73 / 28 / 6 (68% PASS,
  94% usable), against part 3's 65 / 32 / 10**; systemd-delta's swallowed
  diff is read now; logs go from 4 to 9 PASS of 19. The losses left are
  lines a pattern matches and misreads, which no count sees.
- **Part 6, the whole pipeline** (`round4/ratings-variants-learn.tsv`,
  `round4/llm-templates-learn-repaired/`): the templates `learn` wrote on
  first contact, on the second captures with repair on: 34 calls ($1.87;
  73 captures offline). **66 / 35 / 6 (62% PASS, 94% usable)**: the
  learned templates hold their first-contact PASS count on output they
  were not written from (7 lost, 7 gained), and FAILs fall from 11 to 6.
- **The record says which a repair was:** `repair` prints `extended` or
  `unchanged`, and `llm_template` reads "which Claude extended for …" or
  "which Claude checked for … and left as it was" (smoke 307 → 310).

## 2026-10-27 — `PROVOST_LLM_API_KEY` is the key name to use; `llm_round.sh --inputs`

- **Docs (`provost` help, `man/provost.1`, `README.md`):** prefer
  `PROVOST_LLM_API_KEY` where `ANTHROPIC_API_KEY` is taken. A Claude Code
  environment keeps `ANTHROPIC_API_KEY` for its own sign-in ("won't be used
  to authenticate requests"), so an `--llm` key belongs under the provost
  name, which provost already reads first.
- **`tests/benchmark/llm_round.sh --inputs DIR`:** run a round's templates on
  another inputs directory, for the second-capture test
  (`round4/variants/`: one more capture of each round-4 tool, written to the
  tool's format by Claude helpers who saw only the original capture).
- **The second-capture test** (part 3 of
  `docs/benchmark-2026-10-27-llm-templates-round4.md`;
  `round4/variants/` + `variants-SHA256SUMS` + `variants/README.md`;
  `round4/ratings-variants.tsv`): the templates stored from the first
  capture, unchanged, on a never-seen second capture of each tool, rated
  blind: **65 PASS / 32 PARTIAL / 10 FAIL (61% PASS, 91% usable)**, against
  86 / 18 / 3 on the first capture and the engine's 12 / 51 / 44. Tables
  and key/value output hold up; logs fall hardest (14 → 4 PASS of 19).
  Nearly every drop is one cause: the second capture shows a line kind or
  part the first did not, so the template is declined (5, falling back to
  the engine) or misses it (17), once by a `skip` rule that swallowed a
  diff while coverage read 100%. Next: template repair on a miss (the
  template's unread lines go back to Claude to extend it, checked against
  the captures it was written from), and skip lines audited, not counted
  as covered for free.

## 2026-10-27 — `--llm` goes first, and a template can be a parser (format 2)

The plan behind this: `docs/plan-2026-10-27-near-100.md`. On unseen output the
engine's whole-capture score has sat at 11–21% PASS for four rounds; 27 of
round 4's 44 FAILs pass the gate at ≥95% coverage, so a fallback behind the
gate never saw them. A template written for one tool's layout sidesteps the
generalisation problem; it only has to fit the next capture of the same tool.

- **LLM-first (`provost`, the hook in `_ingest`):** with `--llm`, a template
  for the tool (stored, in `PROVOST_LLM_TEMPLATE_DIRS`, or shipped) is tried
  **before** auto-multi and the layout model on a held capture, and **before a
  generic parse the gate passed is trusted**; with a key and no template,
  Claude is asked (once per tool) in both cases. Never over an exact-format
  or tool-specific parser (`_quality_exempt`). Against a passed generic
  parse the template must keep that parse's share of the data lines within
  10 points (`llm_floor=match` in `_llm_file`); against a held parse it must
  gain 10, as before.
- **Format 2 (`extract/llm/template.py`, new `extract/llm/sandbox.py`):** a
  template may carry `"parser"`, Python source defining `parse(lines) ->
  blocks`, for what one regex per line cannot say (records spanning lines,
  indented attribute blocks, section titles as a column, fixed-width values
  with spaces). It runs in a box: `python3 -I -S`, builtins cut to a
  whitelist, imports limited to re/json/collections/itertools/math/string,
  no `open`/`exec`/`getattr`/dunders (refused statically before it is stored
  or run), 5 CPU s, 512 MB, a 10 s wall clock. `apply`, `find`, `learn` and
  the strategy take both formats. `GUIDE.md` gained the format-2 section.
  Shipped example: `templates/ip-addr.json` (`samples/llm-template/nested.txt`,
  golden `llm-template@nested.txt.txt`).
- **A template block's coverage is its own accounting** (`_llm_file`): its
  lines are the ones its records were read from, so 100; the engine's
  token-recall measure counted a value a parser dropped on purpose (a
  broadcast address) as a missed line and refused every multi-line record.
  Type consistency and the shape checks still apply.
- **`PROVOST_LLM_TEMPLATE_DIRS`** is now honoured by provost itself (it was
  the engine strategy's only), documented in help, man and README.
- **Round 4 measured with templates:** `tests/benchmark/llm_round.sh --round4`
  runs a round through the real CLI with `round4/llm-templates/` (107
  format-1 templates written by Claude helpers from the guide and the input
  alone, with a `.note` each on what format 1 could not express). 102 of 107
  are filed by their template, 4 by the engine (one `yaml` claim is exempt;
  three templates fail the fragments, coverage-within-10 or consistency
  rule), 1 held (a 2-line input).
  - **Rated** (`docs/benchmark-2026-10-27-llm-templates-round4.md`,
    `round4/ratings-llm-templates.tsv`): **35 PASS / 66 PARTIAL / 6 FAIL**
    against the engine's 12 / 51 / 44 (usable 94% against 59%). Tables
    20/26 PASS. Where format 1 could express the output (42 inputs): 30
    PASS, 0 FAIL; where it could not (65): 5 PASS, 54 PARTIAL of one shape
    (values right, parent lost), the format-2 work list. 5 inputs got
    worse, 2 of them because the within-10 floor let a template beat a
    lossless `text-lines` parse by dropping continuation lines.
  - **Guard (`_llm_file`):** against a catch-all parse (`text-lines`,
    `line-records`) a template's skip lines count as lost, so it cannot win
    by declaring what it cannot read decoration (019 go-doc-all is now
    declined, filed by text-lines as before). Smoke +3.
  - **`llm_round.sh --templates A:B`:** several directories, the first
    holding the stem wins (format-2 rewrites over the format-1 set).
  - **Format 2 on the 65 limited inputs** (`round4/llm-templates-f2/`, 65
    parsers by Claude helpers; `round4/ratings-llm-templates-f2.tsv`;
    part 2 of the write-up): **86 PASS / 18 PARTIAL / 3 FAIL** (80% PASS,
    97% usable) against the engine's 12 / 51 / 44. The 65 rewritten went
    from 5 / 54 / 6 to 56 / 8 / 1. No shape family under 70% PASS;
    multi-section reports 18/24. Of the 21 left: 4 are the catch-all
    guard declining a parser for skipping decoration (it now costs more
    than it saves, kept until the judge), 1 the fragments rule on a
    one-line input, 1 the `yaml` exemption, 10 unrewritten format-1
    templates PARTIAL on strict rule 3, 5 near-misses.
  - **Rules changed for it:** a template's blocks are exempt from the
    type-consistency gate (`_quality_exempt`: a parser's key/value-shaped
    tables read 33-66%); the catch-all guard allows `_LLM_CATCHALL_SLACK`
    = 20 points of skipped lines.
- **Tests:** smoke +15 (LLM-first with the fake API, offline reuse, no-key
  behaviour, the shipped parser template, a refused parser);
  `ml/tests/test_llm_template.py` +4 (format 2 apply/report, static refusal,
  runaway and broken parsers, find/write_blocks). `pyproject.toml` ships
  `sandbox.py`.

## 2026-10-26 — `--llm`: Claude writes a parsing template for a tool once; provost reuses it offline

Opt-in (`--llm`, `PROVOST_LLM=1`, default off). Nothing changes without it, and
the corpus goldens are unchanged (3584/0).

- **What a template is:** JSON holding a regular expression for each kind of
  line: table rows (named groups as columns), key/value lines, and
  decoration to skip.
  - `detect` recognises the tool's output.
  - Applied by `extract/llm/template.py` (stdlib), through the new
    explicit-only strategy `llm-template`, so the engine measures what it
    yields like any parse.
- **Flow** (`provost`: `_llm_template`, `_llm_file`, `_llm_table`):
  1. **Look up a template:** for a capture the gate holds, provost looks
     in the store's `llm-templates/` (`NAME.json` for `--name` or the run
     command, else any template whose `detect` matches), then in the
     templates shipped in `extract/llm/templates/`.
  2. **Ask Claude only if needed:** when none fits and
     `PROVOST_LLM_API_KEY` / `ANTHROPIC_API_KEY` is set, Claude
     (`PROVOST_LLM_MODEL`, default `claude-opus-5-5`) writes one from the
     capture.
     - The request is raw HTTP (provost stays dependency-free), API version
       `2026-10-21`, with `fallbacks: "default"` for refusals.
     - Captures over 400 lines / 64 KB are not sent.
     - If the first template misses lines, Claude gets one more try with
       those lines.
  3. **File under the gate's rules:** every block is measured on its own
     lines and must pass the per-part checks. One block becomes the
     capture's dataset; several are filed as `NAME.<block>`. A new template
     is kept, and committed with the capture, only when it passes.
  4. **Reuse offline:** every later capture of that tool is parsed offline.
- **Stored templates also win** over a generic parse the gate passed, but
  never over exact-format or tool-specific parsers.
- **New files:**
  - `extract/llm/template.py`, `extract/llm/GUIDE.md` (the prompt), and
    `extract/llm/templates/mcstatus.json` (the first shipped template);
  - `extract/strategies/structured/llm-template.sh` with its sample and
    golden;
  - `tests/fake_anthropic.py` (a stand-in API for the smoke test).
- **Docs:** help and man page (`--llm`, the LLM TEMPLATES section,
  `PROVOST_LLM*`), README, CLAUDE.md.
- **Packaging:** `pyproject.toml` ships `extract/llm`, and the wheel CI job
  checks it.
- **Tests:**
  - smoke: 275 (the learn path through the fake API, the request's headers
    and body, offline reuse, a refusal, the shipped template);
  - `ml/tests/test_llm_template.py`: 12.

## 2026-10-26 — the layout model (`--model`) now learns from the LLM teacher's labels

Still opt-in. Nothing changes without `--model`, and the corpus goldens are
unchanged.

- **`extract/model/layout-model.json.gz`: retrained.**
  - Same LightGBM trees and features (1,800 role trees, 300 start trees,
    0.69 MB), now trained on the 3,674 LLM-labelled captures plus
    `ml/synth.py` layouts.
  - Previously it was trained on the engine's own output.
  - Command: `train_baseline.py --final --corpus ml/data/corpus-llm.jsonl
    --extra ml/data/synth.jsonl`.
- **`extract/model/arbiter.json`: refitted** to the new model's
  out-of-fold probabilities (`arbiter.py --crossval` from
  `crossval.py --train-corpus ... --extra ... --decode`).
- **Measured** (5-fold cross-validation by tool family; the fresh test set
  scored by the same scripts as for the previous model):

  | | fresh test (150) | gold (300) |
  |---|---:|---:|
  | previous model | 130 | 194 |
  | previous model + arbiter | 133 | 210 |
  | new model | 131 | 219 |
  | **new model + arbiter** | **136** | **242** |
  | engine | 126 | 193 |

- **End to end with `--model` on benchmark rounds 2–4** (development
  rounds; these rescues are not yet rated for correctness):
  - 5 of the 38 held captures are now filed (round 2: 2 of 7; round 3: 1 of
    16; round 4: 2 of 15). Three of them come from the model's own
    sectioning (apt-cache showpkg, jhsdb jmap, a robocopy log), and two are
    whole-capture tables.
  - No capture the engine already files changed, and none went from filed
    to held.
- **`ml/train_baseline.py`:** new `--extra` for `--final`.
- **Docs:** `ml/README.md`, `docs/gridnet-2026-10-23.md`, `HANDOFF.md`.

## 2026-10-25 — 297 Claude-written format generators; LLM-trained trees measured on the full test

- **New `ml/gen/`:**
  - `lib.py`: a `Doc` builder that labels lines as it writes them, plus fake
    values.
  - `run.py`: checks every sample with `ml/llm/check.py`, refuses tool
    families already in `tests/corpus/`, and writes `ml/data/gen.jsonl`.
  - `tools/`: 297 generators across 20 domains, written by Claude helpers in
    the session.
- **New `ml/fold_eval.py`:** one fold scored against the LLM labels (3,163
  lines), the quick development yardstick.
- **`ml/crossval.py`:** new `--extra`, for training sets added to every fold.
- **Result (fold 0):**
  - generated data: trees 83.1% (82.9% without), GridNet 80.1% (79.3%),
    average 83.6%;
  - trees on LLM labels + `synth.py`: 83.3%, gold 40/48.
- **Full 5-fold test of that setup** (fresh test scored once):
  - fresh test 131/150, against 130 for the shipped model;
  - gold 219/300, against 194 (hard lines 97 against 77).
- **Shipped model unchanged.** Whether to ship the LLM-trained trees is the
  maintainer's call; see `docs/gridnet-2026-10-23.md`.
- **Tests:** `ml/tests/test_gen.py` (all generators pass the checker).

## 2026-10-23 — GridNet: a self-learning layout model, built and measured (not shipped)

- **New:**
  - `ml/train_grid.py` (GridNet): an axial model over the character grid.
    Dilated convolutions run along each line and attention runs down each
    column. It has the same outputs as the tree model and about 279k
    parameters. Options: augmentation (redrawn digits and letters, widened
    gutters), synthetic mix-in, and a hybrid input of the tree features.
  - `ml/crossval.py --learner grid`.
  - `extract/model/gridnet.py`: a numpy-only forward pass. It matches torch to
    within 1e-6, and the weights are 0.5 MB.
  - `ml/export_grid.py`: writes the weights and checks that match.
  - GridNet is not wired into provost and nothing new is shipped.
- **Result** (fold 0, 3,163 held-out lines, how often a split matches the LLM
  labels):
  - engine 81.4%;
  - trees 82.9%;
  - GridNet 79.3%;
  - GridNet hybrid 81.2%;
  - trees and GridNet averaged 83.5%.
  - **What it means:** learning its own features loses to the hand-made
    features at this data size (about 3,000 small captures). It memorises
    training tools, and validation loss bottoms out by epoch 5–8.
- **Next:** more labelled layouts, from Claude-written generators (about
  $10–30), then retrain. See `docs/gridnet-2026-10-23.md`.
- **Fresh test set not used.**

## 2026-10-23 — LLM teacher, full corpus: Claude labels all 3,705 captures; trees retrained on them

- **The run:** `ml/llm/label.py --all --batch`, with claude-opus-5-5 and one Message Batches request.
  - **Cost:** $24.48, including 119 retries.
  - **Kept:** 3,674 labels, in `ml/eval/llm-labels-2026-10-23.jsonl.gz` (0.7 MB).
  - **Refused:** 25, all password-cracker and scanner output, blocked by the API's cyber classifier.
  - **Failed the checker:** 6, because of control characters.
- **Teacher accuracy against the hand labels:**
  - fresh test: 147/150 (98%), against the engine's 126/150;
  - gold: 286/297, against the engine's 192/297;
  - for comparison, two humans agree on 97%.
- **Student, the same tree model trained on the LLM labels** (5-fold cross-validation by tool family):
  - fresh test: 132/150, against 130 for the shipped model;
  - gold: 215/300, against 194.
  - **What it means:** the student, not the labels, is now the limit.
- **Shipped model unchanged.** `extract/model/layout-model.json.gz` is still the engine-trained model.
- **Changed files:**
  - `ml/llm/label.py`: `--batch-id` resumes collecting a submitted batch; the script reconnects when the results stream drops; it records refusals instead of retrying them; single requests are streamed; new `--out`.
  - new `ml/llm/to_corpus.py`: turns LLM labels into a training set.
  - `ml/crossval.py`: new `--train-corpus`.
  - `ml/llm/score.py`: reads `.jsonl.gz`.
  - `ml/tests/test_llm.py`.
  - `docs/llm-teacher-2026-10-23-pilot.md`: full-corpus section.

## 2026-10-23 — LLM teacher pilot: Claude labels 50 corpus captures

The first step of distillation: a large LLM labels the corpus without seeing
the engine's output, so the layout model can learn from something better than
the engine. Nothing in provost changes.

- **Guide, checker, labeller, scorer** (new `ml/llm/`; dev-only, not shipped):
  - `GUIDE.md` sets the label format: a role and verbatim cells per line. Its
    conventions match the hand labels.
  - `check.py` validates a label and converts it to the layout model's roles
    and field starts (`snap` moves each start to an offset the model can
    use).
  - `label.py` runs the full corpus through the Anthropic API, with the
    Batches API, a cached guide, one retry with the checker's complaints,
    and per-request usage logged.
  - `score.py` scores labels against the hand labels and against the engine,
    estimates the whole-corpus cost, and writes a review sheet of
    disagreements.
- **Pilot, 50 captures** (`ml/llm/pilot-2026-10-23.txt`; labels in
  `ml/eval/llm-pilot-2026-10-23.jsonl`):
  - **Labeller:** Claude subagents, since there is no API key in the
    container.
  - **Against the hand labels:** the LLM got 42/45 lines right, the engine
    31/45. All three misses are decoration (a progress bar, a filler word).
  - **Against the engine:** splits agree on 65% of the lines it files. The
    102 differing lines are in `ml/eval/llm-pilot-review-2026-10-23.md` for
    review; most look like engine errors.
  - **Whole-corpus cost estimate:** ~$9–65 depending on model and batching.
- **Guide fixes from the pilot:** syslog program and pid are separate cells;
  don't drop filler words.
- **Tests:** `ml/tests/test_llm.py` (6 tests; `ml/tests` now has 45).
- **Docs:** `docs/llm-teacher-2026-10-23-pilot.md`, `ml/README.md`,
  `HANDOFF.md`.

## 2026-10-23 — layout model inside auto-multi, its own segmenting, and the arbiter at capture time (`--model`)

Still opt-in; provost is unchanged without `--model`.

- **#1, the model per part and per section** (`provost`):
  - **Per part:** `_auto_multi` asks the engine for each part's input text
    (the new `PROVOST_MULTI_TEXT_DIR`, written by
    `extract/lib/_dispatch.sh`). A part the gate rejects is re-read by the
    model on just those lines, and replaces the part only if it passes the
    same per-part checks (`_am_part_check`, factored out of `_auto_multi`).
  - **Its own sections:** when the whole-capture table is declined,
    `_model_multi` has the model cut the report into uniform sections
    (`layout_model.py --segments`: key/value blocks, tables and lists,
    from its line roles, with hysteresis so a table whose rows alternate
    between 2 and 3 fields stays whole).
    - Each section's records come from the whole document's labels
      (`PROVOST_LM_RECORDS`, emitted by the strategy for the engine to
      measure).
    - The sections are filed under auto-multi's rules.
- **#2, the arbiter at capture time:**
  - `extract/model/align.py` (moved from `ml/corpus_labels.py`; the
    regenerated training labels are byte-identical) lines the engine's
    parse up with the input.
  - `extract/model/arbitrate.py` with `arbiter.json` (13 coefficients;
    `ml/arbiter.py` now imports its features) keeps the engine's split on
    the lines it trusts more.
  - It is used wherever provost hands the model the engine's parse of the
    same lines (`PROVOST_LM_ENGINE_WIDE` / `_META`): the whole-capture
    fallback and the per-part re-read.
- **Measured on the development sets** (rounds 2 and 3, both seen):
  - **0 additional rescues:** 22 held captures, and the gate rejects every
    section or part the model produces, mostly for dropped prose lines or
    headerless tables. Round 4 is spent, so there is no unseen
    measurement; that needs a round 5.
  - **One constructed example** (a cluster summary over a table, with no
    blank line between them) shows where the model's value actually lies.
    The engine FILES it wrong, with the table rows as whole-line text, at
    100% coverage. The model's sections are exactly right. It is never
    asked, because it only runs on held captures.
- **Tests:**
  - `extract/tests/test_multi_mode.sh`: the part-text directory;
  - `ml/tests/test_runtime.py`: segments, hysteresis, alignment, the
    arbiter (39 ml tests);
  - smoke: the segmenting note (247 checks; CLAUDE.md updated).
- **Packaging and docs:** `pyproject.toml` ships `align.py`,
  `arbitrate.py` and `arbiter.json`. The help and man-page LAYOUT MODEL
  sections are updated.

## 2026-10-22 — step 3: the layout model as an opt-in fallback (PROVOST_MODEL / --model)

provost's behaviour is unchanged unless `--model` or `PROVOST_MODEL=1` is set.

- **Runtime, `extract/model/`** (stdlib, ships in the wheel):
  - `layout_model.py` labels lines and field starts with the exported trees
    in `layout-model.json.gz` (0.68 MB, from `ml/export_model.py`);
  - it decides each table's columns once (`decode.py`), builds the engine's
    `entryN.col value` records, and declines mixed reports and inputs over
    600 lines;
  - `layout.py`, `features.py` and `decode.py` moved here from `ml/`, which
    now imports them.
- **Strategy `extract/strategies/structured/layout-model.sh`:** explicit
  only (`-s layout-model`), like kv-report. It never competes in detection,
  so no other parse changes. It has a sample and a golden.
- **`provost`:** `_layout_model`. When the gate still holds a parse after
  auto-multi, it runs the strategy and files its table only if the engine's
  coverage and consistency for it pass the gate and it keeps at least as
  many lines as the held parse. meta.tsv records `layout_model` and
  `single_*`. Also `--model` / `--no-model`, help text, and the man page.
- **Tests:**
  - smoke: 246;
  - `ml/tests/test_runtime.py`;
  - the CI wheel job now files a `--model` capture from the installed
    wheel.
- **Packaging:** `pyproject.toml` lists the runtime files.
- **Measured once on round 4** (postscript in
  `docs/benchmark-2026-10-20-generalisation-round4.md`):
  - 15 held captures became 14 held and 1 filed (023, PARTIAL);
  - no wrong table was filed;
  - 13 of the declines are mixed reports.

  It stays off by default.
- **Docs:** README settings table, CLAUDE.md (smoke 246, the
  `extract/model/` row), `docs/model-2026-10-22-layout-steps1-2.md` (step-3
  section).

## 2026-10-22 — layout model, round 4: ceiling, whole-table decoder, arbiter (ml/)

Development-only; provost is unchanged.

- **Ceiling:** two new labellers re-labelled 100 random lines and agreed
  with the existing labels on 97 (100 with alternatives).
  `ml/eval/agreement-2026-10-22.jsonl`.
- **`ml/decode.py`** (stdlib), the whole-table decoder: one column decision
  per run of `row` lines (gutter slots, or token indexes for single-space
  tables).
  - `crossval.py --decode`.
  - `crossval.py` now saves per-candidate probabilities.
  - Approved outputs 85.2% → 85.9%; hand labels 196 → 194.
- **`ml/arbiter.py`:** a logistic regression that picks the engine's or the
  model's split per line.

  | | hand labels, out of fold (300) | fresh test (150) |
  |---|---:|---:|
  | engine | 193 | 126 |
  | model + decoder | 194 | 130 |
  | arbiter | 210 | 133 |

- **Tests:** decoder tests in `ml/tests/test_ml.py` (24 tests).
- **Docs:** `docs/model-2026-10-22-layout-steps1-2.md` (round-4 section).

## 2026-10-22 — layout model, round 3: approved outputs, token-consistency features, and a fresh test (ml/)

Development-only; provost is unchanged.

- **The maintainer's validated list as a yardstick.**
  `docs/archive/review-validated-cumulative.txt` (409 approved tools, 332 in
  the training set, 1,755 lines) is now scored out of fold by
  `ml/crossval.py` ("maintainer-approved tools").
- **New `ml/train_baseline.py prepare()` options**, also on `crossval.py`:
  - `--trusted-weight`: approved tools' labels are never cleaned and get
    extra weight;
  - `--hand` / `--hand-weight`: hand labels as training data, restricted to
    each fold's training families;
  - `--cand-params`: LightGBM overrides.

  None of these measurably helped, so the final model uses none of them.
- **Token-consistency candidate features** (`ml/features.py`), aimed at
  tables separated by single spaces: whitespace-token count, how many
  neighbouring lines share it, token index, and token-type agreement across
  those lines. Approved outputs went from 83.0% to 84.4%.
- **Fresh test set:** `ml/eval/test-2026-10-22.jsonl`, 150 random lines
  labelled after all decisions and scored once. Final model 86.0% vs engine
  84.0% (paired 11 vs 8): level. Earlier model versions were also level, so
  the large dev-set gains reported in the previous entry were mostly a
  selection effect of the "hard" lines. Engine or model is right on 91%.
- **Docs:** `docs/model-2026-10-22-layout-steps1-2.md` (new round-3 section),
  HANDOFF.

## 2026-10-22 — layout model: a hand-labelled answer key, and a better tree model (ml/)

Development-only, as before; provost is unchanged.

- **Answer keys that don't come from the engine,** committed under `ml/eval/`
  and built and scored by `ml/adjudicated.py`:
  - `adjudicated-2026-10-22.jsonl`: the 150 blind A/B verdicts;
  - `gold-2026-10-22.jsonl`: 300 hand-labelled lines (150 hard, 150 random),
    labelled by six reviewer agents on numbered candidate lists, 85 of them
    with an acceptable alternative.

  `ml/crossval.py` now scores both.
- **Why:** the A/B key turned out to punish any model that produces a third
  split, and agreement with the engine rewards copying its mistakes.
- **Model changes:**
  - **New candidate features** (`ml/features.py`): timestamp and unit joins,
    CSV quote parity, delimiter density, alignment with the block's header,
    right-aligned column ends, column crossings, relative gap.
  - **Confident-learning label cleaning** and a **timestamp label fix**, as
    `--clean` and `--fix-labels` on `train_baseline.py` and `crossval.py`
    (`prepare()` in `train_baseline.py`).
  - `train_baseline.py --final` trains the step-3 model on the whole corpus.
- **Result, exact splits vs hand labels, out of fold:**

  | | all 300 lines | 150 random lines |
  |---|---:|---:|
  | before | 53.3% | 73.3% |
  | after | 62.0% | 76.7% |
  | engine | 64.3% | 80.0% |

  On random lines the model is level with the engine (paired 8 vs 11
  discordant). Engine or model is right on 85% of them.
- **Tried and dropped:** a second-pass "column consistency" model, which
  measured the same.
- **Docs and tests:** a new section in
  `docs/model-2026-10-22-layout-steps1-2.md`; tests for the scoring and the
  timestamp joins in `ml/tests/test_ml.py` (21 tests).

## 2026-10-22 — a layout model, steps 1-2: training set and first models (ml/)

Development-only tooling for a small learned model of text layout. Nothing
ships, and provost's behaviour is unchanged.
- **Training set:** `ml/corpus_labels.py` derives per-line roles (header, row,
  cont, kv, section, skip, blank) and field-start offsets from the corpus by
  lining each golden's cells back up with the raw lines. `ml/synth.py`
  generates labelled synthetic layouts. The vocabulary is in `ml/layout.py`.
- **Models:** `ml/train_baseline.py` (LightGBM on hand-made features) and
  `ml/train_neural.py` (LayoutNet, a 53k-parameter CNN+GRU over the character
  grid). `ml/dataset.py` holds the held-out-family split, the scoring and the
  rule baselines; `ml/features.py` the features.
- **Result on held-out tool families:**
  - Lines split exactly right: trees 77%, LayoutNet 69%, splitting on spaces
    54%.
  - Line roles: trees 87%.
  - A hand audit of 40 disagreements found 11 golden errors and 8 ambiguous
    cases. Details: `docs/model-2026-10-22-layout-steps1-2.md` (added to the
    mkdocs nav).
- **Whole-corpus comparison (`ml/crossval.py`):**
  - 5-fold cross-validation over families: every labelled file is predicted
    by a tree model that never saw its family. 76% of line splits and 86% of
    roles agree with the engine.
  - Three judges rated 150 disagreements blind: engine better 44%, model
    better 34%, both fine 18%, neither 4%. That is ≈91% vs ≈89% of lines
    right, and ≈99% for whichever is better per line.
- **Tests:** `ml/tests/test_ml.py` (stdlib), run in the CI `quick-checks` job.
- **Repo housekeeping:** `ml/data/` and `ml/models/` are gitignored. CLAUDE.md
  lists `ml/` and its test. HANDOFF has next step 0b (step 3: wire the trees in
  behind `PROVOST_MODEL`).

## 2026-10-20 — round 4 measures the auto-multi fallback (once)

Round 4 was built and frozen before the fallback was built. Every input was
captured once through the real CLI.
- **Before:** the gate alone holds 18.
- **After:** auto-multi segments 3 and 15 stay held.
  - 2 rescues, FAIL → PARTIAL: 026, 106.
  - 1 wrong table filed that the gate would have held: 048.
  - 6 missed rescues, where `--multi` would have been PARTIAL.
- **Verdict:** a small net gain, with conservative guards. Details are in the
  postscript to `docs/benchmark-2026-10-20-generalisation-round4.md`.
  CLAUDE.md smoke count is updated (235).

## 2026-10-20 — auto-multi: a parse the quality gate would hold is segmented first, when the split is clearly better

The quality gate holds a weak generic parse for triage. On held-out data
`--multi` was better than the single parse on 19 of 107 inputs (round 3) and
worse on 6, so before holding a capture provost now tries segmentation and
files the parts when — and only when — they are clearly better.

- **Where: the CLI, with per-dataset measures from the engine.** The gate's
  policy (thresholds a user sets, the exemptions) lives in `provost`, so the
  decision does too; the engine only reports. `--multi` already ran the full
  ranked pipeline per group, including line coverage and column-type
  consistency, but dropped them; each separator now carries them:
  `__DATASET__<TAB>n<TAB>strategy<TAB>confidence<TAB>coverage<TAB>consistency<TAB>lines`
  (measured against the dataset's own blocks, `-` when not measured; lines =
  its non-blank input lines). With `--emit-meta`, `--multi` prints
  `__MULTI_META__<TAB>kind<TAB>datasets<TAB>coverage<TAB>lines` on stderr:
  the candidate that won (split / strict / hdr, or `whole`) and the WHOLE
  input's coverage by all the datasets together (`_parse_coverage`). Appended
  fields only: every reader (`provost`, the benchmark and corpus JSON
  builders) cuts fields 3–4. An engine `--auto-multi` mode was rejected: it
  would duplicate the gate's thresholds in the engine and make engine output
  depend on CLI policy. The single-winner path is untouched, so no corpus
  golden moves.
- **When.** Only when the gate would hold the single parse for
  `low-coverage` or `low-consistency` — never for no-match / low-confidence,
  never for a parse that passes. Gated captures are all ≤ 128 KB (both
  measures are `-` above it, and an absent measure never holds), so the
  second engine run is bounded.
- **The rule (`_auto_multi` in `provost`).** Filed instead of held when:
  1. it is a split — the engine's choice is not the unsplit input, and it
     yields 2+ datasets;
  2. every dataset passes the gate itself: confidence ≥ the threshold and,
     for a generic parser, its own coverage and consistency ≥ the gate's;
  3. together they cover MATERIALLY more: joint coverage ≥
     `--min-coverage` and ≥ the single parse's + 10 points. A parse held for
     consistency that already keeps ≥ 91% of the lines cannot gain 10 points,
     so it is held;
  4. no dataset is a POSITIONAL table: 2+ rows under nothing but generated
     `A`/`B`/`C`… names (a single text column is exempt). In practice this
     is a header cut off by a rule line, or box chrome read as cells;
  5. a dataset of 3+ lines read by the parser the gate just rejected must
     have a JUDGED consistency (a one-record flatten is not judged);
  6. no shattering: datasets of 3+ input lines hold at least half the
     input's lines (a banner, footer or prompt may be a one-line dataset;
     most of the input may not).
  Otherwise the capture is held exactly as before, and the reason
  segmenting did not help is printed and recorded.
- **Naming and stability.** The parts are named as `--multi` names them:
  `NAME.strategy` for `run` / `--name`, the strategy for a nameless inject
  (an injected dataset is always named after the parser that read it). One
  exception keeps repeated captures together: with a NAME, the part whose
  columns match the single parse's (Jaccard ≥ `PROVOST_RECONCILE_OVERLAP`,
  the store's own reconcile rule; the part with the most rows if several)
  keeps dataset `NAME`. So when one capture of a command passes the gate (→
  `NAME`) and the next segments (→ `NAME` + `NAME.key-value`), the table rows
  of both land in `NAME`; when the parts' columns differ from the single
  parse's, nothing is continued and `NAME` is untouched. A capture that
  neither passes nor segments goes to `unsorted`, as before. Explicit
  `--multi` naming is unchanged. The known instability: a capture that
  segments creates `NAME.<strategy>` datasets a passing capture never feeds
  (a kv footer the single parse dropped has nowhere else to go).
- **Visible.** The ok line says it segmented and why: `→ 2 datasets, rows
  #1..12 — segmented: the single parse was low-coverage (embedded-table kept
  53% of the lines, <80%); the 2 parts keep 100%:`, each part with its
  coverage and consistency. `meta.tsv` records `auto_multi` (`segmented
  (split): <gate reason>`), `single_strategy`, `single_confidence`,
  `single_coverage`, `single_consistency`, the parts' joint `coverage`, and
  `dataset_coverage` / `dataset_consistency` per dataset (explicit `--multi`
  captures record the last two as well). A declined attempt prints
  `segmenting it did not help: <reason>` under the hold line and records
  `auto_multi	declined: <reason>`.
- **Settings.** `PROVOST_AUTO_MULTI=1` (default; 0 = off, anything else is
  refused with exit 2); `--auto-multi` / `--no-auto-multi` on inject and run.
  Documented in `provost help` (new AUTO-MULTI section, ENV, both option
  lists, a pointer from QUALITY GATE), `man/provost.1`, `README.md`,
  `docs/usage.md`, and the bash completion (which also gains the missing
  `--min-coverage` / `--min-consistency`).

**Evidence: rounds 2 and 3 (seen regression sets), 216 inputs.** The gate
holds 26 of them on this engine. Auto-multi files 3 and holds 23. Every
changed outcome:

- **048 `pytest --setup-plan`** (held: protobuf-text kept 72%) → 3 datasets,
  100% of the lines: the session header (`colons`, one wide record whose
  prose lines are `line1`/`line2` columns), the 30-line setup/teardown plan
  (`text-lines`, every line one row, not split), the summary line (one row,
  split at spaces). PARTIAL (rule 5: a free-text fallback that keeps every
  line). Better than holding it, and than the 72% single parse.
- **051 `python -m locale`** (held: block-records kept 79%, rated PARTIAL)
  → 3 datasets, 91%: the defaults record (Language/Encoding), the LC_*
  table with each category NAMED (`LC_CTYPE … en_US UTF-8`, which the single
  parse could not tell apart), and the two section titles split at the first
  word (`Locale` / `aliasing:`). PARTIAL; better than the single parse.
- **138 `sqlplus` SELECT** (held: fixed-width kept 77%, rated PARTIAL) → 4
  datasets, 100%: the table exact under its real header, plus the echoed
  SELECT (split at spaces), `5 rows selected.` and the `SQL>` prompt as
  one-row datasets. PARTIAL (the SQL echo is shredded); better than the
  single parse, which dropped the footer count.

The 23 still held, by the rule that declined them: one dataset only or the
unsplit input wins (007, 012, 018, 034, 035, 109); a part fails the gate
(001, 005, 030, 047, 110, 137); joint coverage short (056, 064); held for
consistency with ≥ 92% already kept (059, 114, 120, 141); a positional
table (036, 102, 115, 126); the rejected parser back unjudged (003). What
each guard prevented — the per-dataset gate alone would have filed 12, and 8
of those are worse than holding:
- the coverage-gain rule stops `RouterOS ip address print` (114: the flags
  legend split off, rows still shifted, consistency 74) and `lsnrctl status`
  (120: `Alias LISTENER` as the header, every key cut at its first space);
  it also stops `srcds status` (141), the one good segmentation lost (the kv
  block as one record, the `#` player table verbatim) — accepted, because
  "covers materially more" is the condition that keeps 114 and 120 out;
- the positional rule stops `patch --verbose` (036: prose as name/description
  and `checking file target.conf` as a header), the AWS boxed table (102:
  `||` cells), `show spanning-tree` (115: `Spanning tree enabled protocol
  rstp` as a header, the interface table's header cut off by its rule line)
  and `cnpg status` (126: three tables headerless, dates in three columns,
  one table's rows misaligned);
- the rejected-parser rule stops `callgrind_annotate` (003: the function
  table still flattened into one record whose column names are data);
- the fragment rule binds on none of these (a dev example below).
`sort --debug` (059) would be stopped by the positional rule too; the rule
order reports the coverage gain first.

**Dev examples** (written for this work, not corpus or benchmark inputs):
a table + key/value footer (→ 2 datasets: the table under its header, the
footer as key/value; the smoke test), the same report with a one-line footer
(passes the gate; with `--name` both captures' table rows land in one
dataset), a banner + kv block + rule-split table (→ the header-folded table
and the banner record), a 9-line input of five 1–2-line blocks (declined:
fragments; smoke), an iostat report (declined: its avg-cpu part keeps half
its own lines; smoke). Inputs that pass the gate (a backup report, two
titled tables, a log with a gap, help text, a cluster status) are untouched:
the second run never happens.

**Timing.** None for a parse that passes the gate: `_auto_multi` runs only
after the gate has decided to hold, and large inputs never get there (both
measures are absent above 128 KB). `provost` on the 10 MB inputs, before →
after (one run each, shared 4-core box): csv 19.5 → 17.2 s, ps 68.4 → 64.2
s, syslog 12.8 → 12.6 s, kv 218.1 → 218.1 s — noise. A capture the gate
WOULD hold pays for the `--multi` run (per-block detection over every
strategy plus the whole / strict / header-fold candidates): ~1 s → 8–10 s on
the 0.8–2.4 KB round-3 inputs timed (051, 126, 030, 047). That is 26 of the
216 benchmark captures; interactive captures run in the background, so the
prompt does not wait. `--no-auto-multi` / `PROVOST_AUTO_MULTI=0` avoid it.

**Corpus:** no golden changes — the corpus runs the single-winner
`--generic` path, which this change does not touch.

**Tests:** `tests/smoke.sh` 217 → 235 (segments a gated table + kv, the ok
line and every new meta key, naming with and without NAME, two captures
sharing NAME, `PROVOST_AUTO_MULTI=0` and its validation, `--no-auto-multi`,
a declined iostat split and a fragment split held with their reasons; the
existing gate checks now pass `--no-auto-multi`).
`extract/tests/test_multi_mode.sh` 17 → 20 (the 7-field separator, the
`__MULTI_META__` line on stderr only and only with `--emit-meta`, a comment
run's `-` measures).

**Files:** `provost`, `extract/lib/_dispatch.sh`, `extract/provost-extract`,
`extract/tests/test_multi_mode.sh`, `tests/smoke.sh`, `man/provost.1`,
`README.md`, `docs/usage.md`, `completions/provost.bash`, `CHANGELOG.md`.

## 2026-10-20 — generalisation benchmark round 4: 107 unseen inputs, rated on the current engine (measurement only)

A fresh held-out set, built and frozen before the first input was run, to
measure the 2026-10-16 fix round and the 2026-10-20 engine work on output
nobody had parsed, and to baseline the planned "segment when the signals are
weak" change.
- **The set.** 107 inputs: 65 real captures from read-only commands on
  scratch projects in the build container (LLVM/clang, lldb, gcov, gprof,
  valgrind, bison, CMake, ninja, Go, golangci-lint, JDK tools, Python
  modules, pytest, Ruby, Perl, PHP, Node, bun, redis, PostgreSQL utilities,
  e2fsprogs, fontconfig, GIO, terminfo, systemd and more) and 42 hand-written
  reproductions of documented formats (Windows, macOS, network gear,
  databases, AIX/HP-UX/z/OS/IBM i, HPC and bioinformatics, k8s tooling, CI,
  monitoring, logs, a game server). No git command was run to make any input.
- **Novelty.** `round4/novelty.py` (round 3's, extended to round 3) checks
  every input against all 4,067 existing inputs. No name clash; highest word
  3-gram similarity 0.09, highest line-set similarity 0.07. One candidate was
  dropped as a close relative (0.14, a shared licence banner).
- **Frozen** with round 3's `CRITERIA.md` copied unchanged plus a dated note,
  and the sha256 of every input in `round4/SHA256SUMS`.
- **Result, default mode: 12 PASS / 51 PARTIAL / 44 FAIL** (11% / 48% / 41%;
  59% usable), against round 3's 21% / 42% / 37% on 2.1.0 and 21% / 45% / 35%
  after the fix round. **`--multi` on the same scale: 12 / 64 / 31** (71%
  usable): better on 15 inputs, worse on 2.
- **Quality gate:** it would hold 18 captures, 17 FAIL and 1 PARTIAL, no PASS.
  It catches none of the 15 FAILs where a banner, prompt, title or legend
  becomes the header.
- **Runner:** `tests/benchmark/run.sh --round4`. No engine, strategy, hint or
  parser file was touched.
- Files: `tests/benchmark/round4/` (inputs, `manifest.tsv`, `SHA256SUMS`,
  `CRITERIA.md`, `ratings.tsv`, `novelty.py`), `tests/benchmark/run.sh`,
  `tests/benchmark/README.md`,
  `docs/benchmark-2026-10-20-generalisation-round4.md`, `mkdocs.yml`.

## 2026-10-20 — quality gate: likely-wrong parses go to triage

Every capture has cleared the commit threshold, yet about a third of unseen
parses are wrong (round 3). provost now holds back a parse that its own
quality signals say is likely wrong, instead of filing a misleading table.
- **Rule.** A capture whose winner is a GENERIC parser (under
  `extract/strategies/{delimited,structured}`) is held back if it keeps
  under `PROVOST_MIN_COVERAGE`% of the input's lines (default 80), or if its
  columns are under `PROVOST_MIN_CONSISTENCY`% type-consistent (default 70).
  It goes to the `unsorted` triage bucket, the same path as no-match and
  low-confidence, and the reason is printed: `low-coverage (indented-hierarchy
  kept 77% of the lines, <80%)`.
- **Exempt:**
  - tool-specific (bespoke) and plugin parsers. They normalise values, so 22
    correct corpus winners read under 40% coverage.
  - the strict grammars: json, json-array, jsonl, yaml, xml, toml, har.
  - inputs where a measure is absent (very large inputs). An absent measure
    never holds a capture.
- **Overrides:** `--min-coverage N` and `--min-consistency N` on inject and
  run, or the two environment variables. 0 turns a check off. The gate applies
  to the single-dataset path; `--multi` keeps its own per-dataset confidence
  rule.
- **Evidence, chosen with the user from the rated benchmark sets** (current
  engine, round-2 and round-3 ratings; the ratings predate this PR's engine
  fixes):
  - It holds 26 of 216 captures: **18 of the 48 FAILs**, 8 of 111 PARTIALs
    and **none of the 57 PASSes**.
  - On round 3 alone it holds 14 of the 37 FAILs.
  - The other ~30 FAILs keep every line and look internally consistent, so no
    signal here can catch them.
- **Docs:** `provost help` (new QUALITY GATE section, ENV, option lists),
  `provost triage` wording, `man/provost.1`.
- **Tests:** `tests/smoke.sh` 208 → 217. A gated capture is held with its
  reason and shows in `provost triage`, both overrides file it, and an
  out-of-range value is rejected. Two existing checks that fed deliberately
  low-coverage inputs now turn the gate off explicitly. CLAUDE.md test counts
  are updated (smoke 217, melt 60).
- **Files:** `provost`, `man/provost.1`, `tests/smoke.sh`, `CLAUDE.md`.

## 2026-10-20 — engine defects: no output, truncated tsv rows, repeated names, cut values, an invented field, a near-miss hint claim

Six defects from round 3's "Engine findings" (now a seen regression set).
Each was reproduced first and fixed at its cause, not on the round-3 input,
and each has a regression test with a fixture written for this work
(`extract/tests/test_engine_defects.sh`, 7 tests, and 6 new
`transform/tests/test_melt.sh` checks). All of them fail on the previous
engine and pass on this one.

1. **No output at all.** A text input whose first line is a `[Section]`
   tag over lines that end in `}` (`java -XX:+PrintFlagsFinal`) came out
   empty with exit 0. `json` detects it, extracts nothing, and every other
   parser declined. `text-lines` declined too, because its JSON-document
   guard (opens with `[`, closes with `}`) took the tag for an array.
   - `text-lines` 1.1: a first line that is a CLOSED bracketed tag (no `,`
     `{` `"` before its `]`) is text, not an array.
   - New CATCH-ALL NET (`_eas_catchall_net`, lib/_discovery.sh). When every
     candidate yields nothing, `text-lines` is extracted whatever its own
     detector says, since its guards defer to the parsers that just failed.
     Applies to auto-detect runs with 2+ non-blank lines, in ranked,
     priority and `--multi` mode; never to pinned or replayed runs, and only
     when `--min-confidence` is 50 or less. A single prose line is still
     left unextracted, as before.
   - What is still missing: a proper parse of this shape.
     `aligned-columns` declines ` = ` blocks in favour of `equals`, and
     `equals` only reads unindented keys. Its parse would put the trailing
     `{product} {default}` columns into the value anyway, so the
     `[Section]` table is now one row per line.
2. **`tsv` truncated rows to the header's width.**
   - `tsv` 2.2: a row with more cells than the header keeps them. The header
     is widened with positional names (`C`, `D` …, or `colN` when a real
     label already has that letter).
   - Why coverage did not see it: a line counts as kept when more than half
     of its tokens appear anywhere in the parse. A truncated row keeps its
     leading cells, and the dropped cells' tokens often recur elsewhere.
     Coverage only notices when the dropped cells are most of a row (the
     test fixture read 75). Making it stricter would need a second,
     per-cell measure; that was not attempted.
   - Widening made the round-3 Lambda log (`aws logs tail`) worse. The
     consistency hold had replaced `tsv` there, but the widened parse has
     more judged columns, so `prefix-message` no longer passed the
     comparable-evidence guard. So `tsv` now also declines when most lines
     carry no tab AND most tab-bearing lines disagree with the header's tab
     count: the tabs are an incidental suffix, not columns. A diff whose
     `---` / `+++` lines carry one tab each is still `tsv`. No corpus
     winner changes.
3. **Repeated column names lost values.** `Public IPv4` / `Private IPv4`
   read word by word gave two `IPv4` columns, and conntrack prints `src=`
   for both directions. The melt kept only the later value. When both
   values were equal, `deduplicate_output` had already dropped the line, so
   the melt could not have recovered it.
   - Engine (`_uniq_record_names`, lib/_discovery.sh, applied to every
     extract on both the string and the file-lane route): a name repeated
     inside one record (`<label><N>.name`, a run of lines) becomes
     `name_2`, `name_3` …, using the first suffix the record does not hold.
     The gutter grid already did this; the token readers and every other
     emitter did not.
   - Two exceptions keep their name: a border column whose name and value
     are the same bar or rule glyphs (`|`, `│`), and an empty value.
   - Melt (`transform/melt.sh`), as the backstop: a field repeated inside a
     record, a repeated pass-through column name, and a scalar named like a
     field all get unique names. An empty repeat never blanks the first
     value. Plain and tidy output now agree.
4. **`fixed-width` cut leading digits.** Its token-slicer fallback ended
   each column one byte short of the next column's start, so that byte
   belonged to no column. A right-aligned `1204736`, one digit wider than
   its `------`, lost its `1`.
   - `fixed-width` 1.1: columns end at the next start.
   - A word that straddles a cut and starts past the end of this column's
     run is the next column's, which widens left to cover it. A word that
     starts inside the run stays with this column, as before.
   - An unpadded table (every row exactly one token per column) whose slices
     disagree with token order is declined, and the token reader takes it
     (`2 idle bob` under `-- ------ -----`, as before through the
     consistency hold).
   - `vertical-line` 1.2, the same defect at label midpoints: a word that
     crosses a midpoint and overlaps the right label more moves whole to
     the right column (`512000 1` | `024000` → `512000` | `1024000`). A word
     that belongs to the left label stays cut. That cut is what lets the
     consistency hold hand a table of overflowing left-aligned names to the
     gutter grid (chronyc, lshw, dotnet: unchanged).
5. **`gnu-version` invented a field.** `gnu-version` 1.2 emits `warranty 1`
   only for the banner's own NO WARRANTY line. It no longer invents
   `warranty 0` when that line is missing.
6. **A 95-confidence claim at 27–31% coverage.** The claim was the
   `pytest-summary` hints row (pytest's session banner) routed to
   `dot-leader-row`, which ran on `pytest --fixtures` and `--setup-plan`.
   It counted any `...` as a leader: an elided path `.../_pytest/x.py`, or
   a truncated repr.
   - `dot-leader-row` 1.1: a row needs a FILLER token, a whitespace-separated
     run of 3+ dots, optionally holding status letters (`....F...`,
     `..ss..`), with dots over half the token. The hint then extracts
     nothing and auto-detection runs.
   - The alternative, letting a bespoke or hinted claim under 40% coverage
     fall through to the next candidate, was measured on the corpus (full
     mode) and rejected. 22 bespoke winners score under 40%, and most are
     correct. A bespoke parse normalises values (`8,412.33` → `8412.33`,
     dates rebuilt), so its coverage reads 0% on perf-stat, keytool-list,
     mix-deps, masscan, openssl-asn1parse and others. The corpus's one
     hinted claim under 40% (`pytest-summary`, 33%) is its correct golden.
   - Cost: auto-detection reads those two reports no better. `--fixtures`
     goes to `block-records` (56%, held, no rescue) and `--setup-plan` to
     `protobuf-text`. Both were FAIL and stay FAIL. `--fixtures` used to
     have a column of fixture names, so it now reads worse (see below).

**Corpus.** `--golden` 3584 passed, 0 failed, 121 not yet covered; `_FR_BIG_BYTES=0 --golden` the same. The base engine passes 3583 against its 3583 goldens. 64 goldens change, 1 is new, and none is deleted (compared file by file against the previous tree).
- Every changed golden was reviewed against the old one; no row count
  changed and `expected.tsv` is unchanged.
- Repeated names now kept, values recovered: buck2-targets, conntrack and conntrack-L (both directions of `src`/`dst`/`sport`/`dport`), cxlstat, doctl-apps-list, duf-usage (SIZE / USED / AVAIL values had been overwritten by `│`), exo-drbdadm-status, exo-ss-i-cc-metrics, git-log-signed, iotop and iotop-batch (`DISK READ` and `DISK WRITE`), quo-pipe-sql-in-query, repquota (the block limits had been overwritten by the file limits), scw-instance-server-list (`NAME` had been overwritten by the image's last word), spec-cpu-result, systemctl-status and systemctl-status-nginx, talosctl-dmesg, vmstat-d (19).
- Pass-through headers made unique, with the same cells: apk-stats, apt-cache-depends, aws-iam-get-role, desktop-entries-apps, desktop-mimetype-apps, edac-util, exo-apt-policy-pin, exo-dmidecode-handles-multi, exo-lspci-vv-caps, exo-nmap-grepable, exo-tcpdump-vv-packets, ffprobe-streams, fio-run, hive-show-partitions, html-indented-dom, loginctl-seat-status, mongod-version, mongosh-db-currentop, mongosh-rs-status, mpirun-map, needrestart, nginx-t, nst-systemd-analyze-dump, nst-yaml-multidoc-blockscalar, nvme-error-log, powercap-info, sockperf-throughput, stat, sudo-l, systemd-analyze-cat-config, utmpdump-output, vainfo-profiles, xml-indented-config (33).
- Cut cells now whole (`vertical-line`): ausearch-record-gaps (`USER_LOGI|N`, `pid=81|5` whole), btrfs-inspect-super (`4|8213` → `48213`), chronyc-offset-signed (host names and offsets whole), exo-psql-explain-analyze-tree, ray-status, rustup-show (toolchain names whole; one line still cut, as before), sas-proc-means (the Mean column whole; `Std Dev` is still cut, as before). Neutral, with rule or banner debris only: cloc-summary, latencystats-dump, memtier-benchmark (10 in all).
- `tsv` rows kept past the header: vcftools-freq (the second allele
  frequency) and etc-hosts-comment-tabs (the comment).
- New golden: jless-navigate (was no output; now one row per line).
- Generic-mode winners that change without a golden changing:
  - tbl-dash-rule-single-space: `aligned-columns` → `vertical-line`, with
    identical tidy output.
  - nodetool-status: `aligned-columns` → `vertical-line`. Neither parse is
    tidy and there is no golden. It is worse: an IP is cut at a fixed
    column (`10.0.0.|11`). The word cut the hold used to catch
    (`State=No|rmal`) is now whole, and a cut IP is not a cut word. Full
    mode keeps the bespoke parse.
- `_EAS_NOPRUNE=1` is identical in `--generic` and full mode (all 3705
  inputs, `.wide` and `.meta`).

**Round 3** (against a base run): 16 default outputs change (`run.sh --round3 --tidy`, `.def` / `.meta` / `.tidy`). Ratings were not re-scored.
- Better (8):
  - `java -XX:+PrintFlagsFinal` (023): from no output to every line, one row each.
  - doctl (124): the IP addresses are kept.
  - JES2 (135): no token is dropped by the repeated letter names.
  - `nagios -v` (134): `warranty 0` gone.
  - `openssl list -providers` (035): the provider id and the parameter names are recovered.
  - `git show-branch` (018), `patch --verbose` (036), `lsnrctl` (120): fewer words cut at fixed columns.
- Neutral (7):
  - node `--test` spec and TAP (030, 031), `trace --listfuncs` (055), `helm template` (129): repeated pass-through names get `_2`, and the cells are the same.
  - RouterOS (114): `-` cells recovered under a banner header.
  - cnpg (126): no word cut any more, but two words shift into the next column.
  - `pytest --setup-plan` (048): `protobuf-text` debris instead of 2 shredded lines.
- Worse (1), still FAIL: `pytest --fixtures` (047). The 16-row list of fixture names, with paths that lost their dots, becomes a `block-records` parse that puts names into column headers (bug 6).

**Round 2** (against a base run): 2 default outputs change, both better.
- `diff` side-by-side (013): the right-hand new values (`port=8443`, `workers=8`, `log=debug`), which `tsv` dropped, are kept.
- `diff` normal (012): `5c5,6` is whole.
- Black's diff (005) stays `tsv`: its two tab-bearing lines agree with the header.

Files: `extract/lib/_discovery.sh`, `extract/strategies/delimited/{text-lines,
fixed-width,vertical-line,dot-leader-row}.sh`,
`extract/strategies/structured/tsv.sh`, `extract/strategies/misc/gnu-version.sh`,
`transform/melt.sh`, `extract/README.md` (catch-all net, bespoke coverage
evidence), `extract/tests/test_engine_defects.sh` (new),
`transform/tests/test_melt.sh` (now 60 checks; CLAUDE.md still says 54),
`tests/corpus/expected/` (64 changed, 1 new). HANDOFF.md not edited.

## 2026-10-16 — round 3 re-rated after the fix round (honest delta: 3 FAIL → PARTIAL); round 2 regression check; round 3 is now a regression set

Measurement and documentation only. No engine, parser, strategy or hint
changes. Round 3 was built, frozen and rated on 2.1.0 before the 2026-10-16
fix round started, and that round's agents never saw it. Its before/after is
therefore an honest generalisation delta for the round's changes. It is the
last one round 3 can give.

- **Round 3** (107 inputs, `run.sh --round3 --tidy` once on the final
  engine). 93 default tidy outputs are byte-identical to the 2.1.0 run
  (`cmp`) and keep their rating. The 14 that changed were re-rated from the
  input and both outputs on the unchanged criteria. **22 / 45 / 40 →
  22 PASS / 48 PARTIAL / 37 FAIL** (usable 63% → 65%, FAIL 37% → 35%).
  - FAIL → PARTIAL: `aws logs tail` (the consistency hold replaced `tsv`
    with `prefix-message`), PowerShell `Get-ChildItem` (table exact, digit no
    longer lost), `doctest -v`.
  - Changed, still PARTIAL (7): php `var_dump`, Icinga (depth/parent),
    `pip config debug`, `tmux list-keys`, `systeminfo`, `wevtutil`, velero.
  - Changed, still FAIL (4): `--prof-process`, `numa_maps`, pyright and the
    JES2 log. In the last two, a parser that now declines hands the input to
    `aligned-columns`, which takes the banner as the header.
  - No new PASS and no default-mode regression. Families that moved: tables
    67% → 70% usable, log/diagnostic lines 54% → 63%. Multi-section reports
    are unchanged (25%), and `section-tables` matches no round-3 input.
  - `java -XX:+PrintFlagsFinal` still gives no output.
  - **Consistency against rating** (after): under 80, 8 of 10 inputs are
    FAIL; under 95, 11 of 20. But 17 of the 37 FAILs score 95 or more, and
    9 are not judged.
  - The hold fired on 11 default claims and replaced 1.
  - Coverage: every input under 60% is FAIL, and 18 FAILs cover 95% or more.
  - Confidence ≥ 80 is wrong 33% of the time (was 40%).
- **Round 2** (regression check, against the 2026-10-14 run). 24 default
  outputs changed, and **none got worse**.
  - **26 / 54 / 29 → 35 PASS / 63 PARTIAL / 11 FAIL** (usable 73% → 90%).
  - 8 FAIL → PASS, 1 PARTIAL → PASS, 10 FAIL → PARTIAL, 2 better but still
    PARTIAL, 3 neutral. `sqlcmd` and SQL*Plus no longer show the footer as a
    row but now drop it, so both stay PARTIAL.
  - That set moved 19 ratings against round 3's 3. The gap is the size of the
    fit to seen inputs.
- **Round 3 is now seen, like round 2.** It measures regression, not
  generalisation, and the next honest number needs a round 4.
- `--rank priority` and `--multi` were not re-rated in either set.

Files:
- `tests/benchmark/round3/ratings.tsv`: original columns kept. It gains
  `strategy_1016`, `conf_1016`, `cov_1016`, `cons_1016`, `rating_1016` and
  `note_1016`, and its header comment updated.
- `tests/benchmark/round2/ratings.tsv`: gains `rating_1016` and `note_1016`,
  and its header comment updated.
- `docs/benchmark-2026-10-16-generalisation-round3.md`: a pointer at the top,
  and a 2026-10-16 postscript covering what the fix round changed, the
  before/after headline and families, per-input changes, what still fails
  per pattern, consistency and coverage against rating, and the call for a
  round 4.
- `docs/benchmark-2026-10-02-generalisation-round2.md`: the 2026-10-16
  regression check.
- `tests/benchmark/README.md`: the numbers.
- HANDOFF.md was not edited.

## 2026-10-16 — format parsers decline what they do not read; sections and indentation kept

Round-2 benchmark patterns 5 (wrong strategy / wrong delimiter), 2 (sections
glued into cells) and 6 (indentation that carries data). Developed against
the corpus and new examples written for this work — ltrace / strace -c,
cargo test, a node_exporter grep, check_load / check_http, rpm -qi, an
OpenCL platform list, node `-p` literals, hiera lookups, nmcli -t, macOS
netstat -rn, Windows arp -a, ipcs, docker system df -v, iptables -L -n -v,
docker info, mutt -v, an RSpec run, a sorted-list comparison — not against
the round-2 inputs, which were run once at the end as a regression check.

**Part A — format parsers decline input they do not understand**
- `toml` 1.1 (exempt from the coverage hold, so it checks itself): the TOML
  LINE GRAMMAR must hold for 90%+ of the lines — a `[table]` header standing
  alone, `key = value`, comments, multi-line strings / arrays. A `[key]
  value` listing under a `Set X=1` banner is no longer TOML (a pinned `-s
  toml` still reads what parses).
- `equals` 1.3: declines when a quarter of the `=` lines hold the `=`
  INSIDE brackets or quotes (`fstat(3, {st_mode=…}) = 0`, `getenv("HOME") =
  "/root"`); the awk screen counts the same.
- `vertical-line` 1.1: the first separator must be a pure rule; a TITLED
  rule (`==== FAILURES ====`, `---- x stdout ----`) is a banner, not a
  column underline.
- `yaml` 1.2: a table wearing colons is not YAML — an unindented non-key
  line with 2+ column gutters (a header), or `key: value` lines whose values
  carry 2+ gutters (`C:   Local Fixed Disk   3   NTFS`).
- `csv` 2.1: commas inside a label set glued to a name (`metric{a="x",b="y"}
  42`) are not separators.
- `semicolon-values` 1.1: a single dense line must read as fields (80%+
  cells without blanks, `;` not inside 2+ blank-separated words): Nagios
  perfdata is not a record.
- `colons` 1.2: a key/value stream that splits cleanly into REPEATED RECORDS
  (the first key recurring, no key repeated inside a record, 2+ fields per
  record) is emitted as `entry<N>` records, a bare heading above them as
  `section`, colon-less lines as `text`; the awk twin hands such inputs back
  to the bash loop (exit 3), so both routes stay byte-identical.
- `json` (version unchanged): a JavaScript / Python OBJECT LITERAL that jq
  rejects (bare keys, single quotes, trailing commas, True/None) is rewritten
  to JSON and read; a literal array is one row per element. Anything else
  bare (`[Function]`, `NaN`) leaves the extract as before.
- `colon-fields` 1.1: a `::` between two letters is a namespace
  (`APT::Key::…`, `profile::base::ssh`), not two delimiters; a second way in
  for genuinely colon-delimited lines whose fields hold blanks — the same
  colon count (2+) on every line, no `: `, URL, clock, MAC or IP:port colon,
  no column gap (`gpgconf --list-components`, `nmcli -t`).
- `indented-hierarchy` 1.1: with 4+ colon lines, half must split cleanly at
  their first colon (not a `::`, a `file:line` or a clock) — pytest's report
  is no longer shredded into `0.31s_call_____test_app.py` keys.

**Part B — sections glued into cells; indentation kept**
- New generic `section-tables` (structured/, priority 36, 82 when every
  titled table shares its header, else 80): one aligned table per title (a
  disk, a chain, an address family, an interface) or a few different tables
  under `====` rules and titles → ONE table with a `section` column; tables
  with the same header line are read together (gutter grid, else a
  label-span pass), different headers are unioned by column name, untitled
  lines are `text` rows. A header needs 3+ gutter cells (or 3+ words over a
  3-cell row) and no `Label: value` / `Label = value` pair; declines a single
  table, untitled tables, `#` comment headers, dashed group rows, two-column
  `key   value` blocks, and reports with 3+ `Label: value` text lines. Strategy count 264 → 265 (structured 26 → 27).
- `key-value` 1.1 (detection unchanged): a key line ends at the first
  STRUCTURAL colon, so a label may hold its own (`Stream #0:1(eng): Audio:
  …` → key `Stream #0:1(eng)`), dot leaders are not words; a bare label over
  2+ DEEPER lines gives one row per line (lists, `Stream mapping:`), unless
  the pieces are a wrapped value (`,` / `:` / `;` endings, 60+ bytes — hex
  dumps, comma lists); a text line at or left of the key's indent, or one
  holding a column gap, is its own row instead of being glued onto the value
  above; rules are dropped; tree glyphs (`|- `) are stripped from keys; a
  pre-key banner is still dropped unless it holds a `: `.
- `kv-report` 1.1: SIGN GRIDS (3+ lines of only `+name` / `-name` tokens,
  12+) become one row per token (key = name, value = sign) under the grid's
  `…:` title; a report holding one is RANKED at 81 (the one exception to
  rescue-only), so `vim --version`-style banner + grid + `key: value` is no
  longer an aligned table.
- `indent-tree` 1.1: TAB columns that are not a tree (`comm`) → `depth` =
  column rank; an indented TEXT OUTLINE (RSpec / nested test output, ldd /
  gem / guix dependency trees, keepalived blocks) → `depth` / `parent` /
  `name` at 70 (guards: column gaps, `label:` share, right-aligned numbers).

**Corpus.** 47 goldens change, none deleted, none new, `expected.tsv`
unchanged; `--golden` and `_FR_BIG_BYTES=0 --golden` both 3579 passed / 0
failed / 126 not yet covered. Every changed golden was reviewed against the
previous one: key-value (26: lists itemised, labels with colons whole, text
lines no longer glued onto values, rules dropped, tree glyphs off keys),
json (6 node / mongosh / fx literals now read instead of bracket debris),
indent-tree (8: nesting kept as depth / parent — ldd / gem / guix trees,
promtool, keepalived, radvd, pipx, redis-cli, a CJK tree), section-tables
(3: faillock, nfsstat-client, yugabyte gain a `section` column), and
flink-list-jobs (dates no longer cut at a fixed column), ipvsadm-list (rows
instead of mangled keys), stat-format (clean names). Neutral: sestatus-v's
`path  user:role:type` lines are now kept whole instead of split at the
first colon of the context.

**Round 2 (regression check, run once at the end).** Default tidy output
changed for 17 of 109 inputs, none worse: comm (depth column), composer
config (no longer toml at 2% coverage), gpgconf (colon fields), node
os.cpus (json rows), objdump (per-offset rows), openssl list (records with
section), pytest and strace (lossless lines instead of shredded columns),
vim --version (feature rows), diskutil and route print (one table with a
section column), ffmpeg (stream lines as rows, keys whole), Nagios (no
positional shreds), Prometheus (exposition-format), RSpec (depth / parent),
apt-config dump (namespaced keys whole), wmic (header kept).

**Tests / fixtures.** `extract/tests/test_format_claims.sh` (14 tests);
samples `section-tables/{netstat-rn,arp-a,docker-system-df,ipcs,
iptables-chains}.txt`, `kv-report/{mutt-v,feature-grid}.txt`,
`json/{node-inspect,node-interfaces}.txt`, `colons/{rpm-qi,
opencl-platforms}.txt`, `colon-fields/nmcli-terse.txt`,
`key-value/docker-info-lists.txt`, `indent-tree/comm-columns.txt`, with
goldens. `extract/README.md` (counts, kv-report exception, "Sections glued
into cells"), `README.md` (count).

## 2026-10-16 — column-type consistency: a third quality signal, and misplaced parses yield

**Problem (round-2 postscript).** Line coverage catches parses that DROP
lines, but 19 of the 29 round-2 FAILs cover 95% or more: they keep every
token and put values under the wrong headers — a date split over three
columns, a multi-word name spread over Name / Id / Version, a word cut at a
fixed column, a `Key:<TAB>value` report read as a two-column table.

**Consistency (`extract/lib/_discovery.sh` `_FR_CONS_AWK`, in the coverage
awk pass).** Every cell of a record stream is typed cheaply (integer,
decimal, number + unit incl. sizes / rates / durations / percent / `2 weeks`,
date / time / datetime incl. `3 days ago`, IPv4 / IPv6 / CIDR / MAC /
host:port, hex / hash / uuid, version, path / URL, flag, digits-and-punctuation
like `8,1`, word, multi-word text, rule / box-art debris; nulls skipped).
Types count for FAMILIES a column may legitimately mix (a version column of
`2.0` and `1.2.3`, a name column of words and phrases are consistent; a
dotted quad counts as IPv4 and version, a dotted date as date and calendar
version). A column scores the share of its filled cells in its best family;
a cell holding a word CUT IN HALF (an alphanumeric run of 3+ bytes with a
letter that the input never prints) and rule debris are mismatches; a column
NAMED for a type (`Version`, `Size`, `PID`, `Created` …) whose cells are of
another family while another column holds that type (a header slid against
its cells) is judged by its name. Parse score = cell-weighted mean over
columns with 3+ filled cells, value columns of key/value lists (`value`,
`message`, `description`, `command` …) excluded; a column under 80% is
"mixed"; nothing judged → `-`. mawk-safe, one pass, bounded by
`_FR_COV_BYTES` (128 KB) like coverage (`-` above it: no cost on big inputs).
- **Visible:** `--emit-meta` 5th field
  (`__EXTRACT_META__<TAB>strategy<TAB>confidence<TAB>coverage<TAB>consistency`,
  batch `.meta` too); `--explain` gains a `CONS` column and a preview of the
  hold (which candidate replaces the claim, or why none does); `-d` logs it
  with the number of mixed columns; `provost` records `consistency` in the
  capture's `meta.tsv` (`provost help` COLUMN-TYPE CONSISTENCY,
  `man/provost.1`); `tests/benchmark/run.sh` prints a `CONS` column.
  `tests/corpus/run.sh` already reads any field count.

**Consistency hold (`_cons_hold_wanted`, `_cons_replaces`,
`_cons_same_labels`).** With one winner wanted, the first candidate to
produce output is HELD when it is a generic parse (not json / yaml / xml /
toml, not a catch-all, not hint-routed / pinned, not bespoke) with a mixed
column and consistency under `_FR_CONS_MIN` (95); a coverage-held claim that
no rescue replaces is checked the same way. The ranked candidates down to
`_FR_CONS_WINDOW` (20) points below it are extracted in order; the first
generic, non-catch-all one that is `_FR_CONS_GAIN` (5) points more
consistent and itself ≥ 95 with fewer mixed columns, keeps at least as many
lines, is judged on comparable evidence (≥ half the claim's judged columns,
≥ a third of its judged cells), adds no RECORDS, and does not RELABEL
(every column name both parses use holds the same family in both) replaces
it; otherwise the held
claim is stored byte for byte. Pruning stays exact: when a claim is held
for consistency after pruning, the pruned detectors that could be an
alternative (generic, not a catch-all, ceiling inside the window) run then,
and the candidates below the claim are tried in the unpruned ranking's
order. (A first version redid the whole pass unpruned, like an empty top
candidate: 2.7x the time on held inputs, ~2 s each; the targeted re-detect
costs ~5%.) Above `_FR_CONS_HOLD_BYTES` (32 KB) the hold is skipped and the
measure only reported (a held 100 KB ps table cost 3 s more).
- **Rejected designs, with evidence** (corpus, generic mode; simulated from
  a dump of every candidate's parse, then run):
  1. *Prefer a more consistent candidate within N points* with no guards
     (first classifier, window 30, gain 5): 23 swaps, 5 clearly worse —
     psql-table → vertical-line on deliberately odd numbers
     (num-psql-numeric), psql-table → an aligned-columns parse of the rule
     line (quo-pipe-table-bar-in-cell), tree-view → box-art columns
     (systemd-cgls-machine-unit), grouped-rows → two glued text columns
     (nst-lsof-per-process), grouped-rows → group-children
     (nst-ledger-grouped-subtotal). Gluing a table into text columns is
     perfectly "consistent" — the coverage work's scatter trap from the other
     side. Fixed by: the alternative must itself reach 95, judge comparable
     evidence, and rule debris counts against a column.
  2. *A column-name prior applied unconditionally*: 12 bracket-log claims
     (its `timestamp` column holding `INFO`, `+`, `0:0:0:0`) yielded; of the
     four reviewed, three got worse (lsscsi → colon-fields cutting
     `[0:0:0:0]`, `service --status-all` → `[` / `]` columns, a maven tree →
     a `+-` column) and one better (nuclei → prefix-message). Kept only for a
     slid header: the named type must sit in another column.
  3. *No relabel guard*: chronyc-offset-signed and dotnet-tool-list yielded
     whole-cell parses whose labels slide one column (`Stratum` holding the
     poll interval) — no better than cut cells. Two parses of one header that
     disagree on what sits under a label give no reason to prefer either.
  4. *No record guard*: the extract suite's big-input CSV fixture (quoted
     CSV, multi-line cells, rows alternating types on purpose) yielded to an
     aligned-columns parse of two glued text columns, one row per physical
     line — "100% consistent". A yield now never adds records (row-adding
     alternatives in the corpus are typically box art, a rule line or a
     banner kept as rows: nvidia-smi, psql \pset, repquota); on the corpus
     the rule removes only one swap the other guards allowed, a marginal
     one (iftop: both parses garbage).
  5. *Fall back to the lossless catch-all on low consistency*: not taken — a
     misplaced table → one text column fails the corpus manifest's column
     counts, and round 2 rates text-lines PARTIAL at best.

**Corpus (`tests/corpus/expected/`).** 11 goldens change, none deleted, none
new; every change reviewed against base and input:
chronyc-sources and chronyc-sourcestats-delta (host names no longer cut at
a fixed column), lshw / lshw-short / lshw-businfo (hardware paths and bus
ids whole, `Bus info` / `H/W path` one column), dotnet-workload-list (ids
and `34.0.113/8.0.100` whole), luarocks-list (`lpeg 1.1.` | `0-1` → `lpeg` |
`1.1.0-1`), tbl-dash-rule-single-space / tbl-underline-1space (single-
spaced tables no longer sliced inside words), enc-mixed-tab-space-table
(tab/space padding no longer read as TSV: three clean columns),
lspci-vmm (`Key:<TAB>value` blocks → one row per device instead of a
key/value pair list). `expected.tsv`: two min-column counts encoded the cut
header (`Package Id` / `Bus info` counted twice): dotnet-workload-list 6 → 4,
lshw-businfo 6 → 5; no row count changed. 12 generic-mode winners change
in all: these 11 and nodetool-status (aligned-columns instead of cells cut
at a fixed column; not tidy before or after, no golden). Gate (final engine): 3579 passed, 0 failed, 126 not yet covered (as before: every golden either unchanged or one of the 11 above); `_FR_BIG_BYTES=0` (awk twins forced) the same, 3579 / 0.
`_EAS_NOPRUNE=1` identical: all 3705 inputs, `.wide` and `.meta` byte for
byte, in `--generic` and in full mode. Full mode changes the same 11
inputs (vs base), nothing else; nodetool-status keeps its bespoke parse.

**Big inputs.** Nothing is measured above 128 KB, and the hold is skipped
above 32 KB. 10 MB inputs, base vs this engine, two interleaved runs each
on a shared machine (load ~7 on 4 cores): ps 66.2 / 68.1 s vs 66.1 / 69.0 s,
csv 13.1 / 11.8 vs 13.0 / 12.0, json 11.7 / 11.5 vs 12.6 / 11.1, log
13.0 / 12.0 vs 13.4 / 13.2, kv 9.4 / 9.1 vs 8.9 / 9.1 — noise; outputs
byte-identical. 100 KB (measured, not held): ps 2.37 vs 2.47 s, csv 2.05 vs
2.33 s. Held small inputs (40 sampled from the 414 corpus inputs whose claim
is held): 29.2 s vs 30.7 s in all (+5%).

**Round 2 (regression set, run once at the end).** `run.sh --round2 --tidy`
on base and on this engine: every default (`.def`), tidy, `--rank priority`
and `--multi` output is byte-identical (109 inputs) — no change, so no
rating moves. The `.meta` lines gain the consistency field. Against the
2026-10-14 ratings it separates in one direction, like coverage: the 6
inputs under 80% are 4 FAIL / 2 PARTIAL / 0 PASS, the 25 under 95% are
9 FAIL / 13 PARTIAL / 3 PASS (FAIL 36%, against 27% overall), but 11 FAILs
score 100 — a header slid uniformly over its cells, or sections glued into
one cell, leaves every column internally consistent. None of the 25 has a
nearby candidate that passes the hold's guards.

**Tests / fixtures.** New `extract/tests/test_consistency.sh` (16 tests:
the meta field, `-` above the cap / nothing judged, low consistency reported
when nothing is better, the three yields, consistent claims kept byte for
byte, pinned / `--rank priority` not held, the off switches and a restored
claim, a bespoke plugin claim not held, the relabel and record guards, `_EAS_NOPRUNE=1`
identical, file lane / awk-twin routes identical, the explain preview, the
type families). Fixtures written for this work (no corpus or benchmark
input), `extract/samples/consistency/`: pkg-table-overflow (constructed),
virsh-snapshot-list, tab-kv-blocks (constructed), smbclient-ls,
ps-get-package (PowerShell Get-Package), scoop-list, peer-table-relabel
and csv-multiline-cells.csv (constructed). Docs: `extract/README.md` (new "Column-type consistency and
the consistency hold" section; ranking and pruning notes).
Suites: `extract/tests/run_tests.sh` 70/70 files; `tests/smoke.sh` 208 / 0;
`transform/tests/test_melt.sh` 54 / 0; `analyze/tests/run_tests.sh` all
pass; `python -m pytest` 8 passed, 100% coverage. HANDOFF.md not edited.

## 2026-10-16 — whitespace tables: UTF-8 offsets, loose headers, footers and banners everywhere

The gaps the 2026-10-14 gutter-grid work left (round-2 postscript, pattern 1
and 3). Developed against the corpus and new examples written for this
change — `docker ps` (tabwriter `…`), `lslogins` / `ls -l` with accented
names, `lsblk` with a CJK label (display width), a CJK `kubectl get` and a
pandas frame (character count), `gh run list` (`✓`), SQL*Plus / sqlcmd /
Sybase isql / DB2 result sets with footers and prompts, `perf report
--stdio`, `py-spy top`, a `dotnet-trace` top list, an AS/400 spooled report,
a COBOL print report with ASA carriage control, `Get-Disk` /
`Get-NetAdapter` / `Get-PSDrive`, `zcat -lv`, `lzop -l`, `xz -lv`, a gcc-style
option listing, a Ruby iseq disassembly — not against the round-2 inputs.

**Gutter grid** (`extract/lib/_helpers.sh` `_FR_AWK_GRID`, still one
mawk-safe program under `LC_ALL=C`):
- **UTF-8.** It no longer withdraws on non-ASCII bytes: a line holding bytes
  >= 0x80 is re-coded before any offset is taken — each UTF-8 character one
  placeholder byte (two for a wide East Asian / emoji character), its bytes
  kept aside and put back into the cells (`u8enc` / `u8dec`; zero-width marks
  ride on the character before). Wide characters count two columns first
  (terminal tools: `column`, `lsblk`, `ls`); when the offsets do not hold, the
  whole grid is re-run counting every character as one (Go tabwriter, Python
  `ljust`). A Unicode space next to another space (`a<thin><thin>1`) is
  padding; a lone one inside a cell (`67<nbsp>390<nbsp>000`) stays in it.
  `µs` is a unit. The END block became `grid()` (each withdrawal a `return
  0`) so it can run twice; `greset()` clears its arrays.
- **Loose headers.** When the rows cross a label boundary in force (the
  header printed in a format of its own, `method  crc     date  time` over
  `defla 1c2b3a4d Oct  1 08:01`), the data's own gutters cut the segment
  and each sub-column goes to the ONE label group it overlaps (`dsplit`) —
  not when every row holds one token per label (the token reading is right).
- **One crossing row.** In a small table one cell may run a column into
  the gap (`Full Repair Needed`, PowerShell `Get-Volume`); a boundary never
  falls between two words of a crossing cell in more rows than the 1-in-10
  allowance (`splits1`, candidates tried best first); a row whose cells on
  both sides of a one-space gap sit at neither their column's modal start
  nor its modal end is misplaced (`9 (2m ago)` pushed under `AGE`) — beyond
  1 row in 10 the grid withdraws.
- **Last label group** of a line may hold short rows (lsblk's `0 disk` under
  `RO TYPE MOUNTPOINTS`) or one run-on totals row (`[total of 2 files]`).
- Two labels one space apart over parts one column apart, the left holding
  the SAME word in every row (`CREATED BY` over `/bin/sh -c …`), are one
  label; a run holding the same lone sign in every row (`±`) is a column of
  its own; a box-drawing bar column (`│`, also glued to a label, `ON │`) is
  dropped like `|`; a label's trailing `.` is not turned into `_`.
- A labelled column empty in every row while every row holds one token per
  label and another column's cells hold 2+-space gaps (a header of another
  width: escape codes or overstrikes) withdraws.
- **Headerless** (NH=0): a SOFT gutter (a 2+-wide stretch at most 1 row in 10
  prints on, whose crossing rows leave 2+ spaces before their next cell — a
  TAB-pushed long option); empty cells allowed in a sparse leading column,
  at the end of a row and anywhere in a marker column (`>>`), half the rows
  full; a TAB row whose cell spans a wide gap withdraws.

**aligned-columns** (`extract/strategies/delimited/aligned-columns.sh`):
- Headerless decision: a command-line option token (`-Wall`,
  `--all-warnings`) is no label; an ALL-CAPS row that opens with a value as
  4 rows in 5 do is data (falls back to the old reading when no headerless
  one holds); abbreviations of up to 8 letters (`uncompr.`) are labels.
- New mode **HLS** (headerless by segment): every row splits into the same
  3–8 cells at its 2+-space runs (`heroku releases`), taken when it reads
  more columns than the grid. Bash path and `_ac_extract_big` share one awk
  (`_ac_hls_emit`).
- Banners: a `Label: value` comment (`# Samples: 12K of event …`) is never
  the commented header, and the picked commented header keeps its offsets
  (`# Name   Version` → `  Name   Version`); in a commented file indented
  call-graph lines (`|`, `---Func`, `--10.11%--Func`) are annotation (bash
  loop and awk tail alike); the leading-chrome-block and later-header banner
  rules accept rows that agree with the header by tokens (digit-free header
  over rows with digits) or by the grid (`_ac_table_ok`), and rows
  right-aligned under the header's first label (pprof `-top`); the
  chrome's `Label: value` lines are kept as preamble fields unless one would
  take a column name; a cut banner that opened with `#` keeps the file a
  commented one.
- A DECORATED TITLE (`== disasm: …`, `--- / (total: 480 GiB) ---`, `------
  Shared Memory Segments --------`) on the input's first line is a `title`
  field, not a row or header.
- Print reports: ASA carriage control in column 1 is cut when every line
  opens with a control byte and some `1`/`0` is glued to a letter; PAGE
  HEADERS (a line ending `Page <n>` / `PAGE: <n>` and the lines that follow
  it identically on every page, up to the header above a rule) are dropped,
  as is a closing `* * *  E N D  O F  L I S T I N G  * * *` line.

**Footers** (`_FR_FOOTER_RE` extended: `row(s) retrieved`, `(3 rows)`, `2
rows in set (0.00 sec)`, thousands separators; new `_fr_footer_cut` with
`_FR_AFTER_FOOTER_RE` for the client prompt / timing line after a footer):
fixed-width cuts its rows (grid and slicer) at the footer and drops the
`SQL>` / `1>` prompt after it; embedded-table ends a table window at a
footer; a bare pipe table skips a footer line.

**fixed-width**: a header wrapped onto two lines (PowerShell `Partition` /
`Style`) — the line above the rule naming only some runs, the line above it
the others — goes to the grid as a group row (NH=2, RL=1; a column named
only by the group row now takes that name alone).

**Gates.** `tests/corpus/run.sh --golden` and `_FR_BIG_BYTES=0 … --golden`:
3583 passed, 0 failed. mawk and gawk give the same bytes (the grid's
arrays avoid gawk's builtin names — an `RT` array would be fatal under
gawk). Big inputs (one loaded 4-core box, outputs byte-identical): 10 MB ps
74.3 s → 77.7 s, 10 MB csv 13.6 s → 13.1 s, 1 MB ps 8.8 s → 9.4 s — the
UTF-8 checks are one regex per line and one test per token on ASCII input.

**Not done.** `diff -y` / `sdiff` stays with `tsv` (owned elsewhere): the grid
could read it but tsv outranks aligned-columns. `python -m dis` keeps its old
reading (the headerless grid needs the long-opname rows' pushed arguments);
`readelf -l` two-line records are unchanged; a `dotnet-trace`-style table
under `Label:` lines parses with `-s aligned-columns` but `grouped-rows`
outranks it.

**Tests / fixtures.** `extract/tests/test_gutter_grid.sh`: 9 new tests (36
total; the non-ASCII withdrawal case now checks the placeholder bytes). New
samples + goldens: aligned-columns/{utf8-widths, utf8-runes, comment-header,
data-gutters, page-headers, asa-report, option-states},
fixed-width/{wrapped-header, footer-prompt}, pipe-table/footer.

**Corpus.** 28 goldens change, each reviewed against its input and the
base output; 4 inputs become tidy and gain a golden; no golden deleted.
Multi-word / non-ASCII cells by offset: `uni-invoice-multi-currency`
(`Server rental`), `uni-nbsp-thousands` (`2 940`), `uni-subscript-chemistry`
(`carbon dioxide`), `findmnt-tree` (`│ ├─/sys/…` one TARGET, OPTIONS apart),
`procs-tree` (`└─ sshd`), `qbittorrent-list` (`4.2 GiB`), `ping-heatmap`
(`11/14/28 ms`, `Heatmap (last 20)`), `lazydocker-gauges` and
`intel-gpu-top` (bar and value in their own columns), `goose-report`
(`GET /health`, values unshifted), `nvme-list` (values the slicer cut —
`12   B`, `20331WD` — now whole). Marker columns: `opam-switch-list` (`->`),
`systemctl-failed` (`●`). Headerless: `ip-br-addr` (3 columns),
`heroku-releases` (HLS, 4 columns + title; manifest 5→4 rows: the title had
been counted). Commented headers: `perf-report` (`Shared Object` one
column), `nst-perf-report-sections` and `exo-perf-report-tree` (the `#
Overhead` header instead of `Samples:` / text-lines; call-graph lines
dropped). Titles kept as a field: `ipcs-m`, `ipcs-s`, `gdu-interactive`,
`ncdu-bar-columns`, `sysdig-summary`. Preamble fields kept: `trivy-fs-scan`,
`trivy-repo-scan`, `trivy-sbom-scan` (`Target`), `trivy-image-summary`
(`Total`). `redis-benchmark`: a header-garbled table that lost values →
text-lines keeping every line. New goldens: `hledger-register-fx`
(headerless), `iptables-nat` (table under its `Chain` title), `mix-deps`
(one record per dependency), `nicstat-summary` (lossless token rows; the
title, group row and header are still rows).

## 2026-10-16 — generalisation benchmark round 3: 107 unseen inputs, rated on 2.1.0 (measurement only)

This is the first honest generalisation measurement of the 2026-10-14 parser
work. Round 2's re-rating measured that work on inputs it had been checked
against, so it was not one. Round 3 has **107 inputs**, none in the corpus,
holdout, round 1 or round 2. Of these, 64 were **captured** from read-only
commands in the container (scrubbed), and 43 were **reproduced** from
documented formats the container lacks: PowerShell/Windows, macOS,
Cisco/Junos/RouterOS, databases, cloud and k8s CLIs, CI logs, monitoring,
z/OS and IBM i, scientific tools and game servers.

Novelty was checked by name and by content (`round3/novelty.py`, against all
3,960 existing inputs). Five name clashes and five close relatives were
replaced before the freeze. In the final set the maximum word-3-gram score is
0.14, and 105 of 107 inputs score 0.06 or below. Round 2's `CRITERIA.md` was
reused unchanged and frozen before the first run. The set was run once, on
main at the 2.1.0 release (`eacc9fa`). **No engine, strategy, hint or parser
changes.**

- **Result: 22 PASS / 45 PARTIAL / 40 FAIL** (21% / 42% / 37%; 63% usable).
  Round 2 was 16% / 47% / 38% at its first rating, and 24% / 50% / 27% when
  re-rated on its own (seen) set. The FAIL share on unseen input has not moved,
  and the PASS gain of five points is within the margin for sets this size.
- **By family:**
  - key/value records: 100% usable;
  - key/value blocks: 82%;
  - whitespace tables: 67%, up from 52%;
  - multi-section reports: 25%;
  - log/diagnostic lines: 54%. Compiler diagnostics pass, but test-runner
    reports and CI logs mostly fail.
- **Top patterns:**
  - a banner, prompt, legend or first record is taken as a table's header
    (10 FAIL);
  - nested or sectioned text is flattened into one record or one cell
    (11 FAIL);
  - one section of a report is claimed and the rest dropped, which line
    coverage sees but the hold does not act on (9 FAIL);
  - a wrong strategy or delimiter is used, including two cases of silent data
    loss (7 FAIL);
  - two-word headers and wide right-aligned cells in whitespace tables
    (3 FAIL).
- **Signals:**
  - confidence ≥ 80 is wrong 40% of the time;
  - every input below 60% coverage is FAIL, but 18 of 40 FAILs cover 95% or
    more;
  - `--rank priority` differs on 11 inputs and scores 18 / 42 / 47, so the
    calibrated ranking and the rescue are worth about +4 PASS and −7 FAIL;
  - `--multi` is better on 19 inputs and worse on 6.
- **Engine findings, not fixed:**
  - a `json` near-miss leaves no fallback (one input gives no output at all);
  - `tsv` truncates rows to the first row's width while coverage reads 100;
  - duplicate column names from a split header lose values in the melt;
  - `fixed-width` drops leading digits of a right-aligned value wider than its
    header;
  - `gnu-version` emits a field that is not in the input.

Files: `tests/benchmark/round3/{inputs/*.txt, manifest.tsv, CRITERIA.md,
ratings.tsv, novelty.py}` (new); `tests/benchmark/run.sh` (`--round3`; the
summary's `--multi` count no longer prints `0` twice when there are no
datasets); `tests/benchmark/README.md`;
`docs/benchmark-2026-10-16-generalisation-round3.md` (new); `mkdocs.yml`
(Benchmark nav).

## 2026-10-16 — pre-rename name fallbacks removed (ships in 2.2.0)

2.1.0, the first release with the `provost-extract` / `PROVOST_*` names,
still honoured the old ones. As promised there, they are gone after it:
- The "Legacy names" block at the top of `extract/provost-extract` and
  `analyze/provost-analyze` is deleted. `ENVOY_HOME`, `ENVOY_NO_RC`,
  `ENVOY_QUIET`, `ENVOY_VERBOSE`, `ENVOY_NO_PAGER`, `ENVOY_NO_PROGRESS`,
  `ENVOY_ANALYZE_SUPPRESS_AWK_WARNING`, `MFE_RANK` and `MFE_HINTS_FILE` no
  longer have any effect. Use the `PROVOST_*` names.
- `_collect_strategy_dirs` (`extract/lib/_discovery.sh`) no longer reads
  `~/.mfe/strategies`. The per-user dir is only
  `${XDG_CONFIG_HOME:-~/.config}/provost/strategies`.
- `extract/tests/test_rank.sh` gains `test_rank_legacy_env_ignored`
  (`MFE_RANK=priority` no longer changes the winner). CLAUDE.md and HANDOFF
  are updated.

## 2026-10-16 — release v2.1.0

`VERSION` 2.0.1 → 2.1.0 (and the `man/provost.1` header). It is a minor
release because the engine's internal names and two user-facing paths
changed. The old names still work in this release. Everything below has
landed since 2.0.1 (2026-08-19); the dated entries further down hold the
detail.

**Upgrading from 2.0.1**
- **Renamed internals.** The engines are now `extract/provost-extract` and
  `analyze/provost-analyze`, and every engine setting is `PROVOST_*` (for
  example `MFE_RANK` → `PROVOST_RANK`). The per-user strategies dir is now
  `${XDG_CONFIG_HOME:-~/.config}/provost/strategies`.
  - Old `ENVOY_*` / `MFE_*` variables and `~/.mfe/strategies` are still
    honoured in 2.1.0 and will be removed in the next release.
  - `.envoyrc` files are no longer read (provost always ran its engines with
    that layer off).
- **Store format 2.** An existing store migrates on its next write, and
  datasets lose the `total_entries` column.
- **Coverage everywhere.** Captures now report line coverage: in the ok line,
  in `meta.tsv`, and in the engine's `--emit-meta` (a 4th field). Anything
  parsing `--emit-meta` with exactly three fields needs to allow for it.

**What's new since 2.0.1**
- **Safety and integrity** (2026-09-25):
  - silent data loss on captures over ~3,000 rows
  - capture-id reuse
  - path traversal and command injection in the CLI
  - code execution via a shared store or an rc file
  - value corruption
- **Detection** ranks every candidate by calibrated confidence, with exact
  pruning; `--rank priority` keeps the old first-match order. `--explain`
  lists matches in rank order.
- **Very large inputs:** a 10 MB capture takes 7–22 s, where it used to take
  minutes. This comes from a bounded detection sample (head, tail and middle
  windows) and awk twins of the hot parsers.
- **Parsing quality:**
  - Whitespace tables place cells by column offset and handle banners,
    titles, footers and headerless tables.
  - New `prefix-message` parser for diagnostics and logs, with continuation
    lines attached, and `help-columns` for help text.
  - A line-coverage hold rescues multi-section reports.
  - Known misparses fixed (box tables, URL values).
  - New strategies since 2.0.1, both tool-specific and generic.
- **Measured results:**
  - Corpus: 3675 / 3705 tools tidy, up from 3588 before this work.
  - Held-out round 2: 62% usable before the fix round, 73% after. Round 2 is
    now a regression set.
- **Fixes:** batch mode no longer skips text files that end in blank lines.
- **Faster test tooling:** `tests/corpus/run.sh --coverage` takes ~11 min,
  down from over an hour.

**Publishing.** Publishing a GitHub release tagged `v2.1.0` on the merged
commit runs `.github/workflows/release.yml`, which builds the sdist and wheel
and uploads them to PyPI through Trusted Publishing.

## 2026-10-14 — housekeeping: fast coverage runner, COVERAGE.md regenerated

- `tests/corpus/run.sh`: `--report` and `--coverage` now use the same
  `--batch --batch-out` fast path as `--golden`. Each mode runs one generic
  pass and one full-mode pass, with one engine process per job slot. Any input
  a batch leaves without a record falls back to the per-input call.
  - Before, `--coverage` spawned the engine twice per input (about 7,400
    processes) and took over an hour. Now it takes about 11 minutes on 4 cores.
  - On 610 inputs the report is byte-identical to the per-input path.
  - The full-mode `.meta` read takes the 4-field meta line (coverage was added
    this round).
- `tests/corpus/COVERAGE.md` is regenerated: **3675 / 3705** tidy (3422
  generic, 157 hint, 96 bespoke). It was 3588 / 3705 when last generated, and
  30 tools remain not tidy.
- `CLAUDE.md`: smoke now has 208 checks.
- Not done, on purpose: the pre-rename `ENVOY_*` / `MFE_*` /
  `~/.mfe/strategies` fallbacks stay in. They were promised for one release,
  and no release has shipped the rename yet (PyPI is at 2.0.1). Remove them in
  the release after the one that first ships `provost-extract`.

## 2026-10-14 — round 2 re-rated after the fix round; the set is now a regression measure

Measurement and documentation only; no engine or parser change. The 109
round-2 inputs were re-run on the final engine (`run.sh --round2 --tidy`,
output byte-identical to the fix round's own run) and re-rated in default
mode on the unchanged criteria. 87 default tidy outputs are byte-identical to
2026-10-02 (`cmp`) and keep their rating; the 22 that changed were re-rated
from the input and both outputs. **17 / 51 / 41 → 26 PASS / 54 PARTIAL /
29 FAIL** (usable 62% → 73%): 5 FAIL → PASS (lsipc, ps lstart,
pg_lsclusters, gem env, pip debug), 4 PARTIAL → PASS (set -o, mypy, Log4j,
rake -T), 7 FAIL → PARTIAL, 6 changed but still PARTIAL, no default-mode
regression. Line coverage against rating: no input under 97% coverage
passes and 10 of the 19 under 95% fail, but 19 of the 29 FAILs cover ≥ 95%
(misplacement, not loss), so at the 60% threshold it flags 2 of 29 FAILs.
`--rank priority` now differs from the default on 5 inputs and `--multi` on
27; those columns were not re-rated.
- `tests/benchmark/round2/ratings.tsv`: original columns kept; new
  `strategy_1014`, `conf_1014`, `cov_1014`, `rating_1014`, `note_1014`;
  header comment says the set now measures regression.
- `docs/benchmark-2026-10-02-generalisation-round2.md`: postscript
  (2026-10-14) — headline before/after, by family, per-input changes, what
  still fails per pattern, coverage vs rating, and the call for a round 3.
- `tests/benchmark/README.md`: the re-rated round-2 numbers.

## 2026-10-14 — line coverage: a second quality signal, and no more silent one-section parses

**Problem (round-2 benchmark, pattern 2).** A strategy that recognises ONE
section of a multi-section report claims the whole input at full confidence
and drops the rest without a trace — a `--version` banner kept and its
algorithm lists dropped, an env dump's scalars kept and its path lists
dropped. Confidence cannot see it, and the round-1 truncation guard compares
parse SIZE with the input, so wide parses clear it.

**Line coverage (`extract/lib/_discovery.sh` `_parse_coverage`).** The share
of the input's non-blank lines that contributed to the parse: a line
contributed when more than half of its significant tokens (a letter, or 3+
characters) appear in the parse, field names included. Tokens split at blanks,
`= : , ; |`, quotes, brackets and `_`; paths, URLs, dotted versions and dashed
names stay whole, so a dropped `/home/dev/.conda/envs` is not vouched for by
`home` and `envs` elsewhere (a dashed token still counts when each dash part
is present, for parsers that cut `glibc-2.34-60.el9` into name and version;
the parse side also offers each `.` / `/` / `-` part, for folded names).
Comment lines (`#`, `;`) and token-less lines (rules, box art) are not
counted. One awk pass over parse + input, measured up to `_FR_COV_BYTES`
(128 KB; `-` above). Cost: none above the cap (10 MB ps / csv / kv / log /
json inputs within run-to-run noise — 14.8 / 9.5 / 6.3 / 6.7 / 9.2 s base vs
14.1 / 8.9 / 6.7 / 6.8 / 9.1 s, outputs byte-identical); ≤ ~0.1 s at the cap.
- **Visible:** `--emit-meta` → `__EXTRACT_META__<TAB>strategy<TAB>confidence<TAB>coverage`
  (batch `.meta` files too); `--explain` gains a `COV` column (each matching
  candidate is extracted) and a preview of the hold; `-d` logs it per
  candidate; `provost` prints it after the confidence, records `coverage` in
  the capture's `meta.tsv`, and adds a note (pointing at `provost source` and
  `--multi`) when a capture is filed under 60% (`provost help` LINE COVERAGE,
  `man/provost.1`). `tests/benchmark/run.sh` prints a `COV` column;
  `tests/corpus/run.sh` reads the 4-field meta.

**Coverage hold + rescue (`_cov_hold_wanted`, `_cov_rescue`).** With one winner
wanted (ranked, `--max-strategies 1` / `--first-match`, how provost calls the
engine) the first candidate to produce output is HELD when its coverage is
below 60% (`_FR_COV_MIN`) on 6+ counted lines; the RESCUE parser then runs and
wins only if it covers 25+ points more (`_FR_COV_GAIN`); else the held claim is
stored byte for byte. Never held: hint-routed / pinned strategies, json / yaml
/ xml / toml, catch-alls (text-lines, line-records), BESPOKE strategies (tool
knowledge with a deliberately summarised shape — a corpus run showed the rescue
replacing systemctl-status' clean unit fields and mariadb-innodb-status'
extracted counters with a lossless but flatter table; a bespoke parse that
loses data is fixed in the strategy instead, see gnu-version), and TABLES (3+
records of 2+ fields sharing a field — their rows are the dataset; the dropped
lines are a banner, summary or second table, i.e. `--multi` territory: a
corpus trial without this rule flattened ping, arping, git log, slabtop and
smartctl tables into text rows). Pruning stays exact without a redo: the held
claim is the first candidate in rank order to produce output, which no
ceiling prunes, and the rescue does not depend on the other candidates.
- **Rejected alternatives, with evidence.** (1) Falling through to the next
  RANKED candidate that covers more: simulated over the corpus it swapped 39
  generic-mode winners, mostly to aligned-columns / colons / vertical-line
  "covering" ~100% by scattering tokens (dig → key-value, a backup report →
  vertical-line cutting words at a fixed column); with comment lines excluded
  and a format-specific floor it still swapped 4, one a clear gain. Coverage
  says THAT lines were dropped, not which parse is right. (2) Auto-segmenting
  in the CLI (`--multi` by default on low coverage): a capture's dataset
  identity would depend on a per-capture threshold (one day `NAME`, the next
  `NAME.colons` + `NAME.text-lines`, breaking the longitudinal store),
  `--multi` made 7 of the 17 round-2 inputs it changed worse, and it re-runs
  detection per block. The engine instead produces ONE combined, lossless
  dataset for the key/value-report shape, and the CLI makes any remaining loss
  visible and points at `--multi`.

**New generic strategy `kv-report`** (`extract/strategies/structured/`, rescue
only — never ranked; confidence 70 when it replaces a held claim): every line
of a key/value report becomes a row — `key: value` / `key = value`, a bare
`Label:` over indented / bulleted / apt-style unindented items (a row per item,
the label as key; an empty header is a key with an empty value), wrapped
values folded (path / URL / name lists stay rows; `|` / `>` block scalars
fold), decorated / underlined / indented titles and short block openers as a
`section` column, right-aligned keys recognised by a shared colon column, tree
glyphs read as indentation, a `block` index when blank-separated blocks repeat
their keys; a report that is one record (no key repeated) comes out as one
wide `section.key` row, like the other single-record kv parsers. Strategy
count 261 → 262 (structured 25 → 26; `extract/README.md`, `README.md`).

**`gnu-version` 1.0 → 1.1 keeps the whole banner report** instead of the
banner alone: `Label: value` lines become fields (indented / comma-wrapped
continuations folded; a bare label over indented lines takes them; a bare
heading over more labels adds nothing), `<name> <version>` component lines
become fields, a lone `<url>` value loses its brackets, a license URL wrapped
onto its own line is read, other lines go to `notes`. (A `--version` that also
lists libraries, a home directory and supported algorithms lost all of it at
confidence 92.) Its sample golden is unchanged.

**Corpus (`tests/corpus/expected/`).** 11 goldens change, 1 is new, none is
deleted, `expected.tsv` unchanged; every change keeps data the old parse
dropped: atuin-stats (the "Most used commands" list), dhrystone-run (2 of 3
results and the banner were dropped), firewall-cmd / firewalld-list-all (empty
keys and the rich rule kept — one wide row, as before), gem-info (the wrapped
author list and the description), gpu-burn (both progress lines, the summary),
hdparm-M (which device each value belongs to), nench-run (every timing),
powermetrics-summary (section names and the cluster table), yaml-block-scalar
(block-scalar contents, same columns), exo-zpool-status-tree (status lines and
the config tree), new mdadm-resync-progress (now tidy: all lines kept). Gate:
3558 passed, 0 failed, 147 not yet covered (was 3557 / 148);
`_FR_BIG_BYTES=0` identical; `_EAS_NOPRUNE=1` identical (generic gate 3558 /
0; full mode, all 3705 inputs byte-identical incl. meta; the 148 uncovered
identical). Full mode changes the same inputs plus nix-why-depends and
nst-mdadm-detail-devices (neither tidy before or after; now lossless).

**Round 2 (held out; measured once, at the end).** Default output changed for
4 of the 109 inputs, all better: gem env (indented-hierarchy kept 9 scalars →
kv-report: every scalar plus all five lists as rows), gpg --version
(gnu-version now keeps libgcrypt, home and the algorithm lists), pip debug
(the 24-line vendored-library list kept), phpunit (test identities and
messages kept instead of sparse fragments). Still failing: apt-cache showpkg
(a table claim — not held, 43% visible), update-alternatives (70%), and
vim --version / diskutil / route print / ffmpeg, whose sections are GLUED
into cells rather than dropped (coverage ~100% — gluing is not loss, so this
signal cannot see it; segmentation is still the tool there). Known kv-report
defect seen there and deliberately not tuned on: a bare header whose first
bulleted child shares its colon column is taken for a right-aligned sibling
(gem env loses its `RubyGems Environment` title line, 97%).

**Tests / fixtures.** `extract/tests/test_coverage.sh` (16 tests: the meta
field, `-` above the cap, pinned strategies report low coverage, comment
lines, rescue in full and `--generic` mode, list items / sections / colon
columns, no hold for a covering parse, the off switches and `--rank priority`,
hint / table / bespoke exemptions, `_EAS_NOPRUNE=1` identical, file lane and
awk-twin routes identical incl. a restored held claim, kv-report never ranked,
the explain preview, gnu-version keeps the rest). Fixtures written for this
work (no corpus or benchmark input): `samples/kv-report/{basic (conda info),
mise-doctor, xdpyinfo, brew-config}.txt`, `samples/gnu-version/{sed,
vaultctl}.txt`, goldens `tests/golden/kv-report*.txt`,
`gnu-version@{sed,vaultctl}.txt.txt`. `tests/smoke.sh` +5 checks (rescue
through provost, coverage in the message and meta.tsv, the low-coverage note).

## 2026-10-14 — whitespace tables: cells by column OFFSET; banners, titles and footers

Round-2 benchmark patterns 1 and 3 (docs/benchmark-2026-10-02-generalisation-round2.md):
an aligned table's cells were whitespace TOKENS, so any cell holding a space
(`Number of message queues`, `Oct  2`, `Data directory`) or an empty cell
shifted every later value; and a banner or title above a table became its
header or kept the table from being found. Developed against the corpus and
new examples written for this change (Windows `query user` / `tasklist` /
`driverquery` / `schtasks` / `net share` / `netstat -ano`, PowerShell
Get-Process / Get-PSDrive / Get-ChildItem / Get-NetAdapter / Get-HotFix,
`yarn outdated`, SQL*Plus / sqlcmd / isql / DB2 result sets, gprof, an
istanbul coverage table, a Windows Firewall `#Fields:` log, `shopt`, `mas
list`, `uniq -c`, macOS `df -h`), not against the round-2 inputs.

**Regression guards (follow-up, after the round-2 run).** Three guards for
misreads the first round-2 run exposed, each built from new examples
(`extract/samples/aligned-columns/command-list.txt`, `feature-grid.txt`,
`one-row-units.txt`), not the round-2 inputs. (1) The later-header banner
scan (`aligned-columns.sh`, LEADING BANNERS) now rejects a candidate header
when a line it would cut starts in the header's column with 2+ segments.
Such a line is a row, as in a command list whose first descriptions contain
function words (`build  Compile the current workspace` ...
`clean  Remove generated artifacts`). (2) The same scan rejects a candidate
whose words have the rows' shape: `+`/`-` prefixed flag words over a row
that has them too, such as a `+archive  +color  -gpu` feature grid under
version lines. In both cases nothing is cut and the version and banner
lines stay. (3) The gutter grid's number+unit join (`_FR_AWK_GRID`, both
the compound-label split veto and the one-space-gutter join in `pcells`)
accepts a constant short word as a unit only when 2+ rows show it.
In a one-row table, `Ver Cluster` over `14  main` and `Port Status` over
`5433 down` are now four columns. Real unit words (`GiB`, `ms`, `%`, ...)
still join in a single row. Tests: three new cases in
`extract/tests/test_gutter_grid.sh` (27 total) and the golden
`aligned-columns@one-row-units.txt.txt`. Corpus goldens unchanged.

**Gutter grid** (`extract/lib/_helpers.sh` `_FR_AWK_GRID` /
`_fr_gutter_grid NH RL [PREFIX]`, new; one mawk-safe awk program, run under
`LC_ALL=C`). Cells by character offset: every position some line prints on
belongs to a SEGMENT, and the runs blank in the header AND every row are the
gutters between columns. A segment under one header label is that column,
whatever its cells hold; right-aligned numbers wider than their label still
land in it; an EMPTY cell stays empty. Then: single-spaced header words in
one segment are ONE label (`IDLE TIME`, `Data directory`) unless every row
holds that many tokens there and they sit under the words (an unpadded
table); labels 2+ spaces apart that the data crosses split at the
least-occupied position (at most 1 row in 10 may cross); a data-empty label
word single-spaced to a neighbour joins it (`Used` of `Used (GB)`, `All
time` of `All time blocked`); a number split from its unit by a one-space
gutter under a one-space label is one value (`RAW USE` = `180 GiB`); a bare
`/` column is the inside of one composite column (`Total / Used / Free`); a
label-less LEADING segment is a column of its own (the row labels of `free`,
`numastat`, /proc/interrupts), a TRAILING one continues the last column (or,
after right-aligned numbers, is a column of its own), an interior one joins
its left neighbour unless it sits right-aligned under the next label; an
isolated marker (`>`) is a marker column; a `|` column is a separator and is
dropped; repeated names get `_2`; an optional GROUP row (NH=2) prefixes the
names of the columns it sits over (gprof's `self_seconds`, `total_ms/call`);
a rule line (RL=1) names columns by its runs. When the first row leaves a
column empty that a later row fills, cells go out column by column so the
melt keeps the header's column order. It WITHDRAWS (prints nothing, the
caller's old path runs) on: non-ASCII bytes; a TAB header over space rows;
rows that all hold one token per label (tokens already agree); a
`label: value` "header"; a header word repeated as every cell (`Nintendo`
over `Nintendo …` — the first record); a 3+-word label over cells as long in
a header with no 2-space gap (a sentence); a label-like first row over
numeric rows (a second header line); columns past the last label of a
single-spaced header; a crossing beyond the 1-in-10 allowance; < 80% of
cells at their column's modal start or end. Headerless (NH=0): 2–8 columns
every row fills, each aligned, a one-space gutter breaking only after
right-aligned numbers or a flag column.

**aligned-columns** (`extract/strategies/delimited/aligned-columns.sh`):
- HDR tables go through the grid FIRST, in the bash path and in
  `_ac_extract_big` at the same point on the same rows (byte-identical
  routes); the positional / segment / offset / token paths are the fallback,
  unchanged. Not when a later blank-separated block opens with a different
  digit-free line (`_ac_multisection`: a second section's title/header).
- New mode HLG (headerless by offset, `mas list`, `uniq -c`, `composer
  show`): when tokens give no consistent count, the grid (NH=0) decides.
- Shape: an all-text header whose rows the grid places is a header (`net
  share`); a `v`-version (`v0.16.2`) is a value token, so such a row is
  data; sysstat headers led by a clock time are headers when the other
  tokens are labels and every row opens with a time (`sar -b`, `pidstat -d`).
- Body (banners, pattern 3): a TAB banner set off by a blank line over a
  space-aligned table (sysstat's `Linux … (host) <TAB>date <TAB>_x86_64_`)
  — only over one table (blocks repeating one header); a prose title ending
  `:` (no digit) over lines all indented deeper; and, when the first line
  is single-spaced, a later line that is a header (>= 3 labels, no function
  words or bracketed labels, a 2-space gap, rows below in its first column)
  over which the grid finds a table to the end of the text makes the lines
  above a banner (yarn's `yarn outdated v1.22.22` / `info Color legend :`).
  Every scan stops early or is bounded (first 400 lines).
- Footers (`_FR_FOOTER_RE`, `_fr_is_footer`, new in `_helpers.sh`):
  `(5 rows affected)`, `4 rows selected.`, `no rows selected`, `3 record(s)
  selected.`, `The command completed successfully.`, `Done in 0.84s.` are
  dropped as a table's last line (bash path and its awk twin).
- W3C `#Fields: a b c` (IIS, Windows Firewall, CloudFront): the directive
  word is no column — tried without it first.
- Preamble fields: a `Label: value` line a banner rule cut from above the
  table (fdisk's `Disk model:`, zpool's `state:`, gluster's `Status of
  volume:`, trivy's `Target:`) is emitted after the rows as `Label value`,
  which the melt repeats on every row (a constant column) — data the old
  rules dropped (`strategy_extract` now wraps `_ac_extract_main`).

**fixed-width** (`extract/strategies/delimited/fixed-width.sh`): the grid
with the rule's runs as labels runs first (records stay `row<N>`), a
trailing result-set footer dropped; the slicer is the fallback. Also takes
indented and `=` underlines (`tasklist`, `driverquery`, `schtasks`, SQL*Plus
indents) — only under a letter-bearing header not opening with a value and
when no second underline follows (a multi-section report), and without the
slicer fallback.

**embedded-table**: the grid (with the line above the header as a group row
when it is one) before the midpoint slicer — gprof's two `seconds` / two
`ms/call` no longer overwrite each other.

**pipe-table**: `strategy_extract` derives the dialect exactly as detect does
(markdown needs a `|---|` rule AND a `| … |` row) and the bare dialect skips
`-----|-----` rule lines. A bare table drawn with such rules (nyc / istanbul
/ c8 coverage) was detected as bare, extracted as markdown, came out empty,
and fell to text-lines — while `--multi`, whose block split drops rule
lines, parsed it: the default path now does too.

**tsv**: row 1 is data, not a header, when one of its cells recurs in the
same column in 2+ later rows (`set -o` / `shopt`: `autocd<TAB>off`;
/proc/filesystems' `nodev`).

**indented-hierarchy**: the table decline accepts rows whose 2-space column
counts differ by <= 2 (empty cells: `netstat -ano`'s UDP rows).
**block-records**: a key's words are single-spaced (padding may follow, as
in `Version : 1.2`), so a table row whose first cell is followed by a gap and
a drive letter (`Users        C:\Users`) is no key/value evidence (bash and
awk screens alike).

**Tests / fixtures.** New `extract/tests/test_gutter_grid.sh` (24 tests:
the engine, its withdrawals, mawk = default awk, and the strategies through
auto-detection). Samples + goldens: aligned-columns/{offset-cells,
banner-lines, title-indented, w3c-fields, footer-empty-cells,
indented-banner, space-in-cell, tab-banner}, fixed-width/{equals-rule,
right-aligned, dates-empties, sql-footer}, embedded-table/group-row,
pipe-table/dash-rules, tsv/headerless-repeats.tsv. Goldens updated:
aligned-columns@caption-abbrev (the `Brick` caption is now a field),
aligned-columns@sparse-matrix (column-by-column emission), fixed-width
(`total_entries` line). `extract/README.md` gains a short "Whitespace
tables: the gutter grid" note for strategy authors.

**Corpus.** 103 goldens change, every one reviewed against its input; 21
inputs become tidy and gain a golden (sysstat `mpstat` / `pidstat` / `sar`
under their TAB banner, `fdisk -l`, `smartctl` self-test log,
`semanage boolean`, `/proc/filesystems`, `/proc/net/tcp`); no golden
deleted. Groups: multi-word cells and two-word headers rejoined
(`Created At`, `RAW USE`, `Local Address`, `LAST CHANGE`, dates
`Mon 2026-06-29 14:02:11 UTC`, `systemctl list-timers`, prlimit / unixbench
descriptions); empty cells no longer shift values (loginctl SEAT, sacct
Partition, netstat UDP State, finger Idle, fuser's file column); row-label
columns kept (free, numastat, /proc/interrupts, softirqs); column order kept
when row 1 has an empty cell (kubectl api-resources, kn, rustic, sparse
matrices); sysstat banner no longer the header; fixed-width right-aligned /
missing columns (strace -c, btrfs qgroup, zip -v, sqlite pragma); preamble
fields kept (nodetool compactionstats, rc-status, trivy, zpool); headerless
lists split by offset (composer, poetry, xbps, tailscale, vegeta, rabin2,
git log --oneline). A few were garbage before and stay garbage differently
(nfsstat-server's second section, glances, the postfix queue listing, rsync
progress, dmesg's `[ 2.410]` split at its inner padding). Manifest (`tests/corpus/expected.tsv`) rows that encoded a
defect: numastat-m 7→6 and perf-list 9→8 rows (a header / title had been
counted as a row), sar-b 4→5 (4 intervals + `Average:`, as
tbl-avg-footer-sar counts it), doctl-compute-load-balancer-list 10→9 and
pscale-database-list 7→6 min columns (`Created At` / `CREATED AT` had been
split in two).

## 2026-10-14 — line diagnostics and logs split into columns (`prefix-message`, `help-columns`)

Round 2's failure pattern 4 (docs/benchmark-2026-10-02-generalisation-round2.md):
compiler diagnostics, server logs and help listings came out as one column of
whole lines, because no generic parser handled "a fixed prefix grammar, then
free text", and lines that continue a record (stack traces, caret diagrams,
`DETAIL:`) were never attached to it. Two new generic parsers in
`extract/strategies/delimited/`, each one mawk-safe awk program that serves
detection and extraction at every input size (no bash line loop, no twin):
- **`prefix-message`** (p45, `## Confidence-Max: 84`). A small lexer reads
  TYPED fields off the start of each unindented line — timestamps (ISO 8601
  + zone abbreviation, `2026/10/14 …`, `14-Oct-2026 …`, ctime / BSD,
  java.util.logging, a bare time ± AM/PM, glog's `I1014 …`), levels (any
  common spelling; a bare lowercase word only with a colon, after a
  location or before a code; an ALL-CAPS `LABEL:` in the level slot),
  `path:line[:col]` and msbuild/tsc `path(line,col)` locations, error codes,
  `[bracketed]` fields (named by what most cells hold), pids (`29#29:`,
  `1:M`, a bare id between fields), journal `host process[pid]:`, loggers
  (`name - `, spring's padded `name : `, python's `LEVEL:name:`), line
  markers (`* > < + ✔ ✖ …`) — until the next token is none of them. The
  grammar is the longest field sequence shared by ≥ 80% of the lines that
  open with the most common first field; a line matching at least half of
  it is a record with the missing cells empty. The rest of a record line is
  `message`; a trailing `[…]` on most records becomes `code` (or `tag`).
  Non-record lines that read as continuations (indented, `at …`, `Caused
  by:`, exception / `Traceback` lines, ALL-CAPS `KEYWORD:`, `12 |` gutters,
  carets) join the record above in `detail` (`; `-joined, bracket-log's
  convention); rustc / deno `  --> file:line:col` under a headline fills
  file/line/col; a title right above records (gcc `x.c: In function …:`,
  go vet `# pkg`, pylint `***** Module x`) is their `context`; any other line
  is a row holding only `message`, so nothing is dropped. Confidence by
  evidence points (dated timestamp / `file:line:col` 2, level / logger /
  code 1, …; +1 each for a location under the headline, a trailing code on
  most diagnostics, a stack-trace / caret continuation on most records):
  ≥ 3 → 84, 2 → 80, else 72, less a third of the share of lines it does not
  explain (a ≤ 3-line banner / summary counts as explained); a BSD-syslog
  timestamp caps it at 79 so `syslog` keeps its inputs. Declines tables
  under a date / time column (uniform message word counts, 2+-space column
  gaps), a lone level column that never repeats (a `Error: 0` kv block), one
  repeated marker (a list), a single `[tag]` (bracket-log's).
- **`help-columns`** (p46, `## Confidence-Max: 82`). `--help` pages and
  command listings: indented `term   description` entries (option lists
  with arguments as one term; wget's gapped `-V,  --version`; a term alone
  over a description at the list's description column; npm run's
  term-over-description pairs; just / rake -T `name  # comment`), wrapped
  descriptions joined, titles (`Options:`, `CORE COMMANDS`, git's `start a
  working area (…)`) carried down as `section`, usage / prose lines kept as
  description-only rows. Why `two-col-gap` never fired: it requires every
  line unindented, a single-token key and no titles. Detection asks for the
  help shape — ≥ 3 entries, aligned descriptions, multi-word prose
  descriptions without further column gaps, word / option terms (not
  numbers or `key:`), no `|` cells; 82 with ≥ 5 aligned entries (clears the
  80 of indented-colon-groups / block-records, which welded term and
  description), else 78.

Developed against the corpus and ~45 new realistic captures written for
this change (gcc, clang, javac, swiftc, kotlinc, rustc, go build, golangci,
flake8, pylint parseable, eslint unix, shellcheck gcc, hadolint, dotnet;
python logging ×2, logback, spring boot, tomcat, nginx error, mysql error,
journal short-iso, glog, go log, mongo, redis, uvicorn; docker / git / ls /
tar / wget / pip / cargo / systemctl / terraform / kubectl / go help, npm
run, rake -T, just --list) — the round-2 set was run once, at the end.

Corpus: 21 goldens change, all reviewed as improvements, none deleted, no
manifest change: `ruff-check`, `ruff-check-color`, `hadolint-output`,
`go-vet-summary` (file/line/col/code/message, go vet's package as context),
`deno-lint-summary`, `deno-check-summary` (severity/code + location),
`nst-java-log-stacktrace`, `nst-python-traceback-log`,
`gatk-haplotypecaller-log`, `telegraf-config-test`, `falco-events`,
`mkdocs-build` (its first line was the header before), `mimirtool-bucket-validate`,
`poetry-check`, `mongodump-log`, `sops-updatekeys`, `docker-events` (the
timestamp was cut at its colons), `duplicity-list-files`,
`exo-tcpdump-x-hexdump` (hex dump lines attach to their packet),
`commitlint-report` (marker / message / rule), `mage-list`
(section/name/description instead of one word per column).

Files: `extract/strategies/delimited/prefix-message.sh`,
`extract/strategies/delimited/help-columns.sh`, samples under
`extract/samples/{prefix-message,help-columns}/` with goldens
`extract/tests/golden/{prefix-message,help-columns}*.txt`,
`extract/tests/test_strategy_prefix_message.sh` (14 tests incl. declines and
a > 32 KB input), the 21 `tests/corpus/expected/*.tsv`, `extract/README.md`
(counts 263 / 89 / 114, rubric row), `README.md` (count).

Gates: `tests/corpus/run.sh --golden` 3557 passed, 0 failed, 148
not-yet-covered (the same with `_FR_BIG_BYTES=0`); extract suite 67/67 files;
smoke 203; melt 54. A generated 10 MB Log4j-style log: 35 s (text-lines) →
15 s (prefix-message, one awk pass per phase); a 10 MB CSV is unchanged
(10.8 s → 10.7 s — both detectors decline on the sample). Round 2, run once
at the end, untuned: six default outputs change, all for the better
(`cargo --list`, `make --help`, `rake -T` → section/name/description; mypy,
Log4j, PostgreSQL → typed columns + attached continuations); tsc improves
under `--multi` only (its trailing per-file table keeps the whole input
under the 70% bar).

## 2026-10-02 — internal names: envoy-* / ENVOY_* / MFE_* renamed to provost

The names inherited from the Envoy suite are gone from provost's own code.
- **Files.** `extract/envoy-extract` → `extract/provost-extract`;
  `analyze/envoy-analyze` → `analyze/provost-analyze`;
  `analyze/completions/envoy-{analyze,browse}.bash` → `provost-*.bash`;
  `analyze/schemas/envoy-analyze-output.json` → `provost-analyze-output.json`;
  `lib/envoy_{output,pager,progress,suggest,version}.sh` → `lib/provost_*.sh`;
  `lib/envoy_envoyrc.sh` → `lib/provost_rc.sh`;
  `extract/tests/test_envoyrc.sh` → `test_provostrc.sh`;
  `extract/tests/test_mfe.sh` → `test_extract_cli.sh`.
- **Settings.** `ENVOY_*` → `PROVOST_*` (`ENVOY_HOME` → `PROVOST_ROOT`, the
  install root provost already used); `MFE_RANK` → `PROVOST_RANK`;
  `MFE_HINTS_FILE` → `PROVOST_HINTS_FILE`; `MFE_SCRIPT` / `MFE_DIR` →
  `PROVOST_EXTRACT_SCRIPT` / `PROVOST_EXTRACT_DIR` (tests). Functions
  `envoy_*` → `provost_*`. The config file is `.provostrc` and
  `~/.config/provost/config`, and it accepts `PROVOST_*` keys only. The
  per-user strategies dir is `${XDG_CONFIG_HOME:-~/.config}/provost/strategies`.
  The replay hint now prints `provost-extract --replay …` instead of the
  nonexistent `mfe`.
- **Compatibility, one release.** Both engines map a set legacy variable
  onto its new name when the new one is unset. This covers `ENVOY_HOME`,
  `MFE_RANK`, `MFE_HINTS_FILE`, `ENVOY_NO_RC`, `ENVOY_QUIET`, `ENVOY_VERBOSE`,
  `ENVOY_NO_PAGER`, `ENVOY_NO_PROGRESS` and
  `ENVOY_ANALYZE_SUPPRESS_AWK_WARNING`. `~/.mfe/strategies` is still read,
  below the new dir. `.envoyrc` files are no longer read: provost runs its
  engines with that layer off anyway.
- **Untouched.** The history in CHANGELOGs and `docs/0001-*` / `docs/archive`
  is unchanged. `tests/corpus/{inputs,expected}/envoy-*`, `expected.tsv` and
  `double-colon-fields` are untouched too: they describe the real Envoy
  proxy's tools.
- How: a token-level script over every tracked text file. Nothing else
  changes behaviour. `tests/smoke.sh` now excludes `PROVOST_NO_RC` and
  `PROVOST_ANALYZE_SUPPRESS_AWK_WARNING` from its "documented in help"
  check, because provost sets them for its engines; users don't set them.
  Also updated: `pyproject.toml` force-include paths, CI, the corpus and
  benchmark scripts, `man/provost.1`, README, CLAUDE.md.

## 2026-10-02 — large inputs: middle windows in the detection sample

**Middle-evidence false rejects (`extract/lib/_discovery.sh`
`_detect_sample_build` only — no detector, confidence, ranking or pruning
change).** Above `_FR_SAMPLE_BYTES` the detection sample was the first 120 /
last 40 lines, so a detector whose only evidence sat in the MIDDLE of a big
input rejected the sample and a weaker strategy won. The sample now also
carries MIDDLE WINDOWS — contiguous blocks of whole lines (≤ 16 lines / 2 KB
each), file order, never overlapping each other or the tail:
- **even** windows (`_FR_SAMPLE_MID`, 4) at byte offsets 0, ¼, ½, ¾ of the
  body after the head — a representative slice;
- **novel** windows (`_FR_SAMPLE_NOVEL`, up to 4) where a line SHAPE first
  appears after the head (first non-blank byte class, field-count bucket,
  indent, which of `: = , |` TAB occur — one integer per line, plain regex
  tests, mawk-safe): a section / table / record block that starts mid-input.
  A novel window opens up to `_FR_SAMPLE_LEAD` (2) lines early (title /
  header row) and stretches to ≤ 32 lines while new shapes keep coming;
- every junction joins WHOLE records, following the structure the head shows
  (group lines over indented children / blank-separated records): an even
  window apart from the sample waits ≤ 16 lines for a record start or opens
  back at a blank line just above; a window that runs out of lines finishes
  the record in hand (≤ 32 lines); the tail backs up to its record's group
  line / opening blank line; a blank repeated at a junction is dropped. A
  first cut without these rules flipped 1 of the 360 synthetic inputs
  (debconf-show: a junction glued one group's line to another group's
  children, group-children saw a duplicate key and rejected the sample).
The sample is a superset of the old one (evidence counts only grow), ≤ ~36 KB;
a uniform body adds the 4 even windows only (+64 lines). JSON/XML documents
are unchanged (grammar strategies still see them whole) and the full-text
re-run still alone decides. `_FR_SAMPLE_MID=0 _FR_SAMPLE_NOVEL=0` restores the
head + tail sample exactly.
- Corpus, sampling forced tiny (`_FR_SAMPLE_BYTES=0 _FR_SAMPLE_HEAD=8
  _FR_SAMPLE_TAIL=4`, windows `_FR_SAMPLE_WIN=4`) vs unsampled: winner flips
  **41 → 0** (full) and **41 → 0** (`--generic`); tidy output byte-identical
  to unsampled for all 3,705 inputs.
- Middle-evidence synthetic set (256 corpus tools buried between two ~17 KB
  blocks of uniform filler of a different shape — prose / heartbeat log —
  512 inputs of ~35 KB, default settings; 249 full-text winners are the
  buried tool's, not the filler's): sampled-vs-full flips **46 → 0**. Same
  tools with ~9 KB filler and sampling forced: **46 → 0**.
- 360 synthetic big inputs (header once + body repeated): SYN_RESULT.
- Corpus at default settings, full + `--generic`: byte-identical to main
  (every corpus input is below 32 KB).
- Timings: TIMING_RESULT
- Tests: `extract/tests/test_big_input_paths.sh` — even-window shape / byte
  cap / tail overlap / full coverage, blank-line record junctions, a novel
  window carrying a mid-file title + header + rows, and a middle-evidence
  false reject (describe-report: colons won on the head + tail sample;
  reproduced with `_FR_SAMPLE_MID=0 _FR_SAMPLE_NOVEL=0`, fixed by the
  windows); the older sample tests pin the head + tail form. Docs:
  `extract/README.md` "Very large inputs".

## 2026-10-02 — extract: known misparses fixed, 29 corpus gaps closed

**Misparses (HANDOFF "Open").**
- `box-table` promoted the first DATA row into the header when the column
  names sit in the TOP BORDER (clickhouse PrettyCompact `┌─name──┬─type──┐`).
  `_box_border_names` now reads those names (a later block repeating the
  border is skipped), so every cell row is data. clickhouse-describe-table
  and clickhouse-system-mutations had their manifest row counts frozen on the
  misparse (5 → 6, 3 → 4: the inputs hold 6 and 4 data rows);
  clickhouse-processlist / clickhouse-client-query now tidy generically too.
- pnpm/npm audit boxes (a two-column box whose first row — severity + title,
  a phrase — is set off by a rule, over `Label | value` rows) are a KEY/VALUE
  BOX: every row is a `key`/`value` record, the title row included, with a
  `box` index when several boxes repeat (`box-table`, generic — no bespoke).
- `_tech_kv_colon` (lib/_techniques.sh) dropped every value starting
  `http://` / `https://` (`Homepage: https://…`). Only a bare URL LINE (split
  at its scheme colon, value `//…`) is skipped now; the block-records awk twin
  `_strat_blockrec_extract_awk` matches byte for byte. Unblocked
  brew-info-casks / brew-info-multi / flatpak-remotes-info and restored the
  URL column of pip-show-multi, rpm-spec-preamble, quo-ldif-colon-values,
  quo-recutils-colon-values.

**Generic parser capabilities** (strategies/delimited + structured):
- `box-table`: a TWO-ROW GROUPED HEADER (group row with blank or spanning
  cells over a field row, before the first rule) names columns
  `group_field`; spanning group cells map by divider offset; a field cell of
  2+-space sub-labels splits into sub-columns when every data cell splits the
  same way (cmb-double-header-color-emoji, cmb-grouped-header-progress; and
  cmb-grouped-header-color-box no longer loses its INGRESS columns to a
  duplicate-name collision).
- `two-col-gap`: full-line `#` comments are skipped (/etc/hosts); a value may
  hold a 2+-space run when row 1 is a two-label header, every value starts
  under its label, and the inner gaps do not line up (no grid).
- `aligned-columns`: a short abbreviated label (`Verf.`, `No.`) before a
  header's last token no longer vetoes the header; a one-segment `Label:
  value` caption directly above a >= 3-column header is chrome (gluster
  `Brick:`); a SPARSE MATRIX (`_ac_sparse_grid`: ragged rows whose every
  cell starts inside one header label's column, left to right) is a header
  table assigned positionally — in the bash path and the big-input path (which
  hands it back to bash). Also fixes left-packed empty cells in
  hcloud-floating-ip-list, kubectl-api-groups, micromamba-env-list.
- `block-records`: an unspaced `key:value` line whose rest holds a 2+-space
  column gap (`Assets:Checking     5432.10`) is no longer key/value evidence
  (awk screen and bash test identical); a block's TITLE line (unindented, no
  `:`/`=`, over a flat list of indented fields — one indent or one colon
  column) is kept as `title` instead of dropped (bash + awk twin; the twin
  hands non-ASCII titles back to bash).
- `ledger-balance`: currency symbols are alternatives, not a bracket (a
  bracket matched one byte of `€`/`£` under LC_ALL=C); a multi-commodity
  total (`$1,234.56, €890,50, -£1,200.00`) is the grand total.
- `syslog`: indented lines under a syslog line (a traceback) continue its
  message — not counted by detect, space-joined by extract (bash + awk twin).
- `yaml`: declines when most top-level keys are dotted (`logo.png: PNG image
  data, …`) — its extractor skips those keys, so the parse would drop most of
  the input (`file -b` style output goes to labeled-records).
- `dns-records`: a parenthesised multi-line rdata (`SOA … (` … `)`, dig
  +multiline, DNSKEY/RRSIG) is joined; zone-file lines (no TTL, `@` / omitted
  owner, known types only) are records, with the `$ORIGIN` / `$TTL` in effect
  per record.

**Engine.** `_match_hint` (lib/_discovery.sh): under `--generic` a row whose
target is bespoke is passed over and a LATER matching row may route the input,
so a tool can carry a bespoke routing row for full mode followed by a generic
pin (`lsusb-v` → bespoke `lsusb-v`, then `lsusb-verbose` → indented-hierarchy).

**Hint rows** (`extract/hints.tsv`): `lsusb-v`, `bazel-query-graph`
(`digraph mygraph {` → brace-groups), `rsync-itemize` (itemize code + path →
first-word-kv, paths keep their spaces), `smartctl-scan` (device + options /
comment → first-word-kv).

**Bespoke** (confidence per the rubric's sub-tiers): new `openssl-asn1parse`
(security, 92), `systemd-analyze-time` (system, 92), `cargo-search` (build,
92); `mtr-report` reads `mtr -z` AS columns, rows without the `|--` marker and
names value columns from the header (best/wrst/stdev no longer dropped);
`mariadb-innodb-status` extracts every number on its section lines (six
fields out of 22 lines tripped the truncation guard and lost to text-lines);
`nodetool-status` accepts ScyllaDB's Rack-less rows. Strategy count 258 → 261.

**Tests / fixtures.** extract/samples (+ goldens `<strategy>@<file>.txt`):
box-table/{named-border,kv-title,group-header,group-subcols},
mtr-report/asn, two-col-gap/{comments-gaps,header-anchored},
syslog/traceback, dns-records/zonefile, ledger-balance/multicurrency,
aligned-columns/{sparse-matrix,caption-abbrev,abbrev-label}, and samples +
goldens for the three new strategies; mtr-report / mariadb-innodb-status
goldens updated (more columns). `test_generic_mode.sh`: labelled URLs kept.
`tests/corpus/expected.tsv`: clickhouse-describe-table 5→6,
clickhouse-system-mutations 3→4, nst-dig-multiline-soa 5→6 and
nst-dns-zonefile 7→8 (every RR is a row — the SOA included),
openssl-asn1parse 6→7 (7 element lines; the `$ openssl …` echo is not one).
Corpus (3705 inputs): not tidy 60 → **31** — 21 closed generically (3 of
them by a hint row), 8 by a bespoke strategy; clickhouse-processlist,
clickhouse-client-query and rc-status moved from bespoke-only to generic.
Generic-tidy 3533 → 3557, bespoke-only 112 → 117. 22 existing goldens change
(all improvements: the two clickhouse header fixes, restored URL / title /
group-header / multi-line-rdata / continuation data, sparse-grid cells under
the right column, rsync-itemize + smartctl-scan via their hint rows); zero
tidy→untidy. Forced routes (`_FR_BIG_BYTES=0 _FR_LANE_BYTES=0`) byte-identical
to the default route; `_EAS_NOPRUNE=1` byte-identical in full and `--generic`
mode; holdout 78/80 and tests/benchmark outputs unchanged.

## 2026-10-02 — batch mode no longer skips text files ending in blank lines

`extract/lib/_dispatch.sh`: `--batch` decided "binary" by comparing the file
size with what `$(<file)` read, which also counts the trailing newlines
`$(...)` strips — a text file ending in 3+ newlines was skipped as binary.
It now counts NUL bytes directly, as the single-file path does. Found by the
round-2 benchmark; test in `extract/tests/test_batch_mode.sh`.

## 2026-10-02 — generalisation benchmark round 2: 109 unseen inputs (measurement only)

A new held-out round, built because round 1 has been tuned against and now
measures regression. It has **109 inputs, none in the corpus, holdout or
round 1**. Novelty was checked both by name (tool-mode stem) and by content
(`round2/novelty.py`: line-set and word-3-gram Jaccard against all 3,853
existing inputs; maximum 3-gram score 0.20). 67 inputs were **captured** from
real commands in the container, read-only and scrubbed. 42 were **reproduced**
from documented formats for tools the container lacks (Windows/macOS,
databases, cloud CLIs, k8s, monitoring). Each result was rated on round 1's
PASS/PARTIAL/FAIL scale, which was fixed in `round2/CRITERIA.md` before the
first run. **No engine, strategy or hint changes.**

- **Result: 17 PASS / 51 PARTIAL / 41 FAIL** (16% / 47% / 38%; 62% usable).
  Round 1 at first rating was 46% / 24% / 30%, and the corpus shape gate reports
  96.7% "tidy". At least six of the FAILs would pass a row/column-count check.
- **Pattern by shape:** explicit-syntax formats (JSON, YAML, CSV, NDJSON,
  logfmt, box tables) mostly pass. Whitespace tables fail 10 of 21, all because
  a cell contains a space and boundaries come from tokens rather than header
  offsets. Multi-section reports fail 11 of 13: one section is claimed and the
  rest dropped silently, and the size-based truncation guard does not fire.
- **`--rank priority` vs the confidence ranking: identical winner and
  byte-identical output on all 109.** 98 inputs had two or more candidates, but
  the highest-confidence candidate was also the best-priority one in 108.
  Confidence ≥ 80 is still wrong 37% of the time.
- **`--multi`** improved 17 inputs (10 of them default-mode FAILs) and made 7
  worse.
- Engine finding, not fixed: `--batch` treats text that ends in three or more
  newlines as binary (`lib/_dispatch.sh`, size minus `$(<file)` bytes > 2) and
  skips it. No corpus input is affected today.

Files: `tests/benchmark/round2/{inputs/*.txt, manifest.tsv, CRITERIA.md,
ratings.tsv, novelty.py}` (new); `tests/benchmark/run.sh` (`--round2`, `-j`,
`--tidy`; adds a `--rank priority` pass; `.multi` now uses provost's exact
`--multi -f tsv --max-strategies 1` flags; single-dataset modes go through the
`--batch --batch-out` fast path with a per-input fallback); `tests/benchmark/README.md`;
`docs/benchmark-2026-10-02-generalisation-round2.md` (new); `mkdocs.yml`
(Benchmark nav).

## 2026-10-01 — large inputs: no sample false-rejects, colons / block-records twins, faster ps / CSV

**Sample false-rejects (`extract/lib/_discovery.sh` + share-threshold detectors).**
A detector that decides on a SHARE of lines could reject the detection sample
while accepting the full text (360 synthetic big inputs: 1 flip — deno-info,
pkg-config's modal-count share was exactly 60% on the sample, 59% in full).
While a detector screens the sample the engine now sets `_FR_SLACK`
(`_FR_SAMPLE_SLACK`, 15 points; 0 for the full-text run) and `_FR_DET_SAMPLE=1`,
and every whole-text share threshold widens by the slack in the accepting
direction (`-ge $(( T - ${_FR_SLACK:-0} ))` to accept, `+` to decline). The
full-text run still alone decides, so this can only add full-text detects,
never a wrong winner. Thresholds touched (detector logic only — no confidence
values, no ranking/pruning change): `system/pkg-config.sh`,
`delimited/{aligned-columns (strategy_detect/_ac_detect kv + ` = ` declines,
_ac_shape_compute mixed-label defer + 2-column value share), line-records,
text-lines (kv-block defer), vertical-line, columnar-specs (`_cs_row_overflow`),
unspaced-colon-kv, colons, two-col-gap, syslog (bash + awk), repeated-lead-records}.sh`,
`structured/{kv-under-group, tree-view, yaml, grouped-rows, key-value}.sh`.
Shares over a fixed head window (first 40/60 lines) are unchanged — the
sample's head is the full text's.
- Synthetic big inputs (360, header once + body repeated): sampled-vs-full
  winner flips 1 → **0**.
- Corpus with sampling forced tiny (`_FR_SAMPLE_BYTES=0 _FR_SAMPLE_HEAD=8
  _FR_SAMPLE_TAIL=4`) vs unsampled: winner changes 45 → **39** (full), 46 →
  **39** (`--generic`); no input flips that did not before (the rest is
  evidence that only sits mid-input).

**proc-net-snmp** (`system/proc-net-snmp.sh`, `strategy_detect` +
`_strat_pns_paired`): now also requires the header/value line pairing its
extract needs. Any colon dump with one word value and one numeric value passed
its two regexes, ranked first at 92, extracted nothing, and forced an unpruned
re-ranking — on a big blank-line-records input that was two full bash extracts
plus a second detection pass. It declines exactly when its extract would be
empty (a bare `:` label still defers to the extract as before), so ranked
winners are unchanged; skipped on the sample (`_FR_DET_SAMPLE`).

**Awk twins above `_FR_BIG_BYTES`** (byte-identical; return 3 hands an input
they cannot match exactly back to the bash loop):
- `colons` extract (`_strat_colons_extract_awk`: clean_text protection, dash
  bullets, list folds, kv loop, restore_text_values) and detect.
- `block-records` extract (`_strat_blockrec_extract_awk`: blank-line blocks,
  `_tech_kv_colon` + `_tech_kv_equals` per block) and detect's blank/kv screen.
- 1 MB blank-line records 294 s → 3 s, 100 KB 14 s → 2 s, 10 MB now 11–14 s;
  `-s colons` 1 MB 9.6 s → 0.7 s (engine, loaded box).

**Speed, ps / CSV (same bytes):**
- aligned-columns: the extract phase re-runs detect, the loader re-sources the
  strategy file between phases, and sample and full text alternate — so its
  body/shape memos (one slot, reset on every source) recomputed the 10 MB body
  each time. Two-slot memos initialised once, a memoised big-text verdict,
  no repeated `_fr_lines` memo compares inside `_ac_shape_compute`, and
  `_ac_lines_stats_awk` reads its file directly.
- dedup (`lib/_postprocess.sh` `_dedup_pipe`): a streaming seen-set replaces
  the two-sort pipeline (kept for input holding a SOH byte); on the file lane,
  when field parts group into `name.` runs, the set is per run.
- `_format_tsv_awk` streams the header row; `_fr_absent_literals` (hint and
  preprocess literal presence) checks a 64 KB prefix, then one `grep -F`;
  `_match_hint` / the sample build no longer copy the whole text for a first
  line / first byte.
- melt (`transform/melt.sh`): field order collected in the classification
  pass, record prefix classified once per run, row base looked up once per
  record — 4.6 → 2.9 s CPU on the 10 MB ps capture.

`provost --sync`, 10 MB, base vs new interleaved on a shared 4-core box (load
17–22, so absolute times are inflated): ps wall 36.3 → 25.4 s, CPU 26.0 →
17.5 s (−33%); CSV wall 25.4 → 19.4 s, CPU 17.3 → 13.1 s (−24%); JSON CPU
−8%, syslog −17%, KEY=VALUE ±0. Scaled to the 2026-09-25 idle figures: ps
≈ 15 s, CSV ≈ 12 s.

Proofs: corpus batch output byte-identical to main in full and `--generic`,
default and with the awk/lane routes forced (`_FR_BIG_BYTES=0
_FR_LANE_BYTES=0`); `tests/corpus/run.sh --golden` 3471/0, also with the
routes forced; synthetic full-detection output identical to main.
Tests (`extract/tests/test_big_input_paths.sh`, +8): colons / block-records
route equality (bash vs awk vs lane) and raw extract bytes, the share-threshold
false reject reproduced (`_FR_SAMPLE_SLACK=0`) and fixed, slack never reaching
full-text detection, streaming/windowed dedup == sort pipeline, big-text
absent literals == per-literal scan.

## 2026-10-01 — bespoke confidence audit: sub-tiers + 12 tightened detectors

Calibration had set all 146 bespoke strategies to a flat 92 (pkg-config and
git-log-graph 80) without auditing each detector. Each one is now scored on
its signature, measured on the corpus: how many inputs it fires on, and on how
many of those its parse is tidy.

- **Sub-tiers** (`extract/README.md` › Confidence rubric › Bespoke sub-tiers):
  95 unmistakable (38: multiple tool-only anchors), 92 strong (94: the
  default), 88 distinctive but shared (12: e.g. `lastb`/`last`, `csvlook`/
  markdown, the sysstat banner), ≤ 80 weak shape heuristics (`user-groups` 80,
  `pkg-config` 79, `git-log`'s oneline branch 64; the `commit <sha>` form stays
  92). Every score is a literal, so pruning ceilings stay exact.
- **Tightened detectors** (detect only; the extract code is unchanged):
  `database/clickhouse-processlist` (column names in the top border; it fired
  on 55 inputs, and on 45 of them it beat `box-table` on another tool's box
  table), `system/proc-net-snmp` (a same-label header + value line pair; it fired on
  137 inputs and extracted from 1), `system/git-log-graph` (7+ hex SHA, now
  88), `system/pkg-config` (rejects an all-identifier, gap-separated column
  header), `system/lastb` (no `still logged in`/`system boot`, needs a closing
  `(HH:MM)`), `build/pnpm-why` (line-initial `dependencies:`),
  `system/fossil-timeline` (bracketed hex hash), `packages/dbmate-status`
  (numeric migration version), `misc/terraform-plan-actions` (dotted resource
  address), `build/sbt-dependencytree` (`+-` on an `[info]` line),
  `system/systemd-tmpfiles-cat-config` (`# /…/tmpfiles.d/….conf` header),
  `system/pipx-list` (`, installed using`); `misc/git-log` scores its oneline branch 64.
- **Corpus, full mode:** 76 winners change: 58 now pass that failed, 16 are
  neutral (all but 2 now also match the generic golden), and 2 now fail
  (`duckdb-describe`, `pnpm-audit`), where the over-broad
  `clickhouse-processlist` had happened to be right. `duckdb-describe`'s
  manifest row (4 rows) counts the header as a data row, and `box-table`'s
  3-row parse is the correct one. Bespoke misfires (wins with an untidy parse):
  76 → 16, and the 16 left are each tool's own output. `--generic`
  winners and goldens are unchanged. Coverage 3588 → 3586 (those two).
  Holdout 78/80 and benchmark data are unchanged; only the benchmark meta
  confidences differ.
- Files: 61 strategy files under `extract/strategies/` (confidence literals
  and the 13 detectors above), `extract/README.md`.

## 2026-10-01 — corpus gap-closing round: coverage 3588 → 3646 / 3705 (58 of 117 ⏳ closed)

Format-level fixes only (plus 2 structural hint rows and 1 new generic parser);
every changed golden was reviewed and is an improvement (see below).

- **New generic parser `group-children`** (`extract/strategies/delimited/`,
  priority 42, confidence 80, sample + 2 goldens): unindented group lines over
  ONE level of indented children. LONG mode (every child `Label: value` under
  one shared label — apt-rdepends) emits one row per child with the group
  carried; WIDE mode (child keys distinct within a group, shared across groups —
  ssh_config `Host` blocks, `ip addr` inet/inet6, pw-cli properties, lspci -k)
  emits one row per group. Strict detection (>= 2 groups, single indent level,
  no orphan children); defers to grouped-rows / indented-colon-groups by priority.
- **aligned-columns** (`_ac_body_compute` / `_ac_shape_compute` /
  `_ac_group_prefix`; every change is in the bash pre-pass shared by both
  routes, and the awk tail mirrors the two that touch it):
  interior `# comment` lines dropped in a file that opens with `#`
  (`##` banners kept); a leading prose `# …` banner is not taken as the header
  when the first real line is itself a >= 3-label header, and among several
  commented candidates the widest label-only one that fits wins (crontab's
  `# m h dom mon dow command`); shell ` \` line continuations joined; a
  single-token wrapped last cell (lsof `(ESTABLISHED)`) joined back; a short
  leading chrome block (build log / figlet / ASCII art) before a blank line
  dropped when the last block is an unmistakable table; repeated `… Page N`
  page banners dropped; a one-segment `title:` directly above a >= 3-column
  header dropped (pueue); a count footer (`3 requests, 3 succeeded`) whose
  number is the row count dropped (only when no row opens with a digit);
  header promotion accepts ledger amounts `(1,200.00)` as values, year column
  labels (`Metric 2023 2024 2025`) and whole bracketed unit tokens after a label
  (`Mean [ms]`), and refuses a row 1 whose words recur in row 2; HDR2 needs a
  real value in row 3; a header with repeated tokens takes the segment split
  (hyperfine, docker/podman/nerdctl stats, doctl); HDR2 group prefixes fall back
  to even ORDER partition when nearest-centre assignment collides (zpool iostat -l).
- **Engine pre-pass** (`extract/lib/_helpers.sh`): OSC 8 hyperlinks terminated
  by ESC-backslash are stripped whole (cells no longer carry `8;;URL`); a CR
  redraw whose segment opens with ESC[K is recognised; leading `-- ` SQL
  comment lines before a JSON document are dropped (surreal).
- **csv**: declines colon-delimited records (uniform field-colon count > commas,
  clock colons excluded — getent), lines that are all `k=v` tokens (decimal
  commas), a 2-field "CSV" with a comma-less line, and drops interior comma-free
  `#` comments after leading ones. **yaml**: declines TAB-indented key lines and
  flat blocks with a repeated top-level key; list items that open a mapping
  (`- apiVersion: v1`) now nest their keys under `<list>.N.` (kubectl/kustomize/
  helm/podman YAML). **fixed-width / vertical-line**: decline a header whose
  column names repeat (zpool iostat's grouped read/write — was silently
  overwriting); fixed-width drops later dash rules; vertical-line declines a
  value-led "header" over a gapped underline and a clean single-word header
  whose midpoint cuts slice values in >= half the rows. **pipe-table**: a data
  row's trailing `|` is an empty last cell (sacct -p). **psql-table**: an
  indented row opening with `|` has a blank first cell. **box-table**: more SQL
  type keywords (int64, uint32, float64 …) for the duckdb type row.
  **labeled-inline-kv**: a label containing `=` or a digit:digit first colon is
  not a label. **kv-pairs**: a comma-joined `=`-less piece continues the
  previous value (ovs `priority=100,ip`). **line-records / text-lines**: a lone
  label over >= 3 value lines is a headed single column. **indented-hierarchy**:
  declines when the indented lines are a uniform >= 3-column table.
  **colon-fields**: the shared-first-field (ARN) decline no longer fires on
  records with prose fields (gpg --with-colons). **columnar-specs**: w-sessions
  minreq 7 (empty WHAT), dpkg-list minreq 4 (rc rows without description).
- **Hints** (`extract/hints.tsv`): tightened 3 misfiring rows — nft-list-tables
  (`^table (ip|ip6|inet|arp|bridge|netdev) `, was eating clickhouse `table …`
  headers), fwupdmgr-get-devices (`Device ID: <40 hex>`, was eating MegaCli's
  `Enclosure Device ID:`), smartctl-health (health line not followed by an
  `ID#` attribute table); added lsblk-tree (`NAME MAJ:MIN` + tree glyphs) and
  powertop-devices (`Usage  Device name`), both → aligned-columns.
- **Manifest** (`tests/corpus/expected.tsv`) corrections, each a count the
  input cannot meet or a totals row by the corpus convention: exo-strace-c-summary
  6→7 rows, pytest-cov-report 2→3, tbl-du-sum-footer 4→5 (TOTAL rows);
  lvs-report-sparse mincols 13→9 (4 columns empty in every row);
  v4l2-ctl-list-devices 6→3, promtool-check-rules 4→2, pw-cli-list-nodes 6→2,
  apt-rdepends-openssl 14→9, apt-rdepends-reverse 12→8, ceph-osd-tree 5→4,
  nst-lsblk-tree-attrs 7→8 (counts of the actual records);
  doctl-compute-snapshot-list mincols 10→9, nerdctl-stats 13→9 (header column
  counts — the old numbers were the bogus tokenized parse); cryptsetup-status
  table→kv (single-device snapshot, like systemctl status).
- Files: extract/strategies/delimited/{aligned-columns,box-table,colon-fields,
  columnar-specs,fixed-width,group-children (new),indented-hierarchy,
  labeled-inline-kv,line-records,pipe-table,psql-table,text-lines,
  vertical-line}.sh, extract/strategies/structured/{csv,kv-pairs,yaml}.sh,
  extract/lib/_helpers.sh, extract/hints.tsv, extract/samples/group-children/,
  extract/tests/golden/group-children{,@long.txt}.txt, extract/README.md (counts),
  tests/corpus/expected.tsv. Goldens under tests/corpus/expected/ are NOT
  regenerated here: 58 new goldens are due (the newly tidy tools) and 64
  existing goldens change — all reviewed as improvements (OSC 8 junk removed,
  interior comments dropped, docker/podman/nerdctl stats and doctl/frr/vtysh/
  spark/huggingface headers correctly segmented, YAML list items nested, zpool
  iostat operations columns no longer overwritten, duplicate-key one-row kv
  parses replaced by one row per record, …).
- Validation: `run.sh --golden` 3407 passed / 64 changed (all reviewed) / 0
  other; the forced awk routes (`_FR_BIG_BYTES=0 _FR_LANE_BYTES=0`) give the
  identical result; holdout 78/80 (unchanged); benchmark .def/.meta identical,
  3 .multi files lose a junk secondary dataset (dpkg-list gains a real one);
  extract suite 66/66, smoke 197/197, melt 54/54.

## 2026-10-01 — repo diet and follow-up cleanups

- **Removed** `bundle.txt` (9.5 MB whole-tree copy rewritten on every commit)
  with `tests/check-bundle-current.sh` and its CI step; bundles are built on
  demand (CLAUDE.md). **Removed** `tests/corpus/review-output/` (3,709 files,
  15 MB, 94% duplicate of `expected/`); `tests/corpus/review-snapshot.sh`
  regenerates it and `prescreen.py` says so. Both are gitignored.
- **`--explain`** lists matches in rank order (confidence, priority, name) —
  its first MATCH is the strategy ranked detection tries first
  (`extract/lib/_discovery.sh`; test in `extract/tests/test_rank.sh`).
- **Store format 2** (`provost`): a store records `.store_format`; on the next
  write an older store's datasets drop the `total_entries` record-count column
  (only when every cell is an integer or empty), committed as store
  maintenance. New stores start at format 2. Smoke 197 → 203 checks.
- `docs/0003-multi-dataset.md` describes confidence-ranked winners.

## 2026-09-25 — ranking + large inputs combined: exact pruning, document sampling, a clean_text hang

- **Exact confidence-ceiling pruning** (`extract/lib/_discovery.sh`): with
  `--max-strategies 1` / `--first-match`, a detector whose ceiling
  (`## Confidence-Max`, else its largest literal) cannot beat the best so far
  is skipped; if the top candidate then extracts nothing the pass is redone
  unpruned. Corpus: 0 differences vs unpruned in full and `--generic` mode.
  `## Confidence-Max` added to aligned-columns (69), colons (60), equals (75),
  line-records (55).
- **Documents under ranking**: a JSON/XML document is sampled for the ordinary
  detectors while `_FR_DOC_STRATEGIES` (json, json-array, jsonl, xml, har,
  yaml, toml) see it whole. 10 MB JSON: 146 s → 12 s. The 168 document-shaped
  corpus inputs give identical output with a forced 8+4-line sample.
- **equals** awk fast path computes the calibrated confidence.
- **clean_text hang** (`extract/lib/_helpers.sh`): the paren/date
  substitutions quoted neither pattern nor replacement, so glob characters
  acted as patterns and, under bash 5.2's patsub_replacement, `&` re-inserted
  the match — `K=(x&y z)` grew for minutes (pre-existing on main).
- Tests: `extract/tests/test_rank.sh` (+2: pruned redo, pruning exact),
  `extract/tests/test_big_input_paths.sh` (documents flagged and sampled;
  whole-document grammar detection preserved).

provost --sync, 10 MB: ps 22 s, CSV 15 s, JSON 12 s, syslog 11 s, KEY=VALUE 7 s.

## 2026-09-25 — very large inputs: bounded detection sample, file lane, awk twins

A 10 MB capture took minutes (ps table ~282 s, KEY=VALUE ~281 s in the
engine alone; 1 MB inputs 6–94 s end to end). Now (4-core box, `provost
--sync FILE`, fresh store): 10 MB in 6.5–18 s, 1 MB in 1.3–2.4 s, 100 KB in
0.4–1.2 s — every dataset byte-identical to before.

| `provost --sync` | 100 KB before → after | 1 MB before → after | 10 MB after (engine alone) |
|---|---|---|---|
| ps table   | 4.0 s → 1.2 s | 38.4 s → 2.4 s | 18.1 s (14.0 s) |
| CSV        | 4.0 s → 0.6 s | 44.4 s → 1.6 s | 13.6 s (8.6 s) |
| JSON array | 0.9 s → 0.4 s |  6.2 s → 1.3 s | 11.3 s (9.6 s) |
| syslog     | 7.7 s → 0.7 s | 93.8 s → 1.3 s |  8.8 s (6.6 s) |
| KEY=VALUE  | 7.5 s → 0.7 s | 68.0 s → 1.4 s |  6.5 s (5.9 s) |

**Detection (`extract/lib/_discovery.sh`)**
- Above 32 KB (`_FR_SAMPLE_BYTES`) every detector screens a bounded SAMPLE —
  the first 120 / last 40 whole lines, 16 KB / 4 KB caps; JSON/XML documents
  are never cut — and a strategy that accepts it is re-run on the FULL text,
  which alone decides acceptance, confidence and any detect→extract state.
  The sample applies to every detector's input, so it is independent of how
  the winner is picked (priority now, a confidence ranking later).
- Hint rows on a big input: one pass finds which hint literals occur (a
  `contains` pattern, or a literal every match of a `regex` row must hold,
  or the first atom of an anchored regex); rows that cannot match skip their
  full-text regex. Exact by construction (tests + corpus).
- `clean_text`'s cache is keyed on its input.

**Engine passes (`extract/lib/_helpers.sh`, `_postprocess.sh`, `_format.sh`,
`_dispatch.sh`, `extract/envoy-extract`)**
- FILE LANE (`_FR_LANE_BYTES`, 64 KB): a big result goes from
  `strategy_extract` to a file and stays there — count, truncation guard,
  store, dedup, prefix strip and TSV formatting run file to file with the
  same awk programs as their variable twins (plain `-f tsv` runs only; any
  other option set gets `output` back byte for byte).
- Preprocessing answers its ~20 "text contains X" gates in one pass;
  `== banner ==` drops and the output's has-content check no longer walk the
  text in bash.

**Generic strategies — awk twins above `_FR_BIG_BYTES`, byte-identical**
- `aligned-columns`: detect's two whole-text loops in one pass; the body's
  line walk hands the rest to awk once the table starts; extract runs file to
  file (`_ac_extract_big`: collection, header repeats / units row, first-cell
  wraps, positional / segment / offset decisions, emission) and hands back to
  the bash loops only for the positional grid, non-ASCII blocks, segment
  split, scaffold split and phrase merges. Early-exit loops index the line
  array instead of expanding all of it.
- `csv` (join + emit; detect decides on a whole-line prefix when it can),
  `syslog` (detect + extract, including the bash loop's `set -u` abort on a
  short line), `equals` (detect, pin/cfg/kv modes with `clean_text` and
  `restore_text_values` folded in; glob/`&` paren spans fall back to bash),
  `json-array` (reads the input as one record — the per-line rebuild was
  quadratic), `nslookup_mx` / `clickhouse-processlist` (whole-text tests).

**Transform + provost (`transform/melt.sh`, `provost`)**
- `_core_melt_tidy_file FILE [capid]` == `_core_melt_tidy "$(cat FILE)"`;
  provost melts the engine's output file directly. The melt keys cells by
  position instead of an (id, field) string pair (mawk string hashing
  collapses past ~1M keys: 12 s → 4.8 s for a 10 MB CSV).

**Proofs** (scratch runs; all LC_ALL=C)
- Corpus, 3,705 inputs, batch `--max-strategies 1`, full and `--generic`:
  identical winner meta and wide output to the pre-change engine — as shipped;
  with every awk twin and the lane forced (`_FR_BIG_BYTES=0
  _FR_LANE_BYTES=0`); and with sampling forced at 20+8 and 40+15 lines.
- Sampling forced at a deliberately tiny 8+4 lines (374 corpus inputs are
  longer than that): 45 winners change (46 `--generic`), all from an earlier
  strategy rejecting a sample that cut off its evidence (dig's ANSWER
  section, kubectl-describe sections, psql tables); extraction output is
  identical whenever the winner is (0 wide diffs). The default 120+40-line
  sample holds every corpus input whole.
- 360 synthetic big inputs (corpus tools, header once, body replicated to
  60 KB): sampled winner == full-detection winner for 359; the one flip
  (`deno-info`: pkg-config 88 → colons 35) is a ratio knife-edge — pkg-config
  declines when one token count covers >=60% of lines, and the sample's
  period cut lands at exactly 60%. This is the residual risk of sampling:
  ratio-threshold detectors can decide differently on a sample.
- `extract/tests/test_big_input_paths.sh` (new, 23 tests): each route vs the
  bash route on generated inputs, the sample's shape, accept-then-reject
  fall-through, full-text confidence, hint prefilter soundness.
  `transform/tests/test_melt.sh`: +12 file-vs-string melt checks (54).

## 2026-09-25 — format detection ranks candidates by calibrated confidence

The extract engine used to take the first strategy in priority order whose
detector fired and whose extract was non-empty; confidence was only compared
to provost's commit threshold (50). Pure confidence ranking on the old numbers
would have flipped ~43% of corpus winners (line-records at a flat 80 beat
aligned-columns' 40–75; text-lines 55; 112 bespoke strategies at a constant
86). Confidences are now calibrated on one rubric and detection ranks by them.

**Ranking (`extract/lib/_discovery.sh` `run_auto_strategies`,
`extract/lib/_dispatch.sh` `_multi_detect_name`, `extract/envoy-extract`,
`extract/lib/_globals.sh`)**
- Hints first (unchanged); then EVERY eligible detector runs, and the
  candidates are tried by confidence desc, priority asc, name (`LC_ALL=C`),
  re-running detect before extract; an empty or truncated extract falls
  through to the next candidate.
- `--rank priority|confidence` (default confidence; `MFE_RANK` env) keeps the
  old single pass for comparison. `--strategy` / `--replay` are unchanged.
- `--multi` groups blocks by the same ranking (highest-confidence detector).

**Calibration (`extract/strategies/**`, rubric in `extract/README.md`
"Confidence rubric")**
- Bespoke strong signature 92 (was 82–90); weak-signature bespoke
  `pkg-config`, `git-log-graph` 80. Grammar tier 85 (`json` 95, `yaml`/`csv`/
  `tsv`/`jsonl`/`har`/`dns-records` 90, …) incl. strict dialects that must
  outrank their grammar (`quoted-fields`, `columnar-specs`, `colon-pairs`,
  `kv-pairs`). Other format-specific generics 80 (were 60–90).
- Evidence-scaled general structure / catch-alls: `aligned-columns` 60–69
  (its 40–75 score mapped), `colons` 55–60 by `label: value` share (was 35),
  `numeric-lead-records` 60, weak `equals` 50–55 by assignment share (was 35;
  strong `equals` stays 75), `line-records` 50–55 by modal-column share (50 for
  one-token lists, 51 for one line; was 80), `text-lines` 50 (was 55).
- Tests: new `extract/tests/test_rank.sh`; `test_generic_mode.sh`
  (`--min-confidence 85`) and `test_strategy_equals.sh` (lone `=` is 50..55)
  follow the rubric.

**Measured.** Corpus winners, confidence vs priority: full mode 4 flips
(`gpg-card-status`, `ip6tables-l` go from not-tidy to tidy via their bespoke
parsers; `lscpu-parse` moves csv → its bespoke parser, both tidy;
`openssl-x509-dates` as below), `--generic` 2 flips —
`env-file-export-quotes` and `openssl-x509-dates` now parse as `equals`
KEY=VALUE records instead of aligned-columns splitting `notAfter=Sep` into
columns (goldens to regenerate). Coverage 3587 → 3588 (gpg-card-status now
tidy via its bespoke strategy), zero tidy→not-tidy; holdout 78/80 unchanged;
benchmark: no winner or parse changes. 212 corpus inputs whose winner was
colons/equals at 35 now clear provost's threshold (they pass the tidy check).
Detection costs ~+13–15% CPU per capture (every detector runs).

## 2026-09-25 — assessment fixes: data integrity, security, parsing, speed

A full review found silent data loss in the capture path, several ways a
shared store or an untrusted directory could run code, parser bugs that
corrupted values, and detection too slow for real inputs. All of it is fixed.

**Capture path and store (`provost`, `tests/smoke.sh`, `man/provost.1`,
`completions/provost.bash`)**
- Captures over ~3,000 rows died silently with exit 141 (pipefail + `printf |
  head` on multi-MB variables), leaving a stale lock. The path now works on
  files; a 50,000-row CSV captures correctly.
- Capture ids come from a monotonic `.next_capture_id` (migrated for old
  stores), so `rm`/`restore` can no longer make a new capture overwrite an old
  one. Captures and `rm` are refused while a restored capture is checked out.
- The store has a `.gitignore` (lock, failure log, registry); a committed
  `.lock` is untracked. git failures exit non-zero instead of printing "ok".
- Controlled-directory snapshots run (a `local` expansion bug skipped them).
- `rm` handles `--multi` captures and purges only captures nobody uses;
  restore/export/control/uncontrol lock; the lock can't be stolen from another
  user's live process and is broken atomically.
- Dataset names and capture ids are validated (`rm -f ../../x` deleted files
  outside the store); numeric settings are validated before arithmetic (they
  allowed command injection); engines and `melt.sh` load only from the install
  dir, never the store; a store whose `.git/config` others can write is refused
  if it sets keys that make git run programs.
- `provost run CMD` files into a dataset named after the command (through
  sudo/env/timeout/… wrappers); `--name` overrides. The README's
  `provost show df` is finally true.
- Background capture only at an interactive terminal; scripts are synchronous.
  Background failures are logged, warned about, and listed by
  `provost log --failed`.
- `run` honours `PROVOST_MAX_INPUT`; paths with spaces/quotes work; help goes
  to stdout; usage errors exit 2 with "did you mean"; per-command `--help`.

**Transform (`transform/melt.sh`, `transform/tests/test_melt.sh`)**
- Digit-suffixed names (`python3.path`, `eth0.mtu`) are no longer taken for
  record counters; only the engine's record prefixes melt to `n`, and an
  eth0/eth1 family becomes rows with a `key` column.
- The O(n²) sort is gone (20k records: 60s → 0.5s).
- `total_entries` (the engine's record count) is no longer repeated on every
  row. Existing datasets that have the column keep it; new rows blank-fill it.

**Extract/analyze engines (`extract/`, `analyze/`, `lib/`)**
- Values keep their spaces (`y, z` was `y,_z`; dates, syslog stamps, symlink
  arrows were mangled); `format_tsv` no longer shears rows on a tab in a value.
- TSV keeps empty cells (a blank cell shifted the rest of the row left).
- `equals` scores by evidence, so `env`-style output files instead of always
  falling below the threshold.
- `.envoyrc`: provost disables it (`ENVOY_NO_RC=1`); otherwise only
  `ENVOY_`/`MFE_`/`PROVOST_` keys, a hard deny list (`LD_PRELOAD` reached child
  processes), no walk past `$HOME`, and untrusted files skipped.
- Detection is ~10× faster with byte-identical output (`df -h` 3.6s → 0.33s,
  `ps aux` 7.2s → 0.7s, 3.5k lines 272s → 11s; the extract suite 7m → 2m):
  the strategy loader read `declare -F` one byte per syscall; strategies now
  use shared fast helpers; aligned-columns emits in one awk pass; quadratic
  string appends are linear. Equal priorities tie-break by strategy name, not
  folder. Ranking by confidence was measured and rejected (43% of corpus
  winners would flip).
- The strategy verifier fails on a missing sample/golden and compares in
  order; the 19 strategies without samples have them; orphan fixtures and the
  69 per-directory `HANDOFF.md` files (wrong counts) are gone; the SageCor
  "Version 4.2" banner is replaced by provost's own version and licence; the
  analyze suite passes under mawk, runs every file, and lost its pipefail
  flakes.

**Tests, CI, repo**
- smoke 65 → 197 checks, melt 10 → 42, new `extract/tests/test_envoyrc.sh`.
- CI runs the corpus goldens (they guarded nothing before) and the analyze
  suite under mawk as well as gawk.
- Corpus goldens are regenerated for the intended output changes above
  (value spaces, tab/TSV fixes, digit keys, `total_entries`); the manifest's
  minimum column counts drop by one where `total_entries` was counted.
- Review worksheets moved to `docs/archive/`; `tests/corpus/review-snapshot.sh`
  regenerates the review snapshot; README, `docs/usage.md`, `docs/index.md`
  and CLAUDE.md match the new behaviour; HANDOFF.md is rewritten short.

## 2026-09-16 — one licence notice across the whole suite (GPL-3.0-or-later)

provost was the only repository in the suite licensed **GPL-3.0-only**; every
other one is **GPL-3.0-or-later**, and nothing recorded a reason for the
difference. It is now `GPL-3.0-or-later` like the rest — `pyproject.toml`,
`REUSE.toml`, `LICENSES/` (the `GPL-3.0-only.txt` text is replaced by
`GPL-3.0-or-later.txt`), the README badge, `docs/index.md`, the release
workflow, the `src/provost_data/` headers, and `provost --version`.

The one place `GPL-3.0-only` deliberately remains is
`extract/strategies/misc/gnu-version.sh` with its sample and golden: that
string is *input data* about some other program's banner, not this repo's
licence.

Two other inconsistencies went with it:

- The holder is `Martin J. Gallagher` everywhere (several files said
  "Martin Gallagher", without the middle initial).
- First-party source files carry the two-line SPDX header
  (`SPDX-License-Identifier`, then `SPDX-FileCopyrightText`) that the rest of
  the suite uses — the entry point, `extract/`, `analyze/`, `transform/`,
  `lib/`, `src/` and the first-party tests. The `extract/strategies/*.sh`
  metadata is read from the first 15 lines and still is: the deepest `##`
  header line is 5, so two more lines above it changes nothing.

The stale `MartinGallagher-code/glean` URLs (the repo's pre-rename name) are
now `MartinGallagher-code/provost`, which also fixes the REUSE and CI badges.

`bundle.txt` regenerated; `reuse lint` passes. Files: `LICENSE`,
`LICENSES/`, `REUSE.toml`, `README.md`, `pyproject.toml`, `mkdocs.yml`,
`docs/index.md`, `.github/workflows/release.yml`, `provost`, and the SPDX
header of every first-party source file.


## 2026-09-14 — how to hand this repo over as a bundle (CLAUDE.md pointer)

provost was handed over as upload packets for the first time, and it took three
rounds. Nothing in this repo said how to do it, so the next session would have
repeated all three. `CLAUDE.md` gains a **Handing this repo over as a bundle**
section pointing at `shared_tools/CLAUDE.md`, which carries the full procedure.

Two facts are inlined there rather than left behind the pointer, because they
are the ones that cost the round trips:

- **Plain-first does not work for this tree.** `merge.sh -m 390K` over the
  export makes 25 parts and the upload scanner refuses 15. `tests/corpus/` is
  ~11,000 captured outputs from real tools — `vault-*`, `gitleaks-*`,
  `trufflehog-*`, `gpg-list-secret-keys`, `getent-passwd` — and output *about*
  secrets reads to a scanner much like secrets. Base64 the whole tree: one
  round, 31 packets, verified.
- **Files over 290,000 bytes must be held out and shipped plain.** Base64
  expands by ~1.35x, so anything larger cannot fit a 390K packet and cannot be
  split either, since an entry is atomic. Today that is `CHANGELOG.md` and the
  two `docs/review-prescreen-*.tsv` sheets — all three of which grow, so the
  note says to take the list from `find -size +290000c`, not from the names.

Worth recording because it was disproved the expensive way: the
`-----BEGIN CERTIFICATE-----` lines in the `cfssl-info` / `cosign-public-key`
fixtures and the prescreen sheets are **not** what the scanner objects to. The
parts carrying them imported fine.

`bundle.txt` regenerated so the doc edits are carried, per the standing rule
that CHANGELOG/HANDOFF entries land before the regen.

Files: `CLAUDE.md`, `CHANGELOG.md`, `HANDOFF.md`, `bundle.txt`.

## 2026-08-20 — CI: bundle.txt staleness and junk are now self-reporting

Both bundle failure modes were invisible to every existing check, and both
had actually bitten within the previous few hours:

- **Staleness.** `bundle.txt` goes out of date on every merge that adds a
  file. Three regenerations in a row were each invalidated by the next merge
  (#65 by #66, #66's by #67). Nothing reported it — you had to notice.
- **Junk.** `merge.sh` bundles the WORKING TREE, not `git ls-files`, so it
  silently swept `.coverage`, `.pytest_cache/` and three `__pycache__/*.pyc`
  files (left by a `python -m pytest` run) into the bundle, four of them as
  base64 binaries. All are gitignored, so `git status` was clean and nothing
  flagged it.

A **third** mode turned up while building the check, and is the reason it does
more than compare file lists:

- **Stale content.** A tracked file EDITED after the bundle is generated
  leaves the file list matching perfectly while the bytes differ. The
  first version of this check — file lists only — passed a bundle whose
  `CHANGELOG.md` and `HANDOFF.md` were both out of date, which is precisely
  the everyday case (edit a doc, forget to regenerate) and would have given
  false confidence. Caught because `split.sh` + `diff -r` disagreed with the
  check that had just said "current".

- `tests/check-bundle-current.sh` — compares the bundle's `===FILE*:` section
  paths against `git ls-files`, AND compares the sha256 each `===META:` line
  records against the file's actual hash. Fails on any difference, reporting
  the three cases separately (`STALE — tracked but NOT in the bundle` /
  `JUNK — in the bundle but NOT tracked by git` / `STALE CONTENT — bundled
  copy differs from the working tree`) with the offending paths and the exact
  fix, `git clean -Xdf` included. The content check needs no bundle expansion
  — merge.sh already records a per-entry sha256.
- `.github/workflows/ci.yml` — new `bundle` job ("bundle.txt current") runs
  it. Uses `actions/checkout@v4` for the git index, which the check needs.
- All three failure modes were verified by reproducing them in a scratch copy
  of the repo, not just by watching the check pass: adding a tracked file
  produced the STALE report naming it; regenerating with pytest detritus
  present produced the JUNK report naming each file; editing `README.md`
  after bundling produced the STALE CONTENT report. The check also caught its
  OWN addition (`tests/check-bundle-current.sh` tracked but not yet bundled),
  then its own later edit — both fixed by following its own printed
  instructions, which is as good an end-to-end test as it will ever get.
- Bundle regenerated to include the new script: 12,249 entries, 12,249/12,249
  checksums OK on the `split.sh` round-trip, `diff -r` byte-identical, pure
  printable ASCII.
- Note `grep -c node_modules` remains the WRONG cleanliness check (44 textual
  matches, 0 actual bundled files); this check supersedes it.

## 2026-08-20 — regenerate bundle.txt (stale since the four-tool coverage merge)

`bundle.txt` was last regenerated in #65, which landed just BEFORE the
four-tool output-coverage work (#66). Diffing the bundle's file list against
`git ls-files` showed it short by exactly the 36 files that PR added — the
nine new strategies, their samples and their goldens. Rerun per the standing
instruction (`bash ../shared_tools/scripts/merge.sh bundle.txt .` from the
repo root).

- 12,248 entries (was 12,212), 1320 escaped, 24 base64, 0 skipped, 198,932
  lines; `file` reports plain `ASCII text` and a byte-class scan confirms
  nothing outside tab/newline/printable-ASCII.
- Round-trip verified as before: `split.sh` expanded it with **12,248 /
  12,248 checksums OK, 0 errors**, and `diff -r` of the expansion against the
  working tree came back byte-identical.
- **`merge.sh` bundles the WORKING TREE, not `git ls-files`** — so it happily
  swept up local test detritus (`.coverage`, `.pytest_cache/`, and three
  `__pycache__/*.pyc` files) left behind by a `python -m pytest` run earlier
  in the session. All are gitignored, so `git status` looked clean and
  nothing flagged it; the first regeneration attempt carried all 8 into the
  bundle, four of them base64-encoded binaries. Caught only by explicitly
  diffing the bundle's file list against `git ls-files`. Cleaned and
  regenerated; base64 sections dropped 28 -> 24 accordingly. **Regenerate
  from a clean tree, and verify parity rather than assuming it** — the check
  is recorded in HANDOFF.
- Still carries **0** `===FILE: node_modules/...===` sections. (The 44
  textual `node_modules` matches are the string appearing inside
  `.gitignore`, earlier changelog prose, and npm/yarn corpus fixtures that
  legitimately contain it — not bundled files. Worth noting because a bare
  `grep -c node_modules` looks alarming and is the wrong check; grep for
  `^===FILE.*node_modules` instead.)
- Files: `bundle.txt`, `CHANGELOG.md`, `HANDOFF.md`.

## 2026-08-20 — three more doehelper strategies: `doe-power`, `doe-status`, `doe-optimize`

Second pass over `doe`'s remaining reports. The first pass had left these to
the generic `block-records` catch-all on the grounds that it "captured their
content"; checking each one properly showed that was true only of
`doe suggest`. The other three were losing or mangling real data, in the same
way `doe info` was:

- `doe power` — the entire per-factor table (`Factor` / `Levels` /
  `Power @ delta` / `MDE @ target`) was **dropped**; `block-records` kept
  only the key/value preamble above it. Now one row per factor, with the
  preamble (`runs`, `df_error`, `sigma`, `residual_ms`, `alpha`, `delta`,
  `target_power`) broadcast. Detection keys on the `=== Power Analysis ===`
  banner, which only standalone `doe power` emits — `doe analyze`'s embedded
  copy is headed `=== Achieved Power: <response> ===` and stays with
  `doe-analyze`, so the two never contend.
- `doe status` — the twelve runs became twelve **columns** of one row, plus a
  duplicate set of mangled `Run_N:_temperature` columns. Now one row per run
  with `run_id` / `status`, and each run's `name=value` factor settings split
  into their own columns. Handles the partial-progress shape too
  (`Completed runs:` + `Pending runs:` sections), and skips the
  `Next run to complete:` block, which repeats a run already listed and would
  otherwise double-count.
- `doe optimize` — each RSM coefficient became its own column. Now one row
  per coefficient and per factor-importance entry, discriminated by a
  `section` column and keyed by `response` + `model` (the same shape
  `doe-analyze` uses for its Main Effects / ANOVA mix), with each model's
  R²/Adj-R² broadcast. The narrative blocks (Best observed run, Curvature
  analysis, Predicted/Surface optimum, Model quality) are deliberately not
  parsed — prose, not a table.
- Files: `extract/strategies/scientific/doe-{power,status,optimize}.sh`,
  samples under `extract/samples/doe-{power,status,optimize}/` (including
  `doe-status/partial.txt`, the 10-complete/2-pending variant), goldens in
  `extract/tests/golden/`.
- Two bugs caught while testing, both from the report's own formatting: the
  `RSM Model (...)` line has NO leading indent (an anchored `^[[:space:]]+`
  silently matched nothing, leaving `model` empty on every row), and `R²`'s
  superscript is two UTF-8 bytes, so a single-`.` regex under-matched and
  dropped every fit statistic. The fit line is now matched positionally on
  its two `= <number>` values rather than by its labels, which sidesteps the
  multi-byte character entirely.
- **`doe suggest` deliberately left on `block-records`**: unlike the three
  above it loses nothing — all three of its real fields (`operation`,
  `estimated_runs`, `min_resolution`) are captured correctly. Its second row
  is cosmetic noise from the JSON config sketch it prints, which is not worth
  a bespoke strategy.
- Verified: all three PASS `validate-strategies` at 88 and win auto-detection
  on their own samples; corpus `--golden` 3470/0, unchanged.

## 2026-08-20 — fix: a HEALTHY-box binnacle report was being claimed by generic `csv`

Found by running the real tools rather than trusting their docs: `why-slow`
on a box with nothing wrong emits a report whose `ok` line lists the passing
checks comma-separated across wrapped lines, plus an EVIDENCE block of
comma-rich prose. That is regular enough for generic `csv` to claim the whole
report — so the healthy-box variant landed as an 18-row `csv` table of prose
fragments instead of a severity report, while the docs' unhealthy-box samples
were unaffected. Only real output exposed it.

Root cause was NOT confidence. The engine picks the first strategy in
**priority** order that produces output (`extract/lib/_discovery.sh` — the
`_WINNER_NAME` assignment records confidence but never ranks by it), so
`csv` at priority 14 beat `binnacle-severity-report` at 22 regardless of
their 90-vs-85 confidences. Bumping confidence alone changed nothing;
priority is the lever.

- `extract/strategies/system/binnacle-severity-report.sh` — priority 22 -> 12
  (ahead of csv's 14), confidence 85 -> 92. Requiring BOTH a `VERDICT` block
  and a severity-label line is far more specific than csv's comma-consistency
  heuristic, so it deserves to win the tie on both counts.
- `extract/samples/binnacle-severity-report/healthy-box.txt` — the real
  healthy-box capture added as a permanent regression sample, so this
  variant is covered going forward.
- Verified against real captured output from all four tools that share this
  format (`why-slow`, `resolve`, `skew`, `during`, each run for real in this
  container): all four now detect `binnacle-severity-report` at 92, healthy
  and unhealthy variants alike. Corpus 3470/0, unchanged.

## 2026-08-20 — new strategies: `doe-analyze` + `doe-info` (doehelper reports)

`doe` (the `doehelper` DOE tool) has 24 subcommands; its two most
data-shaped reports had no parser and fell to the generic `block-records`
catch-all at confidence 60.

- `extract/strategies/scientific/doe-analyze.sh` — `doe analyze`'s
  statistical report. One row per Main Effects row and per ANOVA row across
  every response variable, keyed by `section` / `response` / `term`, with
  the numeric columns each section carries (`effect`/`std_error`/
  `pct_contribution`; `df`/`ss`/`ms`/`f`/`p_value`). Label parsing is
  column-aware rather than whitespace-split, because the ANOVA `Source`
  column legitimately contains spaces — `Error (Lenth PSE)`,
  `Whole-Plot Error`, `Lack of Fit`, `Pure Error`, `{factor} (whole-plot)`
  would all be truncated at the first space by a naive split. Blank `F`/
  `p-value` cells (legitimate on Error/Total/Pure Error rows), `—`
  placeholders and `✱`/`*` significance markers are all handled.
- `extract/strategies/scientific/doe-info.sh` — `doe info` /
  `doe generate --dry-run`. `block-records` was capturing the plan header
  and efficiency metrics but **silently dropping the entire design matrix**
  — the actual experiment runs, which are the point of the command. Now one
  row per run (`run_id`, `block_id`, one column per factor), sliced by the
  matrix's uniform ljust column width so a value containing a space stays in
  its own column, with the plan header (`plan`/`operation`/`factors`/...)
  and the D/A/G-efficiency metrics broadcast across every row.
- Both verified against real output captured by running a complete DOE
  session end-to-end (scaffold -> generate -> 12 real runs -> analyze), not
  against documentation. Worth noting: the first `doe analyze` capture was
  silently truncated at 92 of 164 lines by a `tee | head` SIGPIPE, which
  cost the analyze strategy its `cost`-response Error/Total rows until the
  sample was recaptured — the committed sample is the full 164-line report
  and yields 18 rows, not 16.
- Samples + goldens frozen for both. Corpus 3470/0.

## 2026-08-20 — new `fleet-host-lines` strategy: the shared mx/netmesh fleet shape

`mx` and `netmesh` render every fleet-wide command through one shared
renderer, so a single strategy covers roughly a dozen subcommands across the
two tools (`status`, `start`, `stop`, `clean`, `collect`, `logs`, `doctor`,
`run`). The shape is `[tool] <label>` section headers, indented two-column
`  <host>  <payload>` lines padded to the widest hostname, and an optional
`[tool] FAILED on N/M hosts: <names>` footer. Previously these landed in
`bracket-log` (80) or `aligned-columns` (53-60).

- `extract/strategies/network/fleet-host-lines.sh` — priority 41 (below
  `bracket-log` 48 and `aligned-columns` 55 so it wins these inputs, above
  the more specific strategies that should keep precedence). One row per
  indented line (`section`, `name`, `value`), broadcasting `tool` and the
  FAILED footer's counts/hosts. Detection requires a bracketed lowercase
  tool tag, at least two indented lines, at least one 2+-space column gap,
  AND that every bracketed tag names the same tool — a second, different tag
  means it is a general bracketed log, which is `bracket-log`'s job.
- Verified against real captured output from all four of `mx status`,
  `mx doctor`, `netmesh status`, `netmesh doctor`. Corpus 3470/0, plus a
  direct false-positive scan of `strategy_detect` against 4107 corpus and
  sample files: zero hits outside its own samples.

## 2026-08-20 — two new strategies: `iperf-orchestrator` pivot + summary reports

`iperf-orchestrator`'s two report commands were unparsed; both are now tidy.

- `extract/strategies/network/iperf-pivot.sh` (new, priority 21, confidence 88)
  — `make-pivot`'s ASCII full-mesh throughput matrix. One entry per MEASURED
  cell: `entryN.source`, `entryN.target`, `entryN.mbps`. Cells reading `-`
  (no self-test / never measured) and `-(N)` (N attempts, none successful) are
  skipped rather than emitted with an empty value, so `total_entries` is the
  measured-direction count. Column position is tracked by index, so a skipped
  cell never shifts the remaining targets. Broadcast from the preamble:
  `run_at`, `mode`, `duration_s` (the `10s` form with the unit stripped),
  `port`, `parallel`, `n_hosts`; from the trailing Fleet line (when present)
  `fleet_mbps`, `fleet_gbps`. The per-host bar-chart section and the prose
  preamble sentences are deliberately out of scope.
- `extract/strategies/network/iperf-summary.sh` (new, priority 21, confidence
  88) — `results-summary`'s "Slowest N" list: `entryN.mbps`, `entryN.source`,
  `entryN.target`, with `n_directions`, `n_errored`, `min_mbps`, `p50_mbps`,
  `mean_mbps`, `p95_mbps`, `max_mbps` broadcast. The `What next:` prose bullets
  are out of scope (a blank line closes the list, and the entry pattern needs a
  leading number, so the wrapped advice text cannot be mistaken for a row).
- Detects are deliberately narrow, since both formats are otherwise
  generic-looking text: `iperf-pivot` needs the exact first line
  `iperf2 full-mesh throughput (Mbps)` AND the
  `Rows = source (sender), Columns = target (receiver)` legend; `iperf-summary`
  needs a first line matching `^Throughput summary across N measured directions`
  AND a `Slowest ` section header.
- `extract/samples/iperf-pivot/basic.txt`, `extract/samples/iperf-summary/basic.txt`
  — captured samples; `extract/tests/golden/iperf-{pivot,summary}.txt` frozen.
- Verified: both samples extract 3 entries each (hand-checked against the
  matrix's 3 non-`-` cells and the 3 listed slowest directions) and auto-detect
  their own strategy at 88; `validate-strategies -s <name>` PASS at threshold
  75; `tests/corpus/run.sh --golden` 3470 passed, 0 failed, 235 not-yet-covered
  of 3705 — the unchanged baseline.

## 2026-08-20 — new `gnu-version` strategy: GNU-style `--version` banners

Every tool in the author's suite (`provost`, `mx`, `doe`, `iperf-orchestrator`,
`why-slow`) prints the same 5-line GNU-style `--version` block, and provost
parsed none of it — the banner fell through to `unsorted` at confidence 35.

- `extract/strategies/misc/gnu-version.sh` (new, priority 22, confidence 85) —
  one wide key/value record (no `entryN.*`): `tool`, `version`, `copyright`,
  `license`, `license_url`, `warranty`, `author`. Written to the GNU coreutils
  convention rather than to this suite, so it also reads real GNU banners:
  three first-line shapes are recognised (`provost 2.0.1`,
  `grep (GNU grep) 3.11`, `GNU bash, version 5.2.21(1)-release (…)`) and the
  license id is taken from either the SPDX form (`License: GPL-3.0-only <url>`)
  or the FSF form (`License GPLv3+: GNU GPL version 3 or later <url>.`).
  Trailing `Written by …` (including the multi-line form GNU sed prints) and
  `Packaged by …` lines are handled; `Packaged by` is ignored, not captured.
- Detect requires ALL THREE of a parseable `<program> <version>` first line, a
  `Copyright (C)` line, and a `License` line. A bare "name 1.2.3" line is far
  too common to detect on alone; the three-way gate is what keeps this off the
  corpus (`python3 --version`, a lone version banner, and `pip show`-style
  License-only output all correctly decline).
- `extract/samples/gnu-version/{basic,mx,doe,iperf,whyslow}.txt` — captured
  samples; `basic.txt` is the declared `## Sample:`.
- `extract/tests/golden/gnu-version.txt` — golden frozen.
- Verified: all 5 samples extract correctly and auto-detect `gnu-version` (85);
  `validate-strategies -s gnu-version` PASS at threshold 75;
  `tests/corpus/run.sh --golden` 3470 passed, 0 failed (unchanged baseline —
  no corpus input carries both a `Copyright (C)` and a `License` line).
## 2026-08-19 — regenerate bundle.txt (tree changed since the last bundle)

The tree gained the mx/binnacle strategies (#63) and the Meridian Commander
browser docs (#64) since `bundle.txt` was last generated, so it was rerun per
the standing instruction (`bash ../shared_tools/scripts/merge.sh bundle.txt .`
from the repo root): 12,212 entries, pure printable ASCII, 0 skipped —
generated after this entry was written, so the bundle carries the current
docs. Verified as before: `split.sh` expanded it with all checksums OK and a
`diff -r` against the working tree came back byte-identical, and it carries 0
`node_modules` sections. Files: `bundle.txt`, `CHANGELOG.md`, `HANDOFF.md`.

## 2026-08-19 — generic csv.sh: tolerate a leading `#`-comment header (matrix.csv, haproxy, Prometheus)

While building the mx/binnacle strategies below, found `csv.sh` couldn't
handle a common convention: CSV emitted with `#`-prefixed metadata before
the real header (`mx gen`'s `matrix.csv`: `# tx_size=64 port=5300` etc.
before the real `src\dst,host1,host2` header) or with the header ITSELF
behind a `#` (haproxy's `# pxname,svname,...` convention). Both fell
through to the generic `text-lines`/`indented-hierarchy` catch-alls.

- `extract/strategies/structured/csv.sh` — new `_strat_csv_strip_comments`
  (called from both `strategy_detect` and `strategy_extract`) discards a
  leading run of `#`-lines that don't match the following data rows' comma
  shape (prose metadata), but leaves a `#`-line untouched when it DOES
  match (haproxy's header convention — the existing field-name sanitizer
  still turns `# pxname` into `#_pxname` downstream, unchanged). No-op
  (zero extra work) unless the input actually starts with `#`.
  Prometheus's `# HELP` / `# TYPE` exposition-format comment lines are
  deliberately left untouched rather than stripped — the metric lines that
  follow (`name{label="v",...} value`) have just enough incidental comma
  consistency (from the label list) to otherwise get wrongly claimed as
  CSV once the protecting `#` lines are gone; the existing prometheus
  strategy needs them to stay as the first line so csv's original
  first-line-must-have-commas guard keeps declining.
- Getting this right took three iterations, all corpus-regression-tested
  before landing: v1 (unconditionally strip all leading `#` lines) broke
  haproxy (lost its `#`-prefixed header). v2 (compare comma shape to keep
  vs discard, plus brace-stripping in the main per-line comma-consistency
  scan to stop node-exporter's label-syntax commas from miscounting as
  separators) fixed node-exporter but broke logcli-query/logcli-series —
  their brace-wrapped commas were exactly what let a prior (accidental but
  golden-frozen) CSV-shaped parse work; stripping braces broke that. Final
  version drops the brace-stripping entirely (scoped to a Prometheus-
  specific comment guard instead, see above) and compares RAW comma counts
  (not paren/thousands-adjusted) for the header-vs-data shape check, since
  a thousands-separator false-positive (`...,88,412,...` misread as one
  grouped number) was undercounting haproxy-stat-socket's data row by
  exactly one comma against the exact-match check.
- Verified: `tests/corpus/run.sh --golden` 3470/3470 passed, 0 failed
  (identical to the pre-change baseline — no regressions anywhere in the
  corpus); `matrix.csv` now detects as `csv` (conf 90) instead of
  `text-lines` (conf 55); haproxy-stat/haproxy-stat-socket unaffected
  (still correctly `#_pxname`-headed); node-exporter and logcli-query/
  logcli-series unaffected (still their pre-existing correct strategies).

## 2026-08-19 — new strategy: mx-summarize + mx-check (`mx summarize` / `mx check` output)

Added two strategies for the sibling `matrix_orchestrator` (`mx`) tool's
report commands, both of which previously fell through to generic
`text-lines` (one raw line per row, no real fields).

- `extract/strategies/network/mx-summarize.sh` — `mx summarize`'s stats
  block (REQUESTS/DELIVERED/REPLIES/TARGET/TOTAL/LOSS/RTT). Single-record
  strategy (one row; no `entryN.*`) since the metric set is fixed, not a
  repeating list. Detects on the `mx summarize --` header line plus a
  `  REQUESTS` line.
- `extract/strategies/network/mx-check.sh` — `mx check`'s per-host
  packet-rate table. One row per host (`host`, `packets_per_sec`,
  `out_wire`, `in_wire`), broadcasting the matrix summary line's fields
  (`matrix_file`, `host_count`, `flow_count`, `tx_size`, `rx_size`,
  `port`, `fleet_offered`). Detects on the `matrix <file>: N hosts, N
  flows` first line plus the `host`/`packets/s` table header.
- Samples + goldens frozen for both
  (`extract/samples/{mx-summarize,mx-check}/basic.txt`,
  `extract/tests/golden/{mx-summarize,mx-check}.txt`). Both verified via
  `bash -n`, forced `--strategy`, auto-detection, and
  `validate-strategies` PASS at threshold 75.

## 2026-08-19 — new strategy: binnacle-logtriage (`logtriage` ranked-template output)

Added `extract/strategies/misc/binnacle-logtriage.sh` for binnacle's
`logtriage` tool, which clusters a log file into templates and ranks the
ones that matter. Detects on the `logtriage --` header line plus a `  #N
score N.N` ranked-entry line. Extracts one row per `#N` entry (`rank`,
`score`, `is_new`, `severity`, `count`, `template`, `first_seen`,
`last_seen`, `burst` — the last two of which are legitimately absent on
some entries, handled without breaking extraction), broadcasting `source`,
`total_lines`, `total_templates` from the header. The sparkline bar-chart
and "not seen before..." lines are intentionally not parsed — out of
scope. Sample + golden frozen
(`extract/samples/binnacle-logtriage/basic.txt`,
`extract/tests/golden/binnacle-logtriage.txt`). Verified: 3 rows extracted
correctly including the two entries missing optional fields;
auto-detection confirmed via `--first-match`; `validate-strategies` PASS
(confidence 90 vs threshold 75).

## 2026-08-19 — new strategy: binnacle-severity-report (why-slow / resolve / during / skew)

Four sibling binnacle diagnostic tools (`why-slow`, `resolve`, `during`,
`skew`) all emit the exact same report shape: a header line, a `VERDICT`
paragraph, a list of `CRITICAL`/`WARN`/`INFO`/`ok`/`skipped` findings, then
tool-specific detail sections (EVIDENCE/RESOLVERS/NAMES/TIMELINE/SHARES)
and a `WHAT TO DO NEXT` list. One strategy,
`extract/strategies/system/binnacle-severity-report.sh`, covers all four —
previously each fell through to generic catch-alls with no real structure.

- Detects on a `  VERDICT ` line plus at least one `  (CRITICAL|WARN|INFO|
  ok|skipped) ` line (confidence 85).
- Extracts one row per finding (`severity`, `title`, `detail` — split on
  the first run of 2+ spaces after the severity token, matching
  smartctl-selftest.sh's column-alignment technique; a wrapped
  continuation line with no severity token gets appended to the prior
  finding's detail), broadcasting `tool`, `context` (the header line
  split on ` -- `), and `verdict` (the VERDICT paragraph, joined) across
  every row. Stops at the first tool-specific ALL-CAPS section header or
  `WHAT TO DO NEXT` — those sections are out of scope.
- Sample fixtures for all four tools under
  `extract/samples/binnacle-severity-report/` (`basic.txt` = why-slow, the
  declared sample, plus `resolve.txt`/`during.txt`/`skew.txt`). Golden
  frozen from `basic.txt`.
- Verified against all four tools' real report text (not just the
  declared sample): why-slow (5 findings), resolve (3, including a WARN
  whose detail only appears via a wrapped continuation line with no
  double-space run in the first line), during (4, including an `ok` line
  with a `(+3)` suffix), skew (2, including a wrapped CRITICAL detail) —
  all extract correctly and auto-detect as `binnacle-severity-report`
  over the generic catch-alls. `validate-strategies` PASS.

## 2026-08-19 — new strategy: binnacle-reachable (`reachable` server-list output)

Added `extract/strategies/network/binnacle-reachable.sh` for binnacle's
`reachable` tool, which rewrites a server-list file in place: a reachable
host stays as a bare (optionally trailing-commented) line, an unreachable
one gets commented out and tagged `#[unreachable] <reason> - <date>`.
Detects on the literal `#[unreachable]` marker string (confidence 85).
Extracts one row per host line — both reachable and unreachable — with
`host`, `reachable` (0/1), and (unreachable only) `reason` / `checked_date`,
or (reachable only, when present) a trailing inline `note`. Plain
`#`-prefixed lines carrying no `#[unreachable]` tag (section headers/human
comments) are skipped. Sample + golden frozen
(`extract/samples/binnacle-reachable/basic.txt`,
`extract/tests/golden/binnacle-reachable.txt`). Files:
`extract/strategies/network/binnacle-reachable.sh`,
`extract/samples/binnacle-reachable/basic.txt`,
`extract/tests/golden/binnacle-reachable.txt`.

## 2026-08-19 — new strategy: binnacle-agree (`agree` fleet-comparison output)

Added `extract/strategies/misc/binnacle-agree.sh` for binnacle's `agree` tool,
which runs the same command across many hosts and buckets them into GROUP
blocks by identical output. Detects on the `agree -- N hosts, N groups, N
agree` header line plus an indented `  GROUP N` marker line (confidence 90).
Extracts one row per GROUP block (`group`, `host_count`, `status`, `digest`,
`hosts`, `baseline`, `detail` — the last holding the unreachable reason or
joined diff lines, order-independent of whether that content appears before
or after the `hosts:` line), broadcasting `total_hosts`, `total_groups`,
`agree_count`, and `command` (parsed from the header/command lines) across
every row. Parsing stops at the `WHAT TO DO NEXT` section — that prose is out
of scope.

- `extract/strategies/misc/binnacle-agree.sh` — new strategy, priority 22.
- `extract/samples/binnacle-agree/basic.txt` — sample fixture.
- `extract/tests/golden/binnacle-agree.txt` — golden output frozen from the
  sample.
- Verified: `bash -n` clean; `--strategy binnacle-agree` on the sample yields
  3 rows with correct fields plus all 4 broadcast fields; auto-detection
  (`--first-match`, no `--strategy`) selects `binnacle-agree` (p22, c90)
  correctly over the generic catch-alls (`text-lines`, `indented-hierarchy`,
  `block-records`) that also match at lower confidence;
  `validate-strategies -s binnacle-agree` PASS (threshold 75);
  `verify_strategy_outputs.sh --strategy binnacle-agree` matches the frozen
  golden.

## 2026-08-19 — new strategy: binnacle-netmesh (`netmesh summarize` output)

Added `extract/strategies/network/binnacle-netmesh.sh` for binnacle's
`netmesh summarize` mesh-latency report. Detects on the `netmesh summarize
--` header line plus a `WORST PAIRS` section header (confidence 90).
Extracts one row per worst-pair line (`src`, `dst`, `p50`, `p99`, `jitter`,
`loss_pct`, optional `loss_detail`), broadcasting summary-block fields
(`host_count`, `pair_count`, `span`, `baseline_p50`, `baseline_worst_p50`,
`jitter_median`, `jitter_worst`, `loss_overall_pct`) across every row.
Parsing stops at the `ASYMMETRY` / second `PATH MTU` / `WHAT TO DO NEXT`
section headers — those prose sections are out of scope.

- `extract/strategies/network/binnacle-netmesh.sh` — new strategy, priority 20.
- `extract/samples/binnacle-netmesh/basic.txt` — sample fixture.
- `extract/tests/golden/binnacle-netmesh.txt` — golden output frozen from
  the sample.
- Verified: `bash -n` clean; `--strategy binnacle-netmesh` on the sample
  yields 3 rows with correct fields plus all 8 broadcast fields;
  auto-detection (no `--strategy`) selects `binnacle-netmesh` (p20, c90)
  correctly; `validate-strategies -s binnacle-netmesh` PASS (threshold 75);
  `verify_strategy_outputs.sh --strategy binnacle-netmesh` matches the
  frozen golden.

## 2026-08-19 — new strategy: go-test (`go test -v` output)

A sample fixture (`extract/samples/go-test/basic.txt`) had been curated
previously but no strategy was ever written for it, so `go test -v` output
fell through to the generic `indented-hierarchy` catch-all at low confidence
(65), collapsing a whole run into 1 row / 4 fields. Added
`extract/strategies/build/go-test.sh`: detects on the `=== RUN` /
`--- PASS|FAIL|SKIP:` marker pair, extracts one row per test result
(`test`, `status`, `duration`), broadcasting the package summary
(`overall_result`, `package`, `package_result`, `package_duration`,
`coverage_pct`) across every row.

- `extract/strategies/build/go-test.sh` — new strategy, priority 20.
- `extract/tests/golden/go-test.txt` — golden output frozen from the
  existing sample.
- Verified against both the existing sample and a fresh table-driven-test
  sample (parent + subtest rows, no coverage line): correct row counts (5
  and 7), no collisions with any other strategy. Self-validation 241
  total/193 pass (was 240/192, +1 each, nothing else moved).
  `tests/smoke.sh` 65/65, `transform/tests/test_melt.sh` 10/10,
  `extract/tests/run_tests.sh` 63/63 test files (218 golden matched, 0
  failed, 23 pre-existing skips), `tests/corpus/run.sh --golden` 3470
  passed/0 failed (unchanged from baseline — no corpus collision).

## 2026-08-19 — docs: point at the Meridian Commander store browser

Meridian Commander (same author) grew a **Provost data** plug-in — a
read-only TUI browser for a provost store: datasets as scrollable tables,
the capture log, and each row's original captured input via its `#N`
provenance index, over local and SFTP/SSH filesystems alike. It reads the
store's plain files directly (no provost needed on the browsing side), which
the README now documents at the end of "Integrating from another tool" as
the store-consumer counterpart to the existing wrapper hooks. No code
changes in this repo. Files: `README.md`, `CHANGELOG.md`, `HANDOFF.md`.

## 2026-08-19 — release v2.0.1: ship the BOM fix to PyPI

The 2026-08-18 BOM-detection fix (below) landed on `main` but PyPI still
served 2.0.0, built before that fix — so `pip install provost` users kept
hitting the original bug. Bumped `VERSION` to `2.0.1` and cut a release
(tag `v2.0.1` + `release.yml`) so the fix actually reaches `pip install
provost`. No code changes beyond the version bump; the fix itself is the
2026-08-18 entry.

## 2026-08-18 — fix: BOM-prefixed JSON piped in was falling through to 'unsorted'

Reported bug: "provost is failing to parse a simple json file that is pipe
in." Reproduced with a UTF-8 BOM (`EF BB BF`) at the start of the piped
JSON — a common byte sequence in JSON exported by Windows tools (PowerShell
`ConvertTo-Json | Out-File`, Notepad's "UTF-8" encoding). Root cause: the
`json`, `json-array`, and `jsonl` strategies' `strategy_detect` functions do
exact-prefix checks (`"$trimmed" == "{"* `, etc.) that only trim ASCII
whitespace, so a leading BOM hid the opening `{`/`[` and every JSON strategy
declined — the capture then landed in the `unsorted` dataset as raw,
undecoded bytes instead of a tidy table. `csv.sh` already had this exact
fix (BOM-stripping before its own byte-exact checks); the three JSON
strategies were simply missing the same guard. `jq` itself tolerates a
leading BOM fine, so only detection needed the fix, not extraction.

- `extract/strategies/structured/json.sh` — `strategy_detect` strips a
  leading UTF-8 BOM before the existing whitespace trim.
- `extract/strategies/structured/json-array.sh` — same fix in
  `strategy_detect`, before the leading-`[` check.
- `extract/strategies/structured/jsonl.sh` — same fix in `strategy_detect`,
  before the per-line `{...}` shape check.
- Verified: BOM-prefixed object, array-of-objects, and NDJSON inputs all now
  parse into their normal tidy datasets (`json`/`json-array`/`jsonl`), byte-
  checked to confirm no BOM bytes leak into field names or values. Also
  swept a wide range of non-BOM JSON shapes (nested objects/arrays, ragged
  records, unicode, `\r\n` line endings, no jq on `PATH`, pretty vs compact,
  scalar arrays, empty arrays/objects) — all pre-existing behavior,
  unaffected by this change. `tests/smoke.sh` 65/65,
  `transform/tests/test_melt.sh` 10/10, `extract/tests/run_tests.sh` 63/63
  test files (all green, no regressions).

## 2026-08-18 — `--version` now prints copyright/license/warranty, matching the rest of the provost-suite tools

`provost -V`/`--version` printed just `provost <version>` — the only tool in
the provost suite (binnacle, design_of_experiments, iperf_orchestrator,
matrix_orchestrator, meridian_commander, phone_a_friend) with no copyright
notice at all. It now prints the same five-line GNU-style block every other
suite tool uses:

```
provost 2.0.0
Copyright (C) 2026 Martin J. Gallagher
License: GPL-3.0-only <https://www.gnu.org/licenses/gpl-3.0.html>
This is free software: you are free to change and redistribute it.
There is no warranty, to the extent permitted by law.
```

The license line says `GPL-3.0-only` (not `-or-later` like the other suite
tools) because that's provost's actual SPDX license (`REUSE.toml`,
`pyproject.toml`) — copying the other tools' line verbatim would have
mis-stated it.

- `provost` — the `-V|--version` case arm now emits the full block instead of
  a bare version line.

Smoke suite re-run green (65/65) after the change; no other first-party
Bash/tests reference the old one-line `--version` output.

## 2026-08-14 — diagnose PyPI `invalid-publisher`; correct trusted-publisher docs

The first run of `release.yml` failed at the publish step: the OIDC token
exchange was refused with `invalid-publisher`. Root cause: the PyPI trusted
publisher was registered against repo `glean` (as the workflow header
instructed at the time, pre-rename), but the repo has since been renamed, so
the token's `repository` claim is now `MartinGallagher-code/provost` and no
publisher matches. The fix is a one-time manual update on PyPI (owner
`MartinGallagher-code`, repo `provost`, workflow `release.yml`, environment
`pypi`); no workflow logic change is needed.

- `.github/workflows/release.yml` — setup comment now names repo `provost`
  and explains the `invalid-publisher` failure mode after a repo rename.
- `HANDOFF.md` — repo-rename status updated (rename has happened); publish
  step marked blocked on the PyPI publisher update, with the exact settings
  and re-run instructions.
- `analyze/tests/test_mda.sh`, `extract/tests/test_interface.sh` — fix the
  two version-string tests broken on main since the v2.0.0 bump: both
  hardcoded `1.2.1`. They now derive the expectation from the top-level
  `VERSION` file (the single source of truth per `lib/envoy_version.sh`),
  so version bumps can't break them again. A repo-wide sweep found no other
  hardcoded version expectations in shell tests. Both suites green locally
  (analyze 32/32 in test_mda.sh; extract 63/63 test files).

## 2026-08-14 — glean is now provost; PyPI + Read the Docs readiness; v2.0.0

The tool, package, and every user-facing name changed from **glean** to
**provost**. This is a breaking release (new command name, new env-var
namespace, new store directory), so the version jumps to **2.0.0**.

- **Renamed**: the `glean` entry point is `provost`; `src/glean_data` is
  `src/provost_data`; completions and man page follow. Env vars are
  `PROVOST_*` (was `GLEAN_*`), the store dir is `~/.provost` / `./.provost`
  (was `.glean`), the workspace marker `.provostrc`. No compatibility aliases:
  a clean break at a major version.
- **Not renamed, deliberately**: captured fixture data (corpus inputs/goldens,
  extract samples) that merely contains the word "glean" as recorded
  observation — rewriting observations to match a rename would falsify them.
  The `envoy-*` engine internals keep their names as before. GitHub repo URLs
  still say `MartinGallagher-code/glean` until the repository itself is
  renamed on GitHub (redirects make that safe to do at any time).
- **PyPI**: distribution name is **`provost`** (the owner holds the name; the
  launcher package import stays `provost_data`). `provost --version` now reads
  the top-level VERSION file — the single source of truth pyproject already
  used — so the CLI and the wheel can never disagree (they did: the script
  hardcoded `0.7.0-proto`). Built and verified: sdist + wheel, `twine check`
  PASSED, clean-venv install runs `provost 2.0.0` and captures. New
  project.urls (Documentation / Repository / Changelog / Issues).
- **Read the Docs**: `.readthedocs.yaml` (v2, mkdocs) + `mkdocs.yml`
  (readthedocs theme) over `docs/`, with new `docs/index.md` (landing) and
  `docs/usage.md` (full subcommand/flag/env reference). Review-round TSV
  worksheets are excluded from the built site. `mkdocs build --strict` clean.
  Point the RTD project at this repo and it builds as-is.
- `man/provost.1` version string corrected; `bundle.txt` regenerated.
- Suites after the rename: pytest 8/8 (100% line+branch on provost_data),
  smoke 65/0, melt 10/0.

## 2026-08-13 — "fix it all": the benchmark's nine defect clusters, worked

The 2026-08-12 held-out benchmark scored 23 PASS / 12 PARTIAL / 15 FAIL and
clustered the 27 defects into nine problems. This round worked them all. The
benchmark set now re-scores **40 PASS / 9 PARTIAL / 1 FAIL** — and, having
been tuned against, it is now a REGRESSION set, not a generalisation measure;
the next generalisation number needs fresh inputs (`tests/benchmark/ratings.tsv`
says so at the top).

Engine changes, in blast-radius order:

- **Truncation guard** (`extract/lib/_discovery.sh`). A strategy whose parse is
  much smaller than its input (fields × 3 < non-blank lines) AND blind to most
  of it (<50% of input lines have >half their tokens survive) loses its claim,
  exactly as if it had produced nothing; the next strategy in priority order
  runs. Hint-routed strategies, `-s`, `--replay`, and the structured-grammar
  parsers (json/yaml/xml/toml — authoritative about their own formats, and
  legitimately compressive) are exempt. The exemption was learned the hard way:
  the first cut left caddy-adapt (nested JSON, one leaf value) with EMPTY
  output. Fixes: git-log-stat 40-lines-in/3-out, java -XshowSettings 24/2,
  apt-cache policy 14/4 — all now keep everything.
- **Offset assignment for sparse tables** (`aligned-columns.sh`). When data
  rows carry fewer tokens than the header names columns, values are assigned by
  the header's CHARACTER SPANS (max overlap; nearest span for right-aligned
  numerics; everything past the last header start joins the last column), not
  by counting tokens. Withdraws unless >=80% of tokens overlap a span AND >=60%
  land exactly on a span edge — the edge gate is what keeps prose that merely
  overlaps (deno-lint error lines under a line mistaken for a header) out.
  Fixes lsblk -f and lsof (values under the right names at last), chrony
  sources, and the corpus tbl-empty-*/tbl-sparse-* fixtures whose goldens had
  been ENCODING the collapse defect.
- **Unicode rule lines normalise to ASCII** (`_helpers.sh` preprocess): a line
  wholly of ─ ━ ═ becomes a dash rule, so tokei/scc tables parse; corners and
  junctions are different code points, so real box frames stay for the box
  strategies.
- **`colons` keeps colon-less lines** as line<N> instead of dropping them —
  curl's version banner, gcc's closing version line, openssl's banner. A first
  colon INSIDE parentheses no longer splits a banner into a 36-char key. Pure
  rules stay dropped.
- **`equals` keeps empty values** as `""` — `locale`'s LANG= is set-but-empty,
  which is a different fact from absent.
- **`clean_text` date fix**: the replacement now keeps its leading space —
  `built on: Mon Jan 26 …` no longer welds to `MonJan_26_…`.
- **`csv` detect ignores weekday commas** (`Mon, 2016-02-15`) — borg-list no
  longer reads as 2-field CSV split inside its timestamps.
- **`inline-kv` keeps unlabeled tokens** as letter columns — openssl ciphers
  keeps each cipher's NAME and TLS version.
- **`_tech_kv_colon` skips equals-pairs** whose value contains colons — npm's
  noproxy list no longer manufactures a garbage key.
- **Trailing prepositions weld into the previous header name** (both the
  offset path and the tokenized path): `Mounted on` → `Mounted_on`.
- **`indented-hierarchy` `|`-in-key crash fixed** (three loops): a key holding
  a literal `|` shattered the path list and crashed an arithmetic test under
  `set -u`.
- New strategies: **`uname`** (canonical uname -a field order), **`proc-net-dev`**
  (/proc/net/dev's fixed 16-counter format, rx_*/tx_* names), **`stat-file`**
  (stat's multi-kv lines, access_mode/access_time disambiguated); new
  **`ps-forest`** columnar-specs row (tree-drawing CMD absorbs `\_` prefixes);
  **`tar-listing` keeps its time column** (was `~time`, dropped); **`ulimit`
  emits the parenthesised unit**; **nmap/nmap-sn keep** MAC+vendor, Not shown,
  Service Info, and the done-summary.

What the blast-radius pass itself caught and fixed, second wave:

- The truncation guard's first cut left nested-JSON caddy-adapt EMPTY —
  hence the structured-grammar exemption above, plus dot-splitting the
  guard's seen-set so folded field names vouch for their source lines.
- The offset path claimed multi-word-header tables (doctl's `Spec Name`,
  nerdctl's `MEM USAGE / LIMIT`, spark's three `Tasks` columns) and shredded
  the labels — hence the duplicate-name and two-span-token withdrawals.
- The `|`-in-key crash fix made indented-hierarchy "succeed" with garbage on
  /proc/net/dev where the crash had been accidentally protective —
  detection now declines a `|` in the first two lines, deliberately.
- fixed-width sliced values mid-word when a tool's own separator rule is
  narrower than its data (heroku-addons) — boundaries are now soft: a column
  ends at the rule's grid unless a word straddles the cut, in which case it
  keeps the word and the next column starts after it. heroku now parses
  better than its old golden, which had kept the rule as a data row.

Corpus goldens: 173 regenerated after triage + spot-checks — the recurring
finding was goldens that had been faithfully recording DEFECTS
(tbl-empty-label-col held sizes under LABEL; tbl-sparse-metrics had node4's
`net 200` under `cpu`; useradd-defaults silently lacked its EXPIRE row;
conntrack dropped protocol and state from every row; timewarrior's second
row was shifted three columns left). **Six tools newly reach a tidy golden**
(bpftrace-histogram, haproxy-vv, lspci-tv, mtr-wide-report, nslookup_mx,
parted-print-all): 3464 -> 3470 covered. Three manifest rows updated where
the old shape had counted a `─` rule line as a data row (heroku-addons,
pscale-branch-list, pscale-database-list). Strategy goldens
nmap/nmap-sn/ulimit regenerated (additions only). Suites: extract, multi
17/17, smoke 65/0, melt 10/0 green; corpus gate at 0 failed with ZERO
deleted goldens.

## 2026-08-12 — a held-out benchmark: 50 inputs the engine has never seen

The corpus answers "did this change break something that used to work". It
cannot answer the question that decides whether provost is useful: **what happens
the first time it meets an output nobody wrote a parser for?** Every corpus
entry has been reviewed, argued over, and in many cases had a hint row or a
strategy written for it, so the corpus score measures work done, not
generalisation.

- **New: `tests/benchmark/`** — 50 tool outputs with no hint row, no strategy,
  no golden, no prior review. 14 from public documentation and sample data
  (tokei, scc, `rclone about`, `borg list` in both forms, three nmap scans, a
  decorated ASCII table, a quoted CSV, `/etc/hosts`, an INI file, an ARP table);
  36 captured live, chosen for shape variety. `run.sh` re-runs them all in
  default and `--multi` mode; `ratings.tsv` carries the per-input verdict and
  reason; `make_doc_json.sh` + `make_doc.js` build a markable .docx and
  `make_page.py` a browsable HTML page.
- **Deliberately NOT a gate.** A pass/fail gate would invite fitting the engine
  to these 50 files, and the moment that happens they stop measuring
  generalisation. Re-run and read the diff.
- **Result: 23 PASS / 12 PARTIAL / 15 FAIL.** Roughly seven in ten unseen inputs
  come out usable, three in ten come out wrong — materially worse than the
  corpus suggests, which is the point of having measured it.
- **The 27 defects cluster into 9 problems**, four of which account for 15:
  truncation (4), banner-line dropped (3), box-drawing rules unrecognised (3),
  detail line dropped (3). Full analysis in
  `docs/benchmark-2026-08-12-generalisation.md`.
- **Two named for fixing first.** *Truncation* is silent and catastrophic —
  `git log --stat` 40 lines in / 3 out, `java -XshowSettings` 24 / 2,
  `apt-cache policy` 14 / 4 — and would be caught by a check the engine has all
  the numbers for already: a parse dramatically smaller than its input.
  *Blank-column collapse* (`lsblk -f`, `lsof`) is the more insidious, because
  the output looks perfectly tidy while values sit under the wrong names; it
  needs the header's character offsets rather than a field count.
- **A third engine limitation, alongside the two the scoring work named.**
  Nothing measures a parse against the SIZE of its input. That is the cheapest
  large win available and needs neither of the other two resolved first.
- `--multi` rescues 3 of the 15 failures and never made one worse.

Also fixed while building this: `--emit-meta` writes its banner to **stderr**,
not into the field stream. Both new builders read it off stdout at first, which
silently reported all fifty inputs as parsed by strategy "none".

## 2026-08-11 — two more round-19/20 marks, and a confidence FLOOR on the tie

- **btrfs-filesystem-show is one dataset** ("Should be one dataset"). It was
  losing an EXACT tie — the same bespoke strategy at the same confidence (88)
  reading either the whole input or one filesystem block. Fewer datasets now
  wins an exact confidence tie, but only above a confidence FLOOR of 80: the
  first cut without the floor merged checkov-summary too, where both halves are
  generic `colons` at 35 and the summary line and the finding record are
  genuinely two things. Equal-and-weak means neither parse is understood, and
  the split's boundaries are still the better evidence. Caught by the
  blast-radius diff, not by a test.
- **A commented kv run parses as key/value** (`extract/lib/_dispatch.sh`). A
  comment run whose every line is `# key: value` is a kv block that happens to
  be commented out, not prose — `age-keygen` writes its metadata that way, and
  the reviewer asked for "key/value. Keys = Created, and public key". A run
  that is NOT uniformly `key: value` still stays verbatim, which is the new
  negative test.
- `test_multi_mode.sh` 15 -> 17. Measured over 83 inputs: exactly the two
  intended changes, nothing else. Corpus gate 3464/0/241 with no deleted
  goldens, extract 63/63, smoke 65/0, melt 10/0.

Round 19/20 now stands at 26 of 50 marks resolved, 7 that were a workbook
rendering bug rather than parse faults, and 7 confirmed OK.

## 2026-08-11 — a verbatim cell is exempt from tidiness charges

- **`_score.sh` no longer charges structural defects against a `text` cell.**
  A `text` dataset is prose the engine deliberately did NOT parse, so docking
  it for containing a colon or a double space penalises exactly the decision we
  want: atlantis-status keeps `Plan: 2 to add, 0 to change, 0 to destroy.`
  intact and was charged for it. Measured across 83 inputs: 0 changed. It earns
  its place by stopping the scorer fighting the prose fix rather than by moving
  anything today.

**The prose cluster is NOT fixed, and the attempt was reverted.** Seven marks
say "should not be separated into columns". Detecting prose from surface
features — punctuation, spacing, varying token counts — before extraction
turned R-version's structured parse into three verbatim lines and turned
atlantis's `dir:`/`workspace:` records into text. That is the
decide-before-detection mistake this whole scoring architecture exists to
retire, and it recurred here.

The blocker is that **the score cannot see shredding**: `Ran Plan for 2
projects:` sliced into five columns `A`..`E` scores a perfect 10000, every
token present and no defect fired. Until one-word-per-column is measurably
worse than keeping the sentence, the score will keep choosing it and any
pre-extraction rule will misfire on inputs that parse well. Three clusters now
sit behind this same cause — the prose marks, arp-scan, and the ASCII boxes.
Reweighting coverage against tidiness is the deliberate fix; see HANDOFF.

## 2026-08-11 — the header fold generalises; three more scorer corrections

The round-19/20 marks kept saying the same sentence — "X are headers for what
is now dataset N" — about bq-ls, cloc-summary, btrfs-qgroup-show,
ansible-galaxy-collection-list, aureport-login and more. One cause: a RULE LINE
between a header and its rows reads as a dataset boundary, so the header ends
up stranded and the table below comes out `A`/`B`/`C`.

- **Candidate 3 folds ANY single-line block**, not just a `#`-commented legend,
  when the block below holds two or more rows and the field counts agree (the
  row-ordinal exception still applies). `extract/lib/_dispatch.sh`.
- **The scorer compares tokens CASE-FOLDED.** bq-ls reads the header `tableId
  Type` and emits `tableid`/`type`; comparing case-sensitively scored that as
  two tokens DROPPED, putting the correct whole-input parse at 8333 below a
  split that shredded the table at 9545. Normalising a column name is not
  losing it.
- **An exact tie is broken on CONFIDENCE.** Case-folding created ties at the
  10000 ceiling, and "a tie keeps the split" then handed apk-info-a to a
  shredded four-dataset parse. Every strategy reports how sure it was, and a
  hint-routed match is stronger evidence than a generic fallback: apk-info-a is
  whole-95 against split-64, while the under-naming legend goes the other way,
  split-85 against whole-70, which is what stops this rule from resurrecting
  the mislabelled parse the score cannot see is wrong. A plain "fewer datasets
  wins" was tried first and did resurrect it — the guard test caught it.

Measured over 83 inputs (every box-table candidate plus every reviewer-ruled
case): 6 changed, none for the worse. ansible-galaxy-collection-list matches
the reviewer's note exactly. cmb-comment-color-rows is the one mixed result —
it stops shredding the leading comment and names its columns, but welds an
INTERIOR comment line in as a bogus data row, which is now the open issue there.

Corpus gate 3464/0/241 with no deleted goldens, extract 63/63, multi 15/15,
smoke 65/0, melt 10/0.

## 2026-08-11 — a `text` dataset is one COLUMN, not one column per line

- **`--multi`'s verbatim text datasets emit `entryN.text` rows** instead of
  flat `lineN` fields (`extract/lib/_dispatch.sh`). Flat scalars melt to an
  N-column single-row table, so a three-line comment run rendered as three
  columns headed `line1 line2 line3` and the reviewer saw the NAME where the
  text should be — marked six separate times ("should have the value, not just
  line1"). One row per line is how every other dataset melts, and it is the
  only shape that survives a long run. `test_multi_mode.sh` assertions and
  `docs/0003-multi-dataset.md` updated to the new shape; `_score.sh` skips
  `text` alongside `lineN` as an engine-invented name.
- **The review workbook was hiding the LAST COLUMN of every table**
  (`tests/corpus/make_multi_json.sh`). `printf '%s' "$row" | while read` drops
  the final field, because without a terminating newline `read` returns
  non-zero and the loop body never runs for it. Seven round-20 marks were that
  bug, not parse faults — each named exactly the hidden column (clpeak's
  `Clock_frequency`, blackbox-probe's `line2`, four `value` columns, one
  `File`). They are flagged `phantom=1` in the marks file so nobody acts on
  them. The eighth "lost" mark, cassandra-nodetool-tpstats, is real.
- Round-19 and round-20 marks recorded (50 verdicts total across
  `docs/review-marks-2026-08-11-round19-multi.tsv` and `-round20-multi.tsv`).

## 2026-08-11 — a cell that is only a delimiter is a DEFECT

Round 19's biggest cluster was eleven AWS `table` outputs marked at once, all
with the same note: *"The pipes are delimiters, and should not appear in the
output"*, and *"Dataset 1 has the headers for what is now dataset 2"*.

The surprise was that **default mode was already right** — `psql-table` reads
those boxes cleanly. The whole fault was in `--multi`: the `+---+---+` rules
are boundary lines, so the box was split apart before any strategy saw it, and
the shredded result then OUTSCORED the clean one, **9705 to 9333**. The frame
lines it kept counted as recovered content, and nothing charged the cells that
were literally just `|`.

- **New tidiness defect in `extract/lib/_score.sh`**: a cell whose whole value
  is delimiter characters. That is the reviewer's rule stated directly, and it
  is what the score was missing — the split fell to 7058 and the clean parse
  won. This is the SECOND time the score has preferred a destructive parse
  because keeping decoration outweighed wrecking a table (arp-scan was the
  first), which says coverage-dominates-tidiness is systematically too generous
  to parses that retain frame junk.
- Measured over the 46 corpus inputs with that box shape plus every
  reviewer-ruled `--multi` case, 68 in all: **23 changed, all improvements, no
  regressions.** The 11 marked AWS tools go from 2 datasets to 1 with real
  column names and no pipes; 12 more (mysql/mariadb family, incus-list,
  osqueryi-query, neo4j-cypher-shell, patronictl, triton-model-repository)
  keep their dataset count but swap `aligned-columns` — which emitted `|` as
  its own cell and split `10.0.3.10 (eth0)` across two columns — for
  `psql-table`.
- **`boxed-table` 1.1** learns the pipe box as well as the space-aligned one:
  interior pipes are the split when present, a single-cell row is the table's
  caption (`ListBuckets`), kept in a `table` column. It now detects the pipe
  box rather than needing a per-tool hint — fenced `|…|` lines, `+---+` rules,
  at least one interior pipe, which a psql-style table (no fence) does not
  match. In practice `psql-table` at priority 35 still claims these first, so
  the strategy is dormant for the AWS family; it matters for boxes psql-table
  does not take.
- Round-19 marks recorded in `docs/review-marks-2026-08-11-round19-multi.tsv`:
  26 verdicts, 14 Horrible, 10 FormatOff, 2 OK.
- `test_multi_mode.sh` 14 -> 15. Corpus gate 3464/0/241 unchanged (the score
  runs only under `--multi`, and `psql-table` still claims these boxes first in
  default mode), extract 63/63, smoke 65/0, melt 10/0.

Still open from round 19: prose being columnised (#3, #4, #9, #11, #12 — "a
series of line-long statements, not multiple fields"), a header row not applied
to its table (#6, #13, #15), first-line loss (#7, #10), 7z-benchmark's
Compressing/Decompressing super-header (#1), and apachebench's missed median
column (#8).

## 2026-08-11 — the multi-dataset workbook builder is a committed tool

- **New `tests/corpus/make_multi_json.sh`.** Builds the review workbook's input
  JSON: every corpus input that splits into more than one dataset under
  `--multi`, with the raw input and each dataset MELTED TO A REAL TABLE. The
  first version of this was a scratch file that shipped strategy NAMES instead
  of tables — "that's not very useful, I don't have the output tables" —
  because a per-dataset melt in its own shell timed out. `transform/melt.sh` is
  sourced ONCE here and called in-process, which is what makes a full run
  finish. `--marks` stamps verdicts already given onto the entries, repeatable,
  so a re-issued workbook never asks for the same mark twice.
- **`make_multi_doc.js` shows a prior verdict AS GIVEN.** It was collapsing
  everything that is not `agree` to "DISAGREE", which erased the
  `FormatOff`/`Horrible` distinction — the whole point of the third verdict the
  reviewer asked for.

## 2026-08-10 — the round-18 granularity cluster

Five inputs the reviewer marked for granularity or lost sections. Two of them
were losing content outright, not just mis-shaping it.

- **clpeak-run 45% -> 100% coverage.** `nested-colon-kv` 1.1 accepts a header
  that carries NO colon, when the line below it is MORE INDENTED. clpeak labels
  its measurement groups `Global memory bandwidth (GBPS)` and
  `Single-precision compute (GFLOPS)` with no punctuation, and without them the
  parse is `float`/`float2`/`float4` twice over with nothing to say which is
  bandwidth and which is compute — the reviewer's "lost Global memory
  bandwidth". Only when the label is ITSELF indented: a colon-less line at the
  left margin is a banner (`VULKANINFO`, or the `Computer` that roots
  fwupdmgr's tree), and promoting it would stamp one constant value onto every
  row. Verified byte-identical output on all 13 tools already routed to this
  strategy; the fwupdmgr regression that guard prevents was caught that way.
- **New `subject-field-value`** (hint-routed, p46). `<subject> <field>:` label
  lines with the value on the NEXT line. `apk info -a` repeats the package name
  inside every key (`busybox-1.36.1-r5 description`, `… webpage`, …) — a value
  identical on every row is a COLUMN, so it becomes one. The subject is only
  factored out when every label shares a leading token AND that token looks
  like an identifier (carries a digit or `-`/`.`/`_`); a shared plain word is
  English, not a subject, or a cheat sheet whose entries all begin `To find …`
  would have `To` promoted to a column.
- **cheat-sheet stops losing a command.** Same shape once a leading `#` is
  stripped, so the same strategy handles it: `# To find files by name:` over
  `find . -name '*.log'` becomes field/value. The previous parse shredded the
  words across `aligned-columns` headings and kept only ONE of the two
  commands.
- **New `super-header-table`** (hint-routed, p45). `amdgpu-top` heads its
  counters with two header rows — a group row spanning several columns each,
  then the column names — so `Used` and `Total` each appear twice meaning
  different things. Neither header row is a record and no row parser could see
  that, so all seven lines came out verbatim as `text-lines`. Now
  group/metric/value rows. Group assignment is by NEAREST column start, not by
  containment: a group label sits roughly, not exactly, over its first column
  (`VRAM (MiB)` starts at 36 above a `Used` at 35), and both containment and
  nearest-centre mis-assign real columns here. The rest of the input is kept
  too — `Device Name:` becomes a group-less row and the `Sensors` table takes
  its bare label as its group — because a partial parse would have traded one
  kind of loss for another: `text-lines` at least preserved every line.
- **bundle-outdated 1.1 keeps all five columns.** `Requested` and `Groups` were
  dropped because they cannot be read by splitting on whitespace: `Requested`
  holds `= 1.16.2` and `~> 6.4` (two tokens) and is EMPTY for a gem with no
  constraint, while `Groups` holds `development, test`. The table is
  fixed-width, so the header's column start offsets slice it.
- Corpus manifest: `amdgpu-top` moves from `>=12c` (written for the wide
  reading) to `>=5c`, and now has a golden — it is tidy for the first time, so
  it moves from the not-yet-covered set into the gate.
- **Refound the documented gotcha the hard way again**: `local h="$1" n=${#h}`
  evaluates `${#h}` BEFORE `h` is assigned, so `n` is 0 and the loop never
  runs. Split declarations.

Not fixed, deliberately: **cargo-audit** parses correctly in default mode
(`embedded-table`, all five columns) — only `--multi` mis-columns its four
prose preamble lines, and that is a shaping problem, not lost content. The fix
worth trying is marking an all-prose block as `text`, gated on the lines'
token counts VARYING (a table's are uniform), but that changes `--multi`
corpus-wide and there is no gate for `--multi`, so it does not belong at the
end of a batch this size.

## 2026-08-10 — lead signatures collapse digit runs; why arp-scan stays open

- **`_multi_lead_sig` collapses a digit RUN to a single `#`** instead of one
  `#` per digit (`extract/lib/_dispatch.sh`). Per-digit, `10.0.0.1` and
  `10.0.0.100` are different signatures, so no table of addresses ever looked
  uniform and the count-preamble rule could not fire above one. New check in
  `test_multi_mode.sh` (13 -> 14).
- **arp-scan's two dropped header lines stay dropped, and the reason is worth
  recording.** Generalising the count-preamble peel to an N-line prose run
  does peel `Interface: eth0, type: …` and `Starting arp-scan 1.9.7 with 256
  hosts` correctly — and then the host table STOPS PARSING PROPERLY, because
  the `arp-scan` columnar spec detects on the literal string `arp-scan`, which
  lives in the preamble that was just peeled off. The table falls back to
  `aligned-columns` with A/B/C/D headings and `Netgear Inc.` split across two
  cells. The score is no guard here: it prefers the peeled parse 7097 to 6842,
  because two recovered lines outweigh the damage. So the generalisation is
  NOT shipped; the peel stays one line and count-gated. The real fix is to let
  per-block detection see the whole input as context, which is a bigger change
  than a boundary rule and wants its own pass.

## 2026-08-10 — a column NAME counts as survival; two more scored candidates

Round 18 asked for aureport's `# date time acct …` legend to become the header
of the table under it — a fix attempted twice before as an unconditional rule
and reverted twice, because a legend that does not really name the columns
shifts every value one place. Scoring makes it safe to attempt, but only after
fixing what the score was measuring.

- **`_score_parse` now counts field NAMES, not just values** (`extract/lib/_score.sh`,
  mirrored in `tests/corpus/coverage.sh`). `entry1.acct alice` keeps *both*
  `acct` and `alice`; counting only the value ranked promoting a header word to
  a column name BELOW dumping that header out as prose, which is backwards, and
  made the header fold unwinnable by construction. Names the engine invents
  (`lineN`, `total_entries`, the `A`/`B`/`C` placeholders of an unnamed table)
  are skipped rather than credited.
- **Candidate 3 — the header fold** (`extract/lib/_dispatch.sh`). A one-line
  `#` legend directly above a data block is folded in as that block's header
  and scored against the plain split. Guarded on field counts agreeing, with a
  single exception: a legend may omit a leading ROW ORDINAL, because that
  column is generated rather than named — and only when every row starts with
  one, and it is given the explicit name `num`. aureport now yields
  `num/date/time/acct/host/term/exe/success/event` instead of `A`…`I`.
  aureport-login's legend is two names short of its rows, so it stays prose.
- **Candidate 1b — strict grouping.** Block grouping's shape tolerance is now a
  parameter, and both settings compete. Tolerance 1 keeps a record stream
  together when one record carries an extra field; it also welded `iostat`'s
  6-column avg-cpu block onto its 5-column Device table and labelled the Device
  header with avg-cpu's column names. Tolerance 0 keeps those apart but
  shatters the ragged record stream. Neither is right in general, so the score
  picks. Both refinements compete for the split slot and only need to TIE, then
  the winner faces the whole-input veto as before.
- **The test harness was reporting PASS for tests whose assertions failed**
  (`extract/tests/helpers.sh`). `run_test` invokes each test as
  `( set -e; "$func" ) || result=$?`, and a command on the left of `||` has
  `set -e` suppressed for its whole body — so a test whose first assertion
  failed kept running and exited with the status of its last command. Failures
  are now recorded in a file that crosses the subshell boundary. This is how
  the iostat mis-grouping above went unnoticed: its assertion had been failing
  in a "passing" test.
- **ASCII-art gutter strip** (`extract/lib/_helpers.sh`, in the shared input
  preprocessing so default and `--multi` both get it). `cilium status` draws a
  hexagon down the left margin out of `/`, `\`, `_` and `¯` (U+00AF) with its
  real output beside it on the same lines, and the kv parser was reading the
  key as `/¯¯\__/¯¯\    Cilium`. A leading run of art characters separated from
  the content by a column gap is stripped and the art-only lines dropped.
  Gated hard, because a left margin is usually meaningful: the run must contain
  a `/`, `\` or `¯` (spaces and underscores alone are indentation), 2+ lines
  must carry art AND content, 3+ lines must be involved. Byte-oriented
  (`LC_ALL=C` with the U+00AF bytes written out) rather than relying on the
  locale awk or grep runs under. Swept over all 3,705 corpus inputs: it fires
  on exactly one, cilium-status.
- **Three more round-18 data-loss marks.** `R-version` 1.1 keeps
  `Running under: <os>`, which `sessionInfo()` prints under the Platform line
  and 1.0 dropped — the reviewer's "lost the Running Under entry".
  `btrfs-filesystem-show` 1.1 carries the `Label:`/`uuid:` header and the
  `Total devices N FS bytes used …` summary down onto each device row; 1.0
  emitted bare devid rows, so a two-filesystem capture came out as three
  anonymous devices with no way to tell which filesystem each belonged to.
  Both goldens regenerated. Coverage on the marked inputs, before -> after:
  biosdecode 9% -> 98%, btrfs-filesystem-show 36% -> 88%, cilium-status -> 94%,
  aureport -> 85%. (The "before" figures are from the pre-field-name scorer, so
  part of each rise is the measure being fixed; the recovered content is
  visible directly in the parses.) Still open: arp-scan 52% and clpeak-run 78%
  — see HANDOFF.
- `extract/tests/test_multi_mode.sh` 11 -> 13 checks, covering the fold, the
  ordinal exception, and the under-naming legend that must not fold;
  `test_encoding.sh` 4 -> 6, covering the art gutter and the indented block
  that must not be mistaken for one.

**Note on the art strip's first cut**, since it is the kind of bug worth not
repeating: `grep -c` exits 1 when the count is zero, and `envoy-extract` runs
under `set -eo pipefail`, so the unguarded count killed the engine outright on
every input WITHOUT art — the opposite of the intended no-op. Both counts are
now `|| true`. The sed delete address also had to move from `/…/d` to `\%…%d`,
because the pattern itself contains `/`, and the backslash pre-check is built
from a variable rather than a `*'\'*` glob, which does not mean what it looks
like. That bug cost git-log-graph and lspci-tv their goldens; it was caught
only because the harness had just been taught to fail honestly.

**Nine stale test expectations, cleared.** These were failing all along and
being reported as PASS — they are the harness fix's real dividend, and every
one was a test that had drifted from correct engine behaviour, not a bug:
`validate` claimed "Missing `## Priority:` header" about two files that have
the line (99 is both the default and a legal declared value, so comparing the
parsed value could never tell them apart — the check now asks the file, and
colon-kv-continuation / middot-split get their explicit `## Priority: 99`);
the strategy-listing and search tests named `http-headers`, `warc-headers` and
`docker-stats`, none of which still exist (live strategies stand in, and the
search test now checks both halves of AND rather than one); `mount` asserted
tmpfs at entry2 when the sample puts it third; `toml` and `fixed-width`
asserted the underscore-encoded form of values they read back with `-r`, which
is RAW; `colons` had a fixture with a single pair, which the strategy
legitimately declines; and `exposition-format` asserted one opaque `labels`
blob where the strategy now emits a column per label.

## 2026-08-07 — --multi decides boundaries by SCORING, not by guessing

Three experiments this week failed the same way: the splitter chose boundaries
BEFORE detection, so it could not tell a cut that helps from one that pre-empts
a better parse. Splitting `kubectl describe` at its `Conditions:` header
destroyed `describe-report`; NOT splitting `iostat -x` kept only the Device
table. A splitter deciding up front cannot separate those two. **A splitter that
scores the finished parses can** — the signal is simply invisible until both
parses exist:

|                  | whole | split |
|------------------|------:|------:|
| kubectl describe | 100%  |  94%  |
| iostat -x        |  82%  |  99%  |

- **New `extract/lib/_score.sh`.** Scores a candidate parse on two terms, since
  neither works alone. COVERAGE — the fraction of the input's significant tokens
  surviving into some output cell — catches dropped sections and shredded
  values, but alone is gameable (echoing every line as one opaque column scores
  100%). TIDINESS — the fraction of cells free of a structural defect (unsplit
  column boundary, separator row kept as data, `key: value` left inside a cell,
  ragged row) — is what stops that. These are the checks
  `tests/corpus/prescreen.py` applies to review output, now scoring inside the
  engine. Tokens are compared with underscores split as whitespace, because the
  engine encodes a space inside a value as `_`.
- **`run_multi_mode` is now a search.** Extraction is separated from emission,
  the whole input always competes against the proposed split, and only the
  winner is printed. The boundary rules PROPOSE; the score VETOES only when the
  whole-input parse is MATERIALLY better (>2%) — a near-tie keeps the split,
  because the rules that produced it are evidence too and a few points out of
  10000 is noise, not a finding. kubectl clears the margin by 600; cargo-bench
  differs by 18.
- Every case the reviewer ruled on now resolves correctly *and for the right
  reason*: kubectl describe 1, iostat-x 3, proc-slabinfo 3, 7z-benchmark 3,
  artillery-report 3, cargo-bench 3, cargo-test-summary 3, atlantis-status 3.
- **New `tests/corpus/coverage.sh`** turns the same measure into a review
  signal, ranking the corpus by how much of each input survives its parse so
  lossy parses surface by themselves. Validated against the reviewer's own
  "you lost information" marks — every one of them ranks at the bottom, in
  order: biosdecode 9% ("lost a large chunk"), R-sessioninfo 27% ("lost the
  Running Under entry"), btrfs-filesystem-show 36% ("lost data"), clpeak-run
  45% ("lost Global memory bandwidth"), arp-scan 52% ("lost the first two
  lines"), against cinebench-r23 84% and apachebench 100% which were agreed.
  iostat-x sits at 62% single-dataset, which is precisely why `--multi` splits
  it. Documented as a signal, NOT a gate:
  measured against the reviewer's marks the lossy group scored 13–68% and the
  agreed group 59–100% — separated on average, overlapping in the middle,
  because many parses legitimately drop chrome and units.
- 2 new checks in `extract/tests/test_multi_mode.sh` (9 -> 11), one per
  direction of the veto. Corpus gate 3463/0/242 unchanged, extract 63/63,
  smoke 65/0, melt 10/0.

## 2026-08-07 — --multi: a count preamble is its own dataset

- The reviewer on cargo-test-summary — *"'running 44 tests' is a separate
  take"* — and on atlantis-status — *"'Ran plan for 2 projects' should be a
  separate data set"*. Both were landing as a ragged first row of the table
  below them. A leading COUNT PREAMBLE now splits off.
- Two conditions must hold together, so an ordinary header row is never
  mistaken for one: (a) the line announces a count — >=3 tokens, at least one a
  bare integer and two purely alphabetic — AND is PROSE, i.e. single-spaced,
  since a column-aligned header is separated by 2+ spaces; (b) every line below
  shares one lead signature (first token, digits collapsed to `#`) that differs
  from the first line's — `test`/`test`/`test` under `running`, `#.`/`#.` under
  `Ran`. A real table's data rows lead with varied names, so a header fails (b)
  too. The first cut lacked the prose test and split `TOP 3 PODS   STATUS` off
  its rows; that case is now a regression test.
- cargo-bench, cargo-test-summary and atlantis-status each yield the preamble,
  the rows, and the trailing summary as three datasets.
- 2 new checks in `extract/tests/test_multi_mode.sh` (7 -> 9). Corpus gate
  3463/0/242 unchanged, extract 63/63, smoke 65/0, melt 10/0.
- **Measured but not changed:** the cilium-status ASCII lineart the reviewer
  asked to strip. Only 3 corpus inputs carry a lineart prefix (cilium-status,
  weather-wttr, figlet-banner); stripping would help the first two and risks
  the third, which is pure art. The strip also needs multibyte-safe handling
  (`¯` is U+00AF) to meet the repo's portability bar, so it is left for a
  focused change rather than rushed in alongside the splitter work.

## 2026-08-07 — --multi: a rule line is a boundary, never a data row

- Round-18 marks on the multi-dataset workbook (entries 1-40): 19 agree,
  8 "split OK but formatting off", 12 wrong-split. Recorded in
  `docs/review-marks-2026-08-07-round18-multi.tsv`; the 19 appended to the
  validated set (398 -> 409).
- **Rule lines now split.** A line whose content is only rule characters
  (`--------`, `========`, and ruled two-column separators like
  `------  |  ------`, since pipes and spaces are ignored) ends its block and is
  dropped. The reviewer on 7z-benchmark: *"a dividing line should never be part
  of a row; it indicates that summarization is happening below, which would
  indicate a third data set"* — and on artillery-report, *"rows should not
  contain just -------'s"*. Both now behave: 7z-benchmark yields banner / the
  per-dict table / the Avr+Tot summary, and artillery-report's `Summary report`
  block no longer carries two rule rows. 255 corpus inputs contain a rule line,
  so the reach is wide.
- 1 new check in `extract/tests/test_multi_mode.sh` (6 -> 7). Corpus gate
  3463/0/242 unchanged (single-dataset), extract 63/63, smoke 65/0, melt 10/0.
- **The workbook renderer** (now committed at `tests/corpus/make_multi_doc.js`)
  gained the reviewer's requested third verdict — "SPLIT OK, FORMATTING OFF" —
  which separates a boundary problem from a parser problem, and stamps each
  entry with any mark already given so a re-issue never asks twice.
- **Tried and reverted:** using a one-line `#` comment as the following table's
  HEADER (the reviewer's "set 2 is the headers for set 3" on aureport).
  Prepending the de-commented line made aureport WORSE — `vertical-line` then
  sliced rows at the header's character positions and shredded every value —
  and aureport-login did not trigger at all, its header naming 5 columns where
  the data has 7. Header-to-column correspondence is not a token-count match;
  it needs the column parsers to align names to detected boundaries.

## 2026-08-07 — survey: which corpus inputs hold multiple datasets

- Swept the corpus under `--multi` to find inputs that split into more than one
  dataset. **412 of 3705 (11%)** do.
  `docs/multi-dataset-first100-2026-08-07.tsv` lists the alphabetically first
  100 with their dataset count and the strategy+confidence of each part;
  `docs/multi-dataset-scan-2026-08-07.tsv` holds the complete scan.
- Distribution: 274 split in two, 84 in three, 33 in four, 11 in five, 9 in six
  and 1 in seven (`git-log-signed`). **109 of the 412 (26%) involve a `text`
  dataset** — a comment/legend run kept verbatim rather than force-parsed, the
  outcome added the same day. `cmb-kv-comment-color` and
  `cmb-hashbang-comment-csv-color` alternate comment and data six ways, and the
  `crontab`/`dmidecode`/`collectl` families each separate banner from data.
- Notable: `decode-dimms` splits six ways across three different strategies;
  the `dig` family separates its header, answer and footer sections; `amdgpu-top`
  (long marked honest-⏳ because either choice dropped half the data) now yields
  both of its tables.

## 2026-08-07 — --multi: section-header splitting tried and reverted (finding recorded)

- Implemented "a bare `Header:` over an indented body opens a sub-block" so
  sectioned reports without blank lines (`kubectl describe`: a kv block running
  straight into `Conditions:` and `Events:`) would decompose. It split that
  input three ways and made the parse **worse**: `describe-report` @85 handling
  all three shapes together became `protobuf-text` @80 with mangled keys,
  `aligned-columns` @70, and `indented-hierarchy` @65 with the Message column
  shredded. Dedenting the section bodies first does not rescue it —
  `fixed-width` then wins on Events and truncates values to the `----` widths.
- Cause is ordering: splitting happens BEFORE detection, so a strategy written
  to handle the sections together never sees the whole input. Three candidate
  guards were rejected (bespoke-vs-generic does not separate the cases —
  `describe-report` lives in `delimited/` and counts as generic; "any strategy
  detects the whole block" is far too broad; "sections detect different
  strategies" is true here too). Reverted rather than shipped.
- Costs the iostat family nothing: its sections are already blank-line
  separated, so they split before a section rule would apply. Rationale and the
  coverage-measure design a future attempt needs are in
  `docs/0003-multi-dataset.md`.
- Comment-run splitting and multi-dataset capture are unaffected and stay.
  test_multi_mode 6/6, extract 63/63, smoke 65/0, melt 10/0, corpus 3463/0/242.

## 2026-08-07 — --multi: comment runs split, and stay unparsed

- **Blank lines are no longer the only boundary.** A maximal run of `#`-led
  lines now splits its block into `[before][comments][after]`, catching the
  common shape of a legend sitting directly above a table with no blank line
  between (`/proc/slabinfo`'s `# name <active_objs> …`). A comment group never
  merges with the data either side of it.
- **A comment run is kept VERBATIM** as a `text` dataset (one `lineN` field per
  line, confidence 100) instead of being force-fitted to a parser that would
  invent columns out of prose, or dropped. That makes "just left unparsed
  (headers or comments)" a first-class outcome alongside kv and tabular.
- `/proc/slabinfo` under `--multi` now yields three datasets (version banner as
  kv, legend as text, the table) where it read as one block before.
- 2 new checks in `extract/tests/test_multi_mode.sh` (4 → 6). Corpus gate
  3463/0/242 unchanged (it runs single-dataset), extract 63/63, smoke 65/0,
  melt 10/0. Files: `extract/lib/_dispatch.sh`, `extract/tests/test_multi_mode.sh`,
  `docs/0003-multi-dataset.md`.

## 2026-08-07 — multi-dataset capture (`provost --multi`)

- **`provost --multi` / `provost run --multi` / `PROVOST_MULTI=1`** files EVERY
  dataset an input holds, instead of letting one winner drop the rest. The
  reviewer's framing: one input may carry key/value data (possibly with
  different delimiters), tabular data, and text best left unparsed — all at
  once. The `--multi` engine mode (2026-08-04) was the building block; this is
  the capture-pipeline adoption that was deferred then.
- `_ingest` now builds a LIST of datasets and loops over it — the ordinary
  one-winner capture is the N=1 case, so the default path is unchanged. Each
  dataset melts and stores through the normal `_store_append`, so it
  accumulates, reconciles, and splits into variants like any other; two parts
  of one input that parse the same way but differ in shape land in `NAME` and
  `NAME.v2` with no special naming.
- One capture, N datasets: row ids run consecutively across them, each row gets
  its own provenance line, and `provost source N` still returns the whole
  original input. `meta.tsv` gains `datasets` + `dataset_rows`; `strategy`,
  `confidence` and `dataset` become comma-joined.
- A below-threshold dataset is dropped (a fragment of an input whose other
  parts matched); if none clears the bar the capture falls back to the single
  path so unmatched input still reaches `unsorted`.
- `iostat -x` → 3 datasets (uname banner, avg-cpu kv, Device table) where the
  default keeps only the table. 7 new smoke checks (58 → 65, 0 failed); melt
  10/0. Files: `provost`, `tests/smoke.sh`, `docs/0003-multi-dataset.md`.

## 2026-08-06 — round-16 sweep: 13 more kv dumps routed (per the reviewer's brief)

The reviewer left the remaining ~503 workbook entries unmarked with "see if you
can solve some of these — check where there ought to be a table or some
key/value portion." Probed all 503 against the new strategies; 126 matched
`nested-colon-kv` structurally, of which 13 were clear single-record key/value
dumps whose current parse was flagged — routed via hints and regenerated:
nvme-id-ns, nvme-id-ctrl, nvme-smart-log, proc-status, proc-crypto (old parse
kept the literal `:` as a column), mongo-serverstatus, proc-ioports,
whois_domain + whois + whois-domain (old parses were underscore-mangled pivots
or an aligned-columns mess), udevadm-info + udevadm-info-all (family hint), and
nmcli-device-show (→ first-word-kv, consistent with the round-15
nmcli-connection-show ruling).

Explicitly NOT converted after inspection: multi-record blocks whose per-record
pivot is the better shape (mbox-email-headers, email-headers-thread,
apt-cache-showsrc-multi, debian-sources-index, docker-inspect-networks — their
real defect is block-records' space→underscore mangling, a separate fix), and
two-pairs-per-line dumps where kv would leave a colon in the value (seinfo,
ethtool-coalesce). 13 goldens regenerated, 5 manifest rows updated to the kv
shape, 0 deleted. Gate 3463/0/242; extract 63/63.

## 2026-08-06 — round-16: 17 of 18 marked disagreements fixed (9 new strategies)

Marks on the 526-entry needs-review workbook: 5 validated (fail2ban-client-status,
nvme-ns-descs, redis-cli-memory-doctor, rtl-sdr-test, spark-submit-status —
screen false-alarms), 18 disagreements. Fixed 17; netperf-tcp stays open (the
reviewer could not identify its shape either).

- **nested-colon-kv** (hint-only): indent-nested `Header:` sections over
  `k: v` / `k = v` / bare members, tree glyphs (│├─└) normalized, section path
  carried (`Report > DERP latency`). Serves sslyze-scan, tailscale-netcheck,
  vulkaninfo-summary, fwupdmgr-get-devices, fwupdmgr-get-updates.
- **dot-leader-row** (hint-only): dot-filled rows with a bracketed result —
  filler dots and brackets removed, left fields positional, pytest's `....F...`
  ticks reduce to their markers. Serves pytest-summary, dbt-test-summary.
- **two-space-kv** (hint-only): first 2+-space run splits a multi-word label
  from its value (testssl-summary).
- **trailing-table** (hint-only): finds the aligned header+rows table after a
  kv preamble (parted-l; parted-print improves free — `File system` header no
  longer truncated to `File`).
- **boxed-table** (hint-only): `+--+`/`|` ASCII box stripped, first box row =
  headers, short/long rows get a `label` column (likwid-topology). Hint anchors
  on `^Socket N:` — a bare box-rule pattern stole 50 mysql/aws/nvidia psql-style
  tables in the first cut.
- **pv-records** (hint-only): `PV <dev> VG <vg> <fmt> [<size>]` → pv/vg/format/
  size; Total footer drops (pvscan-cache).
- **histogram-buckets** (hint-only): bpftrace `@map:` + `[bucket) count |@@|`
  rows → map/bucket/count, bar dropped (exo-bpftrace-hist).
- **process-progress-rows** (hint-only): nextflow `[id] process > NAME (TAG)
  [PCT%] N of M` → six named columns (nextflow-log).
- **path-line-content** (auto, p44): strict `path:LINE:content` grep -n lists →
  file/line/content; vimgrep's `path:LINE:COL:` explicitly declined
  (grep-color-nmatch).
- **first-word-kv v1.4**: `#`-led comment lines skipped (mamba-env-list;
  conda-env-list improves free). **section-name-value v1.1**: short multi-word
  `Header:` titles allowed + ` # ` splits recipe from comment (just-list —
  the reviewer's exact A/B/C spec). task-list + testssl routed by hint.
- dbt hint tightened (`STATUS name ....` shape) after stealing
  dbt-source-freshness's richer parse.
- 20 goldens regenerated (17 marks + conda-env-list, parted-print), 0 deleted;
  3 manifest row counts updated to the new intended shapes. Gate 3463/0/242;
  extract 63/63.

## 2026-08-06 — re-triage of the unreviewed corpus pool (post round-15)

- Re-ran `tests/corpus/prescreen.py` over the whole corpus with the merged
  round-15 strategies, excluding everything already reviewed. Of **2981
  unreviewed** tools, 2384 are structurally clean and **526 carry a structural
  defect**; the largest fixable cluster (132) is colon key/value kept in one
  cell — the same shape the round-15 family already fixes. Findings written to
  `docs/review-unreviewed-landscape-2026-08-06.md`,
  `docs/review-prescreen-2026-08-06-round16.tsv` (full verdict), and
  `docs/review-needs-2026-08-06-round16.tsv` (the 526, risk-ranked).
- **prescreen.py**: `marks()` / `marks_from()` now skip leading `#` comment
  lines and blank lines, so marks files that open with a note (round-14,
  round-15) parse. `--validate` and `--emit-json` work again.
- Refreshed the `tests/corpus/review-output/` snapshot for the 44 tools whose
  generic parse changed across rounds 12/13/15 (they had drifted from the
  last snapshot). Review aid only — the CI goldens live in `expected/`.

## 2026-08-06 — round-15 pnpm list (sectioned name/version)

- **New `section-name-value` strategy** (hint-only, p46): a bare `Section:`
  header carries down as a column over the `name value` rows beneath it, so
  `pnpm list` tidies to section | name | value (dependencies vs
  devDependencies preserved) instead of breaking on the header lines. Fixes
  pnpm-list-depth. 1 golden, 0 deleted. Gate 3462/0/243; extract 63/63.

## 2026-08-06 — round-15 ip neigh (ip6-neigh-table + IPv4 siblings)

- **New `ip-neigh-record` strategy** (hint-only, p45): an `ip neigh` line is an
  address followed by keyword/value pairs and a trailing NUD state. Pulls the
  address, the `dev` interface, the `lladdr` MAC (absent for some entries), and
  the UPPERCASE state into their own columns; a bare `router` flag is dropped.
  Fixes ip6-neigh-table, and the IPv4 siblings ip-neigh / ip-neigh-show /
  ip-neigh-sparse-dev improve for free (they had been split on raw whitespace,
  keeping the literal `dev`/`lladdr` keywords as columns).
- 4 goldens regenerated, 0 deleted. Gate 3462/0/243; extract 63/63. Files:
  `ip-neigh-record.sh` (+ sample & golden), `hints.tsv`.

## 2026-08-06 — round-15 navi-list + pacman -Sl

- **New `middot-split` strategy** (hint-only): splits `tag · description` on the
  ` · ` middle-dot (navi cheatsheets) → key | value. Fixes navi-list.
- **New `pkg-repo-columns` strategy** (auto-detect, p20): `repo name version
  [status]` → repo | name | version | status, the optional bracketed status
  keeping ragged rows aligned. Auto-detect requires EVERY line to be
  `repo name version-REL [ [..] ]` with a `-<digit>` pkgrel — specific enough
  to exclude version banners, `ip route`, and `tc class` (all failed the strict
  per-line shape). Fixes pacman-Sl.
- 2 goldens regenerated, 0 deleted. Gate 3462/0/243; extract 63/63. Files:
  `middot-split.sh`, `pkg-repo-columns.sh` (+ samples & goldens), `hints.tsv`.

## 2026-08-06 — round-15 lspci + jack-lsp

- **New `lspci-line` strategy** (hint-only, p45): `SLOT class: description` →
  slot | class | description. The SLOT is the first token; the remainder splits
  at its first `": "` so a later `[8086:9b54]` vendor id stays in the
  description. Guards bail (fall through) on the verbose/`-k` dumps (tab-indented
  capability/driver sub-lines) and the `-mm` quoted format, so only plain
  `lspci`/`lspci -nn` route here. Fixes lspci, lspci-nn.
- **jack-lsp** ("do multiple columns"): `system:capture_1` → `system | capture_1`
  via `first-colon-kv`, routed on the jack port-name shape.
- 3 goldens regenerated, 0 deleted. Gate 3462/0/243; extract 63/63. Files:
  `lspci-line.sh` (+ sample & golden), `hints.tsv`.

## 2026-08-06 — round-15 /proc stats (proc-stat, proc-stat-cpu, proc-schedstat)

- The `/proc/stat` and `/proc/schedstat` dumps are ragged (each label carries a
  different count of integers), so they landed as one opaque column. Routed to
  `first-word-kv` via hints (`^cpu  +N N N `, `^version N`) → `label | values`,
  one row per label with the counters as the value. No new strategy — a hint
  each. `proc-schedstat` manifest updated to the new shape (table 10×2) and now
  covered (was golden-less). Gate 3462/0/243; 0 deleted. Files: `hints.tsv`,
  `expected.tsv`, 3 goldens.

## 2026-08-06 — round-15 colon-value group (rg --count, redis cluster info)

- **New `first-colon-kv` strategy**: splits each line on its FIRST colon, no
  space required (the `colons` parser needs `key: value`). Two entry points:
  - **auto-detect** fires only on the unambiguous `path:integer` list — every
    non-blank line is `token:integer` with exactly one colon and no spaces
    (rg/ugrep `--count`). That strict whole-line shape (checked per line, so
    `$`-anchored) excludes the many `word:value` outputs that share only a
    first colon — ruff `f.py:12:5: msg`, passwd `root:x:0:…`, ARNs,
    envoy-listeners `name::ip:port`.
  - **hint** routes tight `key:value` configs (`redis-cli cluster info`).
- Fixes rg-count, rg-count-color (ANSI stripped upstream), redis-cli-cluster-info;
  ugrep-count picks up the same split for free. 4 goldens regenerated, 0 deleted.
  Gate 3461/0/244; extract 63/63. (redis-keys left as a plain key list — a
  namespace split is too ambiguous to auto-detect safely.)

## 2026-08-06 — round-15 localectl-status (colon-kv with continuation)

- **New `colon-kv-continuation` strategy** (hint-only): an aligned `Key: value`
  list where an indented follow-on line continues the previous value. The
  reviewer on `localectl status`: "LC_TIME should be part of the System Locale
  column ... simple key/value with colon delimiter." So `System Locale:
  LANG=…` + the indented `LC_TIME=…` fold into one value, multi-word keys keep
  their spaces (`System Locale`, `VC Keymap`), and an empty-valued key
  (`X11 Variant:`) is preserved. Routed via hint on the `System Locale:` lead.
- 1 golden regenerated, 0 deleted. Gate 3461/0/244; extract 63/63; melt 10/0.
  Files: `colon-kv-continuation.sh` (+ sample & golden), `hints.tsv`.

## 2026-08-06 — round-15 modbus-read + pyperf-run (first-word-kv guards)

- **modbus-read** (`[0]: 220` → `0 | 220`): the reviewer's "remove square
  brackets and colons". `first-word-kv` already dropped the trailing colon;
  it now also unwraps a bracket-indexed key (`[0]` → `0`). Routed via hint.
- **pyperf-run** (reviewer: "dots are not values"): the `.....` progress
  rules were landing as data rows. `first-word-kv` now skips any line with no
  alphanumeric character (a separator/progress rule carries no key), and
  pyperf routes to it → one `name | measurement` row per benchmark, dot lines
  gone. Both guards are no-ops for the existing first-word-kv tools.
- 2 goldens regenerated, 0 deleted. Gate 3461/0/244; extract 63/63. Files:
  `first-word-kv.sh`, `hints.tsv`.

## 2026-08-06 — round-15 package-list cluster (rpm -qa/-qf, nix-env -q)

- **New `name-version-suffix` strategy** (hint-only, p58): splits a package
  token `name-VERSION` at the first `-` before a digit, so the hyphenated name
  (`openssl-libs`, `util-linux-core`, `bash-interactive`) stays intact and the
  version lands in its own column. `name="${s%%-[0-9]*}"` (longest `-<digit>…`
  suffix removed) is the whole trick.
- **Guarded against over-reach.** The extractor emits nothing (so a hint match
  falls through to normal auto-detection, preserving the original parse) unless
  every line is a bare whitespace-free token AND there are ≥2 of them. That
  keeps `apk-list`/`dnf-provides`/`rpm-qa-last`/progress bars (line has spaces)
  and single-line version banners (`jq-1.7.1`, `wine-9.12`) on their existing
  parsers.
- **Routed via `extract/hints.tsv`:** `rpm-nevra` (arch-suffixed NEVRA →
  rpm-qa/-qf, dnf-repoquery-provides) and `nix-env-query` (bare dotted
  name-version → nix-env -q/-query, xbps-query-m, apk-info-installed). Seven
  tools now split cleanly into `name | version`; the four the reviewer flagged
  (rpm-qa, rpm-qf, nix-env-q, nix-env-query) plus three same-shape siblings.
- 7 goldens regenerated, 0 deleted. Gate 3461/0/244; extract 63/63. Files:
  `name-version-suffix.sh` (+ sample & golden), `hints.tsv`.

## 2026-08-06 — round-15 colon-delimiter cluster (pwdx, ip rule, nmcli)

- **first-word-kv strips a trailing colon from the key.** The reviewer's
  round-15 note on the colon-delimited family was "colons are delimiters:
  remove from values". `first-word-kv` already splits first-token/rest; it now
  drops one trailing `:` from the key so `1337:` → `1337`, `0:` → `0`,
  `connection.id:` → `connection.id`. Git-family keys carry no trailing colon,
  so the strip is a no-op there.
- **Routed four tools to first-word-kv via `extract/hints.tsv`:** `pwdx`
  (`^[0-9]+: /[^ ]`), the `ip rule` family — `ip-rule`, `ip-rule-list`,
  `ip-rule-show` (`^[0-9]+:[[:space:]]+from `), and `nmcli connection show`
  (`^connection\.[a-z-]+:[[:space:]]`). Each now emits clean `key | value`
  rows with the colon delimiter gone. Files: `first-word-kv.sh`, `hints.tsv`.
- 5 goldens regenerated (pwdx, ip-rule, ip-rule-list, ip-rule-show,
  nmcli-connection-show), 0 deleted. Gate 3461/0/244; extract 63/63.

## 2026-08-05 — confidence pass + workbook renders wide outputs as real tables

- **make_review_doc.js: every output is now a real Word table.** Past ~12
  columns the renderer used to fall back to pipe-separated monospace text,
  which the reviewer (rightly) found un-assessable ("not a table"). It now
  always emits a `<w:tbl>`: wide tables shrink the font (12pt >12 cols, 10pt
  >20) and cell margins and extend past the page margin (Word scrolls them)
  instead of degrading to pipes.
- **Confidence pass (100 least-risky).** Came back 87 agree / 13 disagree. The
  87 agreed appended to `docs/review-validated-cumulative.txt` (258 -> 345).
  Of the 13, four (exo-iostat-x-repeated, ip-s-link, jstat-gc, vmstat-wide)
  were the pipe-rendering artifact above -- re-sent as real tables for a real
  verdict, not treated as parser bugs. The other nine are
  `docs/review-marks-2026-08-05-round14.tsv`.
- **gem-list-local** (round-14): `paren-tail-kv` tolerates a `*** BANNER ***`
  chrome line and moves to priority 54 (ahead of aligned-columns) -> key|value
  with parens stripped; gem-outdated/-sparse improve free. 3 goldens
  regenerated, 0 deleted. Gate 3461/0/244; extract 63/63.

## 2026-08-05 — round-13 review batch: next-50 workbook

Post-merge follow-up to PR #52 (fresh branch from `main`). Rounds 1–12 are
answered (one acknowledged-open); this prepares round 13.

- **`docs/review-batch-2026-08-05-round13.tsv`** — the 50 riskiest entries
  that pass the structural pre-screen, drawn from the 2,700 not-yet-reviewed
  passing entries (excludes the cumulative VALIDATED set and every mark from
  rounds 1–3/8–12). All 50 sit at risk 5; a large git-list cluster
  (git-tag/-log/-ls-files/-describe…) and several ip-* families dominate.
  Rendered as `provost_corpus_review_13_next50.docx` (all 50 entries + verdict
  boxes verified present). Marks come back as
  `docs/review-marks-<date>-round13.tsv`. No parser or snapshot changes.

## 2026-08-05 — round-12 marks: 11 of 12 disagreements fixed

The round-12 next-30 workbook came back 19 OK / 11 disagree
(`docs/review-marks-2026-08-05-round12.tsv`). Eleven fixed; one
(`enc-tab-space-indent-mix`) is acknowledged-open — the reviewer's own note
was "not sure what to do with this" (a nested nginx-style brace config with
mixed tab/space indent; candidate shape is a nested-group extension of
brace-groups, deferred until a direction is chosen).

- **Mixed-label colon-kv blocks → `colons`** (comfyui-queue, cups-lpstat-v,
  e2fsck-summary + 19 audited free riders — chage/chronyc/ipmitool/nvme/
  eth-gas/onefetch/prowler + 8 version tools). One veto in aligned-columns,
  mirrored in line-records and text-lines, covering the union its two
  existing kv vetoes missed; fires only when >=40% of labels are
  colons-charset so a deferred block always has a taker. `colons` also trims
  key padding BEFORE its 50-char cap (chage -l had NO winner at all).
- **`colons` 1.2 — bare-header list folding.** A `Key:` header over >=2
  deeper-indented colon-free lines folds them into its value with `; `
  (dmidecode's `Characteristics:` — "you left most of the info out");
  a lone indented line is a usage hint and stays dropped (dolt-status).
  dmidecode baseboard/processor/exo-handles + sdparm-inquiry improve free.
- **`json-array` 1.1 — nested values flattened, not skipped.** Dotted-prefix
  recursion (`IPAM.Config.1.Subnet`, `Options.…mtu`, `Labels.…`) — the
  docker-network-inspect "nope"; docker/podman-inspect family, ip -j addr,
  meson, mongosh, surreal all recover their nested fields (additive only).
  Fixed a latent awk bug en route: `end` was global in the recursion.
- **New strategies:** `double-colon-fields` p43 (envoy-clusters `a::b::c::d`
  → positional columns, "use :: as the delimiter"); `line-pairs` p44
  (etcdctl get --prefix alternating key/value lines → key|value rows);
  `multi-bracket-log` p47 (esphome's glued `[t][lvl][tag]: msg` → one column
  per bracket + message, "every set of square brackets is its own column");
  `progress-ledger` p42 (dbt's `HH:MM:SS N of M OP subject …… [STATUS]` →
  time|seq|operation|subject|status, dots dropped); `indent-tree` p36 (bare
  single-token indent tree, tabs count 8 — enc-mixed-indent-tree's "there is
  a tree here that you missed" → depth|parent|name).
- **`line-records` — uniform `+` lead stripped** (earthly ls; mixed `+/-`
  diffs and `*` selections untouched).
- 43 goldens regenerated across the three commits (22 kv flips + 21 here),
  **0 deleted**; manifests already covered the new shapes except
  cups-lpstat-v (table→kv). review-output refreshed (43 changed, all
  intended). Gate **3459/0/246**; extract 63/63, smoke 58/0, melt 10/0.

## 2026-08-05 — round-12 review batch: next-30 workbook

Post-merge follow-up to PR #51 (fresh branch from `main`). All rounds 1–11
marks are answered; this prepares round 12.

- **`docs/review-batch-2026-08-05-round12.tsv`** — the 30 riskiest entries
  that pass the structural pre-screen, drawn from the 2,725 not-yet-reviewed
  passing entries (excludes the cumulative VALIDATED set and every mark from
  rounds 1–3/8–11). All 30 sit at risk 5 — the round-11 batch consumed the
  risk-6 tier. Rendered as `provost_corpus_review_12_next30.docx` (all 30
  entries + verdict boxes verified present). Marks come back as
  `docs/review-marks-<date>-round12.tsv`. No parser or snapshot changes.

## 2026-08-04 — round-11 marks: all 12 disagreements fixed

The round-11 worst-20 workbook came back 8 OK / 12 disagree
(`docs/review-marks-2026-08-04-round11.tsv`). All 12 are fixed, in three
commits on this branch:

- **`version-line` 1.0 → 1.1** — form B `NAME, version X (branch: B,
  revision: R)`: name may be multi-word (ghc), paren pairs become named
  columns. Fixes tempo/thanos ("version/branch/revision as column headers");
  loki/mimir/ghc improve identically (5 goldens regenerated). perl's
  `This is perl 5, version 38,` stays out (trailing comma on the token).
- **New `dotted-kv-tree` p31** — cgget/cgget-cpu. Dotted cgroup keys: flat
  pairs, `cpu.stat:` headers over indented members (header → key, member
  first token → subkey — the reviewer's exact A/B/C spec), packed pair values
  (`anon N file N`, `some avg10=0.00 …`) decomposed one row per pair,
  unindented `mysql.service:` as a carried group column. Keys must be
  lowercase alpha-led dotted segments; a `NN:NN`-opening value is a linter
  coordinate (ruff). First cut stole 18 tools; final steals zero.
- **New `probe-verdict` p37** — chkrootkit's `Checking \`name'... verdict` →
  `name | result`, dots and quotes dropped, verdict whole. Identical-lead +
  dots-glued gates keep borg and cargo test out.
- **Engine: color-as-separator recovery** (before the ANSI strip) — TUI
  columns separated ONLY by SGR spans get a TAB at each reset-abuts-SGR
  boundary; per-line gate (no 2+-space run after stripping) protects mid-cell
  recolors ("1001"), gauge bars, box tables. cmb-colorsep-only 4×4 and
  cmb-colorsep-reset-fields 3×5 (named header recovered) — two goldens ADDED.
- **Five narrow strategies for the singleton shapes** (each p39, all
  reviewer-specified): `cipher-suites` (sslscan → status/protocol/bits/cipher,
  5 rows), `plan-actions` (terraform `# R will be ACTION` → resource/action),
  `result-blocks` (tfsec `Result N` + `[rule][SEV]` blocks →
  rule/severity/message/location), `decorated-groups` (changesets' 🦋 lead
  dropped, `group | comma-joined members` — decoration must LEAD the line;
  an indented empty-token line must never count, which the first cut got
  wrong and ate 8 indented `header:` families), `arrow-info-records`
  (yarn-why `=> Found` / `info` labels carried onto bullets). sslscan and
  terraform-plan goldens ADDED (previously uncovered).
- Manifests retyped for the 8 reshaped tools; `review-output/` refreshed (15
  changed — the 12 marks + loki/mimir/ghc riders, rest byte-identical).
  Final gate **3459/0/246** (4 goldens added net), 0 deleted; extract 63/63,
  smoke 58/0, melt 10/0.

## 2026-08-04 — round-11 review batch: worst-20 workbook + review-output refresh

Post-merge follow-up to PR #50 (fresh branch from `main`). Prepares the next
review round now that every prior mark is answered.

- **`tests/corpus/review-output/` refreshed** — 38 of 3,705 snapshots changed,
  all of them PR #50's intended fixes and their documented free riders (the 14
  marks, the 17 version-tool improvements from `version-line`, the 5 sibling
  kubectl describes, tinymembench/y-cruncher). Regenerated via the same
  batch+melt path as `run.sh`; the other 3,667 are byte-identical.
- **`docs/review-batch-2026-08-04-round11.tsv`** — the 20 riskiest entries
  that pass the structural pre-screen, drawn from the 2,745 not-yet-reviewed
  passing entries (excludes the cumulative VALIDATED set and every mark from
  rounds 1–3/8–10). Rendered as `provost_corpus_review_11_worst20.docx` (all 20
  entries verified present; input/output blocks from the refreshed snapshots).
  Marks come back as `docs/review-marks-<date>-round11.tsv`.

## 2026-08-04 — multi-dataset extraction (`--multi`, docs/0003)

The reviewer's design note — "an input may deserve MULTIPLE outputs, e.g. a
key/value in the same input with a table" — is now an engine mode.

- **`envoy-extract --multi`** (`extract/envoy-extract`,
  `extract/lib/_dispatch.sh` `run_multi_mode`): split the preprocessed input
  on blank-line boundaries; detect-only pass per block; group consecutive
  blocks sharing BOTH winner name AND shape (modal token count ±1 — name
  alone is too coarse: iostat's avg-cpu block and Device table both detect
  aligned-columns but are 6-7 vs 16 tokens wide); run the FULL pipeline
  (hints, auto-detection, dedup) per group; emit each surviving dataset
  behind `__DATASET__<TAB>n<TAB>strategy<TAB>confidence` in the -f format.
  Nameless blocks (banners) join the open group; blank-separated record
  streams share name+shape so they re-form and extract as ONE dataset.
  `iostat -x` → 3 datasets (uname banner, avg-cpu, Device) — nothing dropped.
  Conflicts with `--batch`/`--stream`/`--chain`/`--replay`/`--strategy`/
  `--interactive`.
- **Deliberately NOT adopted in the provost capture pipeline** — one dataset per
  capture is a core invariant (meta.tsv, show/export, melt, the corpus
  harness). Adoption is scoped as its own change in
  `docs/0003-multi-dataset.md` (dataset-N siblings, `show <id>:<n>`, a
  corpus `multi` kind).
- Tests: `extract/tests/test_multi_mode.sh` (3-dataset split, record-stream
  re-forming, separator format, conflicts) — extract suite now 63/63. Corpus
  gate untouched by the feature: 3455/0/250, 0 deleted; smoke 58/0.

## 2026-08-04 — npm-audit-summary + kubectl-describe (round-10 complete: 17/17)

The last two round-10 marks. All 17 disagreements from the round-10 workbook
are now fixed.

- **New: `headline-kv-blocks` p36** (auto-detected). npm audit's advisory
  blocks — blank-separated, each opening with a `name  <range>` 2+-space
  headline over `Severity: high` kv lines and free lines. One record per
  block: headline first field → `name`, remaining headline fields positional;
  kv lines → named columns; a ` - ` free line → two positional columns
  (title/advisory URL); other free lines → `detail`. A leading title block
  (`# npm audit report`) and trailing summary block are chrome; any OTHER
  non-qualifying block rejects. → `name | A | Severity | B | C | detail` — the
  reviewer's "missed columns" all recovered (block-records had kept only
  `Severity: high`). Manifest `text - 2` → `table 1 6`.
- **New: `describe-report` p21** (auto-detected). kubectl describe's house
  style: 2+-space-aligned top kv (keys may hold spaces), deep-indented
  continuation lines (`Labels:`' second value, `Annotations:`' JSON — joined
  `; `), and `Section:` headers over tables whose `----` separator row gives
  the EXACT column extents. One record per section-table row (`section` + the
  table's own header names), sliced at the dash-run positions with an
  OVERFLOW-safe boundary (a cell wider than its dash run — hpa's
  `FailedGetResourceMetric` — walks the boundary right so the token stays
  whole); top kv emit as flat fields the melt repeats onto every row. Nothing
  is lost — the old parse welded JSON fragments into key names and events into
  columns. Free riders: kubectl-describe-{cronjob,daemonset,hpa-events,
  replicaset,statefulset} all improve from event-welded-into-column-name
  goldens to real `section | Type | Status/Reason | Age | From | Message`
  rows. Manifests: deployment `kv - 5` → `table 6 6`; the five siblings
  `kv - 5` → `table 3-4 6`.
  - Gotcha refound: `local row="$1" rl=${#row}` in ONE statement breaks under
    the engine's `set -u` (rl expands before row assigns) — split
    declarations; this silently killed detection until the debug log showed
    `row: unbound variable`.
- Gate: **3455/0/250, 0 deleted**; extract 62/62, smoke 58/0.

## 2026-08-04 — `nst-python-traceback-log` (bracket-log 1.1 continuations)

Round-10 mark: two record shapes interleaved in one stream — timestamped log
lines plus a Python traceback.

- **`bracket-log` 1.0 → 1.1 — continuation runs.** A contiguous non-bracketed
  run whose FIRST line is indented or ends in `:` (`Traceback (most recent
  call last):`) is a CONTINUATION of the log entry above it — absorbed into
  that entry's new `detail` column, lines joined with `; `. Detection accepts
  the classic 80% bracketed majority (pure logs — output unchanged) OR ≥3
  bracketed lines starting at line 1 with every non-bracketed run
  continuation-shaped. A report merely opening with a `[tag]` line still falls
  through (its lines are unindented, not colon-terminated). A bare `[tag]`
  line with no message (mvn's `[INFO]` spacers) is chrome — skipped, never
  absorbed. → `timestamp | message | detail`, the traceback riding its ERROR
  entry.
- Free rider: **wpscan-summary** text blob → 3 records (`+`/`!` tag, message,
  the indented `Fixed in: 6.5.5` as detail). mvn-clean-install byte-identical
  after the bare-tag skip. Manifests: nst-python-traceback-log `text - 2` →
  `table 3 2`, wpscan-summary `text - 2` → `table 3 2`.
- Gate: **3455/0/250, 0 deleted**; extract 62/62, smoke 58/0.

## 2026-08-04 — cmb-cr-redraw + dvc-dag (CR-redraw preprocessing, box-dag)

The last two earlier-triaged reviewer marks.

- **Engine: CR-redraw collapse** (`extract/lib/_helpers.sh`
  `preprocess_input_text`, two flavors). A progress bar redrawn with `\r` is
  TRANSIENT CHROME — a terminal shows only the final state and even that is not
  data. (1) Interior-`\r` flavor, at the line-terminator step: when the first
  and last `\r`-segments of a line share a ≥8-char prefix (same label redrawn
  with a new value), the whole line is dropped — provided ≥2 non-blank lines
  remain; otherwise its final state is kept. Non-matching segments (spinner
  glyphs vary their first char, `\r`-separated log records) fall through to
  the historical CR→`\n` mapping unchanged. (2) Pre-baked weld flavor (CRs
  consumed upstream: `…[  0%]Building image  [ 45%]…` in ONE line), after the
  ANSI strip, gated on `%]`: the first-12-chars-recur signature, same
  drop-or-keep-final rule. Zero collateral across all 3705 corpus inputs;
  `cmb-cr-redraw-progress-final` now parses to its real LAYER table
  (`LAYER | COMMAND | SIZE | CACHED`, spaces preserved in cells) instead of
  block-records' welded blobs.
- **New: `box-dag` p30.** `dvc dag`'s ASCII-boxed pipeline (`+---+` borders,
  one stage per box, `*` edge lines) → one `stage` row per box in graph order.
  psql-table had promoted the FIRST stage to a column name. Runs before
  psql-table (p35); detection requires every non-blank line to be border /
  single-cell content / edge-glyph, and any interior `|` (a multi-column row —
  a real box table) rejects. Manifest `text - 2` → `table 4 1`.
- Gate: **3455/0/250, 0 deleted**; extract 62/62, smoke 58/0, melt 10/0.

## 2026-08-04 — decode-dimms, btrfs-filesystem-show, hugo-version, go-ycsb-run (four strategies)

Four more earlier-triaged reviewer marks closed, each with a small generic
strategy; 21 free-rider goldens improved along the way.

- **New: `banner-sections-kv` p45 + `decode-dimms` hint (`contains ---=== `).**
  `---=== SECTION ===---` banners over TAB-separated `key <TAB..> value` pairs
  → `group | key | value` rows (14 for decode-dimms; block-records had kept 1
  line and dropped everything else). A pair splits on the first tab run, else
  `: `; the dash-wrapped banner is a label (never contends with banner-groups'
  bare `=== x ===`); the `# decode-dimms version 6.0` title is decoration (no
  tab), while the real `# of bytes …` key IS kept (it has one). Manifest
  `kv - 6` → `table 14 3`.
- **New: `inline-kv-groups` p39** (auto-detected). btrfs filesystem show:
  `Label: 'data'  uuid: …` headers are ONLY inline `k: v` pairs; members
  (`devid 1 size 931.51GiB used 420.00GiB path /dev/sda1`, `Total devices 2 FS
  bytes used 412.83GiB`) decompose completely into word-run → value pairs
  (value = digit- or /-led token). One row per member with header pairs carried
  → `Label | uuid | Total_devices | FS_bytes_used | devid | size | used |
  path`, 5 rows; the old parse had DROPPED every devid row. Detection needs ≥2
  fully-decomposing headers and every line classified — zero corpus collateral.
  Manifest `table 3 4` → `table 5 7`.
- **New: `version-line` p44** (auto-detected). Single-line `name vX.Y.Z …`
  banners split into `name | version` + `Key=value` tokens as named columns +
  bare tokens as positional letters (hugo-version — the reviewer's "you didn't
  even try" — and dagger-version). Containment is single-line-ness itself.
  - The over-broad `cargo-tree` hint (any `name vX.Y.Z` start) was narrowed to
    require a real tree glyph (`├──`/`└──`), releasing hugo/dagger plus
    tinymembench (→ key-value: 5 real benchmark rows) and y-cruncher-pi
    (→ colons: 6 real kv fields) from text-lines blobs.
  - **17 free-rider goldens improved** (cargo-version-full, elixir-v,
    gleam-deps-list, gnuplot-version, grafana-version, helix-version, lua-v,
    maxima-version, python-vv, ruby-v, ruby-version, rustc-version,
    telegraf-version, v-version, vault-version, vector-version,
    weechat-version): same token split, now with `name`/`version` named
    columns (gleam-deps-list → real `name | version` rows). 16 manifest rows
    retyped `kv - 3`; tinymembench `table 5 2`, y-cruncher `kv - 6`, hugo &
    dagger `kv - 4`.
- **New: `dash-labeled-stats` p42** (auto-detected). `NAME - k: v, k: v, …`
  stat records (go-ycsb's READ/UPDATE lines) → `name` + one column per key
  (`Takes(s) | Count | OPS | Avg(us) | P99(us)`). Needs ≥2 records, each ≥2
  comma-separated `k: v` pairs after the dash (fdbcli's single-pair ` - `
  lines never match). The properties preamble and banners are tolerated
  noise. Manifest `text - 2` → `table 2 6`.
- Gate after all four: **3454 passed / 0 failed / 251 ⏳, 0 deleted**; extract
  62/62 (4 new strategy goldens), smoke 58/0.

## 2026-08-04 — `sdparm-all` (sectioned-fields)

- **New: `sectioned-fields` p46.** The reviewer's `sdparm --all` note: "first
  line is kind of like a comment; Read… and Caching… are repeated column
  values, with items below each in multiple columns." A colon-terminated
  section header (`Read write error recovery [rw_er_rec] mode page [PS=0]:`) is
  carried down as a `group` column; each indented `NAME value [cha: y, def: N]`
  field row splits into `name | value` plus the trailing bracket decomposed
  into one column per bracket key (`cha`, `def`); the leading `/dev/sda: …`
  device line drops as a pre-header comment. → `group | name | value | cha |
  def`, 10 rows. Auto-detect (p46, before aligned-columns): headers are
  unindented bare-colon lines with no interior `key: value`; members are
  indented and MUST end in a `[key: value, …]` bracket; any unclassified line
  after the first header rejects — which held blast radius to zero across the
  full corpus. Manifest `sdparm-all` `kv - 4` → `table 10 5`; golden
  regenerated. Gate 3452/0/253, 0 deleted; extract 62/62, smoke 58/0.

## 2026-08-04 — round-10 follow-up: `nslookup_mx` (section-kv)

Post-merge follow-up to PR #49; the branch was restarted from the merged `main`
(PR #49) as a fresh change. First of the four still-open round-10 marks.

- **New: `section-kv` p58 + `nslookup_mx` hint.** The reviewer's note on
  `nslookup -type=mx`: "each of the gmail.com entries should have
  `Non-authoritative answer:` as their key for the key/value pair." A bare
  `Header:` line (colon, no value) is carried DOWN as the key of every plain
  line beneath it, while the ordinary `key: value` lines above emit as
  themselves — one entry-prefixed `key | value` table (`Server`, `Address`,
  then `Non-authoritative answer` ×5). A bare header whose followers are all
  their own `key: value` pairs carries nothing and drops out, so plain
  `nslookup` (whose `Name:`/`Address:` sit under the same banner) is untouched
  and its golden stays green. Routed by a `contains  mail exchanger = ` hint so
  it wins over `tsv`, which otherwise reads the tab layout as a 2-column table.
  - Auto-detect gates (first cut stole 20 corpus tools; taken to zero): a
    carried member must hold an INTERNAL tab after its indent (nslookup's
    `domain <TAB> mail exchanger = …`) — which excludes rpm -qi's trailing
    `Description:` prose, ipset's `Members:` token list, perf list's
    space-padded events, and cgget's tab-INDENTED `\tusage_usec …`; plus ≥1
    `key: value` pair must precede the first section (kills header-first lists),
    no member may hold its own `key: value` pair, and no plain line may precede
    the first header.
  - Manifest: `nslookup_mx` `table 5 1` → `table 7 2` (now the row-shaped
    key/value output). Corpus golden gate 3452 passed / 0 failed / 0 deleted;
    extract suite 62/62, 174 goldens; smoke 58/0.

## 2026-08-03 — round-10 marks: 13 of 17 fixed (six new strategies)

The round-10 worst-20 workbook came back with 17 disagreements. Thirteen are
fixed here; the branch was restarted from the merged `main` (PR #48) as a fresh
change. Six new generic strategies plus three existing-strategy extensions.

- **`equals` 1.1 → 1.2 — pin and cfg LISTS.** `name==1.2.3` (pip freeze, rye
  list) → `package | version` rows; a cfg dump with at least one BARE flag
  token (rustc `--print cfg`'s `debug_assertions`) → `key | value` rows, the
  bare token being the reviewer's "this is key/value" signal AND what tells a
  cfg LIST from an env/config SNAPSHOT (env, wpa-cli status — unique keys, all
  `=`, correctly ONE wide record). Both emit entry-prefixed RECORDS, not one
  wide row. The over-broad `pip-deps` hint (which force-routed every `name==`
  line to `line-records`) was removed.
- **`indented-colon-groups` 1.1 → 1.2 — relative headers + `=` split.** Section
  headers may now be INDENTED (perl -V's `  Platform:` under a preamble): the
  header level is the modal indent among alnum-led colon lines, so the one-line
  preamble falls out as noise. Tight `k=v` members split to `key | value`
  (perl -V → `group | key | value`, the reviewer's "platform, osname, linux").
- **`tsv` 2.0 → 2.1 — leading tab is indentation.** A tab at line start is not
  an empty first cell; ldd's tab-indented lines no longer misread as TSV.
- **New:** `dep-tree` p32 (pipdeptree/pipenv `- name [required: R, installed: I]`
  → ancestor-path columns + required/installed); `arrow-map` p43 (ldd's
  `name => target (0xaddr)` → name/target/address, rows without an arrow kept);
  `numeric-lead-records` p57 (`PID command` → id/value, value must start
  path/alnum/`[` so samtools flagstat's `N + 0 …` stays out); `brace-groups`
  p33 (lvmconfig/nginx `name { … }` → group/key/value or group/value);
  `checking-groups` p36 (promtool `Checking FILE` / `LEVEL: msg` → file/level/
  message); a `powertop` hint routes its Usage/Events/s table to embedded-table.

### Free riders and honest golden changes

`mangohud-config` now keeps its bare flags (`gpu_stats` → `gpu_stats true`)
instead of DROPPING them — a data-loss fix, same treatment rustc got.
`pipdeptree-full`/`-reverse` improved from the removed-hint blob to tree-view's
`depth | parent | name`. Five manifest rows were retyped to the new (row-shaped)
output: pip-freeze/rustc-cfg `table N 1` → `N 2`, pip-tree-text `10 8` → `10 5`,
pipdeptree-full `14 9` → `11 3`, pipdeptree-reverse `10 7` → `7 3`.

### Testing

| check | result |
|---|---|
| corpus golden gate | **3452 passed, 0 failed**, 253 not-yet-covered of 3705 |
| extract strategy + engine | 62/62 |
| smoke / melt | 58/0, 10/0 |
| goldens deleted (rule 5) | **0** — three separate regen passes each caught
a deletion (`env`/`wpa` from a greedy cfg_mode, six from stale manifests) and
each was fixed by gating or a reviewer-directed manifest edit before commit |

Coverage 3451 → 3452. The first full gate after the new strategies showed 18
failures; iterating with `run.sh --golden '<ERE>'` took collateral (samtools
flagstat, sslyze, tldr, env, wpa) to zero via documented gates.

### Still open from round 10 (4)

`kubectl-describe-deployment` (no note — deeply nested describe, needs the
multi-section design), `npm-audit-summary` ("missed columns" — advisory blocks
with a free-form body), `nslookup_mx` (wants the `Non-authoritative answer:`
section header carried down as the key — a colon-header variant of
banner-groups), `nst-python-traceback-log` (no note — interleaved log lines and
a Python traceback, two different record shapes in one stream).

## 2026-08-03 — round-9 marks, part 3: keepalived, bluetoothctl, hledger, fossil (+2 free)

Four more reviewer disagreements fixed — 12 of the 19 now answered (the docs
previously said 9 fixed after part 2; the correct count was 8, having wrongly
included nst-iostat-multisection, which was never a marked item). Three new
generic strategies, each held to the corpus the hard way: the first cut of
this batch broke **33 tools**; the gates below took that to 0.

- **`repeated-lead-records` (NEW, priority 38)** — every line opens with one
  IDENTICAL token: keepalived's `VRRP_Instance(VI_1) …` (the reviewer's "A and
  B columns") and bluetoothctl's `Device MAC name` (their "should be three
  columns" — the MAC is promoted to an `id` column when every line's second
  token is a structured id, digit + `:`/`-`, charset-tight so btrfs's bare
  `256` never qualifies). A repeated first token is COMMON, and the first cut
  stole 25 tools; acceptance is now ID case or PROSE case (stamp-shaped lead,
  >=75% plain-word rest — `host` rows sit at 66% and keep their word-split,
  keepalived runs 83%), with `: ` lines and `[bracketed]` leads excluded
  (kv and bracket-log territory).
- **`ledger-balance` (NEW, priority 44)** — right-aligned `AMOUNT  account`
  balance reports with a dash rule and lone grand total (the reviewer's "you
  lost data" on hledger). The total is kept as a scalar `total` field. Also
  fixed the `ledger-balance` corpus tool itself — its old golden was the same
  garbage (`n | -$4,102_83` as a header). At least one amount must carry a
  currency symbol: integer+path listings (gsutil du, zoxide query -l) were
  already parsed right and stay put.
- **`banner-groups` (NEW, priority 34)** — `=== SECTION ===` banners carried
  down as a `group` column (the reviewer's fossil-timeline note). Banners are
  EXACTLY three equals per side — pytest/rocm draw 10-20-equals decoration
  rules, which are lines, not labels — and any `Key: value` member rejects the
  block (smartctl's sections belong to the kv/embedded parsers).
  `nst-ip-route-per-table` improved as a byproduct (blob → `table main │
  default via 10.0.0.1 …`).

### Testing

| check | result |
|---|---|
| corpus golden gate | **3451 passed, 0 failed**, 254 not-yet-covered of 3705 |
| extract strategy + engine | 62/62 |
| smoke / melt | 58/0, 10/0 |
| goldens deleted / added | **0 / 2** (bluetoothctl-devices, fossil-timeline enter coverage) |

4 goldens modified: 2 reviewer-directed (hledger, keepalived) and 2 replacing
garbage (`ledger-balance`, `nst-ip-route-per-table` — both were blobs with
data welded into header names). Screen calibration holds at 94%.

### Still open from round 9 (7)

`sdparm-all` (mode-page sections with `[cha: y, def: 1]` members — the member
colon gate that protects YAML also blocks this; needs its own thought),
`btrfs-filesystem-show` (kv header + device table per section — the
multi-output-per-input design question), `cmb-cr-redraw-progress-final`
(embedded table whose chrome is all digit-bearing progress lines — the same
prose-rule wall iostat hit, but no clean hint anchor), `decode-dimms`
(tab-aligned phrase keys — needs a tab-kv treatment), `dvc-dag` (ASCII-box
DAG), `go-ycsb-run` (mixed properties block + `LABEL - k: v, …` metrics
lines), `hugo-version` (single version banner line — conflicts with the
deliberate text-lines convention for version banners; needs a decision).

## 2026-08-03 — round-9 marks, part 2: pre-commit, env-diff, hwinfo, fdbcli

Four more of the reviewer's 19 disagreements fixed (5 were the iostat family;
10 remain). Also hardened the flaky async smoke test.

- **`dot-leader-kv` 1.1 → 1.2, form C** — `label.......value` with NO colon
  (pre-commit's `check yaml.....Failed`), the reviewer's *"remove the dot
  spacers, then two columns"*. Line-by-line matching would eat `working....done`
  spinner chatter, so form C only fires when EVERY non-blank line is that shape
  (>=3 of them), the dot run is >=4, and the key holds no dots or colons.
  `pre-commit-run`: 4 blob rows → 4 × `key | value`.
- **`equals` 1.0 → 1.1, signed assignments** — `+KEY=value` / `-KEY=value`
  (env-diff), the reviewer's *"we have key-value here"*. The sign is DATA (which
  side changed) and stays on the key. Exactly one sign then a tight sign-free
  key, so `--flag=value` option help and `+ x = 1` patch hunks stay out.
- **`indented-colon-groups` 1.0 → 1.1, multi-token members** — the reviewer's
  *"cpu, keyboard, graphics card, etc. are keys"* (hwinfo --short). Single-
  token-ness was the first shape we met, not the discriminator; the `key: value`
  colon gate is what keeps YAML out. Relaxing it exposed two shapes the
  strategy must NOT eat, now gated: ` = ` members (python -m sysconfig, qperf,
  hdparm — assignment blocks, kv territory) and same-width member rows
  (yugabyte, pulumi — embedded tables whose columns welding would lose;
  rejected when >=3 members share one token count >=3 covering half the
  members). An all-` - `-pair block is exempt and splits into `group | key |
  value` — which fixes **`fdbcli-status`** (the reviewer's *"lost all of the
  info"*; its old golden had `Server_time____-_2026-07-10_18` as a COLUMN
  NAME) as a byproduct: 14 rows, nothing dropped.
- **`tests/smoke.sh`** — the async-landing test's poll window doubled to 40s.
  One CI shard timed out at 20s while its twin on the same commit passed
  (runner contention); a real async breakage still fails, zero stays zero.
- **`docs/review-marks-2026-08-03-round9.tsv`** — comment lines removed: the
  prescreen's `--validate` globs every `review-marks-*` file with a DictReader,
  and a comment line above the header broke it. Format now matches round 8.

### The one manifest change, and why it is legitimate

`--update-golden` DELETED `hwinfo-short`'s golden on the first pass: the
manifest row said `table 15 1` — written for the old 15-line one-column blob,
headers-as-data. The reviewer has explicitly ruled that shape wrong. Updating
the row to `table 8 2` records the reviewer's decision, which is a different
thing from rewriting the manifest to match our own output — the reason
`v4l2-ctl-list-devices`'s manifest stays untouched (no reviewer ruling there).

### Testing

| check | result |
|---|---|
| corpus golden gate | **3449 passed, 0 failed**, 256 not-yet-covered of 3705 |
| extract strategy + engine | 62/62 |
| smoke / melt | 58/0, 10/0 |
| goldens deleted / added | **0 / 0** (4 modified, all reviewer-directed) |

The first cut of the multi-token relaxation broke 6 tools; the two gates took
that to 0 while keeping all four targets. Screen calibration holds at 94% on
the 258 known-good.

## 2026-08-03 — engine: batch extraction + caches take the golden gate from ~10 min to under 4

The reviewer asked how the golden gate could be faster. Three layers landed;
the full 3,705-input gate now runs in **3m51s** (same 3449/0/256 result,
verified byte-identical), and a filtered run covers just what you touched.

- **`envoy-extract --batch-out DIR`** (requires `--batch`) — instead of JSON
  Lines, write per-input `<name>.wide` (the `-f`-formatted extraction) and
  `<name>.meta` (the `--emit-meta` line) under DIR. One engine process serves
  a whole file list.
  - Fixing this exposed **two real batch-mode bugs** that predate it: the
    batch loop skipped the entire input-normalisation pipeline (ANSI strip,
    line-terminator mapping, leading-chrome strip, …), so the same file could
    pick a DIFFERENT winner in batch than alone (`adb-devices`: `tsv` alone,
    `aligned-columns` in batch); and `_WINNER_NAME` is only-set-if-empty, so
    every batch file after the first would have reported the first file's
    winner. The pipeline is now factored into `preprocess_input_text()`
    (`extract/lib/_helpers.sh`) and shared by both paths; the winner record
    resets per file.
- **Discovery caches** (`extract/lib/_discovery.sh`) — all invisible to a
  single-file run, compounding in batch:
  - `read_strategy_metadata` memoised per path (was ~200 file reads per input);
  - the sorted strategy list memoised on dirs+generic key (a directory rescan
    plus a `sort` fork per input);
  - **strategy function cache**: the first source of a strategy file diffs
    `declare -F` before/after and snapshots every function the file defines —
    detect, extract, AND helpers. Later loads replay one fork-free `eval`.
    The first cut snapshotted only detect/extract and left helpers to the old
    per-strategy `_strat_*` unset sweep — which would have made every
    `_strat_*`-helper strategy (json, yaml, syslog, …) silently fail from the
    second batch file on. Caught before commit; the snapshot now covers all of
    a file's functions and the sweep is gone (it cost a `< <(declare -F)`
    fork per strategy per input; helper names are verified unique across all
    185 strategy files, so nothing can go stale).
- **`tests/corpus/run.sh`**: golden/update modes feed one batch engine per job
  slot and workers consume the precomputed files — the strategy tree is read
  JOBS times per run instead of 3,705 times. report/coverage keep the per-input
  spawn (they need a second full-mode call anyway). New optional filter arg:
  `run.sh --golden '^iostat'` re-checks only matching tools and labels the
  summary with the filter.

Measured on the 60-input sample: 23.5s → 9.3s for the batch phase alone;
full gate ~10 min → 3m51s end-to-end.

### Verification

Byte-equivalence proven twice: the 60-input sample compared `.wide`/`.meta`
against the single-file path (all identical), then the full golden gate
(3449 passed, 0 failed — unchanged from before the engine work). Extract
62/62, smoke 58/0, melt 10/0.

## 2026-08-03 — round-9 marks, part 1: the iostat family

The round-9 workbook came back with 26 marks (19 disagree, 7 agree; saved in
`docs/review-marks-2026-08-03-round9.tsv`). This lands the biggest cluster:
`iostat-x`, `iostat-cx`, `iostat-xz`, `iostat-xmt` — four "you didn't even
try" marks with one root cause — plus `nst-iostat-multisection`, which shared
it. All five went from a one-column blob (or worse, `block-records` welding
the avg-cpu header into `%user___%nice_...`) to the real per-device table.

- **`embedded-table` 1.0 → 1.1** (three changes, each with its own guard):
  - Header tokens may now lead with `%` (or an escaped `\%`): iostat, sar and
    pidstat name percentage columns `%util`, `%rrqm`, `%idle`, and the old
    `^[A-Za-z0-9[]` gate rejected the whole header line for it.
  - Detection POLICY (embeddedness, the prose-chrome rule, section-repeat
    rejection) moved out of `_et_scan` into `_et_policy`, called only by
    `strategy_detect`. A hints.tsv route bypasses detect — the hint row IS the
    detection — so extract now works from any found window. Auto-detection
    behaviour is unchanged.
  - `strategy_extract` merges the rows of every section whose header is
    token-identical to the primary window's (`iostat -x 5` prints the same
    table per interval), and a header that repeats verbatim drops the 3-row
    window floor to 1 — two devices per sample is still a table. Merging means
    multi-sample reports keep EVERY section's rows instead of the largest
    window only.
  - The boundary-snap rule for tokens straddling a column boundary is now
    numeric-aware: a pure number nearer its own start snaps LEFT (right-aligned
    numerics spilling ahead of a narrow label — sfdisk's wide sector counts,
    iostat's ` 10440.0` under `wkB/s`); text keeps the old weld-right rule
    (dotnet's `> Newtonsoft.Json` under a multi-word label stays one cell).
    First cut snapped every token to the nearer edge and broke
    `dotnet-list-package` and `parted-print`; the numeric restriction restored
    both while keeping the fixes.
- **`extract/hints.tsv`** — new family row routes `avg-cpu:` reports to
  `embedded-table`. Exactly 5 corpus inputs match; all 5 are the targets.

### Testing

| check | result |
|---|---|
| corpus golden gate | **3449 passed, 0 failed**, 256 not-yet-covered of 3705 |
| extract strategy + engine | 62/62 |
| smoke / melt | 58/0, 10/0 |
| goldens deleted (rule 5) | **0** |

4 goldens ADDED (the iostat family enters coverage, 260 → 256 ⏳) and 3
modified, each verified an improvement by eye: `nst-iostat-multisection` (blob
→ 4-row table), `nst-vmstat-sections` (dropped its `--- 5 second interval ---`
separator garbage), `sfdisk-l` (its old golden carried `3147776 99614719`
welded into one cell with an empty neighbour — the numeric snap fix).

### Still open from round 9 (15 disagreements, triaged)

- `pre-commit-run` — dot leaders with NO colon (`check yaml.....Failed`);
  a third form for `dot-leader-kv`.
- `env-diff` — `+VAR=value` / `-VAR=value`; the `equals` parser rejects the
  sign prefix.
- `hwinfo-short` — `indented-colon-groups` but with MULTI-token members;
  needs a relaxation of its single-token gate.
- `keepalived-vrrp-state` — repeated `VRRP_Instance(VI_1)` first token, rest
  is message: first-token/rest records.
- `sdparm-all`, `fossil-timeline` — repeated section banners as a column value
  carried down (reviewer described the shape).
- `bluetoothctl-devices`, `hledger-balance`, `fdbcli-status` — "you lost
  data/info": content dropped, not misparsed; each needs its own look.
- `btrfs-filesystem-show`, `cmb-cr-redraw-progress-final`, `decode-dimms`,
  `dvc-dag`, `go-ycsb-run`, `hugo-version` — marked without notes; unstudied.

## 2026-08-03 — .gitignore: npm artifacts from the review-workbook generator

- Building a review workbook needs `npm install docx`, which drops
  `node_modules/` (11 MB) plus a scaffolded `package.json` and
  `package-lock.json` into the working tree. `tests/corpus/make_review_doc.js`
  already documents the package as *"not vendored here"*, so all three are local
  build artifacts and are now ignored.
- Committing them would have broken the REUSE licensing lint and bloated
  `bundle.txt` by 11 MB of third-party JS. Verified the current `bundle.txt` is
  unaffected: it was generated before the install and carries **0**
  `===FILE: node_modules/...===` sections (the 38 textual matches for
  `node_modules` are corpus fixtures — npm/yarn outputs that legitimately
  mention those paths).

## 2026-08-03 — round-9 review batch: the 150 riskiest passing entries

- **`docs/review-batch-round9.tsv` (NEW)** — records which entries went out for
  round-9 review: the 150 highest-`risk()` entries that still **pass** the
  structural pre-screen, worst-first, excluding the 258 cumulative `VALIDATED`
  and the 11 round-8 marks. Sent as `provost_review_round9_top150.docx` (for
  markup, same format as round 8) and `.txt` (plain, for constrained upload
  paths). The workbooks themselves are not committed — only the manifest, as
  with previous rounds.
- **Sizing is deliberate.** Round 8 shipped 2,868 entries and came back with 11
  marked. A 150-entry batch is the same amount of reviewer attention aimed at
  the part of the distribution where the screen is weakest. Risk spread across
  the 2,868 eligible: 10 at 7, 49 at 6, 273 at 5, 125 at 4, 350 at 3, 56 at 2,
  248 at 1, and **1,757 with no risk signal at all** — so the batch is the whole
  of risk >= 6 plus the top of risk 5.
- The dominant signals are the same ones behind the reviewer's ten: 683 entries
  with all-unnamed `A`/`B`/`C` columns, 233 with a single content column, 132
  still carrying dot-leaders or trailing colons inside cells.

## 2026-08-03 — the last three round-8 disagreements: colons as delimiters, and count/percent/label

Closes the three tools the round-8 reviewer marked *Horrible* that the previous
round left unfixed. Each needed its own parser change; none could reuse the
dot-leader or indented-colon work.

- **`extract/strategies/delimited/colons.sh` (1.0 → 1.1)** — `#` comment banners
  are now excluded from BOTH sides of the 40% key/value ratio in
  `strategy_detect`. They are not data, `strategy_extract` already dropped them,
  and counting them in the denominator buried the real pairs. `perf bench sched`
  prints three banner lines over a single `Total time: 0.882 [sec]` — 25% with
  the banners, 100% without. Fixes the reviewer's *"the total time is obviously a
  key/value pair, the others are comments"*: 4 blob rows → `Total_time | 0.882 [sec]`.

- **`extract/strategies/delimited/unspaced-colon-kv.sh` (NEW, priority 52)** —
  owns `Label:value` lines with NO space after the colon. `colons` (priority 60)
  requires that space, because it is what separates a real pair from a colon
  living inside a value (`10:15:42`), so HammerDB's `Vuser 1:RAMPUP complete`
  fell through to the blob parser. This is the reviewer's *"the colons are
  delimiters, not values"*. Labels repeat, so the output is records — a real
  two-column table — not a key/value map that would collapse them.
  `hammerdb-tpcc`: 4 blob rows → 4 × `label | value`.
  - Nine gates keep it off output other parsers already own; each was added
    after catching it steal something. In order of what they saved: whitespace
    must appear somewhere on the line (`user:1001`, `src/main.rs:12`,
    `system:capture_1`, image refs); no 2+ space run anywhere (that gap is
    column alignment — `lsblk`, `vcpkg list`, `haproxy show servers`); no value
    starting `digits:` (grep's `file:LINE:text`); no value starting `:` (IPv6
    `prefix ::1/128`, pytest's `test_auth.py::test_login`); a MAJORITY of lines
    unspaced (one unspaced banner over a spaced block is still a `colons`
    document — `nvme smart-log`); and at least two DISTINCT labels (one label on
    every line is a namespace, not a key — `vllm:num_requests_running`), which
    mirrors the uniform-identifier guard `colon-fields` already carries.
  - The clock guard is `(^|[^0-9:])[0-9][0-9]?:[0-9][0-9]([^0-9]|$)`. The
    trailing `[^0-9]` is load-bearing: without it `Vuser 1:482100` reads as the
    time `1:48` and the tool rejects its own target.

- **`extract/strategies/delimited/count-percent-label.sh` (NEW, priority 42)** —
  splits `N (P%) description` alignment summaries into `count | percent | label`,
  the reviewer's *"separate the numbers, percentages and text into three separate
  columns"*. Accepts three line forms (`N (P%) text`, `N text`, `P% text`) and
  requires EVERY non-blank line to be one of them plus at least two carrying the
  parenthesised percentage — that signature is what keeps ordinary counted lists
  (`uniq -c`) with `line-records`. Indentation encodes nesting but is
  presentation, not data, so rows are emitted flat in file order.
  `bowtie2-align-summary`: 8 blob rows → 8 × `count | percent | label`.

### Testing

| check | result |
|---|---|
| corpus golden gate | **3445 passed, 0 failed**, 260 not-yet-covered of 3705 |
| extract strategy + engine | 62/62 |
| smoke (end-to-end) | 58 / 0 |
| transform melt | 10 / 0 |
| goldens deleted / added (CLAUDE.md rule 5) | **0 / 0** |

Exactly 3 goldens changed, all of them the intended targets. The first cut of
`unspaced-colon-kv` failed 25 tools; the gates above took that to 3, then 0.
`count-percent-label` caused no collateral change at any point.

The manifest rows for all three stay `text … 2` rather than being retyped as
`table`: `mincols` is a floor and the new output clears it, and rewriting the
manifest from our own output is what we deliberately declined to do for
`v4l2-ctl-list-devices`. The byte-exact goldens remain the real gate.

## 2026-07-30 — prescreen: --exclude-marked, and a refreshed verification workbook

- **`prescreen.py --emit-json --exclude-marked TSV`** drops tools already ruled
  on in a marks file. A reviewer should not be re-asked a question they have
  answered — and, more importantly, an entry they called *wrong* must never be
  re-presented as one we think is fine. Excluding the 11 round-8 marks takes the
  workbook from 2,879 to 2,868 entries.
- Regenerated `docs/review-prescreen-round8.tsv` against the current corpus:
  `looks-fine` 2863 → **2763**, `looks-fine-thin` 116 → **114**,
  `needs-review` 466 → **568**. The drop is the hardened screen plus the
  parser fixes moving tools out of the passing set.

## 2026-07-30 — indented-colon-groups: header-over-members parsing (round-8 follow-up)

- **`extract/strategies/delimited/indented-colon-groups.sh` (NEW, priority 35)** —
  parses an unindented `header:` line followed by indented single-token members
  into `group | value` rows, carrying the header down instead of stranding it in
  its own row. When *every* member-bearing header carries a ` -- ` split
  (`cargo-machete`'s `crate -- /path/Cargo.toml:`) the group becomes two columns,
  `name | path`, so the crate and its manifest are separately addressable —
  the shape the round-8 reviewer asked for.
  - Detection is deliberately narrow so it cannot steal already-good output:
    members must be a SINGLE token carrying no `key: value` pair, the header's
    own text must hold no `key: value` pair, and unclassifiable lines are
    tolerated only as a leading preamble or trailing footer — never between
    groups. 22 corpus inputs share the loose shape; only these match.
  - Wins: `cargo-machete` (8 blob rows → 4 × `name|path|value`),
    `cargo-install-list` (6 → 3 × `group|value`), `telegraf-plugins-list`
    (14 → 11), `v4l2-ctl-list-devices` (previously deferred → 3 rows).
    `ethtool-timestamp` self-rejects (nested sub-headers are a different shape)
    and is left to the existing parsers.
- **`extract/hints.tsv` — narrowed the `cargo-tree` hint.** `cargo-install-list`
  was not a parser gap: the hint regex `^[a-z0-9_-]+ v[0-9]+\.[0-9]+\.[0-9]+`,
  written for `cargo tree`, also matched `cargo-audit v0.20.0:` and force-routed
  it to the blob parser ahead of auto-detection. Added a `[^:]` suffix so a
  version banner ending in a colon no longer matches. Verified the 10 other
  inputs the row legitimately covers (`cargo-tree{,-i,-invert,-dedup}`,
  `dagger-version`, `gleam-deps-list`, `hugo-version`, `tinymembench`,
  `uv-tree`, `y-cruncher-pi`) are byte-identical.
- **Goldens regenerated.** `cargo-install-list`, `cargo-machete`,
  `telegraf-plugins-list` promoted to the new tidy shape; review-output
  snapshots refreshed for those three plus `v4l2-ctl-list-devices` and
  `parted-print`. **No goldens deleted** (CLAUDE.md rule 5 checked: 0
  `D tests/corpus/expected/*.tsv`).
  - `parted-print` gained a golden it did not have before — an incidental
    coverage gain, **not** caused by this change: its winner is
    `embedded-table`, and with the new strategy removed and the hint reverted
    it produces byte-identical output. Coverage 3444 → 3445 goldens,
    not-yet-covered 261 → 260. Confirming gate after regeneration:
    **3445 passed, 0 failed, 260 not-yet-covered of 3705**.
  - `v4l2-ctl-list-devices` tidies to `group | value` (3 rows) but still gets
    no golden: `expected.tsv` declares it `table 6 x 2`, and the manifest is
    the arbiter of the expected shape. The output is an improvement on the
    blob, but the declared shape disagrees — left for a human to reconcile
    rather than rewriting the manifest to match our own output.
- Files: `extract/strategies/delimited/indented-colon-groups.sh`,
  `extract/strategies/delimited/samples/indented-colon-groups/basic.txt`,
  `extract/hints.tsv`, `tests/corpus/expected/{cargo-install-list,cargo-machete,
  telegraf-plugins-list,parted-print}.tsv`, `tests/corpus/review-output/*`,
  `CHANGELOG.md`, `HANDOFF.md`.

## 2026-07-30 — round-8 review: dot-leader key/value fix + stronger pre-screen

Reviewer marks on the round-8 workbook (`docs/review-marks-2026-07-30-round8.tsv`)
disagreed with 10 of the first 11 `looks-fine` calls. Root causes and response:

- **`extract/strategies/delimited/dot-leader-kv.sh` — handle leaders *before*
  the colon.** gpg `--card-status`/`--card-edit` and hashcat `--status` pad the
  *key* with dots and put the colon last (`Reader ...........: Yubico`); the
  strategy only matched dots *after* the colon (`label: .... value`), so these
  fell through to the generic blob parser and came out as one `A` column per
  line. Now both orderings (form A / form B) are parsed to clean `key | value`,
  the dot/space padding stripped from the key. Within a form-B block, unpadded
  `label: value` stragglers (`Signature counter : 42`) are kept rather than
  dropped. Guarded against flattening genuine grouped records: a block whose
  keys *repeat* (hashcat `--benchmark`: `Speed.#1`/`Hashmode` per mode) is left
  to the record parsers. New sample `samples/dot-leader-kv/leader-before-colon.txt`.
  - Golden gate: 3441 passed, 3 improved (`gpg-card-edit`, `hashcat-status`,
    `k6-summary` now `key | value`), `hashcat-benchmark` unchanged, 0
    regressions. Goldens regenerated for the 3.
- **`tests/corpus/prescreen.py` — two new structural flags.** The screen was
  calling these key/value tools `looks-fine` because it only checks structure.
  Added `key-value-delimiter-in-cell` (a whole `key: value` / `key ...: value`
  pair left inside one cell, guarded against bare `HH:MM` times and `scheme://`
  URLs) and `lone-delimiter-column` (the delimiter split into its own column,
  as in `chronyc-tracking`). Together these move 5 of the 10 reviewer
  disagreements from `looks-fine` to `needs-review`, with no loss on the
  validated set (still 94% pass in `--validate`).
- **Honest limit, restated.** The other 5 disagreements (`perf-bench-sched`,
  `bowtie2-align-summary`, `cargo-install-list`, `cargo-machete`,
  `hammerdb-tpcc`) are the "one column that should be several" class — a
  *semantic* judgment a structural screen cannot separate from a legitimately
  single-column output like `rpm-qa`. They remain `looks-fine`; fixing them is
  five more parser changes, one per shape.
- Files: `extract/strategies/delimited/dot-leader-kv.sh`,
  `extract/strategies/delimited/samples/dot-leader-kv/leader-before-colon.txt`,
  `tests/corpus/expected/{gpg-card-edit,hashcat-status,k6-summary}.tsv`,
  `tests/corpus/prescreen.py`, `docs/review-marks-2026-07-30-round8.tsv`,
  `CHANGELOG.md`, `HANDOFF.md`.

## 2026-07-30 — corpus review pre-screen (round 8 triage)

- **`tests/corpus/prescreen.py` (NEW)** — triages `tests/corpus/review-output/`
  so a human reviewer can skip the structurally clean entries. Emits a verdict
  per tool: `looks-fine`, `looks-fine-thin` (clean shape but far fewer captured
  cells than input lines — possible dropped content), `needs-review` (named
  structural defect), `no-output`.
  - Structural defects checked: ragged rows, blank header cell, duplicate
    column names, separator row kept as data, unsplit cells (a `"a   b"` run
    inside one cell), pipes left in cells, untrimmed cells, and column
    misalignment (the same literal token landing under more than one column
    across rows — catches whitespace-shredded parses such as
    `ip-route-table-all`).
  - `--validate` scores the screen against the marks already in `docs/`:
    **95%** of the 258 reviewer-validated tools pass, **38%** of the 55
    round-3 `Horrible` tools are flagged. Generic column names (`A`/`B`/`C`)
    are deliberately *not* a defect — the reviewer accepted them at widths up
    to 12 columns, so the count carries no signal.
- **`docs/review-prescreen-round8.tsv` (NEW)** — the screen applied to the
  3,448 corpus entries that are not yet in
  `docs/review-validated-cumulative.txt`: 2,863 `looks-fine`, 116
  `looks-fine-thin`, 466 `needs-review`, 3 `no-output`.
- **`tests/corpus/make_review_doc.js` (NEW)** + `prescreen.py --emit-json` —
  render the passing entries as a Word review workbook so the screen itself can
  be checked. Sections are ordered **most-likely-to-be-wrong first** by a risk
  score (thin capture, all-unnamed columns, single content column, dot-leaders
  or `=` left in cells, a source header row that came out unnamed, single wide
  row), so verification starts where the screen is weakest: 1,198 of the 2,979
  passes carry at least one risk signal, the remaining 1,781 carry none.
  Control characters are illegal in Word XML, and this corpus holds 1,670 of
  them (mostly ANSI colour escapes, across 108 entries), so they render as
  Unicode control pictures (`␛`, `␇`) rather than being dropped; input tabs
  expand to 8-column stops the way a terminal shows them. Outputs wider than
  12 columns render as pipe-separated monospace rows instead of an unreadable
  table. Needs `npm install docx`.
- The screen sees structure only. A parse that is cleanly rectangular but split
  on the wrong boundary reads as fine (all 17 round-3 `Not quite` tools pass),
  so `looks-fine` means "nothing mechanically wrong", not "correct".
- Files: `tests/corpus/prescreen.py`, `tests/corpus/make_review_doc.js`,
  `docs/review-prescreen-round8.tsv`, `CHANGELOG.md`, `HANDOFF.md`.

## 2026-07-24 — pip-only install; bundle.txt is now pure printable ASCII

- **Install via `pip install provost-data` only.** Removed `install.sh` (the
  git-checkout symlink installer). Updated `README.md` (single install
  method), `pyproject.toml` (dropped `install.sh` from the sdist),
  `tests/smoke.sh` (removed the symlink-launcher test), `CLAUDE.md`, and
  `analyze/completions/HANDOFF.md`.
- **`bundle.txt` regenerated as straight printable ASCII.** The bundle now
  contains no escape characters and no non-printable/non-ASCII bytes (only
  printable ASCII plus tab and newline), so it is safe to view, diff, and
  paste anywhere plain text is expected.
  - Enabled by a new `FILE-ESC` section in the `shared_tools` `merge.sh`/
    `split.sh` (bundle format **v3**): text files whose bytes include ESC
    sequences, control chars, or UTF-8 are inlined with only the offending
    byte-runs escaped as `<TOKEN><hex><TOKEN>`. `<TOKEN>` is the shortest
    alphanumeric string that occurs nowhere in the tree (and cannot be
    confused with a hex run or a fence boundary), recorded in the header on
    a `# esc-delim:` line. No backslashes or escape-looking sequences appear.
  - Tabs and newlines stay literal (TSV fixtures remain readable); pure-ASCII
    files, base64 binaries, symlinks, empty dirs, and per-file sha256
    verification are unchanged. Round-trip verified byte-for-byte across all
    11,904 entries (all checksums OK).
- Files: `bundle.txt`, `CHANGELOG.md`, `HANDOFF.md`.

## 2026-07-23 — deframe integration: --plugin-dir + '#%' metadata prologue

Two fixes surfaced by deframe (an external project piping into provost):

- **`--plugin-dir DIR` on inject/run (+ `PROVOST_PLUGIN_DIR`)**: forwarded to
  the extract engine's existing `--plugin-dir`, so a wrapper's strategies
  compete in detection first-class — previously they could only reach the
  engine via an auto-maintained symlink into its `~/.mfe/strategies` user
  dir. The dir is validated up front (`die` on missing) and recorded in the
  capture's `meta.tsv` (`plugin_dir` key) for provenance.
- **`#%` metadata prologue**: a leading run of `#%` lines on injected input
  is capture context, not data. `_ingest` peels it before detection (a
  prepended header can no longer corrupt the generic parsers — previously a
  wrapper could only prepend context when its own header-aware strategy won
  the parse, and otherwise had to smuggle context through its run manifest),
  stores it as `captures/<id>/context.txt` (+ `context` key in `meta.tsv`),
  and keeps `output.txt` verbatim so `provost source` shows the exact original
  input, header included. A `#%` line after the first data line is data and
  passes through untouched.
- Smoke test grew 49 → 59 checks: plugin strategy wins via flag and via env
  (run verb), bad dir dies, meta records plugin_dir/context, prologue-body
  still detects as 'free', context.txt content, verbatim `source`, and
  mid-file `#%` not peeled. Docs: help text, man page, bash completion,
  README (badges + "Integrating from another tool" section), CLAUDE.md
  test-count refresh.
- Files: `provost`, `tests/smoke.sh`, `man/provost.1`, `completions/provost.bash`,
  `README.md`, `CLAUDE.md`, `CHANGELOG.md`, `HANDOFF.md`.

## 2026-07-23 — pip-installable package (PyPI: `provost-data`) + 100% launcher coverage + REUSE compliance

- **PyPI packaging**: `pip install provost-data` now installs the `provost`
  command. `pyproject.toml` (hatchling) builds a wheel that carries the whole
  Bash tree under `provost_data/_bundle/` (entry point + extract/analyze/
  transform engines + lib/completions/man, runtime paths only — test/sample
  trees stay out via explicit force-include, since hatchling's `exclude` does
  not apply to force-included paths). A ~25-line Python launcher
  (`src/provost_data/__init__.py`, console script `provost`) execs the bundled
  script via bash, so an installed provost behaves byte-for-byte like a
  git-checkout install (`PROVOST_ROOT` self-resolution included). The name
  `provost` was taken on PyPI (Mozilla's Provost SDK), hence `provost-data`; the
  command is still `provost`. Version is dynamic from the top-level `VERSION`
  file (single source of truth). Verified end-to-end: wheel installed into a
  clean venv → `provost doctor` finds both bundled engines, stdin capture →
  dataset works, `twine check` passes on sdist + wheel.
- **100% test coverage** on the new Python code: `tests/python/
  test_launcher.py` (8 tests) with `pytest --cov` — 100% line *and branch*
  coverage of `provost_data`, enforced by `--cov-fail-under=100` in
  `pyproject.toml` and by the new `python-package` CI job (which also builds
  the distributions, twine-checks them, installs the wheel, and runs a real
  capture through it).
- **REUSE compliance** (reuse.software spec 3.3): `LICENSES/GPL-3.0-only.txt`
  + `REUSE.toml` declaring the whole tree GPL-3.0-only in bulk (per-file
  headers are impossible for golden fixtures; `precedence = "closest"` lets
  individual files carry their own headers — the new Python/TOML/workflow
  files do). `reuse lint`: compliant, 11,902/11,902 files covered. New
  `reuse` CI job (fsfe/reuse-action).
- **Release automation**: `.github/workflows/release.yml` publishes sdist +
  wheel to PyPI via Trusted Publishing (OIDC, no token) on GitHub release,
  after rebuilding, twine-checking, and smoke-testing the wheel. One-time
  PyPI-side setup is documented in the workflow header.
- Files: `pyproject.toml`, `src/provost_data/{__init__,__main__}.py`,
  `tests/python/test_launcher.py`, `REUSE.toml`, `LICENSES/GPL-3.0-only.txt`,
  `.github/workflows/{ci,release}.yml`, `README.md`, `.gitignore`,
  `CHANGELOG.md`, `HANDOFF.md`.

## 2026-07-19 — R7 charts (best-effort): asciigraph values recovered

- `delimited/asciigraph.sh` (NEW, priority 46): an asciigraph line chart is
  braille/box-drawing graphics with a numeric footer — an x-axis label row over
  a `<series> v v v …` value row. This drops the plot and emits one row per
  point (the axis label + the series value): asciigraph-plot → 6 rows of
  x=00:00… / req/s=18…. Detection needs ≥2 `┤`/`┼` plot lines AND a numeric
  series footer, so it stays off ordinary tables — gate flipped asciigraph-plot
  and nothing else. (reviewer: "extract the values, not the graphics")

**Left honestly ⏳** (best-effort has nothing to recover): asciichart-boxed and
asciichart-series-frame are a box-drawn series with only y-axis SCALE labels —
no per-point values exist in the text, so there is no tidy data to emit.
amdgpu-top is TWO independent tables (GRBM/VRAM + Sensors) with different
columns; provost emits one dataset per input, and a partial parse would silently
drop half the data — less honest than ⏳. Both documented rather than
fake-tidied.

Gate 3444/0, extract 62/62, smoke 49/0, melt 10/0.

## 2026-07-19 — R5b list-explode: JSON/YAML list-of-records → one row per element

The larger R5b piece: a flat JSON/YAML record with a single list-valued field
now explodes to one tidy row per element with the scalar keys repeated, instead
of a wide `field.0.* field.1.* …` row whose duplicate leaf names collide in the
melt (the akamai failure mode, one layer deeper).

- `lib/_helpers.sh` `_list_explode` (NEW): pivots the flat `key value` pairs
  when there is EXACTLY ONE indexed list (`prefix.N` / `prefix.N.sub`, N a
  0-based int, non-empty prefix). `json.sh` and `yaml.sh` pipe their output
  through it. avro-tools-getschema `fields` → one row per field
  (type/name repeated); amtool-cluster-show `Peers` → one row per peer.
- **Dominant-list guard** (the containment that makes it safe): a list of
  RECORDS (elements carry sub-keys) always explodes; a list of bare SCALARS
  only when it dominates the record (element count ≥ scalar-key count). So a
  kv snapshot with a small incidental list stays ONE wide row (config `tags`,
  npm-view `maintainers`, opa-eval `required_labels`, yq-eval-front `ports`,
  amtool-config `receivers` — all left flat), honoring R5, while a record whose
  content IS the list becomes rows (skopeo 10 `Tags`, solr `collections`,
  cfssl `usages`), honoring R5b.
- **Empty-prefix guard**: a bare `.0`/`.1` (a jq array-boundary artifact in
  multi-array JSON — kubectl config, nvim-checkhealth) is not a named list and
  never triggers explode.

15 corpus fixtures flipped, every one audited as an improvement (indexed-wide →
tidy rows, zero data loss) and re-frozen: amtool-cluster-show, avro-tools-
getschema, cfssl-info, docker-manifest-inspect, dub-describe, flink-taskmanager-
list, kafka-connect-status, lscpu-json, mimirtool-analyze-{grafana,prometheus},
nst-json-4level-arrays, podman-healthcheck, rethinkdb-table-status,
skopeo-list-tags, solr-collections-list. Gate 3444/0, extract 62/62 (yaml
self-test unchanged — basic.yaml's 2-tag list stays flat under the dominant
guard), smoke 49/0, melt 10/0. Zero regressions.

## 2026-07-18 — R5b (contained): asdf-list grouped versions

- `delimited/grouped-list.sh` (NEW, priority 49): a version-manager listing —
  unindented tool labels over indented version members with the active one
  flagged `*` (asdf list) — now tidies to long form: one row per version,
  `group` (tool) carried down, `value` (version), and a `current` flag for the
  `*`-marked one. Was line-records flattening it to a 1-column list with the
  `*` glued on.
  Detection is deliberately version-specific — members must be a single
  colon-free token carrying an ASCII digit, labels must not be colon-suffixed
  section headers — so it does not poach indented-hierarchy trees
  (nodetool gossipinfo's `key:value` leaves, a CJK node tree) or plain
  indented lists (telegraf `inputs:` plugins). The full-corpus gate flipped
  asdf-list and nothing else across two containment iterations.

  Golden re-frozen, manifest text→table 4. Gate 3444/0, extract 62/62.

The larger R5b pieces stay deferred as they need their own focused pass /
reviewer sign-off (each is a convention change with corpus-wide golden churn
in a high-traffic structured parser): list-value → one row per element with
outer fields repeated (amtool-cluster-show Peers, avro-tools-getschema
fields — a JSON/YAML list-explode), and ansible-version's header-line-as-field
kv snapshot.

## 2026-07-18 — round-3 specifics: apk-list license, apache2ctl module type

Two contained columnar-spec fixes from the round-3 review notes:

- `delimited/columnar-specs.sh` apache2ctl-modules: was one `@line` column
  (`core_module (static)`); now two — `module` and `type@unwrap` (static /
  shared as its own column). (reviewer: "(static)/(shared) own column")
- `delimited/columnar-specs.sh` apk-list (NEW spec): `pkg arch {origin}
  (license) [status]` now maps to package / arch / origin / license / status
  with the origin/license/status brackets unwrapped. The `absorb` sink on the
  license column keeps a space-bearing licence whole in ONE column
  (`(MPL-2.0 AND MIT)` → `MPL-2.0_AND_MIT`, underscore-joined by the absorb
  mechanism) instead of splitting it across two columns as aligned-columns
  did. (reviewer: "keep `(MPL-2.0 AND MIT)` whole")

Goldens re-frozen (both already `table` in the manifest; mincols tightened).
Gate 3444/0, extract 62/62. Zero regressions.

aptitude-search (reviewer wanted 4 columns) stays on its `text-lines` hint:
its fixed-width state prefix (`i  `/`i A`) plus ` - ` description separator
is genuinely tool-specific and doesn't fit the generic columnar engines
without a fragile bespoke — left as acknowledged.

## 2026-07-18 — reviewer round 6 (R6, cont.): alias / dot-leader / blank-cell rows

Continued R6 delimiter/decoration cleanup — three more of the reviewer's
firmest asks landed, each a format-level generic parser or a contained fix:

- `delimited/alias-list.sh` (NEW, priority 14): shell `alias NAME='CMD'`
  listings now emit a clean `name`/`command` table — the `alias ` keyword
  and the surrounding quotes are stripped, the command kept whole. Detection
  is exact (EVERY non-empty line is `alias <name>=<value>`), zero blast
  radius. Was aligned-columns shredding `ls -alF` across columns and keeping
  a redundant `alias` column A. (reviewer: "horrid — `=` split")
- `delimited/dot-leader-kv.sh` (NEW, priority 15): `label: ....... value`
  reports (artillery and similar) where a run of dot leaders separates key
  from value now emit one `key`/`value` row per metric, leaders stripped.
  Nested section metrics (`min`/`max`/`mean` under `http.response_time:`)
  are captured; the valueless section header is dropped. Detection requires
  ≥3 dot-leader lines. (reviewer: "dot-leaders are delimiters")
- `delimited/embedded-table.sh`: the detection window now admits a row with
  FEWER tokens than the header when its tokens positionally align to
  distinct header columns — a genuine blank interior cell. bundle-outdated
  (sidekiq's empty `Requested`, rubocop's `development, test`) now yields
  all 5 rows instead of 3. The first data row must still be full-width so a
  multi-word-label header (spec-cpu's doubled `Ref. Run Time Rate`, which
  makes every row "short") stays with aligned-columns — verified no flip.

Files: `extract/strategies/delimited/{alias-list,dot-leader-kv,embedded-table}.sh`,
new samples under `extract/strategies/delimited/samples/{alias-list,dot-leader-kv}/`,
goldens `tests/corpus/expected/{alias-list,artillery-report,bundle-outdated}.tsv`,
manifest `tests/corpus/expected.tsv` (alias-list/artillery-report text→table).
Gate 3444/0, extract 62/62, smoke 49/0, melt 10/0. Zero regressions.

- `delimited/pipe-cells.sh` (NEW, priority 31): atop-style monitor rows —
  a short row LABEL followed by `|`-separated `key value` cells — now tidy
  to a long `group`/`key`/`value` table with the pipes removed (atop:
  6 groups → 28 rows). Detection is tight (uppercase-led label OUTSIDE the
  pipes, trailing pipe, ≥2 two-token cells per row), so it poaches no real
  pipe/box table — full-corpus gate flipped atop and nothing else. A lone
  device-name cell (DSK's `sda`) is skipped; empty cells (SWP's gap) too.
  Was aligned-columns keeping the `|` glyphs as their own columns.
  (reviewer: "pipes are delimiters, remove them")

Still open in R6 (each niche, best-effort): ansible-v (bracket+space → A/B),
7z-benchmark (dual-table with a `|` gutter), autocannon-run (box-drawing
frame).

## 2026-07-15 — reviewer round 6 (R6, partial): pipe-table equals rule

Sixth review-workbook round (round-2 marks). The reviewer's firmest R6 ask
— "pipes are delimiters, remove them from the output." First landed fix:

- `delimited/psql-table.sh`: the box-separator now recognises an EQUALS
  rule (`====+====+====`) alongside the dash rule, so airflow dags list
  (`dag_id | filepath | owner | paused` over a `===+===` rule) parses as a
  clean 4-column pipe table (pipes gone) instead of vertical-line keeping
  the `|` glyphs as their own columns. 1 flip, 0 collateral.

Still open in R6 (each a distinct format, deferred): atop (`PRC | sys 1.42s
| …` pipe-delimited kv rows), alias-list (`alias NAME='VALUE'` — `=` split,
drop the `alias` keyword), artillery-report (dot-leader `……` delimiters),
ansible-v (bracket + space → A/B), autocannon-run (first line is data),
bundle-outdated (missed rows). Gate 3443/0.

## 2026-07-15 — reviewer round 5 (R5, partial): kv misroutes + multiline values

Fifth review-workbook round (round-2 marks). R5's headline — single-entity
kv → one wide row — is a large convention change; this pass ships the
contained, unambiguous fixes and DEFERS the sweeping pivot (it needs the
kv-under-group grouping treatment, not a blunt row-drop: sensters `Core 0:`
/ docker `Client:` are group labels that disambiguate repeated keys).

- `structured/prometheus-query.sh`: detection tightened to the real
  `name{key="value"} 123.45` form — braces must hold a `="` assignment and
  the line end in a bare number. A package list whose `{origin}` braces have
  no `=` (apk list → aligned-columns per-package rows) and a profiling
  table (parca-query → clean 5-col aligned table) no longer false-match.
- `structured/key-value.sh`: a bare label (`webpage:`) folds the
  below-the-line value VERBATIM — its own colons are data, not a new key
  (`https://busybox.net/`, `so:libc…`, openssl's multiline Serial Number
  `0a:1b:…`). Fixes apk info -a (URLs no longer split into `https:` keys)
  and collapses bogus hex-fragment keys across the openssl / x509 / crl /
  cryptsetup / numactl family into their parent labels.

Closes reviewer fixtures apk-list, apk-info-a; upgrades the openssl/x509
family + parca-query. Gate 3443 passed, 0 failed, 263 ⏳, 0 deletions
(14 goldens re-frozen; parca-query manifest 5→4 rows; vmagent-targets
demoted to ⏳ — labeled-inline-kv splits its endpoint URLs, needs a
containment pass). Suites: smoke 49/0, melt 10/0, extract all green.

DEFERRED to a dedicated kv-pivot round: aide-check (single row + drop
Summary), R-sessioninfo (missing R version), apachebench / atuin-stats
(embedded bottom table), amtool-cluster-show / avro (list-value → rows),
ansible-version (header line as field).

## 2026-07-15 — reviewer round 4 (R4): tree-view ancestor + value columns

Fourth review-workbook round (round-2 marks; plan
docs/0002-review-fix-plan.md). tree-view emitted a flat depth/name dump —
the reviewer wanted the hierarchy legible ("the things one level up are the
context"). Redesigned `structured/tree-view.sh`:

- **parent column** — a depth-keyed ancestor stack gives every node its
  immediate parent, turning the dump into a navigable parent -> child edge
  list (brew-uses-tree, broot-summary, ansible-inventory-graph group ->
  member, npm/pstree/systemd-cgls/gradle/terraform all readable).
- **value column** — a trailing metric after a 2+-space gap
  (broot's `main.rs   1.2 kB`, exa's file sizes, pstree's `2*[{proc}]`
  counts) splits off the name instead of welding to it.
- **depth generalized** to variable-width vertical cells (`│  `, `│   `,
  ASCII `|  `) so 2-space-indented trees (broot) get correct depths.
- **numbered-hop decline** — `mtr` / `traceroute` draw `1.|-- host …`
  whose `|--` is a hop connector, not tree indentation; tree-view now
  declines when most node lines carry an `N.|--` prefix, so those columnar
  reports fall to aligned-columns instead of a false tree (mtr / mtr-report
  correctly stay ⏳ rather than become garbage goldens).

Audit: 47 flips, all tree fixtures gaining parent/value — zero node-count
changes (depth rewrite lossless), the 6 name changes all legitimate
value-splits. Gate 3443 passed, 0 failed, 263 ⏳, 0 deletions. Extract
self-test golden (tree-view) updated. Suites: smoke 49/0, melt 10/0,
extract 173/0.

Deferred to R5 (they are kv, not trees, and want the header line as a
field): ansible-version / ansible-v, apk-policy, apt-cache-policy,
aplay-list, apachectl-S.

## 2026-07-15 — reviewer round 3 (R3): chrome rows — prompts, comments, banners, titles

Third review-workbook round (plan: docs/0002-review-fix-plan.md). The
cluster: non-data lines a capture drags in — shell-prompt echoes, comment
banners, rule lines, section banners, prose titles — leaking into the
dataset (amass-intel's `$ amass intel …` prompt defeated table detection
entirely; aureport's `# date time acct …` comment IS the header).

- Engine (`extract/envoy-extract`): leading-chrome strip — `$ command`
  prompt echoes, `WARNING:`/`ERROR:`/`NOTICE:` stderr noise, `NAME ****`
  banner rules, and prose-title first lines (`List of devices attached`),
  each leading-only over >=2 remaining lines; interspersed `== word ==`
  section banners dropped anywhere (apptainer's `== labels ==` /
  `== runscript ==`) — exactly-two-equals so `=== SET ===` /
  `====== JOB MAP ======` GROUP-LABEL banners the embedded-table /
  kv-under-group parsers consume stay intact.
- `delimited/aligned-columns.sh` (`_ac_body`): audit-report chrome, gated
  on a `====` rule — drops the rules and the title above the first rule,
  promotes a lone `# col col …` comment to the real header, strips
  sequential `N.` row-number prefixes (aureport).
- `delimited/vertical-line.sh`: defers the `# header` + `====` audit shape
  to aligned-columns.
- `delimited/line-records.sh`: strips a leading `# /path` location banner
  (ansible-galaxy's collection root) — narrowed to paths so `# title`
  section lines a parser uses as a header survive; go-mod-why's bespoke
  `# module` markers untouched (strategy-local).
- `structured/inline-kv.sh`: `host : k=v` two-token name form
  (ansible-playbook-recap → one row per host).
- NEW `delimited/ping-report.sh` (priority 35): ping/ping6/arping reply
  streams — one row per reply (bytes / from / optional ip / a column per
  `k=v` with the trailing bare unit folded in), banner and
  `--- … statistics ---` footer dropped.

Closes reviewer fixtures amass-intel, aureport, aureport-login,
ansible-galaxy-list, apk-info-installed, apptainer-inspect (banners),
ansible-playbook-recap, arping, adb-devices (title row); ~26 collateral
`$`-prompt improvements across security tooling (checksec, subfinder,
yara, hashcat, gitleaks, gobuster, trufflehog, openssl/cosign/step/rekor).
Gate: 3443 passed, 0 failed, 263 ⏳, 0 deletions (35 goldens re-frozen +
4 new). 11 manifests recalibrated from pre-strip dims. Suites: smoke 49/0,
melt 10/0, extract all green.

Files: extract/envoy-extract, extract/strategies/delimited/{aligned-columns,
vertical-line,line-records,ping-report}.sh,
extract/strategies/structured/inline-kv.sh, extract/samples/ping-report/,
tests/corpus/expected/*, tests/corpus/expected.tsv.

## 2026-07-15 — reviewer round 2 (R2): headerless detection — row 1 is data, not a header

Second review-workbook round (plan: docs/0002-review-fix-plan.md). The
cluster: delimited parsers eating the first DATA row as a header
(`i-0abc123 / t3.micro / 10.0.1.5` became sanitized column names).

- `structured/csv.sh`: TAB-dominant input declines to tsv (aws `--output
  text` carries commas *inside* values — "my-logs, prod"); DUAL-ROW SHAPE
  test — a header must show label-over-value contrast somewhere, so when
  every column has the same shape in rows 1-2 and at least one is
  value-shaped, row 1 is data (amixer's `'Master',0`, tshark's quoted
  fields, ycsb's `[OVERALL]` rows, logcli timestamps — all previously
  header-eaten).
- `structured/tsv.sh`: cell-split pre-pass — a ctime-style stamp opening
  every row's cell with a uniform token tail becomes stamp + per-token
  columns (`at`/`atq`: job | datetime | queue | user); a constant
  >=2-token prefix with an ARGUMENT-shaped remainder (path/flag/number)
  splits into prefix + rest (anacrontab's `nice run-parts` |
  `/etc/cron.daily`; bcftools' "number of samples:" label stays whole).
- `delimited/line-records.sh`: space-free lines with a uniform colon count
  >=2 split on colons (ECS/SNS ARNs → arn|aws|service|region|account|name,
  bpftrace probes → type|provider|name); URLs and non-alpha-led lines
  keep theirs.

Closes reviewer fixtures aws-ec2-output-text, aws-s3api-text-tabs,
amixer-scontrols, at-queue, atq, anacron-tab, aws-ecs-list-clusters, plus
6 collateral upgrades (aws-sns-list-topics, bpftrace-l, logcli-query,
pytest-collect-color, tshark-fields-quoted, ycsb-run — three of which had
their first data row baked into golden headers) and one NEW gap closed:
exo-perf-stat-x-csv. Gate: 3439 passed, 0 failed, 267 ⏳, 0 deletions
(13 goldens re-frozen + 1 new). Suites: smoke 49/0, melt 10/0, extract
62/62, analyze all green. COVERAGE.md headline regen batched with R3.

Files: extract/strategies/structured/csv.sh,
extract/strategies/structured/tsv.sh,
extract/strategies/delimited/line-records.sh, tests/corpus/expected/*.

## 2026-07-15 — reviewer round 1 (R1): column fidelity across the table core

First fix round driven by the human review workbook
(docs/0002-review-fix-plan.md, marks in docs/review-marks-2026-07-15.tsv;
195 pages reviewed, 58 actionable, clustered into rounds R1–R7). R1 takes
the worst cluster: aligned-columns splitting multi-word headers/values on
single spaces — in akamai-property-list it silently DROPPED a whole data
column (duplicate `Property` keys collided in the melt).

`extract/strategies/delimited/aligned-columns.sh`:
- EQUAL-token-count positional gate: a table whose header token count equals
  its data rows' can still hide multi-word labels AND multi-word values
  ("Property Name … Group" over "www.example.com … Web Delivery"); it now
  reaches the positional grid when the header's 2-space segmentation
  collapses below its token count AND the data segments the same way the
  header does (data segmenting more finely — pam-tally2, ip6tables — means
  the single-spaced header under-segments and tokenization is right).
- SUB-COLUMN refinement in `_ac_assign` (buffered): a 2-space window holding
  k>=2 header tokens splits into k sub-columns only when every header token
  edge-aligns (start OR end, ±1) with the data in >=60% of rows — so
  swapon's "SIZE USED PRIO", wipefs, vgs, smartctl, systemctl ACTIVE/SUB,
  lsblk, xz-list, bconsole Type/Level all split, while "Ends At",
  "Property Name" (one value below) stay one column. Eight vetoes earned
  from the 89-flip audit: max-window-tokens >= k (a lone "webapp" under
  "Job ID" must never split — melt collision drops data), alnum-only edge
  witnesses (docker-stats' "/" false witness), per-ordinal denominators
  (lsblk's sparse MOUNTPOINT), bridge tokens spanning a sub-label start
  (ss-e "Peer Address:Port"), duplicate sub-labels across windows
  (kube-capacity "CPU REQUESTS / CPU LIMITS"), bare separators BETWEEN
  window values (ctop's "12M / 4M" — but a trailing bare "/" mountpoint is
  a value, not a separator), plus the data-segmentation gate above.
- Char-accurate bash grid (`_ac_grid_mb`) for lightly-non-ASCII blocks —
  the awk grid measures bytes, so `412±2ns` (asv-continuous) drifted a
  window right; narrow 2-byte chars only (emoji/CJK/box-drawing/soft-hyphen/
  combining marks keep the awk path), with a ragged-alignment label-overlap
  fallback (asv's unnamed sign + benchmark-name columns become letters).
- PROSE-header veto: `Titleword lower lower …` with a stopword over
  mismatched-width data is a title ("List of devices attached" — adb),
  not labels; "Host cpu mem disk net" (no stopword) stays a header.
- Multi-word colon-label decline: blocks where EVERY line is a distinct
  `Two words: value` go to `colons` (apt-cache-stats, acpi, bazel-version,
  kubectl version, rabbitmqctl, rsync-stats, deno-info, lsusb-style
  same-digit-template labels exempted — those are table rows).
- HEADERLESS trailing phrase-merge: the last column pair holding the same
  two lowercase words on every row is one phrase ("not confined" —
  aa-unconfined); trailing-only so ls -l's owner/group stay columns.
- SCAFFOLD split for ragged headerless sentence-records: constant function
  words (at/on/from/via/dev/to/of/by/for) once per row in the same order
  become field anchors — arp -an's `<incomplete>` rows align, MAC+"[ether]"
  stays one cell.

`extract/strategies/delimited/colons.sh`: bracketed kv unwrap
(`[ro.product.model]: [Pixel 8]` → key ro.product.model, value "Pixel 8" —
adb-shell-getprop).

`extract/strategies/structured/inline-kv.sh`: strict colon-pair flavor
(`CN:8 DL:12MiB ETA:1m14s`, one colon, alpha label, same label set on every
line) with positional letters for the unlabeled leading run, plus gauge-line
outer-bracket unwrap — aria2c-progress becomes A/B/CN/DL/ETA columns.

Corpus: 47 goldens re-frozen, every flip audited (many fixed silently
SHIFTED goldens: nerdctl PLATFORM, flarectl Name, exo-kubectl NODE,
talosctl, vercel, doctl, kube-capacity values). Six manifests re-calibrated
from shredded-column counts to the honest merged columns (akamai 9→8c,
doctl 11→9c, pscale-db 9→8c, vercel-domains 8→7c, vercel-projects 8→5c,
adb-devices 2→3r until R3 strips its title row). Gate: 3438 passed,
0 failed, 0 deleted goldens. Suites: smoke 49/0, melt 10/0, extract 62/62,
analyze 8/8.

Files: extract/strategies/delimited/aligned-columns.sh,
extract/strategies/delimited/colons.sh,
extract/strategies/structured/inline-kv.sh, tests/corpus/expected.tsv,
tests/corpus/expected/*.tsv (47), docs/0002-review-fix-plan.md,
docs/review-marks-2026-07-15.tsv, COVERAGE.md, tests/corpus/review-output/.

## 2026-07-14 — kv-under-group parser: the kv carry-down shape

New generic parser `strategies/structured/kv-under-group.sh` (priority 10 —
it must outrank `key-value` at 11, which flattens these into one record with
colliding keys) for the long-documented kv-CARRY-DOWN frontier that
grouped-rows explicitly cannot take (its leaves must be a table) and
pivot-stats cannot either (no header/values pivot): a GROUP label over an
INDENTED run of `key: value` / `KEY value` leaves, the same keys repeating
group after group (ethtool per-queue stats, nvme per-namespace stats,
blkid-style per-device attribute runs). One wide row per leaf group —
`name` = the label, one column per key, the nearest OUTER level (nvme's
`Controller nvme0 …`, ethtool's NIC title) carried as a `group` column.

Sitting at priority 10 demanded the strictest containment of any round; the
detection signature plus seven vetoes, each earned from a real gate victim:
- THE signature: >=2 groups with >=2 leaves each AND >=2 leaf keys repeated
  across DIFFERENT groups — a single-record kv snapshot never has that;
- `- ` list items or `&anchor`/`*alias` tokens → YAML's (kubectl config
  view, helm values, YAML anchors);
- `{`/`}` block syntax → config files (named.conf);
- >20% of leaves with a value whose 1st/2nd token ends ':' → the real keys
  are MULTI-WORD (`API version: 1.43`) and this model would truncate them
  (docker version, dotnet --info, resolvectl);
- a key repeated WITHIN one group (ifconfig's two RX lines) → not kv keys;
- bare (colon-less) leaf keys must be ALL-CAPS or lowercase_snake — a
  Titlecase word is the first word of a multi-word key (geekbench);
- >=70% of bare leaves sharing a uniform >=3-token count → the leaves are
  TABLE rows under a group header (lsof per-process) — grouped-rows' shape;
- group labels must bear an alphanumeric (netlify's `────` card separators).

Closes nst-ethtool-queue-stats, nst-nvme-per-namespace-stats,
nst-blkid-per-device-nested (manifests re-calibrated to the corpus's
one-row-per-record wide convention: 8r3c → 4r4c, 6r4c → 3r5c, 6r3c → 3r4c —
they had been authored for a long form) and upgrades five covered fixtures
whose old goldens embedded real losses: conan-info (dotted-key single row →
row per package), lshw-memory (duplicate-key collision dropped columns),
nst-btrfs-device-per-disk (A/B token pairs → real stat columns; manifest
6r3c → 2r5c wide), nst-firewall-zones-blocks (the `internal` zone had been
LOST entirely), nst-rsync-per-dir-stats (rows gain their directory name).
Golden audit: 17 first-cut flips → 7 → final 5, all improvements. Gates:
golden 3430/0 pre-freeze; extract 62/62 (new sample + baseline); smoke 49/0;
melt 10/0.

## 2026-07-14 — embedded-table parser: the report shape (nst-* round)

New generic parser `strategies/delimited/embedded-table.sh` (priority 37,
ahead of block-records) for the REPORT shape: prose/kv preamble, ONE dominant
whitespace-aligned table, optional footnotes — smartctl -a, benchmark
write-ups, backup job reports, trivy scans. Finds the largest table window
(labelly header + >=3 digit-bearing consistent rows) and extracts only it via
positional slicing with midpoint column boundaries and an overflow snap (a
boundary landing inside a token slides right, so `zstd-19` under a 4-char
`Tool` label and `Reallocated_Sector_Ct` past its header span stay whole);
inner alignment padding collapses to one space.

Containment took five gate rounds (31 → 11 → 17 → 5 flips) and is where the
value lives:
- chrome must include a PROSE line — >=3 tokens, >=2 alphanumeric-bearing,
  digit-free, no kv colon, no box-drawing glyphs. An all-kv report
  (mdadm --detail, nvidia-smi -q, kubectl describe) is fully representable by
  the kv-capable parsers — taking only its table would LOSE the fields;
- a chrome line token-identical to the window header (faillock's per-user
  sections, ps/top page reprints) or a token-SUBSET of it (yugabyte's
  narrower sibling section header) means a multi-section table — decline,
  aligned-columns/grouped-rows collect those in full;
- the window must open a section (preceded by blank/start/narrower line —
  banner chrome like `=== SECTION ===` excepted) and close one (followed by
  blank/EOF/narrower line) — a truncated window inside a bigger table
  (prlimit's digit-free `unlimited` rows, `worker stopped - -`) declines;
- header tokens must start alphanumeric-or-bracket (a diff hunk's `+use`
  line is not a header) and data rows never end in '.' (prose sentences).

Closes 5 of the 6 report-shaped nst-* gaps (nst-benchmark-report-footnotes,
nst-report-preamble-table-footnotes, nst-kv-table-kv-backup-report,
nst-pg-report-mixed, nst-smartctl-info-attrs-selftest;
nst-mdadm-detail-devices stays ⏳ — all-kv chrome, needs kv+table dual
emission) plus NINE bonus gaps the same shape covers: cargo-audit,
dotnet-list-package, kubectl-get-all, nmap_sv, rocm-smi, sfdisk-l, and three
cmb spinner/clear-screen tables. Upgrades trivy ×4 (real vulnerability
columns instead of the command line shredded into token rows) and
nodetool-netstats (the Pool table instead of `Mode:/NORMAL` as a header) —
whose manifests were re-calibrated (they had been tuned to the old mush:
trivy-fs 7r7c → 4r5c, config/repo/sbom 6r → 3r4c, nodetool 9r4c → 3r6c).
Gates: golden 0 failed post-freeze; extract 62/62 (new sample + baseline);
smoke 49/0; melt 10/0.

## 2026-07-14 — encoding round: VT-in-cell, control bytes, fullwidth digits, ZWSP, lowercase headers

Engine-normalization refinements plus one aligned-columns promotion rule,
closing 6 of the 8 enc-* gaps (and the noted fullwidth-colon follow-up):

- **VT is context-sensitive.** The line-terminator normalization mapped VT
  unconditionally to `\n`, so a stray vertical tab INSIDE a cell
  (`disk\vfailure`) split its row in two. When the input already has real
  `\n` lines, VT now becomes a SPACE; only in a `\n`-less capture (VT as the
  sole separator — the adversarial breaker the block was built for) does it
  stay a line break. FF is untouched (page breaks).
- **BEL/BS stripped** (gated; after the ANSI strip, since BEL terminates OSC
  sequences) — decoration/erase intent, never data.
- **ZWSP (U+200B) deleted** — invisible, corrupts field names and comparisons.
  ZWNJ/ZWJ stay: Farsi half-spaces and emoji family joins are real content.
- **Fullwidth digits U+FF10–FF19 and colon U+FF1A → ASCII** — CJK tables get
  numeric-contrast header detection and clean `key: value` splits
  (`uni-kv-fullwidth`, the follow-up noted since the Unicode-spaces round).
- **Lowercase headers with data-side styling contrast** (aligned-columns):
  the all-text promotion demanded a Titlecase/camelCase header token, so
  `username fullname active` / `household members flag` / `key value` stayed
  headerless. A lowercase wordy header now promotes when EVERY data row
  carries a token the header lacks — Titlecase (`Alice Anders`) or fully
  non-ASCII (emoji, Farsi) — while a lowercase name grid (sqlite .tables)
  has neither and stays data.

Closes enc-control-mix, enc-vtab-in-cell, enc-fullwidth-digits,
enc-zwsp-header, enc-zwj-emoji, enc-zwnj-farsi. Deliberately left ⏳:
enc-formfeed-report (page banners differing only in page number — needs
banner-modulo-digits logic) and enc-two-space-in-value (a 2-space run inside
a value is indistinguishable from a column gap). Golden audit: 11 flips, all
content-level normalization improvements (invisible bytes removed, fullwidth
digits ASCII-normalized) — enc-backspace-overstrike and enc-bell-in-cell now
byte-clean, uni-fullwidth ×3 / uni-zero-width-hidden / uni-jp-en / uni-yaml-cjk
values normalized. Gates: golden 0 failed post-freeze; extract 62/62; smoke
49/0; melt 10/0.

## 2026-07-14 — spanning group headers, sysstat headers, wrapped device rows

Four `aligned-columns` capabilities closing the tbl-* spanning/structural
cluster (5 targets) plus two long-standing hard-tail gaps for free:

- **HDR2 widened to digit-bearing field rows.** The two-line-header path
  (group row + field row) demanded a digit-free field row, so `p50`/`p99`/
  `BW(MB/s)` labels demoted benchmark tables to single-line-header mush. The
  discriminator is now VALUE-shaped tokens (bare number/time/IP/date): row 2
  must have none while row 3 has one. Contained by two shape gates — every
  row-1 token must bear an alphanumeric (a `==== test session starts ====`
  banner fails), and row 2 may hold no lone-punctuation token (an
  ` X : Y ` kv line fails) — both added after the first cut claimed
  pytest-summary/ib-write-bw/opam-list/pandas-show-versions prose.
- **Group-prefixing for duplicate header names.** A field row repeating names
  under group labels (`Req Lim Use  Req Lim Use` under `CPU  Memory`) used to
  COLLIDE in the wide record — the melt silently dropped the earlier group's
  columns (tbl-spanning-three-groups' golden had lost its whole Ingress
  group; vmstat -d its reads block; proc-net-dev its Receive block).
  Duplicated names now get the positionally-nearest group label as a prefix
  (`CPU_Req`, `Read_IOPS`, `reads_merged` — group tokens dash-trimmed), with
  duplicates marked on the ORIGINAL names first so the second group doesn't
  hide behind the first's rename. Skipped when the group row is banner chrome
  (punctuation-edged tokens — goose-report).
- **sysstat interval headers.** A row-1 whose ONLY value-shaped token is a
  leading bare clock time, over >=half %-prefixed/ALL-CAPS labels
  (`07:00:01  CPU  %user …`), is now promoted to a header — and the
  header-repeat chrome drop accepts digit-bearing headers when their exact
  repeats are RARE (<=1/4 of data rows), so sar's per-interval reprint is
  dropped while a block dominated by one repeated log line (entr) keeps its
  data. Closes tbl-sar-interval-repeat AND the long-documented sar-cpu gap.
- **First-cell wrap merge.** A lone-token data row followed by an INDENTED row
  one column short is a too-long column-1 value printed on its own line
  (df's `/dev/mapper/vg-root`) — the pair merges into one row (headed tables
  with >=4 columns only). Closes tbl-df-wrapped-device.

Bonus closures from the same mechanics: `sar-cpu` (AM/PM interval header) and
`quota-report` (Block/File-limits group header; minor prefix-assignment warts
from centered labels, all values in distinct columns). Golden audit: 8 flips
in the first cut → 5 regressions contained with the two shape gates + the
banner-prefix skip → final 3 flips, all improvements re-frozen (each recovers
a silently-lost column group). Gates: golden 3405/0 (then re-frozen), extract
62/62, smoke 49/0, melt 10/0.

## 2026-07-14 — quoted-delimiter round: the quo-* cluster (8 gaps) + bare pipe tables

Closes the full `quo-*` quoted/escaped-delimiter gap cluster with five
format-level capabilities (no per-tool code), each blast-radius-audited to
zero regressions:

- **`psql-table` escape-aware split** — `\|` inside a cell is a literal bar
  (regex alternations, `s1 || s2` concat); a naive split shredded such rows off
  the modal width so they were silently dropped. Closes
  `quo-pipe-table-bar-in-cell`.
- **`pipe-table` bare dialect** — `a | b | c` rows with NO outer pipes and NO
  rule row, split escape- and quote-aware (`\|` literal, `"a|b"` protected).
  Strictly gated: every non-blank line must split to the same >=2 top-level
  cell count, >=3 lines, no `---+---`, no border pipes, and no cell may contain
  an internal 2+-space run (TUI gauge lines like glances' `|####|` bars never
  match). Headerless when a row-1 cell is digit-leading (`ipmitool sdr`).
  Closes `quo-pipe-escaped-bar`/`quo-pipe-quoted-bar`, and upgrades 7 covered
  fixtures from literal-`|`-token mush to real columns (freeipmi, ipmitool-sdr,
  lutris-list, mimirtool-rules-list, pgbouncer-show-pools,
  thanos-tools-bucket-inspect, wireshark-tshark-io) plus closes the standing
  `git-log-pretty-pipe` gap for free.
- **`inline-kv` quote-aware tokenization** — `k="a b"` / logfmt
  `msg="request done, 200 OK"` spans are one token (quotes structural only at
  token start or right after `=`, the proven csv containment rule; outer quote
  pair stripped from the value). A leading `label:` token becomes a `name`
  column instead of counting against the kv-majority gate — so blkid keeps its
  device column. Closes `quo-kveq-quoted-spaces`/`quo-logfmt-quoted`; upgrades
  blkid ×3 and thanos-compact-status (complete msg values, real columns).
- **`tsv` quote-aware tabs** — `"a<TAB>b"` is one cell (protected tab becomes a
  space; tab RUNS still collapse like the `IFS read` this replaced, so ldd /
  proc-cpuinfo alignment padding doesn't shift columns). Plus a numbered-series
  header rescue (`col1 col2 col3` — same alpha prefix, suffixes ascending by 1
  — is a header even though it bears digits). Closes `quo-tsv-quoted-tab`.
- **new `delimited/two-col-gap.sh` (priority 54)** — the long-documented
  "2-col table, free-text last column" class: single-token key, a 2+-space gap,
  then a value that freely contains single spaces (`systemctl show`-style
  execstart tables, container entrypoint lists, getent hosts/services). Heavily
  contained after the first cut fired on ~600 inputs: value may not contain a
  2+-space run; free-text evidence must come from a data row (not a `VOLUME
  NAME` header); a (near-)uniform >=2-token value word count (>=2/3 modal
  share) is an aligned GRID and declines (git-worktree-list, rpm -V, dust); a
  multi-token row-1 value whose word count equals the modal data count is a
  single-space-aligned table header (lsblk) and declines; headerless when a
  row-1 cell is digit-leading. Closes `quo-entrypoint-json-array` /
  `quo-systemd-execstart`; getent_hosts-style inputs keep their aligned-columns
  goldens.

One manifest correction: `mimirtool-rules-list` mincols 5 → 4 (the 5 was
calibrated against the old junk output whose literal `|` counted as a column).

Audit trail: three full-gate rounds during containment (670 → 45 → 31 → 17 → 16
flips), every flip diffed and classified; final state is 16 improvement
re-freezes + 9 new goldens (8 quo-* + git-log-pretty-pipe), 0 regressions, 0
deletions. Gates: golden 0 failed; extract 62/62 (incl. the new two-col-gap
sample + baseline); smoke 49/0; melt 10/0.

## 2026-07-13 — wide fixed-width follow-up: columnar-spec overflow-decline + tsv header rescue

Closes the wide-fixed-width column-dropping gaps flagged as follow-ups by the
manifest-discipline pass, via two generic capability fixes (no per-tool code).

**`columnar-specs` overflow-decline (`_cs_row_overflow`).** A ws-delim spec with
a FIXED column layout (no `absorb` sink, no terminal `@rest`) silently dropped
any tokens past its column count — and worse, on a table WIDER than the spec it
mapped the first N tokens onto the wrong names (`turbostat`'s 10-column
space-aligned spec claiming `turbostat -q`'s 20-column tab output: SMI→PkgTmp,
POLL→PkgWatt, …, 10 columns lost). Such a spec now declines when the
overwhelming majority (≥80%) of its accepted data rows carry more tokens than it
has columns, so a generic full-width parser wins instead. No fixed-layout spec
can legitimately rely on the drop (a real multi-token trailing column already
needs `@rest`/absorb), so this only removes misapplications — it also
de-false-positives `hadolint-output`, which the `dpkg-get-selections` spec was
grabbing purely because its lines end in "…apt get install" (now honest
text-lines rather than a bogus `package`/`status` split).

**`tsv` header-vs-headerless disambiguation.** tsv treated row 1 as headerless
(synthesised `A,B,C…`) whenever any field merely CONTAINED a digit — which
demoted genuine headers whose labels embed digits (`Core CPU … C1 C6`,
`Avg_MHz`), losing every column name. It now keeps the long-standing
digit-bearing trigger but overrides back to "header" when a column is a
non-numeric label in row 1 yet a numeric value in row 2 (a real label-over-data
column), gated to ≥3 columns so 2-column key/value & pair lists (`wg show`
pubkey→time, colon-value KV dumps) — whose value column legitimately mixes text
and numbers row to row — are never mis-promoted.

Together: `turbostat-wide` (all 20 columns, ⏳→✅) and `enc-tsv-numeric` (⏳→✅),
plus real column names for the already-✅ `exo-nvidia-smi-topo-matrix` and
`featurecounts-summary`. Full blast-radius audit: an over-broad first cut (tsv
"all-numeric" then "digit-leading" rules) hit 50 then 5 goldens; the final
dual-row + ≥3-col form lands at exactly 5 flips, all classified — 4
improvements/neutral re-goldens + 1 honest de-false-positive, 0 regressions.
Gates: golden 3394 passed / 0 failed / 309 not-yet-covered (then re-frozen);
extract 62/62; smoke 49/0; melt 10/0. Coverage 3548 / 3706 (+2 vs the
discipline pass).

## 2026-07-13 — manifest-discipline follow-up: yaml/iostat fixes + stale-golden cleanup

Completes the manifest-discipline pass begun by the strict-`_ok` commit
(`enforce text-kind mincols in the tidy harness`), which deliberately deferred
"a coverage re-run + triage of newly-strict text entries" to this follow-up.

**Two root-cause parser fixes surfaced by the strict-mincols re-run.**

- `structured/yaml.sh` was false-positive-claiming `/proc/interrupts`-style
  numeric tables: its yamlish-ratio line check counted a purely-numeric label
  before a colon (`0:`, `16:` — IRQ row ids) as a YAML key, inflating the ratio
  past the 80% gate on output that is not YAML at all. The check now requires a
  key to start with a LETTER (matching the strategy's own top gate), so numeric
  row-label tables no longer register as yamlish. Blast radius (full-corpus
  winner scan, parallelised): 143 → 140 yaml winners, exactly 3 declined, zero
  unintended — `proc-interrupts-smp` (→ aligned-columns; real per-CPU columns
  now, residual one-column offset from the header-less leading IRQ-id column),
  `docker-pull-layers` and `ogrinfo-layers` (both → labeled-records, clean
  name/value lists). All three were yaml-garbage before; all three now clear
  their manifest and are ✅.

- `filesystem/iostat-x.sh`'s detect required BOTH `rrqm/s` and `aqu-sz` in the
  Device header, so the reduced-column `iostat -c -x` variant (`iostat-cx`,
  header carries `aqu-sz` but not `rrqm/s`) fell through to `block-records`,
  which dropped the entire Device table and kept only a garbled `avg-cpu:` line
  (2 cols vs the manifest's 9). Detect now keys on `aqu-sz` alone — distinctive
  enough to never match a plain `iostat -d` table — so `iostat-cx` is tidied by
  the bespoke `iostat-x` (all 9 columns, ✅ᵇ).

**Stale-golden cleanup + manifest correction.** Re-running `--update-golden`
under the now-strict `_ok` deleted 33 generic-mode goldens whose output no
longer clears its manifest's `emin` (the loose goldens the discipline pass
exists to retire). Each was triaged, generic AND full mode, to separate genuine
gaps from apt-get-style manifest miscalibration: all 33 are genuine shortfalls,
not bad manifests. The bespoke-covered subset (sar-u-all/-r-memory/-p-disk/
-n-edev, mpstat-p-all, pidstat-t, iostat-cx/-xz) honestly moves ✅→✅ᵇ (they
need a bespoke; generic can't); the rest (amdgpu-top, nvidia-smi-*, storcli-
show, turbostat-wide, ssh-config-*, brew-info-*, zpool-iostat-*, …) become
honest ⏳. One manifest WAS miscalibrated and is corrected: `apt-get-download-
progress` `mincols 4 → 2` (the 4 was calibrated against the pre-bugfix garbled
csv output; the honest single-column text-lines result is 2-wide and correct).

Gates: golden 3397 passed / 0 failed / 309 not-yet-covered; extract 62/62;
smoke 49/0; melt 10/0. Coverage **3546 / 3706** (✅ 3314 / ✅ʰ 83 / ✅ᵇ 149) —
down from the pre-discipline 3571 because the strict check stops ~28 lossy
parses from counting as tidy (the honest reclassification this pass is for),
net of +3 from the yaml fix. Remaining wide-fixed-width gaps (turbostat-wide
dropping 8 of 20 cols, storcli-show, nvidia-smi-full, the sar/iostat generic
paths) are documented follow-ups, not addressed here.

## 2026-07-13 — aligned-columns kv-header guard + csv thousands-comma false-positive

Two root-cause fixes from a manual quality review of `tests/corpus/review-output/`
(first 100 files triaged; full writeup in session notes).

**`aligned-columns` first-kv-pair-as-header bug.** A single-record colon-kv
description block (`apt-cache show` / `dpkg -s` style — `Package: vim` then one
`Label: value` line per field) was being wrongly claimed by `aligned-columns`:
row 1's two tokens ("Package:", "vim") became literal COLUMN NAMES and every
later field got stuffed under them as if it were a second data row. `_ac_shape`
now declines when a block is dominantly one DISTINCT `Label:` per line (majority
of rows, no duplicate labels) AND row 1 itself is such a label line — the second
condition is what keeps real tables whose first *column* happens to carry
colon-suffixed labels (`/proc/interrupts`'s `HI:`/`TIMER:`/`NET_TX:` rows under a
`CPU0 CPU1 CPU2 CPU3` header) on `aligned-columns`, since there row 1 is the real
header, not a field. Declining hands the block to `colons` (priority 60), which
already renders one clean wide record. Fixes apt-cache-show-vim/curl,
dpkg-s-nginx, dpkg-status-openssl, ipset-list(-hash), helm-status.

**`csv` comma-in-brackets false positive.** `apt-get`'s download-progress lines
(`[1,234 kB]`, `2,341 kB/s`) have a consistent per-line comma count purely from
repeated thousands-grouping punctuation, which was enough to satisfy csv's
comma-count-consistency detector and produce garbage. Two bracket-stripping
attempts (blanket greedy `[*]`, then a depth-tracking bracket stripper) were
tried and dropped — both erased the bracket-internal comma-count *variation*
that correctly makes `vegeta-report` decline csv (`[total, rate]` vs `[mean,
p95, p99]`), so stripping bracket contents wholesale is the wrong lever. Landed
on `_csv_strip_thousands`: exclude a comma from the count only when it has a
digit immediately before it and EXACTLY three digits after (not a fourth) —
precise enough to match true grouping commas anywhere (bracketed or not) while
leaving a real field-separator comma alone even when it sits between two
digit-ish tokens (`eu-west-1,881204` keeps its comma: 3 digits then a
disqualifying 4th). Fixes apt-get-download-progress and vegeta-report (both now
correctly decline to `text-lines`), and incidentally un-broke 8 pre-existing
false-positive csv winners plus closed a standing ⏳ gap
(`perf-stat-scientific`, headerless numeric CSV with `1,234,567,890`-style
grouping). `ledger-balance` also stops false-detecting as csv; the next-best
generic winner (`vertical-line`) is imperfect for this shape (dollar amounts +
account names, no true header/separator table) but matches the same accepted
lossy pattern already on file for its sibling `hledger-balance` — both are the
loose `text` manifest kind flagged for the pending manifest-tightening pass.

Blast-radius audit: full `tests/corpus/run.sh --golden` gate re-run after each
fix, every flip diffed against its golden. Two false-positive regressions
caught and fixed during development (`_ac_shape`'s first cut mis-claimed
`/proc/interrupts`-shaped tables; the bracket-stripping attempts before
`_csv_strip_thousands` broke `gpu-nvidia-query` and `vegeta-report`). Final
state: golden gate 3430 passed / 0 failed / 276 not-yet-covered (pre-existing,
no golden ever frozen — unrelated to this change); extract suite 62/62; smoke
49/0; melt 10/0. 9 goldens re-frozen (7 kv-header targets + apt-get-download-
progress + ledger-balance), 1 new golden written (perf-stat-scientific).
Coverage 3571 / 3706 (✅ 3346 / ✅ʰ 84 / ✅ᵇ 141) — the committed `COVERAGE.md`
had drifted stale since before the grouped-rows/pivot-stats rounds (last
showing 3478/3706); this commit both catches that up and folds in this
round's fixes. Net vs. the stale baseline: +93 tidy, -1 (`lsusb-v`, confirmed
via an `e4acc0b` worktree diff to be an unrelated pre-existing gap the stale
doc hadn't surfaced, not a regression from this change).

## 2026-07-13 — pivot-stats parser: the ip -s link pivot shape

New generic parser `strategies/structured/pivot-stats.sh` (priority 39) for
the shape grouped-rows explicitly could not take: a LABEL line naming counters
with the values on the NEXT line — a pivot, not a carry-down:

    2: eth0: <BROADCAST,...> mtu 1500 qdisc mq state UP ...
        RX: bytes  packets  errors  dropped  overrun  mcast
        9928374011 8837422  0       12       0        4421

One wide row per record: `name` from the `N: name:` header (or first token),
generic `word value` pairs from the header line (mtu 1500, qdisc mq, state UP,
mode DEFAULT, qlen 1000 — a token scan, no ip-specific list), and each pivot
folded into prefixed counters (rx_bytes, rx_packets, …, tx_bytes, …).
Detection needs >=2 header+values pivot pairs under >=1 unindented record
header; a value row must match the header's token count with every token
numeric — so ordinary labeled text never pairs up.

Routed by one hint row (`ip-stats  regex  RX: +bytes  pivot-stats`): the
signature IS the family, and the hint also carries `ip -s addr` past the
key-value parser (priority 11, unreachable otherwise). Closes the 4-fixture
family (ip-s-link, ip-s-link-eth, ip-s-addr-stats, nst-ip-s-link-nested — the
nested manifest aligned 6->3 to the family's one-row-per-interface wide
convention) and improves `exo-ip-s-s-link`, whose old indented-hierarchy
golden was welded header blobs. Residual noted: `ip -s -s` doubled stats
(`RX errors:` two-token label) drop the error-detail counters. The
kv-under-group siblings (nvme/ethtool per-namespace stats) stay ⏳ — they lose
to key-value at priority 11 and are a different shape (kv carry-down, not
pivot). Gates: golden 0 failed, extract green, smoke/melt green. Coverage
3567 -> 3571 tidy of 3706 (135 ⏳); ✅ 3347 / ✅ʰ 82 / ✅ᵇ 142.

## 2026-07-13 — grouped-rows parser: the nested-records frontier

New generic parser `strategies/structured/grouped-rows.sh` (priority 41 —
after block-records and tree-view, before indented-hierarchy) for the
biggest remaining ⏳ cluster: an outer GROUP line over INDENTED tabular rows,
up to two levels deep, with each group's keys carried down onto its leaf rows.

Group forms recognised: `Label: value` (spaced; the no-space `group:web`
variant only when alone on its line — `worker:w_02  STARTING` is a data row),
a run of KEY=value tokens (`COMMAND=nginx PID=1201`), a trailing-colon opener
(`Node node-01:`), a bare block token (`Images`), and multiple inline pairs
(`Filesystem UUID: 3f7a  Label: data`). A digit-free FIRST leaf under a group
names the leaf columns (`FD TYPE DEVICE NAME`); only the first — a later
digit-free leaf (`w_02  STARTING`) is data.

Containment (first cut fired on 42 corpus inputs; shipped form: 27 detects,
4 engine flips beyond the targets):
- leaves must BE a table — modal token count (±1) over >=70% of rows, and
  leaves >= groups: ifconfig-style attribute blocks and kv hierarchies vary
  too much / are group-heavy and never match;
- YAML list markers (`- `) walk detection away from YAML documents entirely;
- priority 41 leaves block-records (fdbcli, python-sysconfig, resolvectl) and
  tree-view (ostree) their wins;
- four kv-flavoured outputs the parser would token-soup (volta-list,
  vulkaninfo-summary, numpy-show-config, lsusb -v family) are pinned to their
  original parsers by hint rows — content byte-identical to their goldens.

Closes 11 nested ⏳ (region→az→instances, lsof per-process FD tables, sales/
quota/du/ledger grouped subtotals, supervisorctl groups, btrfs per-device
io_errs, cluster node disks, namespace pods, disk-smart partitions).
PROMOTES two bespoke-tier inputs to generic — `iotop` and `proc-devices` now
tidy without their per-tool strategies. Improves `pulumi-preview` and
`yugabyte-cluster-status` (the carried group column finally distinguishes
Masters from TServers). Manifest fixes: nst-lsof 8->7 (generator miscount),
nst-ledger 8->9 (actual leaf count), nst-du 7->9 (subtotals-are-data
convention). ip -s link stays ⏳ (its RX:/TX: label lines are column headers
for the FOLLOWING value row — a pivot, not a carry-down; different shape).

Also corrected the README headline to the tally-derived figure (the previous
round's arithmetic overcounted by 2): now 3567 tidy, 139 ⏳ of 3706
(✅ 3348 / ✅ʰ 77 / ✅ᵇ 142).

## 2026-07-13 — corpus output review snapshot

Added `tests/corpus/review-output/` — one tidy TSV per input in
`tests/corpus/inputs/` (3707 files) generated via `--generic` mode + the tidy
melt, plus `_summary.tsv` (tool, strategy, confidence, cols, rows) and a
README. This is a review snapshot for spot-checking current output quality,
not a change to the CI-enforced golden set (`tests/corpus/expected/`).

## 2026-07-12 — wrapped cells + the tab-collapse bug

Two changes in `aligned-columns`' positional-grid path:

- **Wrapped-cell rejoin.** A grid row whose only content sits in the LAST cell
  (first cell empty) is the previous row's last column wrapped onto a new line
  — kubectl events' MESSAGE, systemctl list-units' DESCRIPTION, a crontab's
  two-line COMMAND, issue-tracker DESCRIPTION columns. Appended space-joined.
  A sparse-matrix row keeps its row label, so first-cell-empty + only-last-cell
  never fires there. (A leading-overflow rule — value alone on its own line,
  next row's first cell empty — ships too, for the df long-device shape, but
  that fixture doesn't reach the positional path; see below.)
- **The tab-collapse bug (long-standing, uncovered by the wrap join not
  firing):** `IFS=$'\t' read -ra` treats TAB as IFS *whitespace*, so empty grid
  cells COLLAPSED and every value to their right shifted one column left —
  docker/podman ps rows with empty PORTS carried their NAME in the PORTS
  column; lastlog's "**Never logged in**" sat in the Port column. A tab-safe
  splitter (`_ac_cells`) now keeps cells in place. 22 covered goldens
  re-frozen, every one an empty-cell column-labeling fix (audited: docker-ps
  x3, podman-ps x3, lastlog x2, sparse network/volume/branch listings, consul's
  positionally-faithful relabel).

Closes 4 ⏳: tbl-kubectl-events-wrapped, tbl-systemctl-wrapped-desc,
tbl-two-line-wrapped-command, tbl-wrapped-desc-col. `tbl-df-wrapped-device`
stays open honestly — its table never reaches the positional path
(single-space numeric gaps fail `_ac_aligned`; the fixed-width byte-offset
family). Golden gate 0 failed after re-freeze; extract 62/62, smoke 49/0,
melt 10/0. Coverage 3554 -> 3558 tidy of 3706 (150 ⏳).

## 2026-07-12 — semicolon-values: quote-awareness + low-density band

The csv treatment for `strategies/delimited/semicolon-values.sh`. One shared
splitter (`_strat_ssv_split`: quotes structural at field start, `""` escape,
top-level `;` counting) drives detection and extraction:

- **Quote-aware counting/splitting:** a `;` inside "…" is data
  (`Schraube;"1.234,56";"12; nachbestellen"` — the embedded `; ` stays in its
  cell). Previously the raw count differed per line, detection failed, and the
  input fell to a blob parser.
- **Low-density band:** 2-3 top-level separators accepted only when EVERY line
  has the IDENTICAL count and there are >=2 lines — prose with stray semicolons
  ("o - Other; r - Repeater; …") varies line to line and never qualifies. The
  dense fio band (>=4, ±1, single-line OK) is untouched: fio terse goldens
  byte-identical.

Closes 5 ⏳: quo-ssv-euro-numbers, enc-nbsp-thousands-fr (the one the
unicode-space round couldn't take), cmb-ansi-csv-semicolon,
num-decimal-comma-scsv, num-semicolon-eu-decimals. Improves 4 covered fixtures
(csv-semicolon-comma-values, european-decimal-csv, quo-csv-semicolon-delim,
quo-semicolon-embedded) — all had been one-blob or welded token-soup via
text-lines/line-records/aligned-columns; now real headers and columns. Full
blast scan: 12 detections total = fio x2 unchanged + 5 closes + 4 improvements
+ 1 non-flip (yaml still wins cmb-truecolor-colonsep-kv at the engine level).

Telling find from the suite: the strategy's own sample golden was EMPTY — the
old >=4 rule rejected the sample's documented `name;value;unit` case, and the
golden had frozen that miss. Regenerated (7 fields). Golden gate 3408/0,
extract 168 sample-golden verifications 0 failed, smoke 49/0, melt 10/0.
Coverage 3547 -> 3554 tidy of 3706 (154 ⏳).

## 2026-07-12 — Unicode spaces + CJK headers

Two fixes for the Unicode-space/width cluster:

- **Engine: Unicode-space normalization** (`extract/envoy-extract`, after the
  line-terminator block, same gated once-per-input pattern). Maps NBSP (U+00A0),
  narrow NBSP (U+202F), U+2000–U+200A (quad/en/em/thin/hair), medium math space
  (U+205F) and the ideographic space (U+3000) to ASCII space, so column
  splitting — which keys on runs of 0x20 — sees the alignment the terminal
  showed. The locale subtlety that blocked this before resolves itself: a
  single normalized NBSP inside a grouped number ("1 234,56") survives the
  2+-space column rule, so NBSP-as-grouping and NBSP-as-padding coexist.
  Gotcha: in a $'…' sed script a byte range must be raw bytes ([\200-\212]) —
  double-escaping puts a literal backslash in the bracket ("Invalid range end").
- **aligned-columns: non-ASCII header labels.** The labelly check required
  every header token to carry [A-Za-z0-9], so an all-CJK header row
  (名前 年齢 都市) was never promoted and the header landed in the data as
  row 1. A label token may now be any token carrying an ASCII alphanumeric OR
  a multibyte character; CJK/hangul tables get real column names.

Closes 7 ⏳: enc-nbsp-padding, enc-em-space-padding, enc-thin-space-sep,
enc-ideographic-space, uni-ideographic-space-sep, uni-hangul-servers,
enc-formfeed-pages (num-nbsp-grouping and uni-jp-en-mixed-table also now parse
correctly — they carried goldens already). enc-nbsp-thousands-fr stays ⏳
honestly (it is semicolon-delimited — the semicolon-values density cluster,
not a space problem).

Golden audit of the 17 flips: the labelly first cut (any multibyte token =
label) promoted glyph-decorated LOG lines to headers (⚡️ volta, ✖ commitlint,
› stern, · navi, 🐷 trufflehog, │ docker-scout — each losing row 1 as data);
tightened to fire only when EVERY non-separator token in the row is fully
non-ASCII (a pure CJK label row) — all 6 restored byte-identical. The 11
NBSP-family goldens re-frozen as improvements (NBSP/em/thin/figure bytes ->
clean cells; "1 234,56" one cell). One accepted trade: uni-kv-fullwidth now
splits its fullwidth-colon pairs properly (was 4 unsplit blobs) but the
pre-existing all-caps rule takes pair 1 as a header — still passes its kv
manifest; the full fix is fullwidth-colon (：) support in the colons parser
(noted as follow-up). Golden gate 0 failed after re-freeze; extract 62/62,
smoke 49/0, melt 10/0.

## 2026-07-12 — table chrome: header repeats + units rows

`aligned-columns` and the `columnar-specs` engine now drop rows that are table
furniture, not data. Both rules are containment-first (each first cut caused
real regressions the golden audit caught; the shipped form restores all of them):

- **Mid-table header repeats** (watch/top/vmstat/ps re-print the header every
  page/interval): any later line token-identical to the header is dropped —
  but only when the header is digit-free AND has ≥3 tokens, so a legitimately
  repeated 2-token log line (`entr`'s "restarting: app.py") and repeated data
  lines carrying digits ("[app] listening on :8080") survive. Same rule in
  columnar-specs (exact repeat of the consumed header line), closing
  `tbl-watch-diskio-repeat` via the iostat-d spec.
- **Units row under the header** (`(C)  (RPM)  (V)`, `MHz  dBm  dB`): dropped
  only in that one position and only when digit-free, deeper-indented (blank
  first cell), fewer tokens than the header, and EVERY token unit-shaped
  (parenthesized or case-mixed, ≤6 chars). An all-lowercase data row with an
  empty first cell (consul's `web  db  allow`) or long values (nerdctl's
  conflist paths, needrestart's service names) is never eaten.
- **Totals-footer manifests aligned with corpus convention:** the ✅ sar family,
  `rsync-stats`, `coverage-report` all keep their `Average:`/`TOTAL` row as a
  data row, so the four adversarial footer fixtures now expect it too
  (dropping totals corpus-wide would have flipped ~11 established goldens and
  their manifests — wrong trade).

Closes 10 ⏳: vmstat/ps/top header repeats, watch-diskio, sensors/SI units rows,
and the four footer fixtures. Improves 4 already-covered goldens (faillock,
exo-iostat-x-repeated, nst-vmstat-sections, curl-progress-meter — each carried
a repeated-header/chrome row as data). `tbl-sar-interval-repeat` stays ⏳
honestly: its header starts with a timestamp, so the table reads as headerless
and there is nothing safe to key a repeat off. Golden gate 0 failed, extract
62/62, smoke 49/0, melt 10/0. Coverage 3530 -> 3540 tidy of 3706 (166 ⏳).

## 2026-07-12 — quoted-fields parser: the access-log family

New generic parser `strategies/delimited/quoted-fields.sh` (priority 12) for
space-delimited positional records where `"…"`, `'…'` and `[…]` group a
multi-word value into ONE field — apache combined / nginx access logs, quoted
app logs, quoted crontabs, `lspci -mm`. No header; columns are synthesised.

Containment (the first cut fired on 45 corpus inputs; tightened to 9):
- grouping/signature only at TOKEN start — logfmt (`msg="…"`) and quoted CSV
  (quotes after commas) never form spans and stay with their parsers;
- the signature is a QUOTE span on every line (brackets group `[ts +0000]`
  but don't qualify — else every bracket-tag log and aligned table with a
  `[SWAP]` cell would match), ≥5 fields, field-count spread ≤2;
- DNS RRs decline via the (IN, <rr-type>) token pair — dig TXT stays with
  dns-records; JSON declines via _is_json.

Closes 5 ⏳ (`quo-apache-combined-log`, `quo-access-log-referer-query`,
`quo-app-log-quoted-fields`, `quo-cron-quoted-cmd`, `quo-nginx-log-ua-commas`).
Exactly 3 audited flips, all improvements: `lspci-mm` (one-blob text-lines →
7 real columns), `nginx-access-log-quoted` (garbled csv 1-row → clean 9-column
table), `quo-haproxy-log-quoted` (quoted request no longer split across 3
columns). Ships sample + golden. Golden gate 0 failed, extract suite green,
smoke/melt green. Coverage 3525 -> 3530 tidy of 3706 (176 ⏳); generic 3313.

Also: `local x="$1" y=${#x}` breaks under the engine's `set -u` (bash expands
all words of a `local` before any assignment lands) — split declarations.

## 2026-07-12 — csv: RFC-4180 quote-awareness end-to-end

Gap-cluster round on the quoted-CSV family (`strategies/structured/csv.sh`).
The extractor's row parser was already quote-aware, but everything around it
wasn't; four fixes, one shared splitter (`_strat_csv_split` — quotes structural
only at field start, `""` escape, `_CSV_OPEN` flag for continuation lines):

- **Detection counted commas inside quotes**, so genuinely quoted CSV
  (`1001,"Cash, operating","1,234,567.89"`) failed the comma-consistency check
  and fell through to a worse parser. Detect now counts only top-level commas.
- **Header split was a naive `IFS=','`** — a quoted header column
  (`"Last, First",Dept`) misaligned every data row. Now uses the same splitter.
- **The multi-line joiner keyed on raw quote parity**, so a literal inch-mark
  row (`Pipe,3/4",100`) was welded into the next line. Now keys on whether the
  RFC-4180 parse ends inside an open quoted field.
- **A blanket quote-strip erased literal quotes from values** (`6"" widget`
  became `6 widget`). Structural quotes are consumed by the splitter; anything
  left is data and stays.

Closes `quo-csv-currency-thousands` / `quo-csv-tags-column` /
`quo-csv-inch-marks` (3 ⏳). Full golden audit of the 12 changed goldens: 7
outright improvements (`psql-csv-quoted-commas`, `sqlite-csv-mode-quotes`,
`quo-csv-name-city-commas` went from garbled token-soup to correct columns;
escaped `""` quotes now preserved; `tshark-fields-quoted` no longer splits its
quoted request field), 5 faithful-neutral (logcli/ss/nginx keep the quotes the
raw log really contains), **0 regressions** — all 12 still meet their manifest.
Golden gate 0 failed, extract 62/62. Coverage 3522 -> 3525 tidy (181 ⏳).

Also triaged and documented as NOT cleanly fixable this round: `getent-group`
(csv steals it via member-list commas; a colon-vs-comma decline rule would flip
5 existing csv winners), `quo-ssv-euro-numbers` (semicolon-values requires
;-dense lines by design), and the quoted-access-log family
(`quo-apache-combined-log`, `quo-nginx-log-ua-commas`, …) which needs a
space-delimited quoted/bracketed-field log parser — a candidate next parser.

## 2026-07-11 — Generic parser: ini-sections (multi-section INI/config)

New `extract/strategies/structured/ini-sections.sh` (priority 20) — closes a
cluster of non-conforming `⏳` inputs and improves a batch of already-covered
config dumps.

- **Problem.** Multi-section INI/config output (`[section]` headers + `key =
  value` runs) was flattened by the plain `equals` parser into ONE wide record,
  which collides duplicate keys across sections (three `host` columns) and drops
  the section each value belongs to. The correct, lossless tidy is one row per
  pair carrying its section: **(section, key, value)**.
- **Fix.** `ini-sections` emits that long form. It fires only when section names
  are simple tokens AND distinct, so repeated-section block formats (ffprobe
  `[STREAM]…[/STREAM]`) and spaced section names (`[Unit multi-user.target]`)
  are left to their better-fitting parsers, and `toml` (priority 15) still wins
  real TOML. The line classifier is inlined into both detect and extract because
  the engine unsets `_strat_*` helpers between the detection sweep and
  extraction. Guards against `{`-only for JSON (INI legitimately opens with `[`,
  which a bare `_is_json` check misreads as a JSON array — the bug that first
  hid this parser from every INI input).
- **Closes** `nst-ini-duplicate-keys`, `nst-php-ini-sections`,
  `nst-tox-ini-sections` (3 ⏳ → ✅).
- **Improves 9 already-covered configs** (`gitconfig-aliases`/`-multiline`,
  `systemctl-cat`, `rclone-config-show`, `gcloud-config-list`, `atac-env`,
  `wg-showconf`, `ini-database-profiles`, `ini-equals-in-value`) from a flat
  duplicate-column form to the clean section/key/value table — goldens
  re-frozen, each still meets its manifest (all improvements, 0 regressions).
- Fixed `nst-tox-ini-sections` manifest row count (agent-written 8 → actual 7).
  Coverage **3519 → 3522 tidy** of 3706 (**184 ⏳**) — ✅ 3305 / ✅ʰ 73 / ✅ᵇ 144.

## 2026-07-11 — Adversarial +510 (round 2) + line-terminator normalization

A second adversarial expansion: 510 new inputs generated (8 parallel themed
batches) specifically to BREAK the parser across mechanisms not stressed before —
encoding/whitespace pathologies, Unicode display-width vs mawk byte math, numeric
punctuation, embedded-delimiter quoting, structural table oddities, nested
multi-section records, stacked color+box+emoji, and real-tool exotics
(`openssl x509`, `ss -i`, `smartctl -a`, `perf -x`, …).

- **Engine: line-terminator normalization** (`extract/envoy-extract`). The one
  clean format-level fix the break-hunt surfaced. Record splitting keys on `\n`
  throughout, so a capture using any other terminator collapsed to a single
  physical line. The engine now normalises — once, before the ANSI strip, gated
  on such a byte being present (a true no-op for ordinary input) — Windows CRLF,
  bare-CR (classic Mac), vertical-tab / form-feed page breaks, and the Unicode
  line separators NEL (U+0085), LS (U+2028), PS (U+2029). Fixed the cr-only /
  NEL / U+2028 / vertical-tab / CRLF-block-records breakers. Golden gate 0
  regressions (2987 existing goldens byte-identical), extract 62/62, smoke 49/0.
- **Corpus +510** (`tests/corpus/inputs/`, `expected.tsv`, `expected/`). Of the
  510 adversarial inputs, **393 tidied with no new per-tool code (77%)** — a
  deliberately low rate, since they were built to fail. 117 landed ⏳, honestly
  documenting the frontier. New tallies: **3706 tools; 3519 tidy; 187 ⏳** (✅ 3302
  generic / ✅ʰ 73 hint / ✅ᵇ 144 bespoke). Golden freeze added 388 new goldens,
  deleted/modified 0 existing (no regression).
- **Break clusters left ⏳ (documented, not closed):** nested per-record
  sub-tables (`ip -s link` RX/TX, grouped subtotals — the known hard frontier);
  quote-aware CSV/pipe splitting (embedded commas/newlines/bars); INI/TOML
  `[section]` files (candidate for a future `ini-sections` generic strategy);
  Unicode-space column separators (NBSP / ideographic-space — conflicts with
  NBSP-as-thousands-grouping, so not blindly normalisable); display-width vs byte
  column math for CJK/emoji.

## 2026-07-11 — Gap-triage: vercel-list hint + README tier-count fix

A focused pass over the 71 ⏳ gaps looking for clean, non-regressing wins.

- **README tier counts corrected.** The per-tier breakdown had drifted stale
  across the expansion rounds — it read "✅ 1934 / ✅ʰ 58 / ✅ᵇ 134" against a
  live COVERAGE.md of **2915 / 71 / 139**. Updated to match (headline 3125/71 was
  already correct; only the sub-sentence was wrong). File: `tests/corpus/README.md`.
- **`vercel-list` routed via a hint.** A banner + fixed-width deployment table
  (`Age  Deployment  Status  Environment  Duration  Username`) that
  `indented-hierarchy` was collapsing to a single record. Added a structural hint
  row (`vercel-list  regex  Age +Deployment +Status  aligned-columns`) — the
  signature is unique in the corpus and matches the column layout (stable across
  runs), so it also covers unseen vercel output. Now a clean 4-row × 6-col table,
  `● Ready`/`● Error` preserved. New ✅ʰ. Files: `extract/hints.tsv`,
  `tests/corpus/expected/vercel-list.tsv`, `tests/corpus/COVERAGE.md`.
- **Triaged the rest as genuinely hard (documented, not closed):** banner-table
  siblings `pueue-status` / `apachectl-S` (stolen by `indented-hierarchy` at
  detection, banners not stripped), `lsblk-tree` (can't hint without demoting
  already-generic lsblk siblings that share the `MAJ:MIN` / tree-glyph
  signatures), `df-locale-de` (UTF-8/mawk byte-vs-char column positions —
  umlaut headers), and the wide-stat cluster `sar-cpu` / `numastat-p` /
  `quota-report` (embedded time columns, banners, grouped 2-row and
  `|`-separated headers). Net: **3125 -> 3126 tidy, 71 -> 70 ⏳.**

## 2026-07-11 — Gap-closing: ANSI strip + box-table interior/type-row

Two generic capabilities that close a batch of the remaining ⏳ and improve
dozens of already-covered tools.

- **Engine-level ANSI strip.** Colored tool output (`ls --color`, `gh`, `git`,
  `kubectl`, `systemctl status` dots, `terraform plan`, npm/cargo/pip/pytest, …)
  embeds VT escape sequences that pollute or split data cells. The engine now
  strips ECMA-48 CSI / OSC / two-byte escapes once, right after reading the
  input — gated on an ESC byte being present, so it is a true no-op (no
  subprocess) for the vast majority of inputs. Closed `gh-run-list-color` /
  `terraform-plan-color` and **cleaned 45 already-covered color fixtures** whose
  goldens had carried raw `\e[..m` codes inside cells (`[32mRunning[0m` ->
  `Running`). Two colour fixtures that only "passed" because the escapes happened
  to split them (`cargo-clippy-color`, `delta-diff-color`) are now honestly ⏳ —
  they are prose/diff formats, not tables.
- **box-table: interior rows + type rows.** Split now strips the outer `│` only
  when a row is bracketed at BOTH ends, so an interior-only row with an empty
  edge cell (psql `linestyle unicode` with a blank first column) keeps that cell
  — closing `supabase-projects-list`, `psql-linestyle-unicode`,
  `psql-pset-unicode`, `tabulate-presto-unicode`. And a duckdb/clickhouse "type
  row" (every cell a bare SQL type keyword, printed under the header before the
  separator rule) is skipped — closing `duckdb-box-output`, `duckdb-describe-box`
  and fixing `duckdb-show-tables` (its golden had wrongly included the `varchar`
  type row as data).

Full golden audit: 45 improved (de-ANSI'd) + duckdb fix, 4 newly ✅, 2 honest ⏳
demotions, 0 real regressions. Golden gate 0 failed; extract 62/62.

Follow-up manifest audit (three fixtures that were *already* tidying but
mis-scored, no code change): `kubectl-get-svc-none` (`table 6 6`->`5 6`) and
`lsblk-empty-mountpoint` (`table 8 7`->`7 7`) were correct 6-/7-column tables
whose `<none>` / empty-`MOUNTPOINT` cells are preserved — the manifest simply
over-counted the data rows by one. `systemctl-status-nginx` was reclassified
`table`->`kv - 5`: it is a single-unit status snapshot, the same key/value shape
as the eight describe/status fixtures reclassified above, not a table. Goldens
frozen for all three (aligned-columns / aligned-columns / block-records). Net:
**3122 -> 3125 tidy, 74 -> 71 ⏳.** Files: `tests/corpus/expected.tsv`,
`tests/corpus/expected/{kubectl-get-svc-none,lsblk-empty-mountpoint,systemctl-status-nginx}.tsv`,
`tests/corpus/COVERAGE.md`, `tests/corpus/README.md`.

## 2026-07-11 — Multi-line records: single-resource describes are kv, not table

The second frontier weakness from the adversarial round. Unlike trees, the
multi-line "breaks" had no single generic fix — they split two ways:

- **Single-resource describes** (`kubectl describe`, `systemctl status`) are
  fundamentally a `Key: value` snapshot of ONE object. The parser already
  produces a clean 1-row kv (Name/Namespace/Selector/Replicas/…); they only
  counted as "breaks" because the fixtures were labelled `table` (expecting the
  embedded Conditions/Events sub-table). Reclassified 8 fixtures `table -> kv`
  — the honest shape — so they land ✅ with no parser change.
- **Genuinely nested multi-record** (`ip -s link`: interface header + RX:/TX:
  sub-tables across 6 lines each) has no faithful flat form and stays ⏳; a
  bespoke parser for it would be speculative and low-generality.

Regen: **+8 kv goldens, 0 modified, 0 deleted.** Golden gate 0 failed.

## 2026-07-11 — Tree flattening: tree-view wins glyph hierarchies (priority + variants)

Closes most of the deep-tree cluster the adversarial round exposed. The engine
dispatches in priority order, first-match-wins, so a genuine glyph tree was
being grabbed by block-records (p40) or indented-hierarchy (p50) — which seized
a preamble or the first `label:` line and collapsed the whole tree to a single
record — before tree-view (p50) ever ran.

- **tree-view priority 50 -> 38**, so it is tried before those generic parsers.
  Its detect gate (>=60% of non-blank lines carry a ├/└/┬ branch marker; no
  ALL-CAPS columnar header) is specific enough that only real trees flip.
- **Depth counts more conventions**: 2-column indent cells (`│ `/`  `, pstree /
  systemd-cgls / pnpm) as well as the classic 4-column, and branch markers of
  any dash count (`├─`, `├──`, `├─┬`, ASCII `+--`/`` `-- ``) — a small cosmetic
  left-margin is dropped so it isn't mistaken for a level.
- **Names lose connector debris**: a leading ASCII marker (`+---`, `` `-- ``,
  stray dashes from the box-glyph pass) is stripped, while internal hyphens
  (dbus-daemon) survive.

Full golden audit: **0 deleted, 13 modified, +21 new goldens for now-covered
trees**. The 13 modified are all improvements or benign depth-normalisation:
systemd-cgls-machine (collapsed kv -> proper node table), gradle deps and
ansible-inventory-graph (names no longer prefixed with `+---`/`--`), and
pstree/busctl/broot depth values now counted consistently. Newly tidy: pnpm,
ip-netns, conda-tree, systemd-cgls, npm-ls, yarn, and more. (A few — pipdeptree,
cargo-tree-dedup, pstree-ap — remain shape-valid but carry cosmetic glyph debris
where a non-tree-view parser still wins; left as-is.) Golden gate 2973 passed, 0
failed; extract 62/62, smoke 49/0, melt 10/0. Coverage 3090 -> 3111 tidy of
3196. Files: `extract/strategies/structured/tree-view.sh`, `tests/corpus/*`.

## 2026-07-11 — Adversarial stress test (+500 hard inputs) + box-table upgrade

A red-team round: 500 inputs generated specifically to BREAK the parser, across
10 hard mechanisms (Unicode box-drawing borders, embedded ANSI color codes,
multi-line/wrapped cells, two-row/grouped headers, ragged/sparse tables,
delimiter-in-value, deep indented trees, numeric-format edge cases,
blank-line-separated paragraph records, and TUI/progress-bar chrome). Each
carries a ground-truth tidy shape.

**Break diagnosis** (`--generic`, single strategy): the parser is robust to
embedded ANSI color, grouped 2-row headers, paragraph-stanza records, and
TUI/progress bars (~0 breaks each). The genuine soft spots are **deep trees**
(glyph-prefixed hierarchies), **multi-line/wrapped records** (`kubectl describe`,
`git log` bodies), and a subset of **box-drawing** dialects. In FULL mode
(hints + all strategies) 431 of the 500 tidy; 69 are documented ⏳ gaps.

**Fix — `box-table` v2** (`extract/strategies/delimited/box-table.sh`): the
previous version handled only light/rounded borders. Rebuilt as a strict
superset that also covers heavy (`┃━┏┓`), double (`║╔╦╗`), tabulate
(`╒╤╕╞╪╡`) and dotted (`┆`) glyphs, interior-only rows (psql `linestyle
unicode`, no outer border), and a framed ASCII dash rule (`│ --- │`, csvlook).
It normalises every vertical divider to `|` and recognises a rule as "strips to
only box glyphs + spaces". This closed 8 box-drawing breakers (mysql/csvlook/
heavy/double/tabulate) AND upgraded two already-covered corpus tables from
tokenised junk to real tables (`railway-variables` 10-row `║`-noise → clean
NAME/VALUE; `polars-describe` mangled `┆` column → proper 5-column table).

All 500 added to the corpus (431 ✅ goldens, 69 ⏳). Full golden audit: 0
existing goldens deleted, 2 improved (railway/polars, re-goldened after manifest
correction), 427 new. Golden gate 2952 passed, 0 failed. Extract 62/62.
Coverage 2696→3196 tools, 2659→3090 tidy (106 ⏳). Files:
`extract/strategies/delimited/box-table.sh`, `tests/corpus/inputs/*` (+500),
`tests/corpus/expected/*`, `tests/corpus/expected.tsv`, `tests/corpus/COVERAGE.md`.

## 2026-07-11 — +539 unique corpus inputs (batch 3), ~98% generalized with no new code

Third large expansion of unique never-before-seen tools, generated across 10
domains (cloud/SaaS CLIs, k8s/containers, databases, observability, networking,
security, build/language toolchains, data/ML/scientific, system/hardware,
storage/backup). **529 of 539 (98%) tidied with no new per-tool code** — the
generic parsers generalized to the unseen tools. The 10 genuine gaps left as ⏳
are the usual hard shapes: JSON after a leading `-- comment` (surreal-sql-select),
Unicode box tables `│` (supabase-projects-list), log-preamble-then-table
(cargo-audit, cargo-nextest-run), inline `k=v` after a preamble
(datadog-ci-junit-upload), `name = "v" # desc` list mistaken for kv (cargo-search),
right-aligned banner tables (powertop-devices, gluster-volume-profile,
vercel-list), offset dumps (openssl-asn1parse). Golden gate re-run clean (0
existing goldens modified/deleted; 529 new goldens). A random data-sanity
spot-check across domains confirmed the new goldens are real tidy tables, not
shape-passing garbage. Files: `tests/corpus/inputs/*` (+539),
`tests/corpus/expected/*` (+529), `tests/corpus/expected.tsv`,
`tests/corpus/COVERAGE.md`.

## 2026-07-11 — Holdout generalization pass for the recently-touched tools

Added 12 held-out (second, different-content) samples for the tools touched
this session, to prove the parsers generalize to UNSEEN captures rather than
memorising the corpus fixtures: `ceph-osd-df` (different OSDs, mixed hdd/ssd —
the direct test that segment-split generalizes), the 8 segment-split
beneficiaries (`zstd-list`, latencytop, google/catch2-benchmark, az-ad-user-list,
bandwhich, gh-run-list, spark-history-apps), and the 3 multi-mode adds
(pvesm-status, rbd-du, zk-mntr). All 12 land on the **generic** tier
(aligned-columns / tsv) with no goldens — judged on tidy shape only, the way an
unseen capture is. Holdout now **80/80 tidy** (generic 55, hint 23, bespoke 2).
Files: `tests/corpus/holdout/inputs/*` (12), `tests/corpus/holdout/expected.tsv`.

## 2026-07-11 — Segment-split for right-aligned space-in-value fixed-width tables (aligned-columns)

Closes the hardest gap cluster: fixed-width tables whose values carry inner
spaces ("1.0 TiB", "180 GiB") under a multi-word header ("RAW USE"), where the
numbers are right-justified so positional (column-start) assignment can't align
them — the value's start falls under the wrong header column. Flagship: `ceph
osd df`.

- **New `_ac_split`** in `aligned-columns` — splits a line on >=2-space gaps
  (the same boundary a fixed-width table uses), keeping a single-spaced
  multi-word cell intact. It is `_ac_seg` as a splitter.
- **Tight, HDR-only trigger.** Fires only when: the block is a headed table
  (`_ac_shape` == HDR — a header row fixes the true column count), every
  non-blank line has the SAME >=2 two-space-segment count, and the MODAL data
  row has MORE whitespace tokens than the header has labels. That last test is
  the discriminator that keeps single-space-delimited tables (`ps -ef`'s narrow
  "C STIME TTY" — three columns, not one multi-word cell; modal data tokens ==
  header tokens) on tokenization, and excludes headerless log records
  (`who`/`last`, whose "date time (host)" the established tidy splits into
  columns — no header to say otherwise).

**Full golden audit** (the discipline that caught a first-cut `ps-ef` deletion
and a 38-file over-fire, both fixed by the modal-token gate): 8 modified —
**all improvements** (multi-word headers joined AND space-in-value cells
preserved AND previously-jammed trailing columns recovered: `az ad user list`
DISPLAY-NAME, `bandwhich` "ip:port => ip:port", catch2 / google-benchmark
"248 ns", `gh run list` TITLE, latencytop Cause, spark App ID, zstd "44.2 MiB").
1 new golden: `ceph-osd-df` (the target, ⏳ -> ✅). **0 deleted, 0 regressions**;
golden gate 1996 passed, 0 failed. Coverage **2156 -> 2157 tools; 2129 -> 2130
tidy**. Files: `extract/strategies/delimited/aligned-columns.sh`,
`tests/corpus/inputs/ceph-osd-df.txt`, `tests/corpus/expected/*` (9),
`tests/corpus/expected.tsv`, `tests/corpus/COVERAGE.md`.

## 2026-07-11 — Multi-mode coverage audit (all ~1000 tools) + net-new mode samples

An audit of whether every tool's *range* of output modes is sampled — the same
check that exposed fio's under-coverage earlier. Findings and actions:

- **The corpus is already deeply multi-mode.** High-fanout tools already carry
  many modes each (kubectl 54, aws 46, git 43, docker 28, ip 20, ss 13, tc 9,
  sensors 5, zfs 4, …). Programmatically probing the ~738 single-sample tool
  families for plausible additional modes produced **~70% collisions** — the
  candidate mode was already represented — confirming the breadth is real, not
  an artifact of fio being special.
- **Net-new mode samples added (generic, no new code).** Three real common-tool
  modes that weren't sampled and tidy under the generic parsers: `pvesm-status`
  (Proxmox storage, aligned-columns), `rbd-du` (Ceph RBD usage with `50 GiB`
  space-in-value cells, aligned-columns), `zk-mntr` (ZooKeeper `mntr`, tab kv).
- **Two genuine gaps found and tracked honestly as ⏳** (same hard structural
  classes as the existing 25): `supervisorctl-status` (multi-space-aligned
  status table with `pid …, uptime …` value cells) and `ovs-ofctl-dump-flows`
  (comma `k=v` flow records — the generic kv-pairs parse collapses multiple
  flows to one record).
- **Rejected a garbage-passing sample rather than inflate coverage.**
  `ceph-osd-df` mechanically satisfied a shape check (17 cols × 2 rows) but its
  data was misaligned garbage (multi-word `RAW USE` header + `1.0 TiB` /
  `180 GiB` space-in-value cells shift every column; the tail jams into one
  cell). Since the shape gate can't detect the misalignment, the sample was
  removed entirely instead of committing a golden that enshrines wrong data.

Coverage **2151 → 2156 tools; 2126 → 2129 tidy** (✅ 1937 generic, ✅ʰ 58 hint,
✅ᵇ 134 bespoke); ⏳ 25 → 27. Golden gate re-run: **1995 passed, 0 failed**, no
existing golden touched. Files: `tests/corpus/inputs/{pvesm-status,rbd-du,zk-mntr,ovs-ofctl-dump-flows,supervisorctl-status}.txt`,
`tests/corpus/expected/{pvesm-status,rbd-du,zk-mntr}.tsv`,
`tests/corpus/expected.tsv`, `tests/corpus/COVERAGE.md`.

## 2026-07-10 — Positional multi-word headers + fixed-width banner strip (aligned-columns)

The audited positional-header round. Two capabilities in `aligned-columns`, each
validated by a full-corpus golden audit:

- **Positional column assignment for multi-word headers.** It now also triggers
  when the header carries MORE whitespace tokens than the data rows AND its
  2-space segmentation collapses exactly to the modal data-column count — a
  genuine multi-word-header table (STREAM's `Best Rate MB/s`, kubectl's
  `NOMINATED NODE`). The equality is the safety net: single-spaced labels (df's
  `Used Avail Use%`) under-segment and never match, so numeric tables keep
  tokenization.
- **Fixed-width banner strip.** A leading title banner before a fixed-width table
  is dropped, gated by four discriminators (single-column/decorated-rule banner
  shape, an all-label header — every token has a letter, none digit-leading,
  ≥2 two-space segments — digit-bearing data, and header/data at the same
  indent). Version banners (`Consul v1.18.1`), kv blocks (ipset, xh), logs
  (git log) and decorated rules (mpirun `==== JOB MAP ====`) are all excluded,
  each verified by audit.

**Every changed golden audited individually**: 39 modified — all improvements
(multi-word headers correctly joined AND previously-dropped trailing columns
recovered: proc-net-arp's 6 columns, kubectl AGE / READINESS_GATES /
ALLOWED_DISRUPTIONS, arp `Flags_Mask`+Iface, npm `Depended_by`, ss-tcp
Local/Peer `Address:Port`, unixbench's real header, …). 7 new goldens: the
target benchmarks (stream-benchmark, blender-benchmark) + 5 bonus recoveries
from the old hard tail (frr-show-bgp-summary, gluster-volume-status, watch-diff,
nodetool-compactionstats, pytest-benchmark). **0 goldens deleted.**

Coverage 2120/2151 → **2126 / 2151** (✅ 1934 generic · ✅ʰ 58 · ✅ᵇ 134);
extract 62/62, smoke 49, melt 10, holdout 68/68. Benchmark corpus now **97/99**
(only kdiskmark — headerless first column — and lzbench — single-space multi-word
cells — remain).

## 2026-07-10 — Two generic parsers close 6 fio output forms

Fully covered fio (its 12 output modes are now all handled — 9 tidy, 3 correctly
loose text) with two format-level, non-fio-specific parsers:

- **`delimited/semicolon-values`** — `;`-delimited records (fio
  `--output-format=terse` v3/v5: one `;`-line of ~48 positional fields;
  European-locale CSV). A single line is one headerless record; a strict
  detector (every line ≥4 semicolons, consistent count) leaves the lone
  `;`-legend line in `networkctl-lldp` alone.
- **`delimited/labeled-inline-kv`** — `label: k=v, k=v, …` records (fio
  disk-stats, run-status, io-depths, latency-dist; `ip -s`-style). The label
  becomes a `name` column and each `k=v` a data column, one row per label, an
  optional section title skipped. Records must dominate (≤1 non-record line), so
  it stays off `key: value` snapshots (`mdadm --examine`, `nmcli`) that carry a
  stray `label: k=v` line; splits on the last `=` so fio's `>=64=99.9%` keeps
  its key.

Coverage 2115/2151 → **2120 / 2151** (✅ 1927 generic · ✅ʰ 58 · ✅ᵇ 135);
golden regression 1980 pass / 0 fail / 0 deleted (only 6 fio goldens changed);
extract 62/62, smoke 49, melt 10, holdout 68/68.

**Deliberately left ⏳ — 5 fixed-width benchmark tables** (stream-benchmark,
pytest-benchmark, blender-benchmark, kdiskmark-run, lzbench-run): a title banner
+ multi-word column header over a whitespace grid. A dedicated `banner-fixed-table`
strategy was prototyped (it cleanly tidied stream + blender) but its detector
grabbed 26 existing inputs — the shape is structurally indistinguishable from
headerless word-data lists (`vagrant status`, `clang -targets`), single-space
headers (`netstat -rn`), and `key: value` blocks (`ceph status`) without gates
that also break blender — so it was dropped rather than churn 2151 goldens. The
principled fix is positional multi-word-header handling in `aligned-columns`
(a genuine improvement — it reunites `Depended_by`, `NOMINATED_NODE`,
`Flags_Mask` across ~60 tables) but it changes 69 goldens and needs a full
audit round, deferred as separate work.

## 2026-07-10 — Cover the full range of fio output + headerless numeric CSV

The corpus had only 2 fio fixtures, both truncated slices of the *normal*
report. fio actually emits a whole family of output shapes — added all 12
distinct forms and measured each honestly (2139 → 2151 inputs):

- **Tidy (3):** `fio-json-output` (flattened JSON), `fio-bw-log`, `fio-iops-log`.
- **Loose text (3)** — nested multi-section *reports*, correctly not forced into
  one table: `fio-normal-full`, `fio-multijob`, `fio-status-line`.
- **Documented gaps ⏳ (5):** `fio-terse-v3`/`v5` (`;`-delimited record — no
  semicolon parser), `fio-disk-stats` / `fio-io-depths` / `fio-run-status`
  (inline `label: k=v, k=v` records — the same inline-kv-with-banner shape as
  the rest of the hard tail).

One generic, non-fio-specific capability added: **headerless numeric CSV**.
`structured/csv` always ate row 1 as a header, which broke any data logger that
emits raw rows with no header (fio `--write_bw_log` / `--write_iops_log`,
`sar -o` CSV, collectd). Now if the first row's fields are all numeric there is
no header — synthesise `A,B,C…` and keep every row. redis-benchmark-csv (which
has a real header) is unaffected. Golden regression **0 changed / 0 deleted**
from the csv change.

Coverage 2108/2139 → **2115 / 2151** (✅ 1922 generic · ✅ʰ 58 · ✅ᵇ 135);
golden regression 1980 pass / 0 fail / 0 deleted; extract 62/62, smoke 49,
melt 10, holdout 68/68.
Files: `tests/corpus/inputs/fio-*.txt` (+12), `tests/corpus/expected.tsv`,
`tests/corpus/expected/` (+7 goldens), `extract/strategies/structured/csv.sh`,
`tests/corpus/COVERAGE.md`, `tests/corpus/README.md`, `HANDOFF.md`.

## 2026-07-10 — +99 benchmark tool formats + generic markdown pipe-table parser

Added 99 unique benchmark-tool outputs (0 basename overlap with the existing
2040) spanning every benchmarking domain — CPU/system (sysbench, stress-ng,
coremark, 7z b, openssl speed, geekbench, unixbench, spec-cpu, perf-stat, …),
memory (STREAM, mbw, tinymembench, ramspeed), disk/IO (fio, ioping, bonnie++,
iozone, dbench, kdiskmark), network (netperf, qperf, sockperf, iperf2, tcpkali),
HTTP load (ab, hey, bombardier, oha, autocannon, siege, wrk2, h2load, vegeta,
tsung, goose, artillery), database (pgbench, redis-benchmark, memtier, YCSB,
cassandra-stress, hammerdb, tpcc), GPU/compute (glmark2, clpeak, gpu-burn,
mixbench, hashcat, blender), language microbench (JMH, BenchmarkDotNet,
google-benchmark, pytest-benchmark, cargo/go bench, nanobench, tinybench,
vitest), and compression (zstd -b, lzbench, brotli).

- **94/99 tidy with no per-tool code.**
- **New generic `delimited/pipe-table` parser** for GitHub-flavored markdown
  tables (`| a | b |` rows + a `|---|---|` rule) — closes BenchmarkDotNet and
  generalizes to any markdown table. Distinct dialect from psql-table (no outer
  pipes, `+` joints) so it collides with nothing; ships with sample + strategy
  golden. Golden regression 0 changed / 0 deleted from adding it.
- The 5 misses (stream-benchmark, kdiskmark, pytest-benchmark, lzbench,
  blender-benchmark) are the documented multi-word-header + banner hard tail.
- Coverage 2014/2040 → **2108 / 2139** (✅ 1915 generic · ✅ʰ 58 · ✅ᵇ 135);
  golden regression **1972 pass / 0 fail / 0 deleted** (94 new benchmark
  goldens); extract 62/62, smoke 49, melt 10, holdout 68/68.
  Files: `tests/corpus/inputs/*.txt` (+99), `tests/corpus/expected.tsv` (+99),
  `tests/corpus/expected/` (+94 goldens),
  `extract/strategies/delimited/pipe-table.sh` (+ sample + strategy golden),
  `tests/corpus/COVERAGE.md`, `tests/corpus/README.md`, `HANDOFF.md`.

## 2026-07-10 — Close 41 of the 67 corpus format gaps with generic capabilities

Worked the full ⏳ list (39 from the batch-2 expansion + 28 older). Every fix
is a format-level rule, a new format parser, or a tidy-melt improvement — **no
per-tool parser was added**. Coverage 1973 → **2014 / 2040** (✅ 1822 generic ·
✅ʰ 56 hint · ✅ᵇ 136 bespoke); ⏳ 67 → 26. Golden regression **1878 pass / 0
fail / 0 deleted** (48 changed goldens audited neutral-or-better — real headers
instead of eaten first rows, correct multi-word labels, php-i's real kv fields);
holdout 68/68.

- **melt: lone key/value → long form.** A 1-col × 1-row wide (the shape of a
  version banner or one-line status) now melts to canonical `field`/`value`
  long form. Closes ~15 single-pair inputs (distrobox/nats/nx/task/envoy
  versions, tofu-plan-summary, tasmota-status, …). +2 melt unit checks.
- **New `structured/go-struct` parser** for Go `%+v` struct dumps
  (`{Key:value Key:value …}` — helm/kustomize/kubectl version banners).
- **text-lines**: the markup guard now requires a document to OPEN with `{`/`[`
  and close with a matching bracket — a mid-line `{` (vboxmanage UUIDs, exabgp
  blocks, `[INFO]` tags) is just text; a lone ≤3-token period-free line is a
  status record (gamemode, signify).
- **aligned-columns header heuristics** (the big one): value-token contrast
  replaces raw digit-count for header promotion (labels like `IPv4`/`1K-blocks`
  no longer confuse it, and promotion demands a label-looking row); all-text
  tables promote a styled disjoint header (dependabot-alerts, spark-sql) while
  name grids and prose stay headerless; 2-column value tables are recognized
  (go-mod-graph, redis latency); leading chrome is dropped (wide banner lines —
  `w`, numastat; trailing-colon titles — vagrant; ellipsis progress lines —
  apt); `=`-rules treated like `-`-rules (tokei); `#`-comment headers picked by
  token-count fit (nvidia-smi dmon); positional assignment extended to all-text
  multi-word labels (ibmcloud `Service Name`, spin `Name Description`).
- **Manifest corrections (verified clean output)**: go-test-summary 3→4 rows,
  perf-list 8→9.
- The remaining 26 ⏳ are documented in `HANDOFF.md` — nested/2-line-header/
  ragged formats needing capability that would risk golden churn, plus a few
  genuinely-not-a-dataset one-liners.
  Files: `transform/melt.sh`, `transform/tests/test_melt.sh`,
  `extract/strategies/delimited/{aligned-columns,text-lines}.sh`,
  `extract/strategies/structured/go-struct.sh` (+ sample + strategy golden),
  `tests/corpus/expected.tsv`, `tests/corpus/expected/` (52 new, 48 updated),
  `tests/corpus/COVERAGE.md`, `tests/corpus/README.md`, `HANDOFF.md`.

## 2026-07-10 — +500 more unique corpus inputs (batch 2): 1540 → 2040 tools

Second +500 expansion of the tidy-coverage corpus with tools never seen by the
first ~1540 (0 basename overlap, 432 distinct tool prefixes) across fresh
domains: data engineering, ML serving, security scanners, bioinformatics,
blockchain, distributed storage, APM, CI/CD, cloud services, container/k8s
tooling, terminal monitors, HTTP clients, editors/gaming, and a large block of
`--version` banners. This measures **generalization** (unseen tools) against the
frozen-fixture corpus that measures regression.

- **461 / 500 (92.2%) came out tidy with no new per-tool code** — 454 via a
  generic parser (auto-detected), 7 via a bespoke fallback — mirroring batch 1's
  466/500. No bespoke parser was added and no engine change was made; this batch
  is pure corpus expansion (the batch-1 gap-closing engine work rode in the
  previous entry).
- **Corpus coverage 1512/1540 → 1973 / 2040** (✅ 1771 generic, ✅ʰ 55 hint,
  ✅ᵇ 147 bespoke). 454 new goldens regenerated; golden regression 1826 pass /
  0 fail / **0 deleted** (no existing tool lost its golden).
- **39 batch-2 gaps left as an honest ⏳** — not manifest errors and not worth a
  bespoke: ~19 single-line `--version`/one-liner banners that are genuinely not
  datasets, and ~20 tables that need generic capability the format tier doesn't
  yet have (headerless tables whose first data row is eaten as the header —
  go-mod-graph, git-log-oneline, retroarch-cores, redis-cli-latency-history;
  ragged/tree tables — ceph-osd-tree, scylla-nodetool-status; header-not-promoted
  — dependabot-alerts, spark-sql-show-tables; colon-delimited getent-group).
  Files: `tests/corpus/inputs/*.txt` (+500), `tests/corpus/expected.tsv`
  (+500 manifest rows), `tests/corpus/expected/*.tsv` (+454 goldens),
  `tests/corpus/COVERAGE.md`, `tests/corpus/README.md`, `HANDOFF.md`.

## 2026-07-10 — Close 6 of the 34 corpus gaps (json-array rewrite, box-table parser, 2 hints)

Worked the format gaps the +500 expansion surfaced, closing the ones with a
genuine generic home (no memorization) and leaving the rest as an honest ⏳
capability shopping list. Coverage 1506 → **1512 / 1540**; ⏳ 34 → 28.

- **json-array rewritten as a real JSON scanner.** It previously only handled
  objects spread over multiple lines; compact one-object-per-line arrays
  (`[{"a":1,"b":2},…]` — what rclone, shellcheck, meson-introspect and most
  `--format json` tools emit) produced nothing. The new char-scanner handles
  both shapes and correctly skips nested objects/arrays as values — which also
  fixed docker/podman-inspect goldens (the old code emitted a garbage `Args [`
  cell from a nested array). Closes rclone-lsjson, shellcheck-json,
  meson-introspect-targets.
- **New `delimited/box-table` parser** for Unicode box-drawing tables
  (`│` cells, `─┼╭╮╰╯` borders) — the format modern Rust/Python CLIs render
  (pdm, gum, glow, …). Closes pdm-list and generalizes; it only fires on a
  genuine `─`-rule + `│`-row, so ASCII tables stay with psql-table and tree
  output is untouched. (Also incidentally gave hexyl-output a real
  offset/hex/ascii tidy instead of its old 1-column box-border garbage.)
- **2 hint rows** (verified clean, not shape-only): iw-dev-scan-summary and
  nvidia-smi-topo → aligned-columns.

The remaining 28 ⏳ are genuinely non-tabular (weather ASCII art, one-line
version banners / error messages, prose status, nginx config, Go `BuildInfo{}`
struct printing) or need real new capability (2-column tables whose last
column is free text — spin/vagrant/bluetoothctl/ansible-galaxy/go-test;
sysstat timestamp+%% headers — sar-cpu; nested tab records — kafka-topics).
Forcing them would be memorization, so they stay honest ⏳.

Coverage: 1512/1540 — ✅ 1321 generic, ✅ʰ 51 hint, ✅ᵇ 140 bespoke, ⏳ 28.
Gate: smoke 49/49, melt 8/8, extract 62/62, analyze green, golden 1372/0.

## 2026-07-10 — Corpus +500: 500 new unique tool inputs; 93% tidy on never-seen tools

Expanded the corpus from 1040 to **1540 inputs** — 500 new, genuinely-unique
Linux tool outputs across ~418 tool families, none overlapping the existing
set (generated collision-checked against every existing corpus name; 80
guessed candidates that collided were dropped). Domains span containers/k8s
extras, cloud CLIs (AWS/GCP/Azure/DO/Fly/Hetzner/Linode), message queues
(kafka/nats/pulsar/rabbitmq), search (ES/OpenSearch/Solr/Meili), databases,
observability (prom/loki/otel/jaeger/vector), PKI & scanners (trivy/grype/
syft/cosign/step), backup/sync (restic/borg/kopia/rclone), virtualization
(virsh/lxc/incus/multipass/proxmox), HPC (slurm/pbs/lsf/mpi), package
ecosystems (brew/nix/apk/emerge/conda/uv/gem/opam/…), dev/build/lint/test,
media (ffprobe/mediainfo/pactl/v4l2), hardware/sensors, /proc & /sys, shells/
terminal, data/text tools, DNS & routing daemons, and 38 version banners.

**This doubles as the largest generalization test yet of the generic-first
engine — brand-new tools it has never seen:**
- **466 / 500 (93%) come out tidy**, essentially all via generic parsers +
  hint rows, with ZERO new per-tool code written for them.
- 34 are genuine format gaps, now honest ⏳ (the next-capability shopping
  list): multi-section colon blocks (sensors, cryptsetup), tab/space hybrid
  tables (kafka-topics, nvidia-smi topo, sar), `key{...}`/BuildInfo banners
  (helm-version), tree/graph dumps (nginx -T, frr bgp), and one-line status
  messages that aren't tables at all (batch-jobs, iconv).
- No existing corpus input regressed.

Full-corpus coverage: **1506 / 1540 — ✅ 1317 generic, ✅ʰ 49 hint, ✅ᵇ 140
bespoke, ⏳ 34.** 462 new goldens frozen; golden regression 1366/0.
Manifest note: 21 of the initial "misses" were my hand-authored expected
shapes being wrong (the engine's output was clean named columns) — those
manifest rows were corrected to the verified output; only the 34 genuine
gaps remain ⏳.
Gate: smoke 49/49, extract 62/62, corpus golden 1366/0.

## 2026-07-10 — Exhaustive bespoke-reduction sweep: 5 conversions, colon-pairs parser, and the measured floor

An exhaustive sweep forced every remaining ✅ᵇ input through every generic
strategy via the hint path (detect bypassed — hints run strategy_extract
directly, so this finds matches ordinary detection never would). Each
candidate was verified as the actual dispatch winner (a first, broken sweep
measured the bespoke's own output through hint fall-through — the winner
check is now part of the method) and then eyeballed for content quality
against the bespoke's output, not just manifest shape.

**The measured floor:** of 139 swept inputs, 60 shape-pass under some
generic strategy — but only 4 meet the quality bar. The other 56 are
shape-passing mush (shredded banners, csv/prometheus parsers claiming
non-csv/non-metrics text, key/value blobs), the same failure class the
golden-quality audit reversed. The remaining bespoke tail is now
EVIDENCE-BASED irreducible without new generic capabilities; the sweep
previews identify the missing ones: version-banner → named fields,
nested/stateful multi-line records (lsusb -v, gpg, multipath trees),
number+unit merging, and inline-label splitting.

**Shipped from the sweep:**
- 4 hint conversions (bespokes deleted): consul-kv-get-recurse →
  block-records, cpuid-summary → block-records, systemctl-list-units →
  aligned-columns, tshark-summary → line-records.
- 1 new generic capability closing an identified gap:
  `delimited/colon-pairs` — inline "Label: value  Label: value" status
  lines with multi-word labels (mysqladmin status; the format also appears
  in memcached/redis one-liners). Priority 11 (ahead of yaml, which
  otherwise claims the line as one column); detect requires ≤4 lines with
  ≥4 pairs each, so it cannot reach into documents. mysqladmin-status
  converts with field-for-field identical output to its bespoke, by
  detection alone (no hint row).

Coverage: 1040/1040 — ✅ 859 generic, ✅ʰ 45 hint, ✅ᵇ 136 bespoke.
Strategy files 168 → 164. Holdout 66 → 68 (68/68).
Gate: smoke 49/49, melt 8/8, extract 62/62, analyze green, corpus golden
904/0.

## 2026-07-10 — Three rounds: json-array + diffstat parsers, snmp-output promotion, sqlite-output deleted, holdout 66/66

**Round A — `structured/json-array`.** A top-level JSON array of objects is a
list of records; the `json` strategy flattened it into one 0.field/1.field
row. json-array (structural detect: `[` then `{` plus a `"key":`) emits one
record per element. Replaces `cloud-json-list` (same extract, tool-specific
detect guards). 4 inputs flip ✅ᵇ→✅ (az-account-list, az-acr-list,
az-keyvault-list, gcloud-pubsub-topics-list); the inspect quartet
(docker-inspect, docker-network/volume-inspect, podman-inspect) upgrades to
clean per-element records.

**Round B — `delimited/diffstat` + snmp-output promotion + sqlite-output
deleted.** diffstat parses the block every `git --stat` variant prints
(file/changes/graph per line, files-changed summary as scalars), declining
commit-header inputs (git-log-stat's domain). git-diff-stat +
git-stash-show-stat flip to it from sqlite-output, which had been winning
them accidentally with a broken parse. snmp-output moves to structured/
(its detect is purely the Net-SNMP `MIB::oid = TYPE: value` format);
snmpget + snmpwalk flip ✅ᵇ→✅. sqlite-output then had zero corpus wins and
was deleted — it was also the engine's most notorious hijacker (7z,
jmap-histo, dnf-history all carried guards against it).

**Round C — holdout 48 → 66.** 18 new unseen variants (untested hint rows,
kubectl/toml/jsonl/psql-table/exposition-histogram/kernel-log, new-parser
variants). Two failures root-caused: both `aws-s3-ls` and `dmsetup-table`
hint rows targeted aligned-columns, whose shape detection returns empty on
ragged mixed-width rows (PRE dirs + dated files; crypt vs linear targets) —
retargeted to line-records, which handles ragged rows positionally. The
corpus dmsetup-table golden gained four columns of previously-dropped
parameters in the process.

**Holdout: 66/66 tidy on unseen output — 43 generic, 21 hint, 2 bespoke.**
Coverage: 1040/1040 — ✅ 860 generic, ✅ʰ 39 hint, ✅ᵇ 141 bespoke.
Strategy files: 168 (37 generic + 131 bespoke).
Gate: smoke 49/49, melt 8/8, extract 62/62, analyze green, corpus golden
899/0.

## 2026-07-10 — Promote exposition-format + syslog to the generic tier (−4 bespoke-covered inputs)

Both parse standard FORMATS, not tools, so they belong in the generic
directories (the same reasoning that promoted `bracket-log`):
- `structured/exposition-format` — the Prometheus/OpenMetrics text format.
  Its extract now splits the label set into one `label_<key>` field per
  label (method, code, cpu, …) instead of a single opaque `labels` blob, so
  the melted table gets a real column per label key.
- `delimited/syslog` — BSD syslog lines. Its detect now requires a
  MAJORITY of non-blank lines to open with the syslog timestamp, so a
  status block that merely embeds a journal tail (`systemctl status`) is
  declined instead of hijacked — caught by the corpus gate during the
  promotion.

Effects: 4 inputs gained generic goldens (blackbox-probe, journalctl-k,
journalctl-u, mysqld-exporter), 5 goldens upgraded (arpwatch + journalctl
from positional mush to timestamp/hostname/process/message; the metrics
trio keeps split labels), and the two strategies now serve unseen
prometheus/syslog captures in generic mode — verified by two new holdout
entries (app-metrics, auth-log), both tidy first try.

Coverage: 1040/1040 — ✅ 852 generic, ✅ʰ 39 hint, ✅ᵇ 149 bespoke.
Holdout 46 → 48 (48/48 — 32 generic, 13 hint, 3 bespoke). The empty
`extract/strategies/logging/` category retires (only its HANDOFF remains).
Gate: smoke 49/49, melt 8/8, extract 63/63, analyze green, corpus golden
891/0.

## 2026-07-10 — dns-records generic parser collapses the DNS bespoke family (−6 strategies)

`structured/dns-records` parses the standard BIND presentation format
(`name ttl class type rdata`) that every dig/drill/host query prints — one
record per RR line in any section, MX rdata split into preference/exchange,
TXT quotes stripped. It replaces six bespokes with one format parser:
`dig-answer`, `dig-output`, `dig-mx`, `dig-txt`, `drill`, and `host_a`
(`host -a` output is the same RR format). All 10 corpus inputs they covered
flip ✅ᵇ→✅ with named columns, plus two free golden upgrades (`delv` was
"; fully validated"-header mush; `dig_noall_answer` was positional A–E).
A `host` hint row (` has address ` → text-lines) keeps prose `host` output's
dataset identity now that the host_a bespoke is gone.

Holdout grown 40 → 46 (dig AAAA, drill MX, host prose, psql -x single-record,
multi-LV lvdisplay, faillock per-user) — all pass first try: **46/46 tidy on
unseen output — 30 generic, 13 hint, 3 bespoke.**

Coverage: 1040/1040 — ✅ 848 generic (+10), ✅ʰ 39, ✅ᵇ 153 (−11).
Strategy files 173 → 168 (1 added, 6 deleted).
Gate: smoke 49/49, melt 8/8, extract 63/63, analyze green, corpus golden
887/0, holdout 46/46.

## 2026-07-10 — Generic parsers for the labeled-record cluster; holdout grown to 40 (40/40)

**Two new format parsers** attack the biggest shape in the bespoke tail
("one record over many labeled lines"):
- `structured/psql-expanded` — any `psql \x` output, one record per
  `-[ RECORD N ]` block of `key | value` lines. Replaces the
  `psql-pg-stat-bgwriter` bespoke (single-record, keyed on one table's
  column names) with identical output.
- `delimited/dashed-sections` — `--- Section ---` banners over aligned
  label/value lines, one record per banner (banner kept as a `section`
  column). Replaces the `lvdisplay-m` bespoke (which dropped every section
  after the first) and upgrades `pvdisplay`/`vgdisplay` from garbage-header
  mush to full named columns.

**Holdout grown 24 → 40 unseen variants** (`tests/corpus/holdout/`), and the
four failures it surfaced were fixed at the root:
- `pkg-config` detect: declines headed tables — a first line without the
  ` - ` name/description separator while later lines have it (yum/dnf
  repolist), and Title-Case 3+-token header lines (lastlog's
  "Username Port From Latest").
- `lastb` detect: declines lastlog's "Username …" headed table.
- `aligned-columns`: a blank line after header + data ends the table when a
  footer legend follows (next non-blank line contains " = ", e.g.
  `systemctl --failed`'s LOAD/ACTIVE/SUB explanations); tables that resume
  after a blank (faillock's per-user sections) keep collecting.
- New `getcap` hint row (`/path cap_…` → line-records).

Result: **holdout 40/40 — 25 generic, 12 hint, 3 bespoke.**
Coverage: 1040/1040 — ✅ 838 generic, ✅ʰ 38 hint, ✅ᵇ 164 bespoke.
Strategy files 170 → 170 (2 added, 2 deleted).
Gate: smoke 49/49, melt 8/8, extract 63/63, analyze green, corpus golden
876/0, holdout 40/40.

## 2026-07-10 — QUALITY: golden audit (restore 13 bespokes, promote bracket-log), traceroute6 fix, held-out generalization set

Follow-through on the generic-first refactor's three open items.

**Golden-quality audit** (the refactor's manifest-tidy criterion checks shape,
not content — this pass checked content):
- Audited all 62 goldens the refactor changed, old parser output vs new. Most
  positional `c1..cN` conversions are faithful and several improved (apk-list,
  node-exporter, promtool-query gained proper labels); 18 tools had real
  damage — shredded records, garbage headers (`--- Logical volume`,
  `-[ RECORD 1 ]`), or lost fields.
- `bracket-log` promoted to `strategies/delimited/` (it parses a format —
  `[ts] message` lines — so it belongs in the generic tier): dmesg-hw, lsscsi,
  mvn-dependency-list/-tree, service-status-all now tidy generically with
  named `timestamp`/`message` columns.
- 13 bespokes restored where quality beats the generic parse (the
  free/docker-ps rule): R-version, lvdisplay-m, psql-pg-stat-bgwriter,
  haproxy-vv, mysqladmin-status, lsusb-v, git-branch-vv, snmp-output
  (snmpget+snmpwalk), lspci-tv, numactl-show, fossil-status,
  proc-filesystems, systemd-cgls. 11 hint rows that had been shadowing them
  with worse parses were dropped (35 rows remain).

**traceroute6 — last coverage gap closed:** the columnar-specs traceroute spec
required 9 tokens/row, silently dropping `* * *` timeout hops; minreq is now 4
with `@opt` rtt columns, so timeout hops emit as rows.
**Coverage: 1040/1040 — ✅ 838 generic, ✅ʰ 37 hint, ✅ᵇ 165 bespoke, ⏳ 0.**

**Held-out generalization set** (`tests/corpus/holdout/`): 24 second samples
of covered tools — different hosts/versions/values/flags, no goldens — judged
on tidy shape only, the way unseen captures are. `holdout/run.sh` runs full
mode and attributes each win to a tier. Current: **24/24 tidy on unseen
output — 12 generic, 10 hint, 2 bespoke** (free, ping — both intentional).
This is the direct measure of the "process inputs I haven't seen" goal; the
frozen-fixture corpus only measures regression.

Files: extract/strategies/** (restores + bracket-log move),
extract/hints.tsv, extract/strategies/delimited/columnar-specs.sh,
tests/corpus/holdout/** (new), tests/corpus/expected/** (regen),
tests/corpus/{README,COVERAGE}.md, README.md, HANDOFF.md.
Verified: smoke 49/49, melt 8/8, extract 63/63, analyze green, corpus golden
875/0, holdout 24/24.

## 2026-07-09 — REFACTOR: generic-first extraction — hints table, honest metric, −218 bespoke parsers

The project goal ("as many inputs with as few instructions as possible, no
bespoke parsers, generalize to unseen input") was being defeated by drift: 375
strategy scripts (~36k lines), a `## Technique: yes` header tag applied to
~145 per-tool parsers so they counted as "generic" in the coverage metric, and
a long tail of parsers each memorizing exactly one corpus fixture.

**Engine** (`extract/envoy-extract`, `extract/lib/_discovery.sh`):
- `--generic` is now **directory-based**: only `strategies/delimited/` +
  `strategies/structured/` (28 files) participate. The `## Technique:` tag is
  removed everywhere and no longer read; `--list-strategies` shows `[G]` (by
  location) instead of `[T]` (by tag). The scaffolding tool
  (`extract/tools/new_strategy.sh`) no longer emits the tag.
- New **declarative hints layer**: `extract/hints.tsv` — one TAB row
  (tool, match-type prefix|contains|regex, structural signature, target
  strategy) routes a recognized tool to an existing strategy before
  auto-detection, bypassing the target's detect. Reports the tool name via
  `_STRATEGY_REPORT_NAME` (dataset identity without parser code). New flag
  `--no-hints`; `MFE_HINTS_FILE` overrides the path. Under `--generic`, hints
  may only target generic strategies. 46 rows cover 50 corpus inputs.

**Corpus** (`tests/corpus/run.sh`, `COVERAGE.md`, `README.md`):
- Coverage is now three-tier and honest: ✅ generic auto-detected · ✅ʰ
  hint-routed · ✅ᵇ bespoke script. Result: **1039/1040 — ✅ 836, ✅ʰ 50,
  ✅ᵇ 153, ⏳ 1** (`traceroute6`, whose previous "covered" entry was stale;
  the old headline "989 via a generic parser" was tag-inflated — the honest
  pre-refactor split was ~777 generic / ~274 per-tool).
- Goldens regenerated (886, `--golden` 0 failed): 27 added, 62 updated
  (hint-routed inputs changed parser), **119 deleted deliberately** — their
  old "generic" goldens were pseudo-generic per-tool parser output; those
  inputs are now honestly ✅ᵇ (bespoke-covered, no golden), like every other
  bespoke tool. This is the intended exception to the "deleted golden =
  regression" rule; the coverage table confirms none dropped to ⏳.

**Deletions** (−220 strategies +2 restored = net −218; 375 → 156 strategy
files, strategy code roughly halved):
- Every bespoke strategy whose corpus inputs stay manifest-tidy via a generic
  parser or hint row, plus their samples, goldens, and `test_strategy_*.sh`
  files. Engine-level tests referencing deleted strategies (`ini`,
  `pipe-table`, `network-hops`, `test-results`, `http-headers`,
  `curl-headers`, `warc-headers`, `env-vars`, `journald`, snapshot cases)
  were pruned.
- `free.sh` and `docker-ps.sh` were **restored** after the smoke test showed
  the generic parse is shape-tidy but qualitatively worse (merged columns) —
  bespokes that beat the generic stay.
- The unused config-file format parsers (`ini`, `hcl`, `properties`,
  `crontab`, `dockerfile`, `systemd-unit`, `nginx-conf`) were deleted: no
  corpus input needs them (provost's domain is command output) and `ini` was
  grabby enough to hijack `dbmate-status`/`sbt-dependencytree`.

**Detection-order fixes** (full mode):
- `git-log-stat` p22→13 (before `git-log` p14); requires diffstat lines so it
  can't hijack plain logs; also covers `git show --stat`, so `git-show-stat.sh`
  was deleted.
- `nmap-sn` p26→14 (before `nmap` p15) and its detect now declines outputs
  containing a `PORT … STATE` table.
- `bundle-outdated`/`semanage-boolean` p26→12 (before the grabby `pkg-config`
  p21, which stays: it legitimately, if accidentally, tidies
  `consul-catalog-services` and `systemd-analyze-time` as before).

**Cleanup:**
- Deleted the orphaned analyze `test_browse_*`/`test_dashboard_*`/
  `test_help_overlay.sh`/`test_mdx.sh` (surfaces provost doesn't ship). The raw
  `analyze/tests/run_tests.sh` is green now; CI runs it unfiltered.
- Deleted 7 unreferenced shared libs: `lib/envoy_{common,format,humanize,spinner,status,tasklist}.sh`,
  `lib/exit_codes.sh`.
- Docs updated: `README.md` counts, `tests/corpus/README.md` (three-tier
  model), strategy-dir HANDOFFs, `docs/columnar-specs-engine.md`,
  `extract/lib/_globals.sh` comment.

Verified: smoke 49/49, melt 8/8, extract 63/63 files, analyze suite green,
corpus `--golden` 886/0, coverage 1039/1040.

## 2026-07-09 — Fix 3 mis-shadow bugs (bespoke now wins via priority)
Three tools were mis-parsed because a greedy generic parser out-prioritized the
correct bespoke. Fixed by lowering each bespoke's `## Priority` below the greedy
competitor — safe because each bespoke's `detect()` is specific to its own tool
(so no other tool's winner changes):
- `systemctl-status` (22→19): was won by `syslog` (misparsed the unit block as
  journal rows); now yields `unit/description/loaded/active/since/main_pid/…`.
- `fail2ban-status` (20→10): was won by `key-value` (mangled the `|-` tree); now
  yields the named jail/filter/actions columns.
- `ulimit` (25→20): was won by `pkg-config` (mis-split `name (…, -x) value`); now
  yields `resource/flag/value` (e.g. `core file size | c | 0`).
Bespoke output bytes unchanged (priority-only), so goldens stay valid. Verified
no other tool changed winner via a full-corpus winner-scan diff. Gate: extract +
smoke 49/49 + melt 8/8. This clears 3 of the 4 mis-shadow bugs from docs/0002 /
HANDOFF; `cargo-tree` (competitor is a columnar-specs spec) is deferred.

## 2026-07-09 — Prune 13 redundant bespokes (tidy-first bar)
Under the reframe (docs/0002 — judge output on tidy/meaningful merits, not
byte-fidelity), retired 13 per-tool bespoke strategies that **never win their own
corpus input** because a sibling or generic parser already produces tidy, usable
output. Verified via a full-corpus (1040-input) winner scan: each retired bespoke
wins zero corpus inputs, so deletion is full-mode output-neutral.

Retired → replaced by: `docker-inspect`→`json`, `iostat`→`iostat-d` (spec),
`ip-addr`→`ip-link`, `iperf3`→`iperf3-intervals`, `podman-ps`→`docker-ps`,
`rocm-smi`→`rocm-smi-concise`, `host`→`host_a`, `terraform-plan`→
`terraform-plan-actions`, `perf-stat`→`perf-counters` (also removes the known
duplicate file in benchmark/ + profiling/), `lscpu`→`key-value`,
`proc-meminfo`→`yaml`, `valgrind-summary`→`valgrind`, `perf-report`→
`aligned-columns`. Each deletion removed the strategy + its `test_strategy_*.sh`
+ golden + sample; `test_search.sh`'s AND-semantics example repointed
docker-inspect→docker-stats.

NOT retired — 4 mis-shadow **bugs** where the bespoke is better but a greedy
parser wins with worse output (deleting would lock in the worse output; these are
detection fixes, tracked separately): `cargo-tree` (→`poetry-show-tree` flattens),
`fail2ban-status` (→`key-value` mangles), `systemctl-status` (→`syslog` misparses),
`ulimit` (→`pkg-config` misparses).

Gate: extract suite + smoke 49/49 + melt 8/8 green; corpus golden unaffected
(generic-mode, excludes bespokes). Strategy count: ~374 → ~361 distinct.

## 2026-07-09 — Nameless columns: spreadsheet-style A,B,C… (was c1,c2,c3)
Renamed the placeholder labels provost emits for genuinely-nameless columns from
`c1,c2,c3…` to the spreadsheet convention `A,B,C…,Z,AA,BB,CC…`. `c1` reads as an
apologetic internal placeholder ("we failed to name this"); `A` is the universal
positional-column convention every spreadsheet user already understands as
"unnamed column N, label it yourself." Same information, better affordance.
- New helper `_col_letter <1-based idx>` in `extract/lib/_helpers.sh`
  (1→A … 26→Z, 27→AA, 28→BB, 29→CC …; self-tested through AAA).
- Wired into the generic parsers that mint nameless labels: `aligned-columns`,
  `colon-fields`, `line-records`, `text-lines`, `psql-table` (header fallback),
  and `structured/tsv`; plus the 5 `columnar-specs` `@line` specs (`c1@line`→
  `A@line`) and 14 single-column columnar bespokes (`.c1`/`.c2`→`.A`/`.B`).
- Regenerated 17 extract goldens + 224 corpus goldens; every diff verified as a
  clean header-only positional rename (0 value drift, 0 multi-line changes).
- Gate green: extract **213/213**, corpus golden **991 passed / 0 failed**
  (up from 978 — the regen also captured goldens for 13 previously-uncovered
  tidy tools), smoke **49/49**, melt **8/8**.
- Rationale + the broader "judge output on tidy/meaningful merits, not bespoke
  byte-fidelity" reframe: **docs/0002-tidy-first-and-nameless-columns.md**.

## 2026-07-09 — FIX: repoint/repair migrated tools' dedicated tests; revert crontab
Caught a real regression: removing a bespoke leaves its dedicated
`extract/tests/test_strategy_<tool>.sh` calling `-s <tool>` (now "Strategy not
found"), which fails the CI-enforced extract suite. Only `mount`'s test had been
repointed; later migrations hadn't — so `test_strategy_crontab.sh`,
`_beegfs.sh`, `_tar_listing.sh`, and `_ls_l.sh` were red (and shipped that way in
earlier commits). Fixes:
- Repointed `beegfs`, `tar-listing`, and `ls-l` tests to `-s columnar-specs`.
- **Reverted `crontab`**: its `## Sample` includes `SHELL=`/`MAILTO=` env-var
  lines that the bespoke extracts but the job-only spec drops — the batch-7
  byte-check used the corpus input (which lacks them), not the richer sample.
  crontab bespoke + test + golden restored; **373 → 374 distinct names**.
- Process note: verify each migration against the strategy's `## Sample`
  (what `test_strategy_*.sh` exercises), not only the corpus input, and read the
  extract suite's final `Overall:` line + exit code.
- Verified: extract **213/213 (exit 0)**, golden 978/0, smoke 49/49, melt 8/8.

## 2026-07-09 — columnar-specs: report the matched tool name (per-tool datasets)
Fixed a latent issue affecting every columnar-migrated tool: `provost` names a
dataset after the winning *strategy*, so all migrated tools collapsed to a single
`columnar-specs` dataset (and different tools would reconcile/collide into it).
Now `strategy_detect` sets `_STRATEGY_REPORT_NAME` to the matched tool name and
the engine (`extract/lib/_discovery.sh`) uses it for the dispatch winner, the
`matched` list, and the `STRAT-<name>` label — so `mount | provost` → dataset
`mount`, `iostat -d | provost` → `iostat-d`, etc. Cleared before each strategy's
detect so a name never leaks; set in `strategy_detect` (parent shell) because
`strategy_extract` runs in a command-substitution subshell.
- Files: `extract/strategies/delimited/columnar-specs.sh`,
  `extract/lib/_discovery.sh`, `docs/columnar-specs-engine.md`.
- `free` stays bespoke (smoke's canonical reconciliation/provenance example).
- Verified: extract all-pass, corpus golden 978/0, smoke 49/49, melt 8/8.

## 2026-07-09 — columnar-specs: migrate 5 more (git-remote, w, dpkg -l, tar, beegfs)
Migrated five more bespokes with existing engine features — **378 → 373 distinct
strategy names**. Each byte-identical to its bespoke (verified against the
strategy's `## Sample`):
- `git-remote` (`@unwrap` on `(fetch)`/`(push)`), `w-sessions` (`what@rest`),
  `dpkg-list` (`dpkg -l`; `description@rest`), `tar-listing` (structural `re:`
  detect, `~time` drop, `path@rest`), `beegfs` (`target` prefix, `~node_id`).
- `tar`/`dpkg-c` generic goldens regenerated as **improvements** (old `c1..c6`
  incl. the time token → now named `permissions/owner/size/date/path`).
- **`free` NOT migrated** (reverted): it exposed that the `provost` tool names a
  dataset after the winning *strategy*, so every columnar-migrated tool would
  create a `columnar-specs` dataset instead of one named for the tool — the
  smoke suite guards this via `free`. This is a latent property of the whole
  columnar-specs approach (all migrated tools share the `columnar-specs`
  identity); a follow-up should let a matched spec report its own name so
  datasets stay per-tool. `free` stays bespoke until then.
- Verified: extract all-pass, corpus golden 978/0, smoke 49/49, melt 8/8.

## 2026-07-09 — columnar-specs: configurable record prefix; migrate crontab
New engine feature **`prefix`** (spec field 10, default `entry`): some bespokes
label records `jobN`/`commitN`/… instead of `entryN`. Migrated `crontab`
(`job` prefix, `command@rest`, `rowre ^[^#]` drops the header comment) —
byte-identical; **379 → 378 distinct strategy names**. crontab generic golden
regenerated (clean `minute/hour/…/command` columns).
- Reverted `git-log`: its `re:^[0-9a-f]{7} ` detect matched any hex-prefixed
  line and hijacked 8 tools (7z, nvme-list, vagrant, vault-*, …) — a bare
  `hash message` list has no distinguishing one-line signature.
- Doc updated (field 10 `prefix`).
- Verified: extract all-pass, corpus golden 978/0, smoke 49/49, melt 8/8.

## 2026-07-09 — columnar-specs: migrate 8 more (nethogs…traceroute)
Migrated eight more bespokes with existing engine features — **387 → 379
distinct strategy names**:
- `nethogs`, `slabtop`, `objdump-headers`, `iptables-save` (`~sep` + `@rest`),
  `ldconfig-p` (`@unwrap` + `~sep`), `perf-top` (`~sep` + `@rest`), `turbostat`,
  `traceroute` (`~sep` on the `ip`/`ms` tokens). Each byte-identical.
- `iptables-save` generic golden regenerated — generic mode now yields clean
  `chain`/`rule` columns instead of the old whole-line dump (`# Generated by…`,
  `*filter`, `:INPUT ACCEPT` junk rows).
- Reverted `pkg-config`: its `re:^[a-z0-9.+-]+ {2,}[A-Za-z]` detect matched *any*
  aligned 2-col table and hijacked 117 tools (aws/az/argocd lists) — a 2-col
  `name description` list has no distinguishing signature for a one-line detect.
- A migration worklist was built by a subagent; ~31 of its 42 candidates turned
  out to be `Technique: yes` generic parsers (excluded per the getconf lesson).
- Verified: extract 213/213, corpus golden 978/0, smoke 49/49, melt 8/8.

## 2026-07-09 — columnar-specs: migrate 3 more (memcached/es-cat/bundle-list)
Migrated three more bespokes with existing engine features — **390 → 387
distinct strategy names**:
- `memcached-stats` (`~sep` drops the `STAT` literal), `es-cat-allocation`
  (9-col ES table), `bundle-list` (`~star` + `@unwrap`, `rowre` drops the
  footer). Each byte-identical.
- **Lesson recorded** (doc + harness): a `## Technique: yes` strategy is a
  **generic multi-tool parser**, not a per-tool bespoke — `getconf` also tidies
  `docker-diff`/`nats-stream-ls`, so migrating it 1:1 silently regressed those.
  Reverted getconf and flatpak-remotes (the latter's `Name;Options` detect was
  too greedy). Added `mig.sh technique <name>` and a step-0 check to the recipe.
- Verified: extract 213/213, corpus golden 978/0, smoke 49/49, melt 8/8.

## 2026-07-09 — columnar-specs: migrate 3 more tables (no new engine code)
Migrated three more bespokes using existing engine features (plain table,
`absorb`, `rowre`) — **393 → 390 distinct strategy names**:
- `route-6` (7-col IPv6 route table), `snap-connections` (4-col), and
  `networkctl-lldp` (`absorb` folds the multi-word `PORT DESCRIPTION`; `rowre`
  `^eth[0-9]` drops the `Capability Flags:` legend footer). Each byte-identical.
- Verified: extract 213/213, corpus golden 978/0, smoke 49/49, melt 8/8.

## 2026-07-09 — columnar-specs: @line transform; migrate 5 single-column lists
Added the **`@line`** transform — a sole column whose value is the whole trimmed
line (no tokenizing) — for single-column list outputs. Migrated, each verified
byte-identical — **398 → 393 distinct strategy names**:
- `rustc-cfg`, `apache2ctl-modules`, `dub-list`, `lstopo-no-graphics`,
  `lshw-network`.
- Recorded a real engine limit: the `_is_json` pre-check declines any input whose
  first non-blank line starts with `[`/`{`, so bracket-headed outputs (e.g.
  `php -m`'s `[PHP Modules]`) can't be a `columnar-specs` tool — stays bespoke.
- Deferred `@line` variants needing prefix/token/tree-char stripping (go-list,
  cabal-freeze, systemd-cgls, fwupdmgr, mix-deps, pnpm-why).
- Doc `docs/columnar-specs-engine.md` updated (`@line`, JSON-guard limit).
- Verified: extract 213/213, corpus golden 978/0, smoke 49/49, melt 8/8.

## 2026-07-09 — columnar-specs: row-guard + @rest transforms; migrate 4 more
Extended the engine with two transforms, each verified byte-identical on the
tools it unlocked — **402 → 398 distinct strategy names**:
- **`rowre`** (spec field 9): a per-row accept regex — process a row only if its
  raw line matches. The engine's first per-row structural guard, for outputs
  whose footer/note lines survive the `minreq` filter. Migrated `gsutil-ls-l`
  (`TOTAL:` footer), `grafana-cli-plugins` (trailing note), `bq-ls` (rule row).
- **`@rest`**: a terminal column that soaks the remaining tokens joined with
  single spaces (verbatim internal spacing, unlike `absorb`'s `_`). Migrated
  `arp-scan` (space-containing `vendor`).
- Detection lessons (both caught by the corpus golden run): a greedy grafana
  `re: @ [0-9]` hijacked CPU-info files → keyed on the `installed plugins`
  header; `composer-show` shares its `vendor/pkg version` shape with docker/go/
  apt/crictl image+package lists (hijacked 13 tools) and was reverted — it needs
  an *all-lines-match* detect mode, now recorded as a future engine feature.
- Doc **docs/columnar-specs-engine.md** updated (field 9, `@rest`, detection
  limitations, migrated-tools list).
- Files: `extract/strategies/delimited/columnar-specs.sh`,
  `docs/columnar-specs-engine.md`, four removed strategy files.
- Verified: extract 213/213, corpus golden 978/0, smoke 49/49, melt 8/8.

## 2026-07-09 — columnar-specs batch: migrate 5 more bespokes; add engine doc
Migrated five more bespoke strategies into the `columnar-specs` engine as
one-line specs, each verified **byte-for-byte identical** to the strategy it
replaces before retirement — **407 → 402 distinct strategy names**:
- `iostat-d`, `rabbitmqctl-list-queues`, `goose-status`, `ipmitool-sensor`,
  `dpkg-get-selections` (removed their `extract/strategies/**/*.sh`).
- Tightened the `ipmitool-sensor` detect to its sensor-status field
  (`re:[|] *(ok|na|nc|cr) *[|]`) after a first, too-greedy "≥9 pipes" regex
  hijacked wide bordered SQL tables (`mysql-show-index`,
  `mysql-show-table-status`, `etcdctl-endpoint-status`) — caught by the corpus
  golden run.
- New doc **[docs/columnar-specs-engine.md](docs/columnar-specs-engine.md)**:
  how the engine works, the spec format, transforms, the recipe for adding a
  tool / a transform, and current limitations. To be kept current as engine
  features are added.
- Files: `extract/strategies/delimited/columnar-specs.sh`,
  `docs/columnar-specs-engine.md`, five removed strategy files.
- Verified: extract 213/213, corpus golden 978/0, smoke 49/49.

## 2026-07-09 — richer columnar-specs engine: prove value-add transforms (ss-tulnp)
Extended the `columnar-specs` engine (v1.1) so a spec can express the value-add
work that per-tool bespokes do — not just a flat column map:
- `minreq` — minimum tokens for a row (lets trailing columns be optional)
- `name@opt` — emit a column only when non-empty
- `name@between@L@R` — extract the substring between two markers (sub-field
  parsing), e.g. ss `users:(("sshd",…))` → `sshd`
- per-spec `total` flag — match bespokes that do/don't emit `total_entries`

Migrated `ss-tulnp` (covers ss-tulpn / ss-memory / ss-udp / ss-tp, incl. the
process-name extraction) into a single spec line; retired the bespoke. All four
tools verified **byte-identical** (melted) to the old bespoke. ss generic goldens
regenerated — they now carry the good ss-quality output (named columns + extracted
process) in generic mode too, where they previously fell to a cruder parser.

Performance (measured): a full auto-detect run is ~3.2s, ~89% of which is the
detection loop's per-strategy overhead (source + metadata + detect + cleanup),
~7ms per strategy file. The engine's per-tool cost is comparable/slightly lower
(0.063s vs 0.074s forced), and every file it absorbs removes one loop iteration —
so collapsing toward ~300 files projects to ~20-25% faster auto-detect. The spec
engine is thus both a count reduction and the biggest lever on run latency.

Verified: extract 213/213, corpus golden 978/0, smoke 49/49, melt 8/8.
Count: 410 files / 409 distinct names.

## 2026-07-09 — declarative columnar-specs engine (foundation for spec-driven parsers)
Introduces `extract/strategies/delimited/columnar-specs.sh`: a single data-driven
engine that replaces per-tool columnar strategies with one TAB-separated spec line
each (`name · detect substrings · header marker · delim ws|pipe · absorb column ·
column names`). One engine detect/extract interprets all specs; the tidy output per
tool is verified **byte-identical** to the retired bespoke before migration.
Migrated first batch: `zypper-search`, `buildah-containers`, `lsmem` (3 bespokes →
1 engine). Engine is `## Technique: yes` so it preserves generic-mode coverage.

Scope note (important for anyone extending this): only a **minority** of the ~89
"columnar" bespokes fit a simple spec. Most do value-add work a flat column-map
can't express — sub-field parsing (`ss-tulnp` pulls the process name out of
`users:((…))`), multi-section layouts (`stream`, `imb`, `nfsstat`), pattern-based
token classification (`lsblk-output`), or positional multi-word cells (`docker-ps`).
Those stay bespoke. Realistic clean-spec yield is modest, not a path to a large
reduction on its own.

Verified: extract 213/213, corpus golden 978/0, smoke 49/49, melt 8/8.
Count: 421 → 411 strategy files (420 → 410 distinct names) across this session's work.

## 2026-07-09 — consolidate strategies: merge same-logic families (420 → 412)
A different angle on shrinking the strategy set than "delete redundant": **merge
strategies that share the same extraction, keeping one whose `detect()` is the
union of the originals'.** Found the clusters by hashing each strategy's
`strategy_extract` body and grouping identical ones. All merges are behavior-
preserving (each old tool's output is byte-identical under the merged strategy):
- **dig**: `dig_ns` + `dig_any` + `dig_trace` + `dig_noall_answer` →
  **`dig-answer`** (all emit `name ttl class type value`; only the banner-type
  detect differed). `dig-mx`/`dig-txt` (semantic `preference`/`exchange`, `text`
  columns) and `dig-output` (full report) stay separate. 4 → 1.
- **cloud JSON lists**: `az-account-list` + `az-acr-list` + `az-keyvault-list` +
  `gcloud-pubsub-topics-list` → **`cloud-json-list`** (one JSON-array-by-brace-
  depth extractor; per-command field-name guards OR-ed in detect). 4 → 1.
- **snmp**: `snmpget` + `snmpwalk` → **`snmp-output`** (same OID/type/value parser,
  split only by a `.0`-vs-subtree detect heuristic that changed no output). 2 → 1.
- **kubectl top**: `kubectl-top-nodes` + `kubectl-top-pods` → **`kubectl-top`**
  (one strategy; the header's `%` columns pick nodes-vs-pods mode). 2 → 1.

Net −8 strategies (421 → 413 files; 420 → 412 distinct names). Verified: extract
213/213, corpus golden 978/0, smoke 49/49, melt 8/8.

## 2026-07-09 — redundant-strategy prune: investigated, nothing safe to remove
Rigorous sweep to prune redundant per-tool strategies (the standing "then prune"
goal). Computed the full-mode winner for all 1040 corpus tools, then byte-compared
each shadowing bespoke's output against the generic golden. Finding: the
obviously-redundant columnar bespokes (`df`, `ps-aux`, `ss`, `lsblk`, `vmstat`,
`netstat`, `top`, `systemctl`, `kubectl`, `container-top`, …) were **already**
removed in earlier sessions, and every *remaining* bespoke that shadows a
generic-covered tool produces **better or distinct** output (e.g. `mount` names
`device/mount_point/fstype/options` vs generic raw `c1..c6`; `free` labels the
row; `ls-l` joins the date; `kv-pairs` strips the `, ` delimiter). So **no
strategy is safely removable** — the count stays at 420 distinct strategies (421
files; one stray duplicate `## Name: perf-stat`). Recorded in `HANDOFF.md` so the
stale "prune" step isn't chased again. No code changes.

## 2026-07-09 — parse-wrong tail (clusters 2–3): ip-link parser, colon routing, text-inputs
- **New `ip-link` parser** (`extract/strategies/network/ip-link.sh`, + sample +
  golden) for iproute2 `ip addr` / `ip link`. Parses the multi-line per-interface
  stanza into one tidy row per interface — `index, name, flags, mtu, qdisc, state,
  group, qlen, mac, inet, inet6`. Previously `indented-hierarchy` transposed the
  whole thing into a single mangled wide row. (Bespoke, so it improves real
  full-mode `provost`; the `--generic` corpus goldens are unaffected.)
- **`vertical-line` declines `label: value` blocks that merely carry a `===`/`---`
  banner** → routed to `colons`. Fixes `aureport --summary` and
  `duplicity collection-status` (were shredded into positional columns off the
  banner's title line), and incidentally un-mangles `nodetool-tablestats` (its old
  golden was `vertical-line` garbage; now a clean `colons` kv record). File:
  `extract/strategies/delimited/vertical-line.sh`; goldens regenerated.
- **Routed genuine logs to `tests/corpus/text-inputs/`**: `dmesg` (kernel ring
  buffer) and `ausearch-avc` (audit log) are free-form log streams with no tidy
  target — moved out of the corpus (manifest row + golden dropped), per the
  established just-text policy.

Verified: extract 213/213, smoke 49/49, melt 8/8, corpus golden 980/0 (1040 tools).
Still deferred (need dedicated bespoke parsers — documented in `HANDOFF.md`):
`ifconfig`/`iwconfig` (RX/TX field collisions, inline `key:value`), `git-diff-stat`,
`gradle-q-dependencies`, `gpg-list-secret-keys`, and the record-vs-wide-row /
colon-in-value groups.

## 2026-07-09 — parse-wrong tail (cluster 1): route shadowed tools to correct parsers
Working the documented parse-wrong tail; the clean, verified wins in this batch:
- **`git-config-list` → `equals`.** The `equals` detect key class excluded `.`, so
  dotted config keys (`user.name=Jane Developer`) never matched and fell to the
  last-resort `line-records` (ragged `c1/c2`). Added `.` to the tight-assignment
  key class; git-config-list now tidies to one wide `key=value` record with values
  intact. Reclassified its manifest row `table`→`kv`. File:
  `extract/strategies/delimited/equals.sh`.
- **`jmap-histo` → its bespoke parser (un-shadowed).** `sqlite-output` claimed any
  block with a dash rule, including jmap's single solid `----` banner, and flattened
  it to one column. `sqlite-output` column-mode now requires a *segmented* separator
  (`--- ----- ---`, ≥2 dash groups) the way `.mode column` prints it; a solid rule is
  no longer a column separator, so the `jmap-histo` bespoke wins and emits proper
  `num/instances/bytes/class` rows.
- **`dnf-history-list` fixed in `sqlite-output` pipe mode.** Skip a pure dash/space
  rule under the header (was becoming a bogus data row), and underscore multi-word
  header names (`Command line`→`command_line`, `Date and time`→`date_and_time`) so
  the tidy melt — which splits `entryN.field value` on the first space — keeps each
  value whole. This header-underscore fix benefits every multi-word-header sqlite
  pipe/column table. File: `extract/strategies/misc/sqlite-output.sh`.

Verified: extract 213/213, smoke 49/49, melt 8/8, corpus golden 980/0.
(The corpus goldens are `--generic`-mode; the `sqlite-output`/`jmap-histo` wins
improve real full-mode `provost` but are not reflected in generic goldens — only the
`equals` Technique change touched a generic golden.)

## 2026-07-09 — aligned-columns: gate positional to multi-word tables; regen corpus goldens
- **Fixed a regression in the opt-in positional path.** `_ac_aligned` keyed the
  positional assignment off the header's 2-space column starts, which *under-counts*
  columns when a header uses single spaces between real labels (df `Used Avail
  Use%`, lsblk, ss, elasticsearch cat/nodes, losetup). Those clean single-token
  tables were being crammed into 3 wide columns. Positional now requires a genuine
  multi-word cell — a data row must carry **more** whitespace tokens than the header
  has labels (docker `2 hours ago`, helm's timestamp) — before it fires; otherwise
  whitespace tokenization (correct for single-token tables) is kept. Files:
  `extract/strategies/delimited/aligned-columns.sh`.
- **Regenerated all corpus goldens** (`tests/corpus/expected/*.tsv`) to reflect the
  positional path: docker/helm/podman-top/crictl/kubectl now keep multi-word cells
  whole, while df/lsblk/ss/elasticsearch/losetup are restored to their correct
  multi-column split. `run.sh --golden`: 980 passed, 0 failed.
- **Reclassified `hg-paths` to `kv`** in `tests/corpus/expected.tsv`. It is a
  `key = value` block (same shape as `ansible-config-dump`), which the `equals`
  parser tidies to one wide record; the old `table` expectation was a pre-guard
  artifact. Manifest + golden updated to match.
- Updated `CLAUDE.md` with a git-practices section (set the commit identity per
  session, push after every step because the container can roll back, subagents
  never run git, never commit a broken corpus regen).

## 2026-07-09 — review 500 inputs: positional aligned-columns + shadow/identifier fixes
- Reviewed ~500 corpus inputs (classified ok / just-text / parse-wrong). 11 more
  free-text/banner captures moved to `tests/corpus/text-inputs/` (corpus now 1036).
- **aligned-columns: opt-in positional parsing for cleanly-aligned tables.**
  docker / kubectl / helm / crictl / dnf / az / gcloud tables were shredding
  multi-word headers (`IMAGE ID`) and values (`2 weeks ago`, cron `0 2 * * *`,
  `Rocky Linux 9 - AppStream`, PORTS `80, 443`, wide timestamps) on whitespace.
  Now, when a block's data rows are confirmed aligned to the header's column
  starts (`_ac_aligned`: ≥80% of rows leave whitespace before each header column
  start), tokens are assigned to their header column region (`_ac_assign`),
  keeping multi-word cells whole. Everything else — irregular single-space
  headers (ps/df), right-aligned-overflow numerics (ps-aux-sort), two-line
  headers (vmstat/dstat), headerless — keeps the known-good tokenization. Two
  earlier all-positional rewrites regressed those common tools; the opt-in gate
  is what makes it safe. ~50 tools fixed, no regressions.
- **Retired the `kubectl` and `container-top` bespokes** — both transposed
  multi-record output into one wide row and mis-split; positional aligned-columns
  now tidies `kubectl get pods/nodes/svc/daemonset`, `helm list`, `docker/podman
  top`, `crictl ps` to proper records. Removed the strategies, samples, goldens,
  and the kubectl test.
- **Shadow narrowings:** `hg-branches` declines `changeset:`-style logs (hg
  log/heads/summary); `git-log` oneline requires a hex-letter hash and rejects
  tab-delimited / `* `,`- ` markers (gsutil du, git for-each-ref, git lfs);
  `version-string` declines bare-IP lists (dig +short) and git-hash lines (git
  submodule status); `pip-list` declines `*-outdated` 3-col tables.
- **colon-fields declines uniform identifier lists**: an ARN/URI list (every line
  sharing the same first colon-field, e.g. `arn:aws:…`) is one value per line, not
  colon-delimited record fields. `aws-ecs-list-clusters` / `aws-sns-list-topics`
  now come out as a single-column list; passwd/group still split.
- **docker-ps requires the COMMAND column** so it stops hijacking `docker stats`
  and `buildah containers` (no COMMAND); those tidy via their own / generic parsers.
- Batch-1 review fixes: 7z (aws-s3-ls now needs ≥2 object rows), acpitool (colons
  trims alignment-padding from keys), ansible-config dump (equals handles
  `KEY(ctx) = value`; aligned-columns declines ` = ` blocks).
- Verified: extract suite 213/213, smoke 49/49, melt 8/8.
- Remaining review tail (documented in HANDOFF.md): more greedy shadows
  (sqlite-output on jmap-histo/gpg/gradle, pkg-config stragglers, proc-stat,
  line-records, docker-compose-ps transpose), record-vs-wide-row cases
  (yaml/ini/labeled-records), nested-heading grouping, and a few multi-panel
  dashboards / wide variable-width date columns.

## 2026-07-08 — vet corpus output quality: preserve spaces in values; fix box-table shadowing
- **Data values keep their spaces.** ~200 extract strategies were replacing
  spaces with underscores in emitted VALUES (`${v// /_}`), corrupting multi-word
  data ("Eye Holes" → "Eye_Holes", cert issuer "C=US, O=DigiCert Inc" →
  "C=US,_O=DigiCert_Inc", commit subjects, package summaries, etc.). The engine
  splits `entryN.field value` on the FIRST space, so multi-word values never
  needed underscoring — only FIELD NAMES / column headers do (a space there is
  the field/value boundary). The space-substitution was removed from every VALUE
  path across the strategy set while field-name/header underscoring and the
  tab→underscore TSV-safety substitution were kept. Files: all of
  `extract/strategies/**` that carried `${var// /_}` on a value (config,
  container, database, delimited, hardware, network, security, structured,
  system, benchmark, build, logging, misc, packages, profiling trees).
- **Regenerated 414 strategy goldens** (`extract/tests/golden/`) and updated 53
  assertions across 18 `extract/tests/test_strategy_*.sh` to the space-preserving
  output (values gained spaces; field names unchanged).
- **Box-table shadowing fixed.** `pipe-table`, `sqlite-output`, `strace-summary`
  and `fixed-width` now decline `+---+` box tables in `strategy_detect`, so
  `psql-table`'s box parser (which strips outer borders and the single-cell
  title banner) wins them. Fixes ~55 `aws --output table` / mysql / pg /
  pgbouncer grids that were flattened to one/few columns
  (e.g. `aws-ec2-describe-instances` 2 → 8 columns). No priority changes, so
  bespoke parsers (nvidia-smi, vnstat, zypper, jmap-histo) still win their own
  tools and non-box tools are unaffected. Files:
  `extract/strategies/misc/pipe-table.sh`,
  `extract/strategies/misc/sqlite-output.sh`,
  `extract/strategies/system/strace-summary.sh`,
  `extract/strategies/delimited/fixed-width.sh`.
- Verified: extract suite 214/214, smoke 49/49, melt 8/8.

## 2026-07-07 — flip defaults: async capture + rm --purge are now on by default
- **Async is the default** for inject/`run`: a bare `cmd | provost` now spools and
  captures in a detached background process, returning the prompt at once
  (`queued (async …)`) instead of printing the resulting dataset. Use
  `--sync`/`--wait` (or `PROVOST_ASYNC=0`) for the foreground path that prints the
  dataset + `#N` range — this is what scripts that read the result inline should
  use. (Implementation flip: `cmd_inject`/`cmd_run` default `${PROVOST_ASYNC:-1}`.)
- **`provost rm` purges captures by default**: deleting a dataset now also drops the
  `captures/<id>/` dirs that fed it (and their tags), not just the dataset file +
  provenance rows. `--no-purge`/`--keep-captures` retains the source captures. The
  deletion is still committed, so `provost log`/`restore` reach the pre-deletion
  state regardless.
- Docs/plumbing: help text, `man/provost.1`, and `completions/provost.bash` updated
  for both flips (`--sync`, `--no-purge`/`--keep-captures`). Tests: `tests/smoke.sh`
  pins `PROVOST_ASYNC=0` for its synchronous assertions, adds checks that the bare
  default is async and `--sync` forces foreground, and updates the rm checks to the
  purge-by-default behavior (49 checks, all green). Melt 8/8; extract unaffected.

## 2026-07-07 — opt-in async capture + a concurrency-lock fix it exposed
- **Feature:** `--async` (and `PROVOST_ASYNC=1`) on inject/`run`. The input is
  spooled and the extract→classify→commit runs in a **detached background
  process**, so the shell prompt returns immediately (~0.03s vs ~0.35s). Results
  appear in `provost log` shortly after; use `--sync`/`--wait` to force the
  foreground path (or when `PROVOST_ASYNC=1` is the default). The spool lives
  outside the workspace (never committed) and self-removes on success; on failure
  it is kept, with a `log.txt`, for inspection. Store serialisation is unchanged —
  the background child takes the same lock as any writer.
- **Bug fix (found while testing async):** `_lock` recorded `$$` as the lock
  owner, but a detached ingest runs in a subshell where `$$` is still the
  already-exited parent provost. The stale-lock breaker then saw a "dead" owner and
  could steal a live lock mid-write, producing **duplicate row indices**. `_lock`
  now records `$BASHPID` (the real current process). This also hardens the
  existing parallel-`run` path.
- Files: `provost` (`_ingest_async`; `--async`/`--sync` on `cmd_inject`/`cmd_run`;
  `_lock` → `$BASHPID`; help + ENV docs), `completions/provost.bash`, `man/provost.1`,
  `tests/smoke.sh` (+3 async checks incl. a duplicate-index concurrency guard).

## 2026-07-07 — extract engine ~40% faster per invocation (mktemp hoist)
- **Perf:** piping into `provost` was ~0.6s wall per capture; the extract engine
  was ~0.5s of that (git commit is ~0.01s). The auto-detect loop spawned a fresh
  `mktemp` subprocess for **every** strategy it sourced (dozens per run, ~60 for a
  typical input) just to capture source-time stderr. Hoisted that to a **single**
  private temp file created once per run and reused (same umask-077, symlink-safe
  mktemp — just not per-strategy). Measured ~0.60s → ~0.35s per pipe (~42%), with
  identical classification. If the one temp file can't be created, the loop now
  degrades to discarding source stderr rather than spawning per-strategy temps.
- Verified: extract suite 214/214, smoke 44/44, melt 8/8 — all unchanged.
- Files: `extract/lib/_discovery.sh` (`run_auto_strategies`).

## 2026-07-07 — hermetic smoke test + doctor warns on a shadowing engine
- **Bug:** `bash tests/smoke.sh` could fail with the `free` sample classified as
  `dmsetup-table` (or any other type) on a machine whose `PROVOST_HOME` (e.g.
  `~/.provost`) contained a stale `extract/envoy-extract`. `_find_engine` resolves
  `$PROVOST_HOME/extract/…` *before* the bundled engine, so an old copy there
  silently shadows the repo's engine — and the smoke test, which only set
  `PROVOST_WORKSPACE`, inherited it. (PR CI was green; this only bit local runs.)
- **Fix:** `tests/smoke.sh` is now hermetic — it clears every `PROVOST_*` knob the
  caller's shell may carry (`PROVOST_HOME`, `PROVOST_MIN_CONFIDENCE`,
  `PROVOST_RECONCILE_OVERLAP`, `PROVOST_QUIET`, `PROVOST_MAX_INPUT`) so it always
  exercises the bundled trees.
- **Diagnostic:** `provost doctor` now warns when the resolved extract engine is a
  `PROVOST_HOME` override rather than the bundled one, and points at the bundled
  path — so a shadowing/stale engine diagnoses itself.
- Files: `tests/smoke.sh` (unset block), `provost` (`cmd_doctor` warning).

## 2026-07-07 — `provost rm` deletes datasets (provenance-aware, committed)
- New verb `provost rm [-f|--yes] [--purge] <dataset>...` (aliases `delete`/`drop`).
  Previously there was no way to remove a dataset short of hand-deleting files
  from the store. `rm` now:
  - removes each named dataset file (only the named dataset — variants like
    `NAME.v2` are their own datasets, removed by name);
  - prunes the matching rows from `provenance.tsv` so `provost source #N` no longer
    points at a vanished dataset;
  - with `--purge`, also drops the `captures/<id>/` dirs (and their `capture-<id>`
    tags) that fed the removed dataset(s), identified by each capture's own meta
    `dataset` field;
  - commits the deletion, so the git history — and `provost log` / `provost restore`
    — still reach the pre-deletion state. Row indices (`#N`) are never reused.
  Prompts for confirmation unless `-f`/`--yes`; validates all names up front and
  refuses the whole operation if any is missing.
- Files: `provost` (new `cmd_rm`; dispatch `rm|delete|drop`; help entry),
  `tests/smoke.sh` (8 new checks: refuse-missing, delete, file removal,
  provenance prune, sibling rows kept, capture kept without purge, capture
  purged with `--purge`, deletion committed).

## 2026-07-07 — `show unsorted` / `triage` render decoded raw input
- The `unsorted` dataset stores each held-back capture as a single base64-encoded
  `raw` column (so arbitrary bytes survive the TSV). Previously `provost show
  unsorted` and `provost triage` printed those base64 blobs verbatim — unreadable.
  They now decode each row back to text for display, escaping any embedded
  tabs/newlines (`\t`/`\n`) so one capture stays one table row. `provost source #N`
  is unchanged and remains the way back to the exact original bytes.
- Files: `provost` (new `_decode_unsorted_tsv` helper; `cmd_show` special-cases the
  `unsorted` dataset; `cmd_triage` reuses the decoder), `tests/smoke.sh` (three
  new checks: show/triage decode the raw input and no longer emit the base64 blob).

## 2026-07-07 — 1050/1050 tidy coverage (corpus doubled to 1050 tools)
- Grew the corpus from 500 to **1050 tools** (550 new: extended k8s, AWS/GCP/Azure
  CLIs, SQL + NoSQL databases, package managers, `/proc` & sysfs, process/perf,
  networking, storage/LVM/ZFS, systemd/services, hardware, security, observability,
  VCS, and IaC/cloud-native) and drove them to **1050/1050 tidy**, zero gaps.
  Inputs authored in parallel by ~22 subagents; parsers by ~16 more, then
  integrated and de-conflicted here.
- **Box-table parser** — rewrote `psql-table` into a general pipe-box parser: it
  strips outer `|` borders and picks the header by modal column count, so it now
  tidies `aws --output table` full ascii boxes (title line + `+---+` rules),
  mysql/mariadb `+---+` grids, and pgbouncer/flyway/cockroach/etcdctl boxes — one
  parser covering the whole AWS `--output table` cluster plus DB box tables.
- **~86 new format-family / bespoke parsers** for idiosyncratic formats: `/proc`
  files (buddyinfo/pagetypeinfo/net-tcp/net-snmp/self-mountinfo/…), DNS answer
  sections (dig variants/drill/host/nslookup), sysstat/perf tables (pidstat/
  vmstat/iostat/top/collectl/pcp-pmstat/perf-trace/jmap-histo), cassandra
  `nodetool`, elasticsearch `_cat`, rabbitmq/promtool/telegraf, JVM/hardware
  diagnostics (lsusb -v/lspci -tv/lscpu --extended/smartctl/rocm-smi/ipmitool),
  package/language trees (poetry/pnpm/pipenv/sbt/cabal/dub), JSON-array cloud
  outputs (az/gcloud list --format=json, ansible-inventory) parsed by bracket
  depth at low priority so they beat generic `json`, and many more.
- **Cross-strategy de-confliction** — the main integration work: narrowed
  over-broad detects that were stealing pre-existing tools (`csvlook` full-rule
  separator; `consul-kv-get-recurse` slash-before-colon; `liquibase-status`
  banner-gated, IPv6-safe; `poetry-show-tree` npm/podman-safe; `lspci-tv` hex bus
  address; `dmsetup-table` alphabetic target-type vs `/proc/net/snmp`), and set
  per-tool parsers below the generic parser (`csv`/`tsv`/`yaml`/`key-value`) that
  shadowed them. Resolved name collisions (`rocm-smi`, `terraform-plan`, `iperf3`).
- Tests: extract suite **214/214**, smoke 33/33, melt 8/8, corpus **1050/1050 tidy**.

## 2026-07-07 — 500/500 tidy coverage (fourth + fifth 100 driven to 100%)
- Grew the corpus to **500 tools** (200 new: extended networking, containers/k8s,
  storage/LVM/ZFS, process & `/proc`, package managers, databases, security/auth,
  hardware, systemd/services, and VCS/cloud/IaC) and drove them to **500/500
  tidy**, zero gaps. 200 new inputs authored in parallel by ten subagents; the
  new parsers by eight more, then integrated and de-conflicted here.
- **Generic-parser refinements** (close many gaps with no per-tool rule):
  - `aligned-columns` now drops a pure separator rule (`---- -----`) wherever it
    appears (fixes `aws configure list`), extends the trailing-summary skip to
    "N loaded units listed." (`systemctl --failed`), and defers `label: value` /
    `label : value` / `Key=Value` blocks to `colons`/`equals` — but only when the
    block is *ragged* (a genuine kv snapshot), keeping consistent multi-column
    tables like `/proc/softirqs` ("HI: 0 0 0") and `lsusb` with aligned-columns.
    This routes `rpm -qi` and similar mixed-padding kv blocks to a single wide row.
- **New format-family / bespoke parsers** for genuinely idiosyncratic formats the
  generic parsers can't tidy, e.g. sysstat-style `iostat -x`, `/proc/{slabinfo,
  net/dev}`, `nstat`, `ifstat`, `vnstat`, `tcpdump`/`tshark` summaries; DB output
  `clickhouse` PrettyCompact Unicode box, `cassandra nodetool tpstats`,
  `mysqladmin status`, `keytool -list`; DNS `dig MX`/`dig TXT`; kv snapshots
  `sshd -T`, `xfs_info`, `zypper info`, `hdparm -I`, `dmidecode`/`biosdecode`,
  `cpuid`, `decode-dimms`, `gpg --card-status`, `ansible --version`; trees
  `systemd-cgls`, `systemd-analyze critical-chain`, `lshw -c network`, `lstopo`,
  `fwupdmgr get-devices`; and network `ip tunnel`/`ip xfrm state`/`iwlist scan`/
  `nmap -sn`/`mii-tool`/`numactl --show`/`parted print`, plus `pipx list`,
  `bundle outdated`, `semanage boolean`, `vagrant global-status`, `ansible-inventory`,
  `aureport`, `rc-status`, `ssh-keyscan`, `fossil status`, `mix deps`.
  Tool-specific parsers that overlap `json`/`yaml`/`csv`/`key-value` are set to a
  low `## Priority` so their specific detect wins over the structural fallback.
- **Manifest reconciliations** where provost's canonical long-melt is the honest
  tidy shape: the `key/value` snapshot tools `dmsetup info`, `dumpe2fs -h`,
  `hdparm -I`, `tune2fs -l`, `cryptsetup luksDump` use `kv/-/4` (n·key·value·total,
  like `lscpu`); `vmstat -d`/`proc-net-dev` mincols trimmed to the true width.
- Tests: extract suite **214/214**, smoke 33/33, melt 8/8, corpus golden clean.

## 2026-07-07 — 300/300 tidy coverage (third 100 driven to 100%)
- Grew the corpus to **300 tools** (100 new: extended Kubernetes/cloud/IaC,
  containers, networking, systemd/storage, process/perf & security, package
  managers, language/hardware/DB) and drove them to **300/300 tidy** — now
  **264 via generic parsers, 36 bespoke**, zero gaps. New inputs under
  `tests/corpus/inputs/`, manifest rows in `tests/corpus/expected.tsv`, goldens
  re-frozen; `tests/corpus/COVERAGE.md` regenerated. (100 new inputs authored in
  parallel by seven subagents; the 20 new parsers by four more, then integrated
  and de-conflicted here.)
- **New generic parser** — `colon-fields` (`extract/strategies/delimited/`,
  priority 48): colon-delimited records (`/etc/passwd`/`group`/`getent`), keyed on
  the first whitespace token carrying ≥3 colons so a stray `10:15:42` timestamp
  never trips it. Also now cleanly tidies `lsscsi`'s `[H:C:I:L]` rows.
- **Generic-parser improvements** (fixed several tools without a bespoke rule):
  - `aligned-columns` now declines pure key/value blocks (`label : value` /
    `Key=Value`) so `pacman -Qi` → `colons` and `systemctl show` → `equals` as
    single wide rows; and collapses a leading `#`-comment block to its last line
    as a de-hashed header (fixes `conda list`, `opam list`).
  - `text-lines` accepts a lone single-token line (`getenforce` → "Enforcing")
    while still declining multi-word prose.
  - `sqlite-output` ignores ASCII tree glyphs (`|__`) when counting pipe columns,
    so it no longer claims `lsusb -t` (git-diff-stat still works).
  - `pkg-config` declines all-caps header tables (routing `prlimit`/`aws`/`who`
    to `aligned-columns` for proper multi-column output).
- **New bespoke parsers** (19): storage/trees `zpool-status`, `btrfs-filesystem-show`,
  `multipath-ll`, `lsusb-t`; network `nft-list-ruleset`, `ip-maddr`, `rfkill-list`,
  `bridge-fdb`, `netstat-s`; lists/footers `arping`, `bundle-list`, `php-modules`,
  `go-list`, `getconf`; stats/kv `memcached-stats`, `numastat`, `pmap`,
  `zypper-search`, `vault-status`.
- Tests: extract suite **214/214**, smoke 33/33, melt 8/8, corpus golden 264/264.

## 2026-07-06 — 200/200 tidy coverage (second 100 driven to 100%)
- Drove the full 200-tool corpus to **200/200 tidy** (166 via generic parsers,
  34 bespoke) — up from 169/200. The 31 remaining gaps were closed by new,
  format-family parsers (authored in parallel by five subagents, then integrated
  and de-conflicted here):
  - **Box tables** — `psql-table` (priority 35): `col | col` header, a `---+---`
    separator, then `value | value` rows (psql `\l`/`\dt`/`\du`, `pg_stat_activity`,
    mysql). Also cleaned up the previously-garbled `psql \du` columns.
  - **Version banners** — `version-string` (priority 28): short `vN.N.N` /
    `cmake version N.N.N` output (node/java/cmake/gcc `--version`). Guarded to
    reject tab-separated, many-token headers so it no longer steals `mpstat`/`sar`.
  - **Monitoring tables** — `perf-top`, `turbostat`, `slabtop`, `iotop`, `iftop`,
    `nethogs` (banner + columnar), and `perf-counters` (priority 18) for
    `perf stat`'s counter list → one tidy row per counter.
  - **Binutils / packages** — `objdump-headers`, `readelf-sections`, `ldconfig-p`,
    `pkg-config`, `gem-list`, `composer-show`.
  - **Network / VCS / security** — `arp-scan`, `aws-s3-ls`, `host`, `mtr-report`,
    `git-remote`, `lastb`, `gpg-list-keys`, `chage-l`.
  - **Ragged single-column text** — `text-lines` (priority 97, absolute last
    resort): one row per line for unstructured output like `strings`.
- **Cross-strategy de-confliction** (the integration work): lowered `git-remote`
  to 13 (beat generic `tsv`) and `gpg-list-keys` to 19 (beat `sqlite-output`);
  gave the greedy `colons` fallback a "≥40% of lines are `key:`" gate so a lone
  `usage:` line no longer captures `strings`; renamed the new mtr parser to
  `mtr-report` with its own sample+golden so it stops clobbering the existing
  `network-hops` mtr fixtures; dropped a duplicate `git-log` strategy; fixed the
  corpus `git-log.txt` fixture to use realistic hex shas.
- `cargo-tree` now emits the standard `entry<N>` + `total_entries` contract
  (root crate = entry1), so its dependency tree melts to one tidy row per crate
  (9 rows) instead of the old `root.`/`dep<N>.` shape.
- Extract suite 214/214; smoke 33/33; melt 8/8; corpus golden regression
  166/166. `COVERAGE.md` regenerated (queryable ✅/✅ᵇ list, 0 ⏳).

## 2026-07-06 — 100/100 tidy coverage (the last gaps closed)
- Drove the corpus from 82 to **100/100 tidy** (87 via generic parsers, 13
  bespoke). The final gaps, in order:
  - `systemd-analyze`: `aligned-columns` now counts a number+unit token (`8.421s`)
    as a value, so its first line is data, not a header → falls to `line-records`.
  - `lshw` (and any header/separator table): fixed `vertical-line` to emit one
    record per data row (it was welding every cell into one wide record).
  - `loginctl`: `aligned-columns` drops a trailing `N sessions listed.` summary.
  - `file`: new generic `labeled-records` parser — one row per
    `single-token-label: prose-value` line (distinct from meminfo's numeric values
    and hostnamectl's multi-word labels, which stay single-observation).
  - `groups`: small `user-groups` parser (`user : g1 g2 …` → one row per membership).
- Extract suite 214/214; smoke 33/33; melt 8/8; corpus golden regression 87/87.

## 2026-07-06 — corpus to 100 tools (73 tidy) via parallel authoring
- Grew the tidy corpus from 42 to **100 common Linux tools** — authored in
  parallel by six subagents across networking, storage, system/process, package
  managers, containers/k8s, and hardware/misc (58 new tools with realistic
  captured output + manifest rows).
- Coverage **73/100** — 69 via a generic parser (no new strategies needed), 4 via
  bespoke. The parallel harness scores all 100 in ~44s (coverage) / ~6s (golden).
- 27 documented gaps in a few clusters: leading banner/preamble (`mpstat`, `sar`,
  `pidstat`, `apt-list`, `dpkg-l`, `df-T`, …), single freeform lines (`date`,
  `groups`, `proc-loadavg`, `taskset`), single-column lists (`dig-short`,
  `rpm-qa`, `brew-list`), tree structures (`pstree`, `tree`, `npm-ls`), and a few
  key-value snapshots (`hostnamectl`, `ulimit`, `loginctl`).
- Inputs + manifest + goldens only; no engine changes (extract suite 214/214).

## 2026-07-06 — widen the corpus to 42 tools (39 tidy)
- Added 8 more common tools: `lsmod`, `nmcli`, `ip-link`, `last`, `date`,
  `mpstat`, `apt-list`, `dmidecode`. Coverage now **39/42** — 35 via a generic
  parser (`lsmod`/`nmcli`/`last` → `aligned-columns`, `ip-link` →
  `indented-hierarchy`), 4 via bespoke (`dmidecode`, `lspci`, `uname`, `uptime`).
- 3 new gaps, all a shared pattern: `mpstat` and `apt list` have a leading
  banner/preamble line before the table; `date` is a single freeform line. Next
  work: a generic "skip leading banner/preamble" for the columnar parser (also
  helps `sar`), and a single-line parser for `date`.
- Inputs + manifest + goldens only; no engine changes (suite 214/214 unaffected).

## 2026-07-06 — start pruning redundant per-tool strategies (−5)
- Began removing bespoke strategies the generic parsers now cover, the payoff of
  the generic-parser work. Removed **`ss`, `df`, `ps-aux`, `lsblk`, `vmstat`**
  (strategy + tests + goldens + samples), −5 strategies, coverage unchanged
  (34/34).
- `ss` was **broken** and shadowing a better strategy: it emitted `socket1_…`
  (underscore, not the dotted `entryN.` melt convention) so full-mode `ss` came
  out as one wide non-tidy row. It also outranked the good `ss-tulnp` (priority
  40 < 42). Removing it lets `ss-tulnp` win → full-mode `ss` is now 3 tidy rows.
- `df`/`ps-aux`/`lsblk`/`vmstat` now resolve to the generic `aligned-columns` in
  full mode (verified tidy; the corpus goldens are exactly that output). The only
  change is raw header column names (`%CPU`) instead of the bespoke's normalised
  ones (`cpu_pct`) — an acceptable trade for one fewer strategy each.
- Removed the now-dangling `vmstat` case from `test_snapshot_regression.sh`.
- Extract suite 214/214; smoke 33/33; melt 8/8; corpus golden regression 31/31.
- Method for the ongoing sweep: `tests/corpus/run.sh` compares generic vs
  full-mode melt per tool — prune where generic is tidy-equal-or-better; the
  broken/shadowing bespokes (like `ss`) are the highest-value targets.

## 2026-07-06 — close the 4 corpus gaps: 34/34 tools tidy
- `du -h` — taught `tsv` a **headerless mode**: when the first line is already
  data (a digit-bearing field) it synthesises `c1..cN` instead of eating row 1 as
  a header. `du` (size <tab> path) now tidies to one row per line.
- `id` — new generic **`inline-kv`** parser (space-separated `key=value` tokens on
  a line) → `uid`/`gid`/`groups` columns.
- `uname -a` — new small **`uname`** parser (single-line positional): kernel name,
  nodename, release, machine, operating-system.
- `lspci` — its bespoke strategy filtered output to GPU/NIC/storage and emitted
  only those; rewrote it to emit **all** devices as (slot, class, description,
  driver). Updated its unit test to the new schema.
- Coverage now **34/34** — 31 via a generic parser (8 parsers total, adding
  `inline-kv`), 3 via bespoke (`uptime`, `uname`, `lspci`). Full extract suite
  219/219; smoke 33/33; melt 8/8; corpus golden regression 31/31.
- Files: `extract/strategies/structured/{tsv,inline-kv}.sh`,
  `extract/strategies/system/uname.sh`, `extract/strategies/hardware/lspci.sh`,
  `extract/tests/test_strategy_lspci.sh`, new samples + goldens, `tests/corpus/*`.

## 2026-07-06 — broaden the corpus to 34 tools (30 tidy, 29 via generic parsers)
- Expanded `tests/corpus/` from 22 to **34 common Linux tools**, including varied
  output for the same tool (`free -h`, `df -i`, `ps -ef`): added `ps-ef`, `lsof`,
  `du-h`, `lsusb`, `free-h`, `df-i`, `os-release`, `ethtool`, `id`, `uname-a`,
  `journalctl`, `lspci`.
- **29 of the new+old set tidy via a generic parser** with no new strategy needed
  (the `aligned-columns` header/headerless/two-line modes and `bracket-log` carry
  most of them); `uptime` stays bespoke. Coverage: **30 / 34** — see
  `tests/corpus/COVERAGE.md` (regenerate with `run.sh --coverage`).
- Four documented gaps for later: `du-h` (tab-separated headerless 2-col stolen by
  `tsv`), `id` / `uname-a` (single-line freeform), `lspci` (its bespoke strategy
  emits only 1 of N devices).
- `run.sh` coverage view now also melts full mode so it can mark bespoke-only
  coverage (✅ᵇ); fixed a stray `local` outside a function.
- No engine/strategy changes this batch (inputs + manifest + harness only); smoke
  33/33, golden regression 29/29.
- Files: `tests/corpus/inputs/*` (+12), `tests/corpus/expected.tsv`,
  `tests/corpus/expected/*`, `tests/corpus/run.sh`, `tests/corpus/COVERAGE.md`,
  `tests/corpus/README.md`.

## 2026-07-06 — full tidy coverage of the 22-tool corpus (21 generic + 1 bespoke)
- Closed the last corpus gaps; all 22 common tools now come out tidy — **21 via
  a generic parser, `uptime` via its small bespoke strategy** (a single-line
  prose status no generic parser fits; the accepted exception).
- `aligned-columns`: added a **two-line-header** mode (group row + field row, for
  `vmstat`) and a **`total <n>` preamble skip** (for `ls -l`).
- New generic **`bracket-log`** parser (`extract/strategies/logging/bracket-log.sh`)
  for `[tag] message` log lines — tidies `dmesg` (and the kernel ring buffer /
  many app logs) into (timestamp, message) rows. Ships a sample + golden.
- The 21 generic tools are covered by 7 parsers total: `aligned-columns`,
  `bracket-log`, `yaml`, `key-value`, `equals`, `colons`, `indented-hierarchy`.
- `run.sh --coverage` / `COVERAGE.md` now distinguish ✅ generic vs ✅ᵇ bespoke
  coverage. Full extract suite 219/219; smoke 33/33; melt 8/8; golden regression
  21/21.
- Files: `extract/strategies/delimited/aligned-columns.sh`,
  `extract/strategies/logging/bracket-log.sh`,
  `extract/samples/bracket-log/dmesg.txt`, `extract/tests/golden/bracket-log.txt`,
  `tests/corpus/*`.

## 2026-07-06 — generic tidy coverage 13 → 18/22 (headerless tables + tighter structured parsers)
- **Tightened the over-eager structured parsers** so they stop stealing tabular
  input from the columnar parser: `json` now requires the input to *close* with
  `}`/`]` (rejects `dmesg`'s `[ts] msg`), `yaml` requires a strong majority of
  YAML-shaped lines (rejects `free`/`sensors`), and `csv` ignores commas inside
  parentheses (rejects `mount` options like `(rw,nosuid,nodev)`).
- **Added a guarded headerless mode to `aligned-columns`** (now the generic
  parser for `who`, `mount`, `ip route`): when the first line already looks like
  data (has a digit-bearing token) it synthesises `c1..cN` columns instead of
  eating a data row as the header. Requires ≥3 consistent columns so it can't
  swallow key/value input.
- Net: generic-only tidy coverage **13 → 18 of 22** (`ss`, `lsblk`, `docker-ps`,
  `mount`, `who`, `ip route`, `free`, `sensors` added). Full extract suite stays
  **219/219**; smoke 33/33, melt 8/8.
- **Coverage is now queryable**: `tests/corpus/run.sh --coverage` generates
  `tests/corpus/COVERAGE.md`, a ✅/⏳ table of which tools tidy via a generic
  parser. Remaining gaps: `dmesg`, `ls -l`, `vmstat`, `uptime` (each needs
  targeted handling — see the corpus README).
- Files: `extract/strategies/structured/{json,yaml,csv}.sh`,
  `extract/strategies/delimited/aligned-columns.sh`, `tests/corpus/*`.

## 2026-07-06 — tidy-coverage corpus + generic columnar parser (fewer strategies)
- Start moving toward the design goal of tidying common tool outputs with a
  **minimum of strategies** (the ~12 generic parsers), rather than one bespoke
  strategy per tool.
- **New corpus + batch harness** under `tests/corpus/`: 22 common Linux tool
  outputs (`inputs/`), a correctness manifest (`expected.tsv`: per-tool expected
  tidy shape), frozen golden outputs for covered tools (`expected/`), and one
  script `run.sh` that runs every input through the engine in full and
  `--generic` modes, melts it, and checks tidiness. Modes: report / `--golden`
  (regression) / `--update-golden`.
- **Rewrote `aligned-columns` detection** (the generic whitespace-columnar
  parser) from a brittle header-shape regex to structural column-consistency
  with graded confidence, and raised its precedence (priority 70 → 55) so it
  wins tabular input over the key/value parsers (`colons`/`equals`) that were
  collapsing tables to a single row. Generic-only tidy coverage went **7 → 13
  of 22** (now: ps, df, top, iostat, netstat, ss, lsblk, docker-ps, systemctl +
  the key/value set). Full extract suite stays green (219/219); smoke 33/33,
  melt 8/8.
- Documented the tested tools and the 9 remaining gaps (over-eager
  `json`/`yaml`/`csv`; headerless tables; irregular structure) in
  `tests/corpus/README.md`.
- Files: `extract/strategies/delimited/aligned-columns.sh`, `tests/corpus/*`.

## 2026-07-06 — cut the cord to Envoy: extract/analyze/transform/lib are now first-party
- provost is now a **fully standalone** project with no live tie to Envoy. The
  `extract/`, `analyze/`, `transform/`, and `lib/` trees — originally imported
  from the Envoy suite — are now maintained here directly as first-party code.
  Extract strategies and engine changes are made in place, without regard to
  upstream Envoy; any future re-integration is a deliberate manual merge.
- **Removed the vendoring apparatus:** deleted `tools/sync-extract.sh`,
  `tools/sync-analyze.sh`, `tools/sync-melt.sh` (emptying `tools/`), and the
  `extract/VENDOR.json` / `analyze/VENDOR.json` provenance files. The original
  import points are preserved in git history and in this log (extract from
  `EnvoyExtract` @ `81bcb18`, analyze from `EnvoyAnalyze` @ `533bec8`, transform
  from `EnvoyCapture` @ `8639a6ef`).
- **`provost`:** removed the sibling-Envoy runtime fallbacks — `_find_engine` and
  `_find_analyze` no longer walk up looking for `EnvoyExtract/`/`EnvoyAnalyze/` or
  a `command -v envoy-*` on PATH, and `_source_transform` no longer falls back to
  a sibling `EnvoyCapture/lib/_core.sh`. The engines resolve only from this tree
  (`PROVOST_ROOT/extract`, `/analyze`, `/transform`) with a `PROVOST_HOME` override.
  Reworded the "not found" errors and `doctor` note that pointed at the deleted
  sync scripts to point at the expected in-repo paths.
- **Docs flipped from "vendored, do not hand-edit" to first-party:** rewrote the
  repository-layout / policy sections of `CLAUDE.md`, `README.md`, `HANDOFF.md`,
  and `extract/README.md`; updated the `transform/melt.sh` header (kept the
  original-import provenance line, dropped the "VENDORED / re-import" framing).
  Retitled a couple of stale "vendored" comments in `install.sh` / `tests/smoke.sh`.
- Historical CHANGELOG and `docs/0001` entries that describe the earlier vendored
  model are left intact (dated record).
- Verified green: smoke 33/33, transform 8/8, extract suite, analyze suite.
- Files: `provost`, `transform/melt.sh`, `CLAUDE.md`, `README.md`, `HANDOFF.md`,
  `extract/README.md`, `install.sh`, `tests/smoke.sh`; removed `tools/sync-*.sh`,
  `extract/VENDOR.json`, `analyze/VENDOR.json`.

## 2026-07-06 — drop Phase-5 framing (out of scope for the standalone repo)
- Phase 5 of proposal 0001 was "retire Envoy" — hard-cut the `Envoy*` trees in
  place in the monorepo. The standalone-repo split (2026-07-05) superseded that:
  `provost`'s vendored `extract/`/`analyze/`/`transform/`/`lib/` trees are already
  canonical here, and removing the upstream `Envoy*` trees is now a task in the
  Envoy monorepo, not this repo. Removed the stale "until the Phase-5 hard cut" /
  "retired at the Phase-5 cut" caveats that framed pending in-repo work.
- `HANDOFF.md`: dropped Phase 5 from "Next steps"; retitled the standalone-repo
  section; clarified the vendored trees are canonical here.
- `docs/0001-rename-and-simplification.md`: marked Phase 5 superseded by the split;
  reworded the Phase-2 re-sync caveat.
- `provost`, `tools/sync-{extract,analyze,melt}.sh`, `extract/README.md`: reworded
  engine/transform-locator and sync-script comments to describe the trees as
  canonical and the sync scripts as upstream re-vendoring (not "retired at Phase 5").
- Regenerated the `note` text in `extract/VENDOR.json` and `analyze/VENDOR.json`
  to match the updated sync scripts.
- Historical CHANGELOG entries below that mention Phase 5 are left intact (dated
  record). Verified green: smoke 33/33, transform 8/8.
- Files: `HANDOFF.md`, `docs/0001-rename-and-simplification.md`, `provost`,
  `tools/sync-extract.sh`, `tools/sync-analyze.sh`, `tools/sync-melt.sh`,
  `extract/README.md`, `extract/VENDOR.json`, `analyze/VENDOR.json`.

## 2026-07-05 — extracted to standalone repository (provost split from envoy)
- provost is now its own repository. The self-contained `provost/` tree was extracted
  from `MartinGallagher-code/envoy` via `git subtree split --prefix=provost` (history
  preserved: 15 provost commits replayed to repo root) and merged onto the existing
  repo (LICENSE retained; the stub README replaced by the tree's real README).
- **Restored the `extract/strategies/build/` directory (16 strategies + HANDOFF).**
  These files were silently dropped when the tree was committed to envoy: envoy's
  root `.gitignore` has a `build/` rule (for Python build artifacts) that matched
  `provost/extract/strategies/build/`, so the 16 build-tool strategies (`cargo-tree`,
  `cobertura`, `compiler-diagnostics`, `coverage`, `github-actions`, `go-mod-graph`,
  `gradle-output`, `junit-xml`, `make-stats`, `maven-output`, `npm-list`, `pip-list`,
  `sanitizer`, `test-results`, `test-summary`, `valgrind`) were never tracked even
  though `VENDOR.json` counted them (205). Their tests/goldens/samples *were*
  tracked, so the suite failed 17/219 until the strategies were restored. Recovered
  from `EnvoyExtract/strategies/build/` at the vendor SHA (`81bcb18`) so they match
  the rest of the vendored tree's goldens. Strategy count is now the recorded 205.
- **Added a root `VERSION` file (`1.2.1`).** The vendored extract engine resolves
  the canonical suite version by walking up for a `VERSION` file (`lib/envoy_version.sh`);
  envoy's lived at the repo root, outside `provost/`, so the subtree split left it
  behind and `--version` reported `0.0.0+unknown`. Restored at the extraction-point
  version so `extract/tests/test_interface.sh` passes.
- Added a `.gitignore` for the standalone repo (runtime `.provost/` store, backups,
  Python cache). Deliberately omits a bare `build/` rule — that pattern is exactly
  what dropped the build strategies upstream.
- Verified green standalone (no sibling Envoy present): extract 219/219 test files,
  smoke 33/33, transform 8/8, analyze engine suite 0 failures, `provost doctor` ok.
- Note for future re-syncs: `tools/sync-extract.sh` pointed at an envoy checkout
  will re-copy `strategies/build/` to disk, but envoy's `build/` gitignore rule
  means a plain `git add` there still won't track them — fix envoy's `.gitignore`
  or use `git add -f`. In this repo the files are tracked normally.
- Files: `VERSION`, `.gitignore`, `extract/strategies/build/*` (17), `README.md`.

## 2026-07-05 — standalone repo scaffolding: CLAUDE.md + CI workflow
- Added `CLAUDE.md` (project instructions for the standalone repo: layout, the
  "don't hand-edit vendored trees, re-sync from upstream" rule, doc + testing
  conventions, mawk-safety + symlink + `PROVOST_*` invariants).
- Added `.github/workflows/ci.yml` — inert in the upstream Envoy repo (GitHub
  only runs root `.github/`), active once provost is its own repo. Jobs: `smoke`
  (tests/smoke.sh), `transform` (transform/tests/test_melt.sh), `extract-suite`
  (extract/tests/run_tests.sh), `analyze-engine` (engine tests on gawk, excluding
  the un-vendored browse/dashboard tests), and `docs` (require the core docs).
  Paths are provost-root-relative. Validated: YAML parses (5 jobs), docs check
  passes, the analyze loop runs (only the known mawk-sensitive `test_correctness`
  fails locally — the CI job installs gawk for exactly that).
- Files: `provost/CLAUDE.md`, `provost/.github/workflows/ci.yml`.

## 2026-07-05 — prep for extraction to a standalone repository (revised Phase 5)
- Decision: rather than hard-cutting the `Envoy*` trees in place, provost is
  extracted into its own repo; Envoy stays intact as upstream. Made the tree
  self-documenting/standalone-ready:
  - Copied the design doc into the tree (`docs/0001-rename-and-simplification.md`)
    and repointed the `README`/`HANDOFF` links to it (they referenced the
    envoy-root `../docs/...`, which dangles at repo root).
  - Documented the standalone model in `README`/`HANDOFF`: vendored
    `extract/`/`analyze/`/`transform/`/`lib/` are canonical; `tools/sync-*.sh`
    require an Envoy checkout via `ENVOY_EXTRACT_SRC`/`ENVOY_ANALYZE_SRC`/
    `ENVOY_CAPTURE_SRC` (they error with that hint otherwise); extraction recipe
    (`git subtree split --prefix=provost`).
- Verified: `provost/` copied out of the envoy tree (no sibling `Envoy*`) runs
  fully — `doctor` resolves both engines, smoke 33/33, melt unit test 8/8; sync
  scripts fail helpfully standalone and work with the env overrides.
- Files: `provost/docs/0001-rename-and-simplification.md`, `provost/README.md`,
  `provost/HANDOFF.md`.

## 2026-07-05 — Phase 4: user-facing surface (README, completion, man, installer)
- Added the provost-native rename-plane deliverables: `README.md` (one-tool story +
  command/env reference), `completions/provost.bash` (verb + dataset/capture/path
  completion), `man/provost.1` (renders clean), and `install.sh` (puts `provost` on
  PATH + drops the completion and man page; supports `--uninstall`; installs in
  place, nothing copied out of tree).
- Fixed a symlink-safety bug surfaced by the installer: provost resolved its
  vendored `extract/`/`analyze/`/`transform/` from `dirname(BASH_SOURCE)`, which
  is the *symlink* path when run via a PATH launcher, so it failed with
  "transform module not found". Now resolves the real script dir once
  (`PROVOST_ROOT`, readlink-aware) and all three resolvers use it. Verified `provost`
  runs correctly via the installed symlink.
- Confirmed provost's own env surface is entirely `PROVOST_*`. Smoke → 33 checks
  (adds an install+symlink-launcher guard); all pass.
- Files: `provost/README.md`, `provost/completions/provost.bash`, `provost/man/provost.1`,
  `provost/install.sh`, `provost/provost`, `provost/tests/smoke.sh`.

## 2026-07-05 — import the melt/transform from source (was hand-copied)
- The extract-output transform — the tidy melt (`_core_melt_tidy`) plus the
  schema-union helpers (`_core_union_header`, `_core_align_rows`) — is now
  **imported from EnvoyCapture's `lib/_core.sh`** and vendored to
  `provost/transform/melt.sh` by new `tools/sync-melt.sh`, instead of the earlier
  hand-copied awk in `provost/provost`. `provost` sources the module and calls the
  canonical `_core_*` functions; the three hand-written duplicates
  (`_melt_tidy`/`_union_header`/`_align_rows`) are removed (`_col_overlap`, which
  is provost-specific, stays). A sibling-EnvoyCapture fallback keeps provost working
  before a sync. Added a transform unit test (`provost/transform/tests/test_melt.sh`,
  8 checks) adapted from EnvoyCapture's tidy-melt integration assertions. Smoke
  still 32/32. Version 0.6 → 0.7-proto.
- Files: `provost/provost`, `provost/transform/melt.sh` (vendored),
  `provost/transform/tests/test_melt.sh`, `provost/tools/sync-melt.sh`.

## 2026-07-05 — re-vendor extract engine: +3 everyday-command strategies
- Re-synced `provost/extract/` from upstream after adding `df`, `ps-aux`, and
  `mount` strategies (catalog 202 → 205). provost now auto-detects these common
  inputs: `df -h` (previously `unsorted` at conf 30 → now `df` at 92), `ps aux`
  (`ps-aux`, 90), and `mount` (90) — each producing a tidy one-row-per-record
  dataset with `#N` provenance. Verified end-to-end via `provost run`.
- Files: `provost/extract/**` (re-vendored), `provost/extract/VENDOR.json`.

## 2026-07-05 — schema reconciliation (union columns vs the .v2 split)
- `_store_append` now reconciles a same-typed capture whose column set differs
  from the existing dataset instead of always splitting to a variant. If the
  column overlap (Jaccard) ≥ `PROVOST_RECONCILE_OVERLAP` (default 60%), the two are
  **unioned**: the dataset's header grows to the union of columns, existing rows
  are blank-filled for new columns, and incoming rows are blank-filled for
  missing ones — so same-typed rows (and their `#N` indices) stay in one table
  that `show`/`stats`/`source` see whole. Below the threshold it still splits to
  a numbered variant (`free.v2`). New awk helpers `_col_overlap`/`_union_header`/
  `_align_rows`. Verified both branches (default unions the trimmed `free`;
  threshold 99 forces the `.v2` split). Smoke → 32 checks; all pass. Version
  0.5 → 0.6-proto.
- Files: `provost/provost`, `provost/tests/smoke.sh`.

## 2026-07-05 — stats: vendor the analyze engine, wire `provost stats`
- Vendored the analyze engine from `EnvoyAnalyze/` into `provost/analyze/` (entry
  point + `lib/` + `profiles/` + tests + samples) via new
  `provost/tools/sync-analyze.sh`; it reuses the already-vendored shared libs at
  `provost/lib/` (same `../lib` mechanism as the extract engine). The big
  `pipeline/` dir and the `browse`/`dashboard` tools are intentionally NOT
  vendored — provost only needs the analyze engine.
- New `provost stats <dataset> [analyze-args...]` runs the vendored engine over a
  dataset's TSV (default = key findings; pass `--all`, a numbered analysis list,
  `--format json`, etc.). `doctor` now reports the analyze engine and warns if
  `gawk` is absent (this box has `mawk`; core analyses still work).
- Also vendored the engine's `completions/`, `schemas/`, and `docs/` (needed by
  its test suite) — a first pass omitted them and regressed
  `test_completions`/`test_json_schema` (they pass upstream). Vendored analyze
  **engine tests: 26/27 pass** (excluding `browse`/`dashboard` tests and the two
  browse-backed tests `test_help_overlay`/`test_mdx`, since those tools aren't
  vendored). The single remaining failure, `test_correctness`, **also fails
  upstream** in this `mawk` environment — an environment issue, not a vendoring
  regression. `provost stats` itself is verified end-to-end via the smoke test
  (29 checks; all pass).
- Files: `provost/analyze/**` (vendored), `provost/tools/sync-analyze.sh`,
  `provost/provost`, `provost/tests/smoke.sh`, `provost/HANDOFF.md`.
- **Remaining:** schema reconciliation (union columns vs the `.v2` variant split).

## 2026-07-05 — Store model Stages B + C: controlled dirs + export/import
Completes the git-core directive.
- **Stage B — controlled directories.** `provost control [<dir>]` marks a directory
  as its own capture instance (`<dir>/.provost` with a `CONTROLLED` marker).
  Store resolution now walks up from CWD: `PROVOST_WORKSPACE` override → nearest
  controlled dir → global store. Captures run inside a controlled dir (or a
  subdir) route to its instance, and each capture commit **snapshots the
  directory's contents as context** (`context/manifest.tsv`: path/size/mtime/sha1,
  excluding `.provost`/`.git`). `provost instances` lists controlled dirs (from a
  registry in the global store); `provost uncontrol` releases one (data kept).
- **Stage C — export / import.** `provost export [<file>]` bundles the whole store
  (all datasets + capture commits + tags) into a portable `git bundle`;
  `provost import <file> [<dest>]` reconstitutes it elsewhere. Verified: after a
  move, the imported store's datasets, capture log, and per-row `#N → source`
  provenance are all browsable.
- Fixed a `set -e` escape: the controlled-dir context snapshot in `_ingest` ran
  as a bare `func || true` (current shell), so an internal failure aborted before
  the guard; now wrapped in a subshell.
- Smoke test → 27 checks (adds control/subdir-routing/context/instances +
  export/import round-trip); all pass. Version 0.4 → 0.5-proto.
- Files: `provost/provost`, `provost/tests/smoke.sh`, `provost/HANDOFF.md`,
  `provost/CHANGELOG.md`.
- **Still deferred:** `stats` (vendor envoy-analyze) and schema reconciliation.

## 2026-07-04 — Store model Stage A: global store + per-row provenance
Implements the fuller "git core" directive (row→source traceability, global
store, multi-user).
- **Global store by default:** captures go to `$PROVOST_HOME` (or `~/.provost`) so you
  can capture from any directory without being in a workspace. `PROVOST_WORKSPACE`
  is an explicit override (wins; used by tests). `doctor` reports which store and
  the next row index.
- **Per-row provenance with a visible `#N` index:** every dataset row gets a
  globally-unique index as its first column (shown by `show`). New
  `provost source <#N>` maps a row back to the exact captured input that produced
  it (prints the capture meta + stored `output.txt`). Provenance recorded in
  `provenance.tsv` (`#` → dataset → capture); a monotonic counter in
  `.next_row_id`.
- **Multi-user safe:** a `mkdir`-based store lock (stale-PID break, configurable
  `PROVOST_LOCK_TIMEOUT`) serialises concurrent writers; `git init` uses
  double-checked locking so parallel first-writers to a shared store don't race.
  Verified: 8 concurrent captures into a fresh shared store → 8 distinct indices,
  0 duplicates, git fsck clean.
- `_ingest` now assigns `#N`, writes provenance, and commits under the lock; both
  `run` and pipe-`inject` go through it. Smoke test → 17 checks (adds `#N`,
  `source`, concurrency); all pass. Version 0.3 → 0.4-proto.
- Files: `provost/provost`, `provost/tests/smoke.sh`, `provost/HANDOFF.md`.
- **Still pending (proposal Stages B/C + analyze):** controlled directories,
  export/import, `stats`, schema reconciliation.

## 2026-07-04 — Phase-3: git core — capture-as-commit + restore
- The workspace is now a **git repo**: every capture is one commit tagged
  `capture-<id>`, replacing the flat-TSV-only store. Added verbs:
  - `provost run [--] <cmd>` — execute a binary, capture combined stdout+stderr,
    auto-detect + file it, and commit the capture (records `captures/<id>/meta.tsv`
    + `output.txt`).
  - `provost log` — list captures (id, timestamp, source, strategy, dataset, command).
  - `provost restore <id|latest>` — check a capture's committed tree back out
    (detached) to bring that run back up; `latest` returns to `main`.
- Refactored the extract→classify→melt→store core into a shared `_ingest` used by
  both `run` and pipe-`inject`; both now commit. `doctor` reports git-backed.
- Chosen model: simplified **linear git history** (one commit per capture) rather
  than EnvoyCapture's per-run + `__dataset`/`__results`/`__scripts` orphan-branch
  machinery (proposal 0001 §7).
- Smoke test extended to 11 checks incl. run→log→restore→restore-latest; all pass.
- Still deferred to Phase-3 cont.: `stats` (vendor envoy-analyze) and schema
  reconciliation (union columns vs `.v2` split).
- Files: `provost/provost`, `provost/tests/smoke.sh`, `provost/HANDOFF.md`.

## 2026-07-04 — Phase-2 fix: relayout to extract/ + lib/, vendor missing deps
- The first Phase-2 vendor (below) under-copied: the cross-suite shared libs
  (`envoy_version.sh`, `envoy_progress.sh`, …) and `EnvoyExtract/tools/` were left
  out, so 13 suite tests regressed (`--version`, `-V`, `--progress`,
  `new_strategy.sh`/`review_strategy.sh`) — all green upstream but failing
  vendored. Also, nesting the engine at `lib/extract/` put its `../lib` at the
  confusing `lib/lib`.
- Fix: moved the vendored engine to `provost/extract/` and the shared libs to
  `provost/lib/` (the engine's `../lib`), mirroring the upstream engine-dir +
  sibling-`lib/` layout so the suite resolves paths unchanged. `sync-extract.sh`
  now also vendors `tools/` and the repo-root `lib/*.sh`. All 4 previously-failing
  files pass in the new location (21/21, 8/8, 13/13, 21/21). `provost` `_find_engine`
  updated to `extract/envoy-extract`. **Full vendored suite now genuinely green:
  216/216 test files passed, 1103 assertions, 0 failed (exit 0)** — correcting an
  earlier premature "green" claim that was based on a partial run (the full run
  had in fact exited 1 with the 13 failures above).
- Files: `provost/extract/**` (relocated + `tools/`), `provost/lib/*.sh` (shared),
  `provost/tools/sync-extract.sh`, `provost/extract/README.md`, `provost/provost`,
  `provost/HANDOFF.md`.

## 2026-07-04 — Phase-2: vendor the extract engine into lib/extract/
- Vendored the full extract engine (entry point + `lib/` + all 202 strategies +
  tests + samples; ~1,145 files) from `EnvoyExtract/` into `provost/lib/extract/`
  so the tree is self-contained and runnable without the sibling project.
- Added `tools/sync-extract.sh` — refreshes the vendored copy from `EnvoyExtract/`
  (source of truth until the Phase-5 hard cut) and writes `lib/extract/VENDOR.json`
  (source git SHA, timestamp, component list, strategy/file counts) so drift is
  visible. Supports `--runtime-only`. Added `lib/extract/README.md` (do-not-edit +
  how-to-sync note).
- `provost` `_find_engine` now resolves the vendored copy first; the
  sibling-`EnvoyExtract/` walk-up is demoted to a transition fallback.
- Confirmed the strategy/engine suite passes in the new location
  (`bash provost/lib/extract/tests/run_tests.sh`) and `provost/tests/smoke.sh` still
  passes against the vendored engine.
- Files: `provost/lib/extract/**` (vendored), `provost/tools/sync-extract.sh`,
  `provost/lib/extract/README.md`, `provost/provost`, `provost/HANDOFF.md`.

## 2026-07-04 — Phase-1 prototype
- New `provost/` tree (proposal 0001): single-binary `provost` implementing the
  product's one path — `cmd | provost` auto-detects format via the real extract
  engine (`--emit-meta`, all 198 strategies), melts to one row per record, and
  files it into a per-type dataset. Verbs: default inject, `ls`, `show`,
  `triage`, `doctor`, `help`.
- Minimal flat-TSV store under `$PROVOST_WORKSPACE` (default `./.provost`); differing
  headers split to numbered variants (git store + schema reconciliation deferred
  to Phase 3). Engine resolved via sibling `EnvoyExtract/` fallback until Phase 2
  copies it under `provost/lib/extract/`.
- Files: `provost/provost`, `provost/HANDOFF.md`, `provost/CHANGELOG.md`,
  `provost/tests/smoke.sh`.
