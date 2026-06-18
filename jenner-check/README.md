# Jenner compatibility tests

This directory was added by a pull request from
[Jenner](https://jenneranalytics.com). Each `tNNN_*` subdirectory is a small
SAS test derived from code in this repository, so you can confirm that the
same logic runs on Jenner's SAS-compatible engine.

## What's in here

```
jenner-check/
├── README.md                 # this file
├── run_jenner.sas            # pure-SAS runner (PROC HTTP; SAS 9.4M5+)
├── run_jenner.sh             # mac/linux runner (curl)
├── run_jenner.bat            # windows runner (curl)
├── t001_dataset_compare/     # dataset-level metadata comparison
├── t002_rename_list_builder/ # PROC SQL rename-list builder
└── t003_detail_dispatch/     # Detail-parameter report dispatch
    ├── script.sas            # the SAS under test
    ├── autoexec.sas          # options + setup
    ├── expected.json         # frozen pass fields
    ├── expected/             # captured log / output / file URLs
    └── meta.json             # provenance + notes
```

## How to run it

Pure SAS (no extra tooling), from inside `jenner-check/`:

```sas
%include 'run_jenner.sas';
%jenner_check_all();
```

Or, on mac/linux with `curl`:

```bash
cd jenner-check
./run_jenner.sh --all          # run every bundle
./run_jenner.sh t001_dataset_compare   # run one
```

Each bundle's `script.sas` is concatenated with its `autoexec.sas` and sent
to the Jenner API; the runner prints the log, listing, and a pass/fail line
per bundle.

## Don't want future PRs from us?

Reply with `no-more-prs` anywhere in a comment, or open an issue titled
`jenner-check: opt out`, and we'll stop.
