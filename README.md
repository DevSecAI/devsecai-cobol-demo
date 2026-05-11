# DevSecAI — COBOL test app

Small GnuCOBOL command-line sample used to exercise DevSecAI pipelines (SAST, dependency review, SBOM) on legacy COBOL workloads.

## What it does

`devsecai-provision-check` mimics a minimal provisioning gate: it reads an optional `DEVSECAI_API_KEY` environment variable and a single command-line argument (device or tenant id), then prints a deterministic pass/fail line. Behavior matches the Delphi sister repo for side-by-side comparisons.

## Build (GnuCOBOL)

On macOS with Homebrew:

```bash
brew install gnu-cobol
make
```

## Run

```bash
export DEVSECAI_API_KEY=demo-key-12345
./bin/devsecai-provision-check RING-001
```

## Push to GitHub

From this directory:

```bash
git init
git add .
git commit -m "Initial DevSecAI COBOL test app"
gh repo create devsecai-cobol-demo --public --source=. --push
```

Replace `--public` with `--private` if you prefer.
