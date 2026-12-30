# Handoff — provost

The history that used to live here (2026-07 → 2026-09-16, ~100 KB) is in git:
`git show 9f9d7c0:HANDOFF.md`. `CHANGELOG.md` has the dated detail.

## Present state (2026-10-23; commands and store format updated 2026-10-28; `batch` and four readers 2026-10-29)

**provost 2.29.3 is everything through 2026-12-30** (`VERSION`, man header,
the `## 2.29.3` section at the top of CHANGELOG): 2.4.0 (BN-002), the HPC
benchmark outputs (PV-030, below, 2.5.0), the generalisation decision record
(PV-006, 2.5.1: docs only, see "Next steps" 1e), the two `--llm` gate rules
(PV-010, 2.5.2, below) and auto-multi's retuned guards (PV-013, Next steps 1f;
2.5.3); the offline install bundle with an SBOM (PV-025, below; 2.6.0); opt-in
environment capture, `--env` (PV-028, below; 2.7.0); recipes for test
frameworks (PV-023, below; 2.8.0); a structural judge after `--llm` learn and
repair (PV-009, Next steps 1g; 2.9.0); the `--llm` skip audit and the template
ledger (PV-008, Next steps 1h; 2.10.0); units as data, `--units base` (PV-032,
below; 2.11.0); a dataset from Python, `provost_data.load` and `load_df`
(PV-031, Next steps 1i; 2.12.0); secrets scrubbed at capture, host names
pseudonymised on export (PV-033, below; 2.13.0); the tiny LM's arbiter
(PV-012, below; 2.14.0); inputs over `PROVOST_MAX_INPUT` kept by reference
instead of refused (PV-021, Next steps 1j; 2.15.0); the store format as a
versioned spec, `provost store check` and reads that never touch a store
(PV-022, below; 2.16.0); `--llm` through OpenAI-compatible and local
endpoints, and an offline mode (PV-019, Next steps 1k; 2.17.0); signed
captures, the operator trailer and SHA-256 stores (PV-027, Next steps 1l;
2.18.0); store lifecycle, `prune` by a retention policy and `archive`
(PV-029, Next steps 1m; 2.19.0); templates applied without `--llm`,
hand-written, tested with `provost template test`, time-limited, and TextFSM
(PV-039, Next steps 1n; 2.20.0); a survey of the tools near provost
(PV-036, Next steps 1o; 2.20.1, docs only); the command's name used in
detection, `pkg-config` narrowed and full mode checked in CI (PV-037, Next
steps 1p; 2.21.0); `show --format`, `latest` as a capture id and a "Getting
data out" section (PV-041, Next steps 1q; 2.22.0); the benchmark's LLM run
records and two prescreen sheets moved out of the tree, kept at `d9c32f04`
(PV-042, Next steps 1r; 2.22.1, tests and docs only); an interrupted run keeps
what it had printed, marked, and a second signal files nothing (PV-038, Next
steps 1s; 2.23.0); each dataset column's type recorded at capture, stored,
shown and used (PV-040, Next steps 1t; 2.24.0); the store lock taken by an
exclusive create rather than `mkdir`'s exit status (PV-043, Next steps 1u;
2.24.1); a newer store refused by
every command, `store upgrade` and `store format` (PV-045, Next steps 1v;
2.25.0); 28 templates Claude wrote through the real API for the captures rounds 2-4
held, shipped (PV-007, Next steps 1w; 2.26.0); a warning and a meta.tsv record when the
layout model falls back to the trees, and `--strict-model` (PV-044, Next
steps 1x; 2.27.0); a small capture filed in a fraction of the time, by one
ceiling scan and a dataset's own strategy tried first (QD-056, Next steps
1y; 2.28.0); a contributor licence agreement, `CLA.md`, with
`CONTRIBUTING.md` and a pull request template (PV-047; 2.28.1, docs
only); no ticket id in anything provost prints, since provost is public
and its tickets are not (PV-068; 2.28.2); and nineteen fixes found by
running 2.28.1 for the provost book (PV-049 to PV-067, Next steps 1z;
2.29.0); and no ticket id in the docs, the man page or the API's
docstrings either, kept out by `tests/check_no_ticket_ids.sh` (PV-069;
2.29.1, docs only); and a bad `PROVOST_BATCH_REUSE` refused, `search`'s exit
statuses and four `meta.tsv` keys documented (PV-070; 2.29.2);
and tables under `== NAME ==` titles keep their columns (PV-071; 2.29.3). 2.4.0 added `provost
verify` and input hashes (PV-026), the run manifest (PV-020) and the
2026-11-04 to 2026-11-09 fixes to 2.3.0. **From 2.4.0 on every change moves
the version** (`CLAUDE.md`, "Every change moves the version";
`tests/check_version.sh` and CI's `version` job enforce it), so the version at
the top of CHANGELOG is always the version `main` is at. None of 2.4.0 to
2.26.0 is published yet: run the "Release to PyPI" workflow on `main` (or a
GitHub release tagged `v2.26.0`, not both). Either way the release workflow
now also attaches the offline bundle to the GitHub release `v2.21.0`, creating
that release on a dispatched run.

**2.16.0: the store format as a spec (PV-022, 2026-11-11; not published).**
`docs/store-format.md` is the store's specification (format 4, PV-021's keys
and kept-input directory included) and what formats 1-3 differed by; the
promise is "every provost reads every older format", in the spec and the
README. Reads never change a store: `export` no longer migrates (or creates)
one and does not need to lock a store it cannot write, and `GIT_OPTIONAL_LOCKS=0`
keeps `verify`'s git status from rewriting the index. `provost store check
[DIR]` validates a store against the format it records. `tests/store-fixtures/`
holds a store written by the last release of each format (2.0.1, 2.1.0,
2.3.0, 2.16.0; `make.sh` says how), and smoke part `store-spec` reads each one
byte-for-byte unchanged, read-only too, then migrates it. A change to the
format must come with a migration, a `### Format N` section and a fixture:
smoke fails `_STORE_FORMAT` without them. Open, for the owner: whether a
provost should refuse to write to a store whose format is newer than its own
(today it does not; the spec says so). quarterdeck's reader was checked
against the spec; its gaps are QD-031.

**2.8.0: recipes for test frameworks (PV-023, 2026-11-10; not published).**
`docs/integrations/`: `provost-wrap` (a generic wrapper that keeps the
command's exit status), a ReFrame `ProvostCapture` mixin and perflog filing,
a `provost_pytest` plugin and the JUnit XML route, and a GitLab CI job. The
files live in `docs/integrations/examples/` and each page shows them whole;
`tests/integrations.sh` (CI job `integrations`, ReFrame pinned at 4.7.4 there
only) runs every recipe and fails if a page's copy differs from its file, so
edit the file and the page together. The wrapper's checks are smoke part
`wrap`. Open: recipes for bstf and QB wait for the owner to say what those
are (PV-023).

2.3.0 (2026-11-04, on PyPI) added `rm --capture`,
`provost[lm]` (the tiny LM on numpy, weights in `provost-model`) and the
faster `batch` to 2.2.0. 2.2.0 (2026-10-30, on PyPI)
added the quality gate and auto-multi, the engine fixes, removal of the
legacy names, store format 3, browsing and search, `batch`, the opt-in
`--llm` and `--model`, and the 2026-10-29 readers. 2.1.0 (2026-10-16) was
the first release with the rename, store format 2, line coverage and the
2026-10-14 parser work.

**In 2.6.0: the offline install bundle (PV-025, 2026-11-10).** For
air-gapped hosts: `tools/offline_bundle.py` builds `provost-X.Y.Z-offline/`
(wheel, sdist, CycloneDX 1.5 SBOM naming the system tools too, `INSTALL.md`,
`SHA256SUMS`), `release.yml`'s `bundle` job signs every file with Sigstore,
installs it with networking off (`python:3.8-slim`, RHEL 9 UBI) and attaches
it to the GitHub release; CI's `offline bundle` job does the same on each pull
request. User steps: `docs/offline-install.md`. Open, for the owner: whether
the bundle should carry `provost[lm]` (numpy is per-platform and per-Python,
so that is a bundle per target), SPDX as well as CycloneDX, and an RPM. The
first real run of the `bundle` job is the next release.

**In 2.4.0: the run manifest (PV-020, 2026-11-09).** Profiles
of reserved `#%` keys in `extract/manifests/` (`default`, `proposal`),
`provost check-manifest`, `provost annotate`, and `--manifest FILE`,
`--manifest-profile P` and `--strict-manifest` at capture time. Off unless
asked for. Open: the owner's choice of key names (generic `default` or the
proposal's flat names as the default profile) and whether a missing key
should fail by default; quarterdeck filling `sched.job`, `run.id` and
`operator` itself is its own follow-up.

**2.14.0: the tiny LM's arbiter (PV-012, 2026-11-11; not published).**
`--model` with the LM now arbitrates the LM's field splits against the
engine's parse, with `extract/model/arbiter-lm.json` (fitted across five
fold models; out of fold 0.865 → 0.894 per line, better on every fold),
pinned to provost-model 0.1.0. Round 5 model-first: 10 / 23 / 74 →
11 / 26 / 70; on the gate-held 7 no change. Header/row arbitration is
built but not shipped (the corpus does not support it), so `sge-qhost` is
unchanged. Open: whether to add the hand rule for a second header
(`docs/lm-2026-10-29-tiny-labeller.md`, "An arbiter fitted to the LM"); a
new provost-model needs its arbiter refitted (`ml/README.md`, Reproduce).

**2.13.0: secrets and redaction (PV-033, 2026-11-10; not published).** Every
input is scrubbed of known secret patterns before it is stored
(`lib/provost_redact.awk`, in `_receive`; `--no-redact` / `PROVOST_REDACT=0`
turn it off); `meta.tsv` records `redacted`. `input_sha256` stays the hash of
what was received, `output_sha256` that of the scrubbed `output.txt`.
`provost export --redact POLICY` writes a copy of the store whose host names
and addresses are keyed-hash pseudonyms (`lib/provost_pseudo.awk`; history
rewritten through fast-export/fast-import; `verify` passes on the import).
Usage: `docs/usage.md`, "Secrets and redaction". The scrub's corpus footprint
is frozen in `tests/corpus/scrubbed.tsv` (11 inputs, all real secrets). Open:
- The scrub is on by default, as the ticket asked: a change in what new
  captures store (the owner's call to confirm; `--no-redact` restores the
  old behaviour).
- `input_sha256` of a scrubbed capture lets a guess at a weak password be
  checked; documented, not changed (the ticket asked for the received hash).
- Not scrubbed: a controlled directory's own files (`files-*` snapshots,
  kept exact so `provost files --to` restores them; a `.env` there is
  committed unless the directory's `.gitignore` names it) and `annotate`
  values. Whether to scrub snapshots too is the owner's call.
- Not done: `archive --redact` (no `archive` until PV-029), MAC addresses,
  prefix-preserving address pseudonyms. PV-028's `--env` capture should use
  the same scrub (`_scrub`).

