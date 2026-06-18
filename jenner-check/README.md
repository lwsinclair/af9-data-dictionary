# Jenner compatibility bundle

This directory was added by a pull request from
[Jenner](https://jenneranalytics.com). It contains a SAS test derived from
code in this repository, so you can see the repo's own SAS running on the
Jenner engine.

## What's in here

```
jenner-check/
├── README.md            # this file
├── run_jenner.sh        # mac/linux runner
├── run_jenner.bat       # Windows runner (single-file mode)
├── run_jenner.sas       # SAS-side runner
└── t001_af9_prepare/
    ├── script.sas       # the SAS under test (adapted from scripts/prepare-af9-for-nsrr.sas)
    ├── autoexec.sas     # options applied before the script
    ├── expected.json    # stable fields pinned from a passing run
    ├── expected/        # captured log, listing, and artifact links
    └── meta.json        # source file + provenance
```

## How to run it

From inside `jenner-check/`:

```bash
./run_jenner.sh --all        # run every bundle here
./run_jenner.sh t001_af9_prepare   # run just this one
```

The runner concatenates `autoexec.sas` and `script.sas`, submits them to the
Jenner API, and prints the most useful response fields. You can also paste the
script straight into the hosted workspace at
[jenneranalytics.com](https://jenneranalytics.com).

## Don't want future PRs from us?

Reply to this PR with `no-more-prs` (case-insensitive) anywhere in a comment,
or open an issue titled `jenner-check: opt out`.
