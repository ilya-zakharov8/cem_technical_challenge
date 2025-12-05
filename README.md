# Fund Load Restrictions Processor

## Overview

This project evaluates fund load attempts against daily/weekly velocity limits, a per-day attempt counter, and the optional “special sanctions” rules described in the challenge statement (prime-id limits and Monday penalties). It streams JSON lines from `input.txt` and produces `output.txt` containing the adjudication results.

## Key Assumptions

- Daily load counts only include successful loads; counting failed attempts would lock customers out completely after three declined loads.
- Weekly limits follow ISO weeks (`Date#cwyear` / `Date#cweek`), which aligns with a Monday-through-Sunday window.
- Prime-id sanctions are enforced per calendar day based on UTC timestamps, and only accepted prime loads count toward the daily quota.
- Monday loads count double only for velocity calculations; the actual amount remains unchanged for the response payload.

## Running the Processor

```bash
bin/process_loads input.txt output.txt
```

You can omit the arguments to fall back to `input.txt` and `output.txt` in the working directory.

## Tests

RSpec is used for the test suite. Install dependencies and execute the specs with:

```bash
bundle install
bundle exec rspec
```

## Linting

RuboCop enforces the Ruby style rules for this project:

```bash
bundle exec rubocop
```