**2.12.0: a dataset from Python (PV-031, 2026-11-10; not published).**
`provost_data.load(name, store=None, capture=None)` gives rows as dicts
(standard library only), and `load_df` a pandas DataFrame
(`pip install 'provost[pandas]'`). A blank cell is `None`/`NaN`, never 0. Both read
through the new `provost show NAME --tsv`, not the store's files, so
provost stays the one reader. `provost export` writes a git bundle, not rows,
and plain `show` aligns with column(1) where it is installed. The subprocess
costs ~40 ms plus ~7% at a million rows over a direct read
(`tests/perf/load-time.py`). `src/provost_data/_dataset.py`; README "From
Python and Jupyter". Open: quarterdeck's `store.py` reads the store itself
and could use `load` (a quarterdeck follow-up). Whether `load`/`load_df` come
under the versioning promise is the owner's call. The README's promise
names commands and options, which covers `show --tsv`.

**2.11.0: units as data, `--units base` (PV-032, 2026-11-10; not
published).** Off by default, so tidy output is unchanged. With `--units base`
(`PROVOST_UNITS=base`) every column whose unit can be read exactly (from its
name, a `NAME_unit` column, or its cells) gains a `NAME[UNIT]` column right
after it: the same values as plain numbers in `B`, `B/s`, `bit`, `bit/s` or
`s`, converted on the decimal digits (exact past 2^53). Units are read by the
letter (SI powers of 1000, IEC powers of 1024, `b` bits, `B` bytes); a bare
multiplier (`7.8Gi`, `1.2G`) is not read; iperf's `MBytes` are 2^20 (its
source). The capture's `units.tsv` records each column added and each unit's
exact factor; `meta.tsv` says `units  base`. Code: `transform/units.sh`
(`_core_units_base`), applied at the end of `_ingest_parse`, recorded in
`_ingest_store`. Docs: `docs/usage.md` "Units" (the convention), README, help
advanced "UNITS", the man page. Open:
- **The PV-030 HPC strategies' units cannot be read**: `ior`, `hpl`,
  `stream` name them in lower case (`bw_mib_s`, `time_s`, `best_rate_mb_s`),
  which loses MiB against Mib, and `lst-stat` and `mdtest` give one long-form
  `unit` column for several value columns, with different quantities per row
  (MiB/s and RPC/s; ops/s and s). Making them readable changes their tidy
  output (2.5.0 is not published, so no store has them yet): the owner's
  call. A long-form `unit` column would also need its own rule, since one
  `NAME[UNIT]` column holds one base unit.
