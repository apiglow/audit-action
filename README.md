# ApiGlow schema audit — GitHub Action

Grades an OpenAPI schema with [`apiglow audit`](https://github.com/apiglow/apiglow/blob/main/docs/audit.md#8-command-line)
and fails the job on what it finds. One run puts the findings where a
reviewer looks:

- **annotations** on the pull request's diff, at the line of the schema;
- the **Markdown report** on the job summary, rationale and fix for each
  finding;
- optionally, **SARIF** uploaded to GitHub code scanning, where findings
  open and close as alerts.

Same rules and same report as the `#/audit` page of an
[ApiGlow](https://github.com/apiglow/apiglow) documentation.

## Usage

```yaml
on: pull_request

jobs:
  schema-audit:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - uses: apiglow/audit-action@v0.3.0
        with:
          schema: openapi.yaml
          baseline: audit-baseline.json
```

A monorepo — every schema a pattern matches, each audited under its path:

```yaml
      - uses: apiglow/audit-action@v0.3.0
        with:
          schema: 'apis/**/openapi.{yaml,json}'
          args: --fail-on-unmatched-globs
```

Code scanning alerts — the job needs the permission to upload them:

```yaml
    permissions:
      contents: read
      security-events: write
    steps:
      - uses: actions/checkout@v7
      - uses: apiglow/audit-action@v0.3.0
        with:
          schema: openapi.yaml
          sarif: true
```

## Inputs

| Input | Default | |
| --- | --- | --- |
| `schema` | — | Path, URL or quoted pattern of the OpenAPI document; one per line for several. |
| `config` | — | The JSON config your documentation page inlines: its overlays, hidden operations, rule configuration and every spec it declares. Instead of `schema`. |
| `baseline` | — | A baseline file (`apiglow audit --write-baseline`): only the findings it does not list fail the job. |
| `fail-on` | `error` | Fail on a finding this severe or worse: `error`, `warning`, `info`, `none`. |
| `min-severity` | `info` | List only the findings this severe or worse. The verdict still reads the whole report. |
| `annotations` | `true` | Annotate the diff. GitHub shows ten annotations of each kind per step; new findings come first. |
| `summary` | `true` | Write the Markdown report to the job summary. |
| `sarif` | `false` | Upload a SARIF report to code scanning (`security-events: write`). |
| `args` | — | More `apiglow audit` options, separated by spaces: `--min-grade B --language fr`. |
| `version` | the release's | The `apiglow` version to run. |
| `node-version` | `24` | The Node.js version to run it on. |

## Outputs

| Output | |
| --- | --- |
| `passed` | `true` when every check passed. |
| `report` | Path of the JSON report: every finding with its position, fingerprint, rationale and fix. |
| `sarif` | Path of the SARIF report, when `sarif` is on. |

## Versions

A tag of this action is the `apiglow` version it runs: `apiglow/audit-action@v0.3.0`
runs `apiglow@0.3.0`. Pin it like any dependency — a new release can add a
rule, and a rule added under a pipeline is a build that fails for a reason
nobody changed.

## License

[MIT](LICENSE)
