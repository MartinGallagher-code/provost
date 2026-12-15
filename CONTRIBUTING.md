# Contributing

Thank you for helping. Bug reports, ideas and captures that provost files
badly are welcome as
[issues](https://github.com/MartinGallagher-code/provost/issues).

## The contributor licence agreement

provost is GPL-3.0-or-later, and may also be offered under commercial
licences. So that a contribution can be offered both ways, every pull
request needs its author's agreement to the
[contributor licence agreement](https://github.com/MartinGallagher-code/provost/blob/main/CLA.md).
You keep the copyright in your work. Agree by leaving this line in the
pull request's description (the template has it):

> I have read CLA.md and agree to it for this contribution and my later ones.

Once is enough: it covers your later pull requests too. A pull request
without it is not merged. If you contribute for an employer, check first
that they allow it.

## Making a change

The README's *Tests* section and `CLAUDE.md` set out the checks, and CI runs
them all:

- Every pull request raises the version in `VERSION` and the `.TH` line of
  `man/provost.1`, and opens `CHANGELOG.md` with that version's own dated
  section; `bash tests/check_version.sh origin/main` checks it.
- A change in behaviour comes with the tests that cover it, and the suites
  for the trees it touches stay green (`tests/smoke.sh`, the extract,
  analyze and transform suites, and the corpus gate for anything that can
  alter tidy output).
- First-party code is Bash, POSIX-ish and mawk-safe; settings are
  `PROVOST_*`.