- `nvidia-smi dmon`/`pmon` print units on a second header row (`MB/s`), which
  the generic parse drops; fio's JSON, terse and bw-log outputs carry no unit
  (KiB/s by fio's documentation), so nothing is read there.
- Labels that lie: `/proc/meminfo`'s `kB` is 1024 bytes but is read as 1000;
  a piped iperf3 server report (parsed generically, so no tool name) reads
  `MBytes` as 10^6. Only iperf is in the tool-conventions table.
- quarterdeck: QD-010 (qd check) and qd compare should refuse to compare
  columns of different units unless both are `[UNIT]` columns of the same
  base.

**2.7.0: environment capture, `--env` (PV-028, 2026-11-10; not published).**
Off unless asked for. `--env` (`PROVOST_ENV=1`) prepends `#% env.*` lines:
host, kernel, arch, OS release (os-release or `sw_vers`), `$LOADEDMODULES`,
user, and the Slurm job's id, nodes, cluster and partition; `--env=modules`
adds the kernel modules. A manifest profile's optional fifth column (`env`)
claims a reading for one of its keys, so the Slurm job id lands as
`sched.job` (default) or `job_id` (proposal). Variables only from
`PROVOST_ENV_VARS` (globs; default `OMP_* MPI_* OMPI_MCA_* I_MPI_* MPICH_*
UCX_* CUDA_* NCCL_*`); any whose name or value matches `extract/secrets.tsv`
is withheld, warned about and named in `env.withheld`. The input's own
prologue and `--manifest` win over `--env`. Code: `_env_capture_setup` and
`_env_unset_lines`, called from `_manifest_capture_setup` and
`_manifest_apply`. Open:
- **The default allow-list** is the ticket's guess (OMP, MPI, UCX, CUDA,
  NCCL, plus each MPI's own prefix): the owner was asked which variables
  matter at the test events.
- **`operator` and `sut` are not filled** by `--env`, though `user` and
  `host` could be: operator is PV-027's (a commit trailer) and the system
  under test is often a cluster or partition, not the host. A profile can
  claim either in its `env` column.
- **PV-033 (redaction)** should grow `extract/secrets.tsv` rather than start
  a second list; its patterns are Bash EREs today.
- Conbench-style "comparable or only recorded" marking of the readings
  (QD-025's survey) is not done: every reading is just recorded.
- quarterdeck should not pass `--env` where it already has `qd probe
  facts`; nothing in qd passes it today.

**2.5.2: the two gate rules that cost `--llm` a FAIL each (PV-010,
2026-11-10; not published).** The fragments rule (auto-multi parts, model
sections, template blocks) sizes a part by its lines or its table's rows,
whichever is more (`_am_frag_add`, `_AM_FRAG_MIN`, was `_AM_FRAG_LINES`): a
one-line block of six records (round 4's 132, a ServerQuery client list) is
no fragment. And a `yaml` parse is no longer beyond a template already
stored for the tool (plain `Label: text` output is valid YAML: round 4's
020, golangci-lint's linter list, was one 110-column record); Claude is
never asked to write one over a yaml parse, so a real YAML document costs
nothing. Both files now; see CHANGELOG for the round-4 before/after.

**2.5.0: the HPC benchmark outputs (PV-030, 2026-11-10; not published).**
OSU, IOR, mdtest, HPL, HPCG, STREAM's full printout, lnet_selftest `lst stat`,
`ibstat`, `perfquery`, ReFrame perflogs (4.x and 3.x), JUnit XML, `sacct -p`
and the fio 3.x run-status range all tidy, with units in the column names.
Generic first: `xml` record mode (JUnit), `pipe-table` (Slurm `--parsable`,
headerless `key=value` columns), `labeled-inline-kv` (fio's range), a hint
row for `ibstat`; then six bespoke strategies in `extract/strategies/hpc/`
(`hpl`, `hpcg`, `ior`, `mdtest`, `stream`, `lst-stat`), each where no generic
parser keeps the rows (PV-006 may want to weigh them). 27 corpus inputs; the
"HPC benchmark set" table in `tests/corpus/README.md` says which are real
captures and which were written from the tools' source (OSU, IOR, mdtest,
HPCG, HPL 2.3, ibstat, perfquery, lst, STREAM). Open:
- **Real site captures** should replace the source-derived inputs (same
  name, `run.sh --golden`, review the diff); the owner was asked for
  sanitised outputs in PV-030.
- `sinfo -N -l` merges `AVAIL_FE` and `REASON` (one space apart over cells
  with spaces); not in the corpus.
- `ibstat` goes to `kv-report`, which drops the `Port N:` level: fine for one
  port per CA (mlx5), not for a two-port mlx4 CA.
- `equals` drops keys over 50 characters (why HPCG needed a strategy);
  `fixed-width` runs past a table's end into the next block (why IOR and
  mdtest did). Either fix would let those go generic, but both parsers sit
  under many goldens.
- nvidia-smi not re-checked against a current driver (no GPU).
- Units are kept in names, not normalised: PV-032 added `--units base`
  (2.6.0), but these strategies' lower-case unit names are not readable by it
  (above).
- `ml/gen/tools/sci_ior.py` and `sci_osu_latency.py` were removed (their families
  are in the corpus now); the layout model's next retrain drops them.

provost is one Bash entry point (`provost`) over:
- the extract engine (`extract/provost-extract`, 274 strategies, ~118 generic)
- the tidy melt (`transform/melt.sh`)
- units as data (`transform/units.sh`, `--units base`)
- the analyze engine (`analyze/provost-analyze`)

It has a git-backed store and ships as a thin Python launcher
(`src/provost_data/`), with a read-only Python API (`load`, `load_df`) that
reads datasets through `provost show --tsv`.

### The honest picture: generalisation

| measure | PASS | PARTIAL | FAIL | usable |
|---|---:|---:|---:|---:|
| round 2, first rating (unseen, 2026-10-02) | 16% | 47% | 38% | 62% |
| round 3 on 2.1.0 (unseen) | 21% | 42% | 37% | 63% |
| round 3 after the 2026-10-16 round (unseen by its fixers) | 21% | 45% | 35% | 65% |
| round 2 after both rounds (seen: a regression set) | 32% | 58% | 10% | 90% |
| round 4 on the 2026-10-20 engine (unseen) | 11% | 48% | 41% | 59% |
| **round 5 on 2.3.0 (unseen, 2026-11-04)** | **13%** | **56%** | **31%** | **69%** |
| round 5, `--llm` first contact (unseen, rated blind) | 90% | 8% | 2% | 98% |

**On output provost has never seen, about one input in eight is fully right and
about one in three is wrong, and the fix rounds have barely moved that.**
Round 5 (PV-005) confirms it on 107 fresh inputs; its FAIL share is ten
points under round 4's, at the edge of the ±9-point margin, and the PASS
share has not moved. `--llm` is the one reader that changes the answer:
it rated higher than the engine on 85 of the 107 and lower on 1.
They have moved the seen sets a lot. The gap between round 2 (90% usable)
and round 3 (65%) measures how much the fixes fit what their authors could
see. The corpus figure (3677 / 3705 tidy) is a shape check on tuned inputs,
not a quality measure.

Rounds 1 to 5 are all seen now (round 5 was rated for four readers on
2026-11-04: `tests/benchmark/round5/`,
`docs/benchmark-2026-11-04-generalisation-round5.md`). The next honest number
needs a **round 6**: build it, freeze it and rate it before the change it is
to measure, as round 5 was.

**What to do about it is the owner's pick:**
`docs/0004-generalisation-approach.md` (PV-006) weighs the options against
rounds 4 and 5 ("Next steps" 1e).

### This round (2026-10-16, PR #76)

- **Round 3 benchmark:** 107 inputs, rated on 2.1.0 and then once after the
  round.
- **Column-type consistency:** a 5th `--emit-meta` field and a guarded
  consistency hold. It fixed about a dozen corpus misparses but replaced only
  1 of 11 held round-3 claims. Like coverage, it only warns one way: a
  uniformly shifted header scores 100.
- **Whitespace tables:**
  - a UTF-8-aware gutter grid
  - headerless first rows
  - footers handled in every table parser
  - print-report and pprof banners
- **Format parsers decline what they don't understand:** toml, equals, yaml,
  csv, semicolon-values, colon-fields and colons.
- **New `section-tables`** (titled sub-tables in one table with a section
  column), and indentation kept as depth/parent.
- **Pre-rename `ENVOY_*` / `MFE_*` fallbacks removed**; this ships in 2.2.0.
- **Corpus:** 3583 golden passes, 0 failed. COVERAGE.md shows 3677 / 3705.

`tests/corpus/*/envoy-*` are real Envoy-proxy captures, not leftovers.

Behaviour worth knowing:

- `provost run CMD` names the dataset after the command. Piped input is named
  after the winning parser. `--name` overrides both.
- Background capture only at an interactive terminal; scripts run
  synchronously. Failures: `provost log --failed`.
- `rm NAME` deletes datasets; `rm --capture ID[,ID...]` deletes captures and
  the rows they filed in every dataset they fed (2026-11-02, for
  quarterdeck's `qd rm RUN`). Both are one commit.
- Captures and `rm` are refused while `provost restore <id>` (or `prev` /
  `next`) has a capture out; `show --at`, `source ID`, `search --at`,
  `files` and `diff` read any capture from git without moving the store.
- Every dataset row is `#` (unique in the store), `capture` (`c0007`), `n`
  (record within that capture), then the data (store format 3).
- In a controlled directory each capture also commits the directory's files
  (`files-<id>` tags, chained); `provost files`, `provost diff`.
- `provost batch FILE...` files many inputs as one commit, a capture each
  (parse halves in parallel, store halves under one lock). With
  `--context-columns` a `#%` prologue's `key=value` words become row columns.
- A store whose `.git/config` others can write is refused if it sets keys that
  make git run programs.
- Engines run with `PROVOST_NO_RC=1`.
- Detection steps, in order:
  1. best confidence wins, with exact ceiling pruning;
  2. the coverage hold (`kv-report` rescue);
  3. the consistency hold.

  `--rank priority` gives the old first-match order. `--emit-meta` prints
  strategy, confidence, coverage and consistency.
- Large inputs: above 32 KB, detectors screen a sample (head, tail and middle
  windows) and the winner is re-confirmed on the full text.

Suites (all CI-enforced):
- `tests/smoke.sh` (about 2,000 in 33 parts, the core part three times;
  the `units` part's 41, `show-format`'s 103, 111 with qd installed)
- `transform/tests/test_melt.sh` (70)
- `transform/tests/test_units.sh` (86; mawk and gawk)
- `extract/tests/run_tests.sh` (70 files)
- `analyze/tests/run_tests.sh` (mawk and gawk)
- `tests/corpus/run.sh --golden`
- `python -m pytest`
- `tests/check_version.sh` (the version job, BN-002)

`tests/corpus/run.sh --coverage` takes about 11 minutes.

## Next steps

1z. **2026-12-17: nineteen fixes from the book's run of 2.28.1** (PV-049 to
    PV-067; 2.29.0, one pull request). The CHANGELOG section lists each, its
    files and its smoke part. Where to look first:
    - **Store safety.** `_control_refuse` (control on the home directory,
      `/`, an ancestor of home, or the global store), `_snapshot_files`'
      key-file exclusions, `_replace_file` (every temp-file rewrite keeps
      the original's mode; it must stay a plain `mv TMP DEST`, which the
      fault-injection stand-ins in parts `rm-capture` and `lifecycle`
      match), `_require_workspace` / `_no_store_die` for read-only verbs.
    - **Manifests.** `_manifest_precheck` refuses a `run --strict-manifest`
      before the command starts; `_manifest_apply ... KEEP` sets `_CAP_HOLD`,
      which `_ingest_parse` honours by holding the output in `unsorted`.
    - **Records.** meta.tsv `held` (why a capture was held), `removed_datasets`
      (rm, with or without `--purge`), `.git/provost-restored` (which capture
      `restore`/`prev`/`next` brought up), the registry's released rows
      (`uncontrol`, `uncontrol --forget`).
    - **Engine.** `_cmd_resolve` (a command no parser is written for ranks
      nothing lower; fit `unranked` in `__COMMAND_META__`), `_CMD_RELAYS`
      gains the HPC launchers, `crange` in `_ctype.awk`, kv-report's banner
      sections. Seven corpus goldens changed with it (CHANGELOG lists them).
    - **analyze.** `--id-columns`, threshold parsing (now strict: a
      non-numeric value or a stray `)` is an error), `--max-group-unique`.
    - **Open, for the owner** (each ticket's "Decision for you"): the exit
      status of a bad prune policy (now 1); whether `run --strict-manifest`
      refusing before the run is right for commands that print their own
      `#%` keys (the workaround is to pipe); a relative `raw_artifact`
      (PV-061 item 6, not done); `analyze/profiles/.keep` and its pyproject
      entry, unused now that profiles default to XDG; `--kinds` does not
      skip work (every analysis still runs); melt's `n` column is not yet
      passed to stats as an identifier.
    - **This container** fails two smoke checks on main too: "an old git is
      refused for PROVOST_SIGN=ssh" (no `ssh-keygen`) and "...its files are
      read-only" (the suite runs as root). CI runs neither as root nor
      without ssh-keygen.

1y. **2026-11-18: a small capture's fixed cost** (QD-056, quarterdeck's
    ticket; 2.28.0). quarterdeck's one-host `qd run -- ls` spent almost all
    of its time in provost. Two changes, both in the detection path:
    - **One ceiling scan.** `extract/lib/_ceiling.awk` reads every strategy
      file's confidence ceiling in one awk; `_strategy_ceiling` fills its
      cache from it (`_ceil_fill`) instead of one awk per file (about 230
      per engine process). `batch` writes the table once
      (`_ceil_table_write`) and hands it to its parses in
      `PROVOST_CEIL_TABLE` (set for the engines, not by users; provost
      unsets an inherited one). `extract/tests/test_ceilings.sh` keeps the
      old per-file scan as the oracle and counts awk with a PATH shim.
    - **The store's hint.** `_store_hint NAME` reads the capture that filed
      NAME's last row (one `tail`) and, when its meta.tsv has the new
      `header` key (one clean table), `_ingest_parse` tries its strategy
      first under batch reuse's checks. Applies to `batch`, `run` and piped
      input; `PROVOST_BATCH_REUSE=0` turns it off.
    - **Open:** the header compared is the wide one, which names rows
      (`entry1.host ... total_entries`), so a dataset whose row count
      changes (an `ls` of a directory that grew, a fleet of another size)
      is detected afresh. Comparing column names without the `entryN.`
      prefix would reuse those too; it was left for the owner (QD-056's
      review). The next cost is per capture, not per strategy: about 90
      processes for a reused capture (`dirname`, `wc`, `tr`, `head`, `rm`,
      `git`, `sha256sum` ...), which bash builtins could replace.

1x. **2026-11-17: layout-model fallback** (PV-044, 2.27.0). When the tiny LM
    asked for (`PROVOST_LAYOUT_LM`, or `provost-model` installed, torch or
    not) does not load, provost warns once per process and records
    `labeller` = `trees (fallback: WHY)` in meta.tsv; `--strict-model`
    (`PROVOST_MODEL_STRICT=1`) makes it exit 4 with nothing filed. The
    reason comes back from `layout_model.py` through `PROVOST_LM_STATUS`.

1w. **2026-11-17: `--llm` through the real API on the 38 held captures**
    (PV-007, 2.26.0; `docs/benchmark-2026-11-17-llm-held-captures.md`,
    `tests/benchmark/llm-held/summary.tsv`). 0i's steps 1 and 2, done with a
    key the owner provided for this run, passed per command as
    `PROVOST_LLM_API_KEY` and never written anywhere.
    - **The 38, listed:** a count until now. The 2026-10-25 engine
      (`2d4fac58`) holds 7 / 16 / 15 of rounds 2 / 3 / 4. Today's holds 35
      of them, and files round 4's 003, 029 and 137 (not sent).
    - **Result:** of the 35 sent, the default pipeline (learn, skip audit,
      judge, revise; `claude-opus-5-5`) gives **30 PASS / 4 PARTIAL / 1 FAIL**
      (blind ratings, seen captures). The engine filed none of the 35.
      035-od-hex stays held: its template's blocks are fragments.
    - **Cost:** 100 calls, 397,537 input + 130,434 output tokens,
      **US$4.20** (US$0.12 a capture; US$4 / US$20 per million).
    - **Shipped:** 28 of the 30 PASS templates, in `extract/llm/templates/`
      (30 there now). update-alternatives-query and
      cmake-cache-advanced-help rated PASS and are **not** shipped. Their
      `detect` takes corpus captures from their own parsers through the CLI:
      44 (`pip show`, `kubectl describe`, `dpkg -s` ...) and 1
      (`cmake-list-cache`). `ShippedLibrary` in `ml/tests/test_llm_template.py`
      fails any PV-007 template that scores 0.5 or more on a corpus input.
    - **The run records** (all 34 templates, the API log) are at `c9797028`,
      out of the tree as PV-042 set (`tests/benchmark/README.md`).
    - **Follow-ups, not done here:** (a) the two templates not shipped
      could ship with a narrower `detect`, a hand edit to what was rated;
      (b) the 4 PARTIALs (a stack trace cut to one frame, sort's key
      underlines, a merged preamble value, a half line) are what the judge
      misses: a pattern that reads a line, but reads it short;
      (c) a second capture of each shipped tool, to see how often a shipped
      template is passed over offline (round 4 part 3: about one in three
      needed a repair); (d) 0i step 3, letting `--llm` re-check generic
      parses the gate passed, is still open.
1v. **2026-11-17: store format guard** (PV-045, 2.25.0). A store whose
    format is newer than this provost (or not a number) is refused by every
    command that uses it, exit 3, before anything is read or written;
    `_migrate_store` can no longer write 4 over a newer number.
    `provost store upgrade [--dry-run]` runs the migrations on purpose (one
    commit); `provost store format` prints the number. The automatic upgrade
    on first write stays (owner, BN-008 Q6). **Follow-up, not done here:**
    quarterdeck can call `provost store format` instead of reading
    `.store_format` (quarterdeck store.py:302,486).

1u. **2026-11-17: the store lock** (PV-043, 2.24.1). The lock, its break
    mutex, `rm --capture`'s claim and `import`/`archive` destinations no
    longer trust `mkdir`'s exit status (uutils `mkdir` before 0.11.0 exits 0
    on a directory that exists): the claim is an exclusive create (bash
    noclobber) of `.lock/owner`; `.lock` is still a directory for older
    provosts. Spec: `docs/store-format.md`, "The writer's lock".
    **Follow-up, not done here:** a quarterdeck ticket to make parallel
    filing the default again (lift QD-022) once 2.24.1 is its floor.

1t. **2026-11-13: column types** (PV-040, 2.24.0). Every capture records each
    column's type in `datasets/types/NAME.tsv` (the spec's "Column types"),
    from the engine's own cell classes, now in `extract/lib/_ctype.awk` and
    read by both the engine and `transform/types.sh`. A column is never
    silently retyped: counts add up across captures and the type is joined
    with the one recorded, so a column whose cells change kind becomes
    `mixed`. `show NAME --types`, `ls -l`, `stats` (the analyze engine's new
    `--column-types`), `provost_data.load_df` and `store check` use it;
    `rm --capture` and `prune` judge the rows that stay again. Took the
    ticket's suggested answers: a sidecar (in `datasets/types/`, not
    `datasets/NAME.types.tsv`, which an older `ls` and `store check` would
    read as a dataset) and recorded, never enforced. **Follow-ups, not done
    here:** (a) quarterdeck (QD-031) and Meridian Commander's plug-in can
    read the file now; (b) `show --format json` still gives every value as
    a string, as qd does: numbers could be numbers for integer and decimal
    columns, a change to the shape qd shares, so the owner's call; (c) `stats`
    cannot take a `quantity` or `percent` column as numeric (the analyze
    engine reads bare numbers only): `--units base` columns are the way to
    numbers today; (d) the cost is about 3 µs a cell under mawk (2.5 s for an
    800,000-cell capture), paid once per capture, and once per dataset filed
    before 2.24.0 at its next capture.

