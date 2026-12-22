# sf-flow-coverage-sandbox

A demo Salesforce DX project for [sf-flow-coverage](https://github.com/mcarvin8/sf-flow-coverage) and its [VS Code extension](https://github.com/mcarvin8/sf-flow-coverage-vscode). One command creates a scratch org whose Flow coverage is 25%, well below the 75% that **Deploy processes and flows as active** needs, so you can walk through the whole workflow: see the gap, scaffold tests, fix them, and watch coverage climb.

Demo metadata only. Scratch orgs are throwaway, so the coverage ledger and reports they produce are git-ignored here.

## What's in it

| Flow | Type | Starts as | Shows |
| --- | --- | --- | --- |
| `Account_Set_Rating` | Before-save, Account | Covered, 50% of elements | Partial element coverage: `AccountRatingTest` takes only the Over 1M path |
| `Opportunity_Closed_Won_Task` | After-save, Opportunity | Covered, 100% | A Flow with full coverage |
| `Case_Escalate_High_Priority` | After-save, Case | No test | Entry filter, decision, update of a related record |
| `Contact_Normalize_Email` | Before-save, Contact | No test | Formula entry criteria and formulas |
| `Calculate_Discount` | Autolaunched | No test | Input and output variables, `Flow.Interview` test; also a subflow of `Lead_Intake` |
| `Order_Event_Update_Account` | Platform event | No test | `Test.getEventBus().deliver()` test |
| `Stale_Lead_Cleanup` | Schedule-triggered | No test | A test that starts the Flow directly |
| `Project_Kickoff` | After-save, `Project__c` | No test | Org-aware scaffold: required lookup, required field, restricted picklist, validation rules |
| `Lead_Intake` | Screen Flow | Doesn't count | Manual test plan; calls invocable Apex (`LeadScoringAction`) and a subflow |
| `Legacy_Account_Cleanup` | Draft | Doesn't count | Never activated; also in `.flowcovignore` |

2 of the 8 Flows that count have a test, so `readiness` starts at **25%** and asks for 4 more.

Other metadata: the `Project__c` object, the `Demo_Order_Event__e` platform event, the `Flow_Coverage_Demo` permission set (field access on `Project__c`), and three passing Apex test classes.

## Setup

You need the [Salesforce CLI](https://developer.salesforce.com/tools/salesforcecli), Node.js 22.22 or later, and a Dev Hub. The scripts default to the Dev Hub `orgfarm-389035cab1`; pass `--dev-hub <alias>` or set `FLOWCOV_DEV_HUB` to use another.

```bash
npm run plugin:install     # sf plugins install sf-flow-coverage@latest
# or, to test a local checkout of the plugin at ../sf-flow-coverage:
npm run plugin:link

npm run org:create         # scratch org "flowcov-demo", 7 days, set as this project's default org
```

`org:create` creates the org, deploys `force-app` (Flows deploy active, since scratch orgs skip the coverage check), assigns the permission set, runs local tests with `--code-coverage`, and prints `sf flowcov readiness`. Options: `--alias <name>`, `--days <1-30>`, `--dev-hub <alias>`, `--skip-tests`. The other scripts take `--alias` too, or read `FLOWCOV_ORG`.

| Script | Does |
| --- | --- |
| `npm run org:create` | Create, deploy, run tests, show readiness |
| `npm run test:coverage` | Run local tests with code coverage, then readiness |
| `npm run readiness` | `sf flowcov readiness` against the default org |
| `npm run demo:reset` | Delete the generated `*_FlowTest` classes from the org and the project, remove `flow-test-plans/`, rerun tests: back to 25% |
| `npm run org:open` | Open the org in a browser |
| `npm run org:delete` | Delete the scratch org |
| `npm run vscode:dev` | Open this folder in an Extension Development Host running `../sf-flow-coverage-vscode` (build it there first) |

A Developer Edition Dev Hub allows 3 active scratch orgs and 6 creations a day.

## CI

| Workflow | Runs on | Does |
| --- | --- | --- |
| [Validate](.github/workflows/validate.yml) | Every pull request and push to `main` | No org: JSON and metadata XML parse, every class has its meta file, scripts compile, `scaffold --dry-run` reads every Flow, Code Analyzer (fails on High or Critical) |
| [PR org check](.github/workflows/pr-org.yml) | Pull requests that change `force-app`, `config`, `scripts` or project files, unless labeled `e2e` | One-day scratch org via `npm run org:create`, local tests with coverage, readiness, `flowcov gate` against the base branch (commented on the PR), lcov/Cobertura/Sonar reports, deletes the org |
| [Demo end to end](.github/workflows/demo-e2e.yml) | By hand, Mondays, and PRs labeled `e2e` | The walkthrough above in one scratch org: every npm script, scaffold, snapshots, history, drift (fails on drift), dashboard, transform, `demo:reset`, and the gate on `scenario/gate-uncovered-change`, which must fail |

The org workflows need the repository secret `DEVHUB_SFDX_AUTH_URL`, the Dev Hub's `result.sfdxAuthUrl` from `sf org auth show-sfdx-auth-url --target-org <dev hub> --json`. Forks and Dependabot skip them. Each creates one scratch org per run, so mind the Dev Hub's daily limit.

## Demo walkthrough

### 1. See the gap

```bash
sf flowcov readiness
```

25%, 6 uncovered Flows, `Account_Set_Rating` covered with `Set_Cold` and `Set_Warm` uncovered, and `Lead_Intake` listed as a screen Flow with its subflow (no test) and invocable Apex (100%).

### 2. VS Code

Open the folder in VS Code with the extension installed (it's in `.vscode/extensions.json`), or run `npm run vscode:dev` to try a local build.

- The **Flow Coverage** sidebar shows readiness and the Flows grouped by coverage.
- Open `AccountRatingTest.cls`: the label above the method reads `Account_Set_Rating: 2 of 4 elements`. Click it for the diagram.
- Open `Account_Set_Rating.flow-meta.xml` for the gutter marks.

### 3. Scaffold tests

```bash
sf flowcov scaffold --uncovered                 # writes force-app/main/default/classes/*_FlowTest.cls
sf flowcov scaffold --flow Lead_Intake          # manual test plan: flow-test-plans/Lead_Intake.md
```

Or click **+ Test** beside a Flow in the sidebar. With the org, `Project_Kickoff_FlowTest` comes out complete: it builds the required parent Account, a budget, and the kickoff date the validation rule asks for. The others have TODOs to fill in.

### 4. Fix the tests

By hand, or with the [`flowcov-fix-tests`](https://github.com/mcarvin8/sf-flow-coverage#ai-coding-agent-skill) agent skill:

```text
/flowcov-fix-tests Fix the generated Flow tests against flowcov-demo
```

Then deploy and run them: **Deploy & run** above each class in VS Code, or

```bash
sf project deploy start
npm run test:coverage
```

Four more covered Flows reach 75%. Add tests for the Over 100K and Small paths of `Account_Set_Rating` to raise its element coverage too.

### 5. Pull request gate

The `scenario/gate-uncovered-change` branch changes `Account_Set_Rating` (a new Over 10M path) and `Case_Escalate_High_Priority`:

```bash
git switch scenario/gate-uncovered-change
sf project deploy start
npm run test:coverage
sf flowcov gate --from main --output-format markdown > gate.md
```

The gate fails `Case_Escalate_High_Priority` (no test) and draws `Account_Set_Rating` with the new path uncovered. Switch back with `git switch main && sf project deploy start`.

### 6. History, drift, dashboard, reports

```bash
sf flowcov snapshot --trigger manual            # flow-ledger/<org id>/<time>.json
# change something: fix a test, edit a Flow in Flow Builder, run tests again, then
sf flowcov snapshot --trigger manual
sf flowcov history
sf flowcov drift                                # an edit made in Flow Builder shows up here
sf flowcov dashboard                            # flow-dashboard/index.html
sf flowcov transform --format lcov
```

The VS Code sidebar's **Take snapshot** and **Drift from source** use the same ledger.

### 7. Start over

```bash
npm run demo:reset          # back to 25% in the same org
# or a fresh org:
npm run org:delete && npm run org:create
```

`demo:reset` only removes untracked `*_FlowTest.cls` files. Revert edits to tracked files with git.