1s. **2026-11-13: an interrupted run keeps what it had printed** (PV-038,
    2.23.0). The first SIGINT, SIGTERM or SIGHUP while `run` runs its command
    or piped input is read keeps the reading going (`_cap_stream`: the
    command in the foreground as it always was, the reader ignoring the
    signals, and `_cap_watchdog` in the background giving the command
    `PROVOST_INTERRUPT_GRACE` seconds (2), then SIGTERM, then SIGKILL; not the
    command in the background, which bash 5.3 starts with SIGINT ignored for
    good), and files what it printed with `interrupted SIGINT` in
    `meta.tsv`, `[interrupted: SIGINT]` in `log`, exit 130/143/129. A second
    signal, or one while filing, stops at once with nothing filed: the
    foreground filing is now `_ingest_guarded`, its parse and store halves
    each a `_guard_child` in a process group of its own, the lock taken by
    provost between them, and `_cap_rollback` putting back from
    `_cap_snapshot` whatever the killed store half changed (commit, tags,
    git's lock files, index, working tree; earlier uncommitted changes kept).
    The owner's two questions taken at their suggested answers (kept by
    default; 2 s). Smoke part `interrupt`; the smoke runner now fails a part
    that runs past `PROVOST_SMOKE_PART_TIMEOUT` (600 s) by name. **Open:** a `SIGKILL` (Slurm's,
    `KillWait` after the SIGTERM) can still land while filing; it cannot be
    caught, and a store left mid-filing is what `verify` reports; an input
    over `PROVOST_MAX_INPUT` whose filing is stopped leaves its kept copy in
    the artifact directory, as a failed capture always has; a heartbeat
    during a long run (R8 in the PV-036 report) is not done.
1r. **2026-11-13: the benchmark's LLM run records out of the tree** (PV-042,
    2.22.1, tests and docs only). The owner asked how to make provost smaller
    without changing what it does; the survey found the code carries almost
    no dead weight, and the bulk of the tree is records. The 456 templates
    Claude wrote for rounds 4 and 5, round 4's 107 `.note`s, the 7 API logs
    and `docs/archive`'s two August prescreen sheets (572 files, 2.63 MB)
    left the tree. They are at `d9c32f04`, the last commit that holds them;
    every doc link points there, and `tests/benchmark/README.md` ("LLM run
    records") and `docs/archive/MOVED.md` restore them in one command.
    Rating, summary and judge sheets and the frozen inputs stay. Two round-4
    templates are smoke fixtures now (`tests/fixtures/llm-templates/`).
    `llm_round.sh` and `judge_round.sh` stop (exit 2), with the restore
    command, when a template directory is missing or empty
    (`tests/benchmark/llm_archive.sh`). Tracked tree 16.47 MB / 10,396 files
    → 13.85 MB / 9,829; the handover with shared_tools' recipe 58 packets
    → 49. **Open, for the owner:** (a) trimming `CHANGELOG.md`
    (688 KB, 595 KB of it 2.4.0 and older) behind a pointer, as this file did:
    the next largest cut, but `CLAUDE.md` says to leave the old entries;
    (b) shared_tools' provost bundling notes still say 31 packets and three
    held-out files (an ST ticket); (c) the wheel does not ship
    `extract/model/arbiter-lm.json` (not in `pyproject.toml`'s force-include
    list; a 2.22.0 wheel built here has `arbiter.json` only), so a pip
    install has no LM arbiter (PV-012) where a checkout does; (d)
    `tests/smoke.sh` (289,035 bytes) is about to cross the 290,000-byte
    hold-out; (e) the sdist's `include` names `README.md` with no leading
    `/`, so every nested `README.md` ships in the sdist (seven do today);
    `/README.md` would ship the top one only, but changes the sdist; (f) a
    capture's `meta.tsv` is written in place, so anything that reads it
    while a background capture is still writing sees part of it (smoke's
    `redact` check did, on this PR's CI; it now waits for the capture's
    tag). Writing it to a temporary file and renaming it would close that
    for every reader.

1q. **2026-11-13: getting data out** (PV-041, 2.22.0). `provost show NAME
    --format table|tsv|csv|json|ndjson|md` (`_show_as`), the names and shapes
    of quarterdeck's `qd show --format`: JSON an array of objects, NDJSON one a
    line, a blank cell `null`, values strings (the ticket's question, taken at
    its suggested answer: typed values wait for PV-040); CSV RFC 4180; md with
    qd's right-alignment rule. `--tsv` is `--format tsv`, unchanged, and
    `provost_data` still reads it. `latest` and `latest~N` are capture ids
    everywhere one is taken (`_capid_of`; `_capid_refuse` gives an unknown
    one the message any unknown capture gets). `docs/usage.md` and the README
    have "Getting data out": `show --format` with jq, `provost_data`, DuckDB
    and Miller on `datasets/NAME.tsv`, and qd's `show ds:NAME --where`,
    `export --format openmetrics|hec`, `view` and `web`; the smoke part
    `show-format` runs every command in both sections as written (skipping a
    missing tool, and saying so). Checked against qd's own output: CSV and md
    are the same less qd's columns; qd's JSON sorts keys and types numbers,
    its NDJSON leaves a blank key out, its TSV quotes a `"`. **Open:** when
    PV-040 lands, `json`/`ndjson` should write typed values (the docs already
    say so); whether NDJSON should leave a blank cell's key out, as qd does,
    is the owner's call (it writes `null` now, as the ticket asked).

1p. **2026-11-12: the command's name in detection; full mode checked**
    (PV-037, 2.21.0). Tools like jc, ntc-templates and Genie pick a parser by
    the command; provost knew the command (`run`, `listen`) and threw it
    away. Now `provost run` passes it to the engine (`--command`): a
    tool-specific parser written for it (its name, a `COMMAND-` prefix, or a
    new `## Commands:` header: `sysstat` lists sar/mpstat/pidstat,
    `iptables-*` ip6tables, `fdisk` sfdisk, `unzip` zipinfo, `docker-ps`
    podman/nerdctl; `csvlook *`: a format many tools print, never demoted)
    ranks 15 points higher, one written for another command 20 lower;
    generic parsers do not move. `--name` and a batch NAME are a
    weaker `--command-hint` (boost only: a dataset name may be a label). A
    relay (cat, echo, printf, ssh, a shell, grep, sort ...) is ignored.
    `meta.tsv` records `command_name`, `command_changed` and `command_fit`.
    `pkg-config`'s detector now needs `KEY<pad>Name - Description` with the
    second field aligned: it claimed 60 inputs that were not pkg-config's
    (`netstat -anp`, `ip -br addr` ...), now none. `tests/corpus/run.sh
    --full` checks full mode against `full-mode.tsv` (every full-vs-generic
    difference, with its reason); CI runs `--golden --full` when a change can
    reach tidy output. **Open:** three tools' own parsers are worse than
    `--generic` on one input each and are recorded as known defects
    (`go-mod-why`, `pnpm-why`, `systemd-cgls` flatten trees); whether a
    tool-specific parser that wins for another command should face the
    quality gate (today it is only recorded, `command_fit`); a second CI pass
    with command names (`PROVOST_CORPUS_COMMANDS=1`); PV-039's templates could
    be looked up by the command too.

1o. **2026-11-12: a survey of the tools near provost** (PV-036, 2.20.1, docs
    only): [docs/research-2026-11-12-landscape.md](docs/research-2026-11-12-landscape.md).
    It compares provost with over 50 tools in five groups and files five
    Backlog tickets, in rank order:
    - PV-037: pass the command name to the engine, stop `pkg-config`
      claiming 60 other tools' output in full mode, and check full mode in
      CI. The corpus gate tests `--generic` only.
    - PV-038: keep what an interrupted `provost run` had captured. Ctrl-C or
      SIGTERM kept nothing (since done: 1s, 2.23.0).
    - PV-039: hand-written templates applied without `--llm`, documented,
      with `provost template test` and a regex time limit (since done:
      1n, 2.20.0).
    - PV-040: record each column's type once, at capture.
    - PV-041: `provost show --format`, `--capture latest`, and a "Getting
      data out" section (since done: 1q, 2.22.0).
    Runners-up, changes to provost's shape (listed, not filed) and
    quarterdeck's share are in the report. PV-006's pick (docs/0004) is still
    open.

1n. **2026-11-12: templates without `--llm`** (PV-039, 2.20.0). A template in
    the store's `llm-templates/`, `PROVOST_TEMPLATE_DIRS` or shipped is
    applied to every capture it fits, under the same gate, with no `--llm`
    (`PROVOST_TEMPLATES=1`, the default; `--no-templates` turns it off);
    without `--llm` nothing is sent. `--llm` now only lets Claude write or
    extend one, and is refused with `--no-templates`. `docs/templates.md`
    documents format 1 for a person. `provost template test T CAPTURE
    [EXPECTED.tsv]` prints tables, coverage and unread lines and diffs
    (ntc-templates' `.raw`/`.yml` pattern). `PROVOST_TEMPLATE_TIMEOUT` (10 s)
    bounds one template on one capture (a SIGALRM timer; format 2's limit is
    the same setting); past it the template is declined with the reason in
    `meta.tsv`. `meta.tsv` gains `template` (the file). TextFSM templates
    (`NAME.textfsm`, the optional `provost[textfsm]` extra, run under
    `PROVOST_PYTHON`) are used by name; their coverage is recorded, not
    compared, since they pick values and pass the rest by (unread lines go to
    `NAME.notes`). The ticket's two questions were taken at their suggested
    answers (a new verb; TextFSM as an optional dependency), for the owner to
    confirm in review. **Open:** ntc-templates' index (which template for
    which command) is not read: a TextFSM template is used only for a capture
    named for it; the command-name ticket (PV-037) is where that belongs.
    Column types are PV-040.

1m. **2026-11-11: store lifecycle, `prune` and `archive`** (PV-029, 2.19.0).
    `provost prune --policy FILE` disposes of what a retention policy no
    longer keeps (rules: `dataset=NAME|*` or `tag=KEY=VALUE`, then
    `keep-days=N`/`keep-last=N`); a dry run without `--yes`; no policy, no
    pruning. `provost archive --to DIR --before DATE|--older-than Nd` writes a
    git bundle of the whole history, `ARCHIVE.tsv`, `captures.tsv`, the kept
    inputs and `SHA256SUMS` (signed when `PROVOST_SIGN` is set), verifies it,
    and with `--purge --yes` then disposes of the archived captures. `archive
    verify` and `archive import` (read-only) read one back. Every disposal
    goes through `rm --capture`'s all-or-nothing commit and is appended, in
    that commit, to `disposals.tsv`, which nothing prunes; ids are never
    reused. No format bump (a file older readers ignore); `store check`
    checks the log. Owner's questions answered on his behalf, conservatively:
    no records schedule is assumed (no default retention, the policy is the
    owner's to write) and archives are signed only when PV-027's signing is
    configured. **Open:** a disposal removes captures from the working store
    only; git's history (and any clone or export) still holds them, so
    destroying records as a schedule may require would need a history
    rewrite, which provost does not do; kept inputs over the size cap are
    left in `STORE.artifacts` on disposal; `rm` (by name or `--capture`) does
    not write the disposal log; the bundle in an archive is the whole
    history, not only the selected captures. quarterdeck does not read
    `disposals.tsv` or archives yet.

1l. **2026-11-11: signed captures, the operator, SHA-256 stores** (PV-027,
    2.18.0). Every commit carries `Operator: user@host` (or
    `PROVOST_OPERATOR`, which qd sets). `PROVOST_SIGN=ssh|gpg` signs every
    commit and makes capture tags signed annotated tags; a capture that
    cannot be signed (no key, a passphrase key, a failing test signature, a
    commit git cannot sign) fails, and nothing unsigned is committed.
    `verify` checks signatures (`--allowed-signers`, `--require-signed`).
    `provost init --object-format sha256` / `PROVOST_OBJECT_FORMAT=sha256`
    make SHA-256 stores; nothing converts one. Smoke runs the core part again
    on a SHA-256 store and signed (`core@sha256`, `core@signed`). Owner's
    questions answered on his behalf: SSH first (gpg works from the same
    switch and is tested where gpg is installed); signing is per run, from
    the environment, and `verify` fails unsigned captures only when asked
    (`--require-signed`). **Open:** whether a store should record that it
    must be signed (so an unsigned capture is refused, not just reported);
    whether `rm`'s and `annotate`'s commits need anything beyond being
    signed like the rest; gpg's passphrase guard is gpg-agent's, not
    provost's (only ssh keys are checked for a passphrase); a commit that
    git fails to sign after the test signature passed leaves the capture's
    files uncommitted in the store, as any failed commit always has, and the
    next capture commits them without a tag (verify reports it). quarterdeck
    cannot read a REMOTE SHA-256 store yet: QD-032.

1k. **2026-11-11: `--llm` endpoints and offline mode** (PV-019, 2.17.0).
    `PROVOST_LLM_API=openai` sends Chat Completions to the OpenAI-compatible
    server `PROVOST_LLM_BASE_URL` names (vLLM, llama.cpp's server, Ollama,
    Azure); unset, it is the Anthropic Messages API as before. Offline mode
    (`PROVOST_LLM_OFFLINE=1`, or an `llm-offline` file in the store, which no
    environment overrides) refuses in `template.py`'s `call_claude` before a
    request is built; `PROVOST_LLM_ALLOW_HOSTS` limits the hosts. Built and
    tested against fake servers only (`tests/fake_openai.py`,
    `ml/tests/test_llm_endpoints.py`): no real endpoint, paid or local, has
    been called. The owner's two questions were answered conservatively on
    his behalf: it did not wait for PV-007, and offline mode is off by
    default. **Open:** whether a local model writes templates worth keeping
    is PV-007's measurement (run it once against one local model if the
    owner wants the comparison); whether a fresh store should start offline;
    whether a `provost` command should set `llm-offline` rather than `touch`.

1j. **2026-11-11: inputs over the cap kept by reference** (PV-021, 2.15.0).
    Over `PROVOST_MAX_INPUT` an input is filed, not refused: the whole of it
    (scrubbed) is kept outside git in `PROVOST_ARTIFACT_DIR`, else
    `<store>.artifacts` beside the store, named by its sha256; its first
    `PROVOST_MAX_INPUT` bytes (to the last whole line) are parsed, and
    `meta.tsv` says `truncated`, `parsed_bytes`, `raw_artifact`, `raw_sha256`.
    `source` and `verify` re-hash the kept copy. `--refuse-oversize` /
    `PROVOST_OVERSIZE=refuse` is the old behaviour. The owner's two questions
    were answered conservatively on his behalf (a directory beside the store,
    overridable; no git LFS; parse the head) and are his to change.
    Follow-ups: a purge of kept copies no capture names (`rm` leaves them,
    PV-016's territory), an optional upper bound on what is kept, and
    whether `export` should offer to carry them.

1i. **2026-11-10: the Python API** (PV-031, 2.12.0). `provost_data.load` /
    `load_df` over `provost show NAME --tsv` (new). CI's `python-package`
    job installs pandas (the `load_df` tests need it for the 100% gate) and
    loads a dataset from the installed wheel. Follow-ups: quarterdeck's
    `store.py` onto `load`, and whether the API joins the versioning promise.

1h. **2026-11-10: `--llm` skip audit and the template ledger** (PV-008;
    2.10.0). 0j's next steps 1 and 2. Repair on a miss was already built
    (0k); now:
    - **A skipped line is not covered for free.** One with a letter or digit
      is *set aside* and counts as unread until Claude has judged its kind
      decoration (the template's `"decoration"` list): in the gate, in
      `find`, in learn's and repair's coverage. `learn` makes one more call
      when its template sets lines aside (their count and one line per kind);
      `misses` sends unjudged set-aside lines, or a set-aside share 25 points
      above the examples', to repair. A template with no `"decoration"`
      record trusts what its examples set aside; one with no examples (a
      library template) trusts nothing. `template.py audit` shows it;
      `meta.tsv` has `llm_skip_audit`.
    - **The ledger:** `llm-templates/NAME.seen.tsv` records every capture a
      template files (how: learned / extended / checked / read, counts,
      input hash), under the lock, committed with the capture. Repair checks
      an extension against every capture it was written from that the store
      still has (`--earlier`), not only the three examples it keeps.
    - **With the judge (PV-009, 1g):** both run. After `learn` the skip
      audit comes first (its call only when the template sets lines aside),
      then the judge's review; after `repair` the audit rides in the repair
      call and the review follows. A judge's revision is held to the audit's
      coverage, keeps the template's `"decoration"`, and must still read the
      ledger's other captures too (checked, not sent).
    - **Not measured:** the lift. Needs a key and a fresh frozen round (round
      5 is spent). The audit's call could ride on the judge's (both review
      what a template sets aside): one call per new tool saved.

1g. **2026-11-10: a structural judge after `--llm` learn and repair**
    (PV-009; CHANGELOG 2.9.0; `extract/llm/JUDGE.md`). One review call
    after Claude writes or extends a template: PASS or up to five
    structural fixes, fed back to the writer once, kept only if the
    revision reads as well, still reads the earlier captures and passes
    the gate. On by default (`PROVOST_LLM_JUDGE=0` turns it off).
    - **Measured on round 5's stored templates** ([`round5/llm-judge/`](https://github.com/MartinGallagher-code/provost/tree/d9c32f046ca1d9457a3ecd7439c2dcf410f85c34/tests/benchmark/round5/llm-judge) at d9c32f04,
      `judge_round.sh`): 74 PASS, 26 revised; the 26 rated blind before and
      after, 17 / 9 / 0 → 25 / 1 / 0 (9 better, 1 worse: `postfix-qshape`'s
      TOTAL row lost its label). $3.70 for 126 calls. Round 5 was seen, so
      this is not an unseen number.
    - **Not measured:** the review after `repair` (no second captures in
      round 5), and the judge inside a fresh `learn` run end to end.
    - **Next:** a round 6, frozen first, with `--llm` (judge on) as one of
      its readers; a new kind of line a pattern *reads* wrongly on a later
      capture (0k's LXD rows) is still not caught, because `misses` only
      sends unread or skipped lines to repair, and the judge runs only after
      a repair.

1f. **2026-11-10: auto-multi's guards retuned** (PV-013, 2.5.3; the postscript
    to `docs/benchmark-2026-11-04-generalisation-round5.md`).
    - **The change:** a part read by a tool-specific parser must keep the
      gate's coverage of its lines (048 held). A positional part sinks a split
      only on evidence of a lost header or shredded rows (box chrome, mostly
      empty cells, a header-like line just above it).
    - **Measured:** round 4 (tuning set) 2 rescues and 1 wrong table → 5 and
      none. Round 5, once, after the commit: 0 → 1 of 3 possible, no wrong
      table. Rounds 2 and 3 unchanged.
    - **Round 5 is spent for auto-multi now.**
    - **Still held:** round 5's 104 and 109 (the cut-off-header evidence is
      right, but raters took the `--multi` output as PARTIAL), and round 4's
      031, 109 and 133 (the per-part coverage and consistency minimums).
      Nothing seen separates those from the parts the minimums rightly hold.
    - `tests/benchmark/auto_multi_round.sh --roundN` measures a round
      through the CLI.

1e. **2026-11-10: how to generalise, measured; the owner's pick is pending**
    (PV-006, `docs/0004-generalisation-approach.md`, 2.5.1). It answers step 1
    below with rounds 4 and 5; `python3 tests/benchmark/what_if.py`
    reproduces every figure.
    - **A** (`--multi` on weak signals) already ships as auto-multi, and it
      never adds a PASS.
    - **B** (the signals decide more) tops out at 15–19 PASS of 107. The
      signals cannot see 7–8 FAILs a round.
    - **C** (hold weak parses) halves the wrong tables filed, but holds
      42–46% of unseen captures with the widest rule.
    - **D:** `--model` adds nothing. `--llm` as the fallback for held
      captures adds 6–14 PASS. **D′**, `--llm` first (what `PROVOST_LLM=1`
      does), scores 87 / 18 / 2 and 96 / 9 / 2.

    The note recommends **C and D′ together**: `--llm` first wherever a key or
    local endpoint is configured (after PV-019), and offline, hold parses
    under 95% coverage or with unjudged consistency. Once the owner picks,
    record the pick here and in CHANGELOG (under a new version), set the
    note's status, and file the follow-up tickets its last table lists,
    including round 6.

1d. **2026-11-10: every change moves the version** (shared_tools BN-002).
    2.3.0 → 2.4.0, numbering the twelve dated entries since 2.3.0 and this
    change; CHANGELOG's next section is `## X.Y.Z — YYYY-MM-DD — summary
    (PV-NNN)`. `tests/check_version.sh` (shared_tools' template; places:
    `VERSION`, the `man/provost.1` header) and CI's `version` job fail a pull
    request that does not bump past its base. Publishing 2.4.0 is the
    owner's call.

1c. **2026-11-09: `provost verify` and input hashes** (PV-026). Every
    capture records `input_sha256` (as received, before CRs are stripped),
    `input_bytes` and `output_sha256` (of `output.txt`) in `meta.tsv`, and
    the commit carries `Input-SHA256:`/`Output-SHA256:` trailers.
    `provost verify` runs `git fsck --full`, flags uncommitted edits, checks
    tags, re-hashes each capture's output against `meta.tsv` and the
    trailer, and fails on capture ids that are not in the history (an `rm`
    purge is counted, not failed); pre-2.4 captures are "unhashed". It cannot
    detect a rewritten history on its own: docs/usage.md "Verifying a store"
    says so, and PV-027 (signing) is the stronger anchor. Not done: a report
    file a test report can cite (the ticket's open question).

1b. **2026-11-09: PyPI links fixed, versioning policy written** (PV-034). The
    repo is public; Documentation points at docs/usage.md on GitHub until
    the mkdocs site is imported on Read the Docs (then point it back and
    `tools/check-project-urls.py` will confirm it). CI checks every
    `[project.urls]` link. README states the versioning and support policy.

1a. **2026-11-09: `batch`'s lock hold measured** (PV-024,
    `docs/lock-2026-11-09-batch-hold.md`). About 50 ms per input; 200-input
    chunks hold it ~10 s against the 30 s timeout. No change made; the doc
    lists the cheap wins in order. `tests/perf/batch-lock-time.sh N` repeats
    the measurement. quarterdeck's `filing.py:228` comment is right and can
    cite the doc (a quarterdeck follow-up).

0z. **2026-11-09: CI smoke green again** (PV-035). The runner now starts the
    suite with SIGINT ignored, which hid it from the two `rm --capture`
    interrupt checks; `own_pg` in `tests/smoke.sh` resets SIGINT to its
    default for the job it starts. Reproduce the old failure with
    `python3 -c 'import signal,os; signal.signal(signal.SIGINT, signal.SIG_IGN); os.execvp("bash", ["bash","tests/smoke.sh"])'`.

0x. **2026-11-04: smoke and the extract suite run in parallel** (PV-018).
    One job per CPU, `PROVOST_TEST_JOBS=N` to change it, `=1` for the old
    serial run; output is printed whole, per file or part, in order. Smoke's
    checks sit in parts (`if _part NAME; then ... fi`); a new check goes in
    one (`core` if it uses `$WS`), and the suite refuses a check outside one.
    On 2 CPUs the two went from 7 min 13 s to 3 min 32 s, and every suite
    from 11 min to 7 min 21 s. CHANGELOG has the measurements.

0w. **2026-11-04: `rm NAME` no longer promises `restore`** (PV-016). Its
    message, the man page and `help advanced` now say git's history (the
    commit before the deletion) holds what was deleted, the same wording as
    `rm --capture`; a purged capture's `files-<id>` tag now goes with its
    `capture-<id>` tag. Making `restore` reach a purged state (tagging the
    pre-deletion commit, or `restore` taking a commit) was not done.

0v. **2026-11-04: round 5 is built, frozen and rated** (PV-005,
    `docs/benchmark-2026-11-04-generalisation-round5.md`). 107 unseen inputs
    (65 captured, 42 reproduced), frozen in b0fd175 before any run, each
    rated blind for four readers:
    - default engine 14 / 60 / 33 (69% usable);
    - `--multi` 14 / 59 / 34;
    - layout model alone (shipped LM, model-first) 10 / 23 / 74;
    - `--llm` first contact 96 / 9 / 2 (105 API calls, about $4.30).
    It answers the measurements 0a, 0d, 0e, 0h and 0k were waiting on:
    - the engine generalises no better than before;
    - `--multi` helps where the gate holds (3 of 7 FAIL to PARTIAL);
    - the LM still does not beat the engine (better on 13, worse on 51);
    - `--llm` is right first time on nine captures in ten.
    Round 5 is now spent for all four; the next change to be measured needs
    a round 6, frozen first. The open `--llm` question is second captures
    (round 4's part 3), not first contact.

0u. **2026-11-04: a data column named `#` is filed as `#_2`** (PV-011). The
    melt renames it so it never shares a name with the store's row id, and
    `meta.tsv` records `renamed_columns`; a dataset filed before has its
    second `#` renamed on the next append, values kept. Closes the "Small"
    item under 0j and 0k (round 4's case 124). CHANGELOG has the detail.

0t. **2026-11-04: 2.3.0 is ready to publish** (PV-003). It carries
    `rm --capture`, which quarterdeck's `qd rm RUN` needs, and the `lm`
    extra. Publishing is the owner's: run "Release to PyPI" on `main` once
    the release PR has merged, then check `pip install 'provost[lm]'` in a
    fresh venv.

0s. **2026-11-03: work is ticketed** (PV-001). Every change goes through a
    ticket in `MartinGallagher-code/shared_tools` (`tickets/provost/`, PV-…;
    provost_model's are PM-…), moved Backlog → In Progress → Review →
    Done (Adversarial Test only when the owner asks, 2026-11-04, ST-005); see "Every task is a ticket" in `CLAUDE.md`.
    `ticket.py status provost` there lists what is open and next, and
    replaces this list as the place to look for the work still to do.
    Pull an existing `shared_tools` clone first (2026-11-04, ST-004): a stale
    one has a stale `CLAUDE.md` and a stale `ticket.py`.

0r. **2026-11-02: the tiny LM ships without torch**
    (`pip install provost[lm]`). The 18-layer model is exported to 8-bit numpy
    arrays (`ml/export_lm.py`) and run by `extract/model/lm_numpy.py` with a
    pure-Python tokenizer (`bpe.py`).
    - **The weights** live in their own repository and package,
      `MartinGallagher-code/provost_model`: `provost-model` 0.1.0, 85 MB,
      Apache-2.0. It is published on PyPI: 0.1.0 went up on 2026-11-02 by
      that repository's `release.yml` (Trusted Publishing, no token). In a
      fresh venv, `pip install provost[lm]` from this branch's wheel pulls it
      from PyPI, and `--model` labels with it.
    - **Faithfulness:** on round 4 the 8-bit model rates exactly like torch
      (5 / 30 / 72; 84 of 107 outputs byte-identical, the other 23 rated
      blind to the same ratings). On fold 0 the export scores 0.863 like
      torch.
    - **Cost:** 282 MB peak memory, a 0.5 s load, no torch import. About 1.7
      times torch's time per capture on 4 CPU cores (round 4: 14.5 min for
      107 captures).
    - **Discovery:** with `PROVOST_LAYOUT_LM` unset, an installed
      `provost-model` is used; `0` keeps the trees. `PROVOST_PYTHON` is set
      by the pip launcher so the package is found.
    - **Next:**
      1. release provost (2.3.0), so `pip install provost[lm]` works from
         PyPI: the `lm` extra exists only from that release on;
      2. a new model means: train (`ml/train_lm.py`), export
         (`ml/export_lm.py --model DIR --out
         ../provost_model/src/provost_model/model --check 200`), bump
         `provost_model/__init__.py`'s `__version__` and its CHANGELOG,
         merge, then publish a GitHub release (or run "Release to PyPI"),
         and `release.yml` uploads it;
      3. `--embed 4` saves 13 MB but moves 19 more round-4 outputs; a
         vocabulary cut is the bigger saving if size ever matters.

0q. **2026-10-29/30: a tiny pretrained LM as the layout labeller, on a CPU**
    (PR #90; `ml/train_lm.py`, `extract/model/lm_runtime.py`,
    `docs/lm-2026-10-29-tiny-labeller.md`). The user asked for an
    ultra-small model trained on provost's own inputs and results, which
    trains and runs on a CPU.
    - **What it is:** SmolLM2-135M with LoRA, plus two heads giving the trees'
      two answers. The capture is echoed so a causal model sees the rows
      below a header.
    - **Per line, fold 0** (627 held-out captures): **0.863 split agreement
      and 39/48 gold**, against trees 0.829 / engine 0.814 (both 32/48) and
      the documented trees + GridNet 0.835. It is the first learner past the
      ~83% plateau. Two passes, about 2 h on 4 cores. Continuing it on
      generated layouts scored lower (0.854, 37/48), so the corpus labels
      stay the training set.
    - **All five folds** (1–4 trained on the user's iMac, M4 GPU, 15.5–19
      min a fold): the LM wins every fold, 0.842–0.893. Over all 14,468
      lines: LM 0.862, trees 0.819, engine 0.814; gold 240 / 212 / 189 of
      287. Two epochs is about right (fold 3 kept epoch 1).
      The model on every fold (`lm-all`) was trained there too; the user has
      it, and weights are not in git.
    - **Whole captures, round 4, model-first, blind-rated:** LM 7 / 30 / 70,
      trees 2 / 32 / 73, default engine 12 / 51 / 44. Neither model replaces
      the engine: it cannot file nested, log or mixed output. On the 18
      captures the gate holds (all `--model` touches) the LM rates 0 / 5 / 13
      against the engine's 0 / 1 / 17.
    - **Capture time, opt-in:** `PROVOST_LAYOUT_LM=DIR` with `--model` labels
      with the LM instead of the trees, without the arbiter; with no model or
      no torch the trees label as before.
    - **Weights are not in git** (`ml/models/`, gitignored): a 22 MB adapter
      plus the base model from Hugging Face.
    - **Workflow lesson:** run nothing else while it trains. Four torch
      threads on four cores stall behind any other process, even a
      low-priority one. A worker restart kills a run: resume it with
      `--init DIR/last --start-step N`, N being the step recorded in
      `DIR/last/config.json` (checkpoints every `--ckpt-every` steps).
    - **Environment:**
      - `pip install torch transformers peft lightgbm scikit-learn`; the
        PyPI torch runs on CPU, and download.pytorch.org is blocked here.
      - `python3 ml/llm/to_corpus.py ml/eval/llm-labels-2026-10-23.jsonl.gz`
        and `ml/corpus_labels.py` rebuild `ml/data/`.
    - **Next:**
      1. **Retrain `lm-all` with `--no-val`** (on the Mac, about 25 min).
         The current `lm-all` was trained before `is_val` was fixed
         (2026-10-30) and never saw the 403 old validation captures.
         `--no-val` trains on all 3,674.
      2. ~~**`fold_eval.py` on macOS** crashes with LightGBM and torch in one
         process (two `libomp` copies).~~ Fixed 2026-11-04 (PV-014): the
         torch learner now trains in a spawned child process whenever the
         trees train too, so the two never share a process. Verified on
         Linux (identical scores, and the process maps show each library
         in its own process); **still to confirm on the Mac** with
         `ml/fold_eval.py --fold 0` at full threads and no
         `OMP_NUM_THREADS`.
      3. **18 layers is the size** (measured 2026-10-30/31 on the iMac).
         - It matches all 30 on all five folds: 0.862 against 0.862, gold
           246 against 242 of 287.
         - It is 95.6M parameters against 140.1M.
         - 12 layers dipped below the engine on fold 4; 6 and 3 are worse.
         The final model at 18 layers, `lm-all-l18`, was trained on the
         iMac on 2026-10-31: 14 min, a 14.5 MB adapter, validation loss
         0.540. The weights are with the user, not in git. It was trained
         without `--no-val`, so on 3,271 captures, not 3,674.
         Next:
         - **Round 4 with `lm-all-l18`** (2026-10-31): 5 / 30 / 72, the same
           as the 30-layer `lm-all` (5 / 31 / 71); gate-held 0 / 2 / 16, also
           the same. So 18 layers is the model to use. Its blank result on
           round 3's `cmake-cache-advanced-help` is a one-off.
         - Optionally retrain it with `--no-val`, for the other 403
           captures (14 min on the iMac).
         - Shipping it without torch is done: see 0r.
      4. **Whole captures are limited by what the model files, not how it
         reads lines.** Round 4 with `lm-all` (2026-10-30) rated 5 / 31 / 71
         against fold 0's 7 / 30 / 70, and 0 / 2 / 16 on the gate-held 18
         against 0 / 5 / 13. One regression: `sge-qhost` took a data row as
         the header. The lever is the output shape (nesting, multi-line
         records, logs) or an arbiter, not more training.
      5. ~~an arbiter fitted to the LM's probabilities, so `--model` keeps the
         engine's split where it trusts it more;~~ Done 2026-11-11 (PV-012,
         2.6.0): splits only; header/row left out (see 2.6.0 above);
      6. decide how to ship: torch is hundreds of MB, so an ONNX/int8 export
         for `extract/model/` is the likelier route.
      7. Train on a GPU when one is to hand: `--device auto` picks cuda or
         mps, and an M4 iMac ran a fold in about 20 minutes, against 2 hours
         here.

0p. **2026-10-30: `batch` parses each name's first input side by side**
    (after #91). #91's pre-pass parsed the first input of every name one
    after another, before the parallel parse of the rest began: a batch of
    many names (qd's `probe facts inventory` files 7 probes' answers and
    its own `qd.hosts`/`qd.runs`, 9 names) waited on 9 full detections in
    turn with the other CPUs idle. They now run `-j` at a time, as the rest
    do. That qd request on six hosts: 26 s -> 16 s. Same captures, same
    order, same hints.

0o. **2026-10-30: `batch` reuses a name's detection** (after 2.2.0). The
    first input of each name is detected; the rest try its strategy first
    and keep the result only if it is the same table (strategy, header,
    coverage no lower). 200 one-format inputs: 70 s -> 22 s through qd.
    Equivalence checked on 400 corpus inputs (376 identical, 24 refused by
    the rule and detected from scratch). Not done: reusing the detection
    of a hint row (its label is not a strategy name, so `-s` refuses it --
    those inputs are detected from scratch, correct but not faster).

0n. **2026-10-29: four readers qd was working around.** qd converted
    some outputs to TSV before filing them, and escaped quotes in its own
    tables, because provost read them badly. Fixed here instead:
    - **TSV quotes are data.** `tsv` deleted every `"` from every value
      after its split had already consumed the structural ones: `said
      "hi"` filed as `said hi`, a JSON column lost its quotes (the corpus
      golden `quo-tsv-json-column` had frozen exactly that). `""` inside a
      quoted field is now one quote, as in CSV.
    - **Nested JSON without jq.** `json`'s no-jq fallback read `"key":
      value` pairs a line at a time and stopped at the first nested value.
      `_json_walk` (`extract/lib/_helpers.sh`, mawk-safe awk) prints what
      the jq filters print — leaves under jq's paths for `json`, top-level
      keys with nested values as compact JSON for `jsonl` — and was
      checked byte for byte against jq on every JSON input in the corpus
      and samples (98 and 15). One difference, documented: jq 1.7 spells
      `1e3` as `1E+3`.
    - **JSON Lines after `#` comments.** `jsonl` skips comment lines in
      detection and extraction; a header line or two used to push the
      records out of its three-line window and the file read as aligned
      columns.
    - **`dc-results`** (`strategies/misc/`): the floor-plan viewer's
      results format (`!test` metadata over `test target value k=v`
      samples) written by mx export, iperf export-overlay, reckon
      --overlay, dcprobe and dcimport. A row per sample, its test's
      metadata on each. Claimed only by its `!test` lines: a `--no-meta`
      file is shaped like ordinary output, and stays with the generic
      parsers.

0m. **2026-10-29: `provost batch` and `--context-columns`**, for
    quarterdeck (`qd`), which drives the toolchain on a fleet and now
    files what comes back through provost: one capture per host, with
    `#% host=NAME ...` context.
    - **`batch`:** N inputs, a capture each (id, `source`, tag), ONE
      commit. `_ingest` is now `_ingest_parse` (no store writes, LLM
      templates aside) + `_ingest_store` (under the lock); `batch` runs the
      parse halves in parallel (`-j`) and the store halves in input order
      in one lock. 40 inputs: 13 s against 55 s as single captures, on 4
      CPUs; the lock is held about 50 ms an input, so a batch of several
      hundred inputs keeps other writers waiting past
      `PROVOST_LOCK_TIMEOUT` (30 s). Not built: committing in chunks for
      very large batches.
    - **`--context-columns`:** `key=value` prologue words as columns after
      `#` and `capture`; clash → `_NAME`; `unsorted` untouched; default off.
    - The results format and NDJSON after comments, listed here as worth
      doing next, are done: see 0n.

0l. **2026-10-28: provost as a test runner — every run viewable** (PR #88).
    Asked for in one session: a short help, search on git, a way to see
    every run, a capture id per row, a listen on commands, and an import
    that said every bundle was invalid.
    - **Import fixed:** `git bundle verify` refuses to run outside a git
      repository, so importing from an ordinary directory always failed. It
      now verifies in a scratch repository.
    - **`capture` column (store format 3):** every row is `#`, `capture`,
      `n`, then the data. Older stores are migrated on the next write from
      `provenance.tsv`; a data column already named `capture` keeps its name
      and the added one is `_capture`. Store format 4 (2026-11-04, PV-015): a
      reconcile names column 2 alike on both sides first, so a data column
      `capture` never lands in it; format-3 datasets it got wrong are
      repaired from `provenance.tsv` on the next write.
    - **Run files:** a capture in a controlled directory commits the
      directory's files too, tagged `files-<id>`, chained run to run, built
      with a scratch index (the store's tree never holds a copy).
      `.gitignore` honoured; `PROVOST_FILES_MAX_SIZE` (1 MiB) caps a file.
    - **Browse, all from git:** `show --capture ID` / `--at ID`,
      `source ID`, `prev` / `next` (move the restored store), `files`,
      `diff` (rows only A or only B filed, plus the files that changed),
      `search` (`git grep`: rows, `--output`, `--files`, `--at`).
    - **`listen CMD`:** a shell function per command in
      `~/.config/provost/listen.sh` running it through `run --show` (new:
      output shown and filed). Envoy's `watch`, dropped in the rename,
      comes back at shell level.
    - **Help:** `provost help` is 47 lines; `provost help advanced` is the
      full reference, ordered by how a capture is filed. Smoke checks every
      setting there, every command, and a 79-column width.
    - **Not built / worth doing next:** `diff` compares rows as multisets
      (row order and `n` ignored), which suits test results; a keyed diff
      (match rows on a column, report changed values) would suit tables
      like `df`. `listen` pipes the command, so it loses its terminal
      (no colour; Python buffers): running it under `script` would keep a
      pty. The run-files snapshot happens when the capture is filed, which
      at a terminal is in the background just after the command ends.

0k. **2026-10-27 (later): `--llm` measured through the real API, template
    repair on a miss, and a clean-up after extraction** (PR #87, stacked on
    #86; parts 4–7 of `docs/benchmark-2026-10-27-llm-templates-round4.md`).
    - **Where it stands (round 4, rated blind):**

      | | PASS | PARTIAL | FAIL | usable |
      |---|---:|---:|---:|---:|
      | default engine | 12 | 51 | 44 | 59% |
      | first contact, `learn` + clean-up | **87** | 18 | 2 | 98% |
      | the whole pipeline, second capture + clean-up | **83** | 22 | 2 | 98% |

      API cost: about five cents a tool on first contact; on a later
      capture, a call only when the template meets a kind of line it has
      not met (about one capture in three on round 4's second captures).
    - **First contact (`learn`):** before the clean-up, 66 / 30 / 11 for
      $5.20 (108 calls).
    - **Repair** (`template.py misses` / `repair`, wired into
      `_llm_template`): a stored template that meets a kind of line it has
      not met goes back to Claude once, with the captures it was written
      from (its `"examples"`), and the extension is kept only if it still
      reads them. Part 3 rerun: 73 / 28 / 6 against 65 / 32 / 10.
    - **Clean-up** (part 7): values keep to their cells (a newline inside a
      parser's value had made junk columns: all four first-contact
      FAILs); the lines a template sets aside that carry a word or a number
      go to `NAME.notes` instead of being dropped; the catch-all guard no
      longer counts skipped lines as lost. Measured +21 / +17 PASS, nothing
      rated lower. Not built: dropping empty columns (they are the tool's
      schema) or rule/header rows (none in 602 template tables).
    - **What is left, in order of how much it would lift:**
      1. ~~**The judge, aimed at structure.**~~ Done 2026-11-10 (PV-009,
         see 1e). The ~20 PARTIALs left are a
         parent the template does not keep (an op tree, iseq headers,
         trunk members, taxonomy depth, caller/callee links), a record
         split across tables, a two-layout header half applied; plus, on
         later captures, a new kind of line a pattern matches and misreads
         (LXD rows as units). One call after `learn` and after `repair`,
         PASS or a list of fixes, fed back once.
      2. **Two gate rules still cost a FAIL each:** the `yaml` exemption
         (020 never reaches a template) and `_AM_FRAG_LINES` counting lines,
         not records (132 is held on every run). *(Done 2026-11-10, PV-010:
         both file from their stored templates. Still open: on FIRST contact
         Claude is not asked to write a template over a yaml parse, so 020
         needs its template stored, by `learn` or by hand.)*
      3. Then the library (plan step 5) and round 5, built and frozen before
         anything runs. Round 4 is spent for `--llm`.
    - Small: the melt should rename a template column colliding with the
      row id. *(Done 2026-11-04, PV-011: see 0u.)*

0j. **2026-10-27: `--llm` goes first, templates can be parsers (format 2),
    and round 4 is measured with templates** (`docs/plan-2026-10-27-near-100.md`
    is the plan; CHANGELOG has the detail).
    - **Why:** four rounds at 11–21% PASS on unseen output; the gate files
      27 of round 4's 44 FAILs at ≥95% coverage, so nothing behind it ever
      ran. A template written for one tool only has to fit that tool's next
      capture: no cross-tool generalisation needed.
    - **Done:** LLM-first hook in `_ingest` (before auto-multi/model on a
      held capture; before a generic parse the gate passed is trusted);
      `extract/llm/sandbox.py` runs a format-2 parser in a box;
      `PROVOST_LLM_TEMPLATE_DIRS`; `tests/benchmark/llm_round.sh`;
      [`tests/benchmark/round4/llm-templates/`](https://github.com/MartinGallagher-code/provost/tree/d9c32f046ca1d9457a3ecd7439c2dcf410f85c34/tests/benchmark/round4/llm-templates)
      (107 format-1 templates by Claude helpers, with `.note`s on what
      format 1 could not express; at d9c32f04 since PV-042).
    - **Round 4 with templates** (`docs/benchmark-2026-10-27-llm-templates-round4.md`):
      format 1 alone **35 / 66 / 6**; with format-2 parsers for the 65
      inputs format 1 could not express, **86 / 18 / 3 (80% PASS, 97%
      usable) against the engine's 12 / 51 / 44**. No shape family under
      70% PASS. Of the 21 left, 4 are the catch-all guard declining a
      parser that skipped decoration, 1 the fragments rule on a one-line
      input, 1 the `yaml` exemption, 10 unrewritten format-1 templates
      PARTIAL on strict rule 3, 5 near-misses.
    - **Second capture** (part 3; `round4/variants/`, frozen; rated blind):
      the same stored templates on a never-seen second capture of each
      tool score **65 / 32 / 10 (61% PASS, 91% usable)**. Nearly every drop
      is a line kind the first capture never showed: the template is
      declined (5, falls back to the engine) or misses it (17); once a
      `skip` rule swallowed a diff while coverage read 100%.
    - **Not yet measured:** the first-contact rate through `learn` (two API
      attempts, no iteration).
    - **Next:**
      1. ~~**Template repair on a miss:** a stored template's unread lines on
         a new capture go back to Claude to extend it (one call), kept only
         if it still reads the captures it was written from; record which
         captures each template has seen. Then rerun part 3.~~ Done: 0k
         (repair), 1h (the ledger, every capture checked).
      2. ~~Skip lines audited (count + sample, judged), not counted as
         covered for free.~~ Done 2026-11-10 (PV-008): see 1h.
      3. The judge (step 3), then with the key the `learn` run, the library
         (step 5) and round 5.
      - **The key:** add it as `PROVOST_LLM_API_KEY` (a Claude Code
        environment keeps `ANTHROPIC_API_KEY` for its own sign-in).
      - Small: `_AM_FRAG_LINES` should count records; the melt should
        rename a template column colliding with the row id (done
        2026-11-04, PV-011).

0i. **2026-10-26: `--llm`. Claude writes a parsing template for a tool once,
    and provost reuses it offline** (`extract/llm/`, LLM TEMPLATES in
    `provost help`).
    - **Tested** end to end against a fake API (`tests/fake_anthropic.py`).
    - **Not yet run against the real API:** the session's key was deleted.
    - **Next:**
      1. ~~With a real key, run `--llm` over the 38 captures held in rounds
         2–4 and rate the templates.~~ Done 2026-11-17 (PV-007, 1w).
      2. ~~Grow `extract/llm/templates/` from the templates that prove good.~~
         Done: 28 shipped (1w).
      3. Consider letting `--llm` re-check generic parses the gate passed.

0h. **2026-10-26: `--model` ships the LLM-trained trees, with a refitted
    arbiter.**
    - **Measured:** fresh test 136/150 (previous model + arbiter 133,
      engine 126); gold 242/300 (210, 193).
    - **Still opt-in**, and the corpus goldens are unchanged.
    - **Next:**
      - an end-to-end round 5 to measure `--model` on unseen captures;
      - consider making the model the default fallback for held captures.

0g. **2026-10-25: 297 format generators** (`ml/gen/`), **plus the
    LLM-trained trees measured on the full test** (`docs/gridnet-2026-10-23.md`).
    - **Generated data:** small gains for GridNet (+0.8 points), none for the
      trees.
    - **Trees on LLM labels + `synth.py`:** fresh test 131/150 (shipped
      130); gold 219/300 (194), hard lines 97 against 77.
    - **Decision needed:** ship these trees as the opt-in `--model`? It
      would need the arbiter refitted and the layout-model golden
      regenerated.
    - **Otherwise the layout model has plateaued** at about 83% of the
      teacher's splits on unseen families.

0f. **2026-10-23: GridNet, the self-learning model, was built and measured,
    and is not shipped** (`ml/train_grid.py`, `extract/model/gridnet.py`,
    `docs/gridnet-2026-10-23.md`).
    - **Result:** on 3,163 held-out lines it matches the LLM labels 79–81% of
      the time, against 82.9% for the trees. Averaging the two gives 83.5%.
      Too little data (about 3,000 small captures) for it to learn layout
      from scratch.
    - **Next:** have Claude write a few hundred format generators (correct
      labels by construction, about $10–30), then retrain both models and run
      the full 5-fold test plus the fresh test once. Needs a new
      `ANTHROPIC_API_KEY` in the environment.

0e. **2026-10-23: LLM teacher. Claude labelled the whole corpus (3,674 of
    3,705 kept; $24.48)** (`ml/llm/`, `ml/eval/llm-labels-2026-10-23.jsonl.gz`,
    `docs/llm-teacher-2026-10-23-pilot.md`).
    - **Teacher:** 147/150 on the fresh test lines (engine 126/150) and
      286/297 on gold, against a 97% human ceiling.
    - **Student:** the same tree model trained on these labels scores 132/150
      on the fresh test (shipped model 130/150) and 215/300 on gold (194).
      **The student is now the limit, not the labels.** The shipped model is
      unchanged.
    - **Next:**
      1. A character-grid model that learns its own features from the whole
         capture, trained on the LLM labels (numpy/onnxruntime at capture
         time, as an optional extra).
      2. Then a round 5 to measure it.
      3. Review a sample of the 8,931 lines where the LLM and the engine
         differ (`ml/llm/score.py --sheet`); the pilot's 102 lines are in
         `ml/eval/llm-pilot-review-2026-10-23.md`.
      4. ~~**Rotate the API key the user pasted into chat on 2026-10-23.**~~
         Done: the owner confirmed it revoked on 2026-11-04 (PV-004). A
         replacement goes in the environment as `PROVOST_LLM_API_KEY`, never
         in chat or git.

0d. **2026-10-23: the model now works inside auto-multi (per part, and
    with its own sections) and arbitrates with the engine per line.**
    - **Result:** 0 extra rescues on rounds 2 and 3 (22 held captures). The
      gate rejects every model section there, for dropped prose lines or
      headerless tables.
    - **Where the value is instead: captures the engine files WRONG at
      high coverage.** One constructed example: a summary over a table,
      with no blank line between them, filed as whole-line text cells; the
      model's sections are exactly right.
    - **Next:**
      - the model as a second opinion on FILED generic parses (hold or
        replace when it disagrees strongly);
      - a round 5 to measure that honestly.

0c. **2026-10-22: the layout model is in provost, opt-in (`--model`,
    `PROVOST_MODEL=1`, default off).**
    - **Where:** the runtime is `extract/model/` (stdlib; the trees are
      `layout-model.json.gz`, rebuilt by `ml/export_model.py`), behind the
      explicit-only strategy `layout-model`.
    - **When it runs:** only for a capture the gate still holds after
      auto-multi. Its table is filed only if it passes the same gate.
    - **Round 4, measured once:** 15 held captures became 14 held and 1 filed
      (PARTIAL); no wrong table was filed. Almost everything still held is a
      mixed multi-section report, which the model declines by design.
    - **Next:** apply the model per segment inside auto-multi (the parts
      the engine can't read), and use `ml/arbiter.py` where both produce a
      table.
    - **Round 4 is now spent** for this change too; the next honest
      measurement needs a round 5.
    - **Ceiling and arbiter:** the labeller-agreement ceiling is about 97%.
      The arbiter scores 88.7% on the fresh test (model 86.7%, engine 84%).
      `ml/decode.py` became `extract/model/decode.py`.

0b. **2026-10-22: a small learned layout model, steps 1-2 (`ml/`, dev-only,
    nothing ships).** Write-up: `docs/model-2026-10-22-layout-steps1-2.md`.
    - **Training set:** 2,831 corpus files (18,231 lines) labelled from the
      goldens with line roles and field starts, plus a 4,000-document
      synthetic generator. Stdlib tests run in CI (`quick-checks`).
    - **Best model:** LightGBM trees trained on the corpus. On held-out tool
      families they split 77% of lines exactly right, against 54% for
      splitting on spaces (about 85% after a hand audit of label errors).
      Roles: 87% (95% counting row≈kv). Size: 3.3 MB gzipped.
    - **LayoutNet** (a 53k-parameter CNN+GRU, 100 KB) reaches 69%: smaller,
      not better. Synthetic data barely transfers to real tools.
    - **The labels are now the limit:** about a third of the disagreements are
      provost's own golden mistakes.
    - **Measured against 300 hand-labelled lines** (`ml/eval/gold-*.jsonl`,
      scored out of fold by `ml/crossval.py`):
      - the improved tree model is right on 62% of all lines and 77% of
        random lines;
      - the engine scores 64% and 80%;
      - one or the other is right on 85% of random lines.
      - The model uses the new features plus `--clean 0.05 --fix-labels`;
        `train_baseline.py --final` builds it.
    - **Fresh test (150 random lines, scored once; `ml/eval/test-*.jsonl`):**
      model 86.0%, engine 84.0%, so the two are level. One or the other is
      right on 91%.
      - The large dev-set gains were mostly a selection effect: the "hard"
        lines were picked where the first model was wrong.
      - On the 1,755 maintainer-approved lines the model matches 85%.
      - Don't expect it to replace the engine. Step 3 should use it only
        where the gate holds the engine's parse.
    - **Step 3 (next):**
      - a pure-Python tree evaluator, so there is no new dependency;
      - wire it behind `PROVOST_MODEL` (off by default), only for captures the
        gate would hold, and accept its parse only if it passes the gate;
      - measure once on round 4. `tests/benchmark/` was never read by `ml/`.
    - Reproduce: `ml/README.md`.

0a. **2026-10-20, PR #79 (unreleased; would be 2.3.0):**
    - **Round 4:** 107 unseen inputs on the 2.2.0 engine.
      - Default mode: 11% PASS, 48% PARTIAL, 41% FAIL (59% usable).
      - `--multi`: 71% usable.
    - **Automatic `--multi` fallback** (`PROVOST_AUTO_MULTI=1`): before the
      gate holds a weak parse, segment it and file the parts if every part
      passes the gate.
    - **Measured once on round 4:** 2 rescues, 1 wrong table filed, 6 missed
      rescues. That is a small net gain.
    - **Next:** loosen the guards to recover more of the 8 possible rescues,
      tighten the per-part check that let 048 through, then measure on a
      round 5. *Done 2026-11-10 (PV-013): see 1e.*

0. **Done 2026-10-20 (PR #77), not yet released.**
   - Six engine defects from round 3 are fixed: no-output fallback, tsv
     truncation, duplicate names losing values, fixed-width cutting digits,
     the invented gnu-version field, and the dot-leader near-miss.
   - The **quality gate** is in: likely-wrong generic parses (coverage < 80 or
     consistency < 70) go to triage. On the rated sets it holds 18 of 48 FAILs
     and 0 of 57 PASSes. Tune it with `PROVOST_MIN_COVERAGE` /
     `PROVOST_MIN_CONSISTENCY`, or turn it off with 0.
   - Release as 2.2.0 together with the 2026-10-16 work.

1. **Rethink the approach before another fix round.** *(Weighed 2026-11-10
   in `docs/0004-generalisation-approach.md`, PV-006; the owner's pick is
   pending: see 1e.)* Two rounds of
   pattern-level fixes, each developed against new examples, moved unseen
   FAIL by only 1–3 points while seen sets improved a lot. More heuristics in
   the same style will probably fit what we can see again. Options worth
   weighing:
   - Use `--multi` segmentation by default when coverage or consistency is
     weak. `--multi` was better on 19 round-3 inputs.
   - Make the parse-quality signals decide more often, not just veto.
   - Narrow the claim: report low confidence and route to triage instead of
     committing a wrong table. Today every input clears the commit
     threshold, but a third are wrong.
2. ~~Engine bugs found by round 3~~ — fixed 2026-10-20 (see 0). Originally:
   - `java -XX:+PrintFlagsFinal`-style input gives no output at all.
   - `tsv` truncates rows to the first row's width while coverage reads 100.
   - duplicate column names lose values in the melt.
   - `gnu-version` emits a field that is not in the input.
   - a bespoke parser claims near-miss input at under 31% coverage and is not
     held.
3. **Round 4**, built before the next fix round, to measure it.
4. **Release 2.2.0** when PR #76 lands, following the 2.1.0 steps (CHANGELOG
   2026-10-16 release entry). Publishing needs a person: this session type
   cannot create GitHub releases.
