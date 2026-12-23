# sf-flow-coverage-sandbox

A demo Salesforce DX project for [sf-flow-coverage](https://github.com/mcarvin8/sf-flow-coverage) and its [VS Code extension](https://github.com/mcarvin8/sf-flow-coverage-vscode). One command creates a scratch org where every Flow that counts has a test, so readiness for **Deploy processes and flows as active** is 100%. It shows what that finished state looks like: Flows covered by tests that `sf flowcov scaffold` generated and that were then finished by hand, element coverage gaps that remain, a pull request gate, and the coverage history and drift tools.

Demo metadata only. Scratch orgs are throwaway, so the coverage ledger and reports they produce are git-ignored here.

## What's in it

| Flow | Type | Elements covered | Test | Shows |
| --- | --- | --- | --- | --- |
| `Account_Set_Rating` | Before-save, Account | 3 of 4 | `AccountRatingTest` | Partial element coverage: `AccountRatingTest` takes the Over 1M path, and Accounts that other tests insert take Small. Nothing takes Over 100K, so `Set_Warm` is uncovered |
| `Opportunity_Closed_Won_Task` | After-save, Opportunity | 1 of 1 | `OpportunityTaskTest` | A Flow with full coverage from a hand-written test |
| `Case_Escalate_High_Priority` | After-save, Case | 2 of 2 | `Case_Escalate_High_Priority_FlowTest` | Entry filter, decision, update of a related record |
| `Contact_Normalize_Email` | Before-save, Contact | 4 of 4 | `Contact_Normalize_Email_FlowTest` | Formula entry criteria and formulas |
| `Calculate_Discount` | Autolaunched | 4 of 4 | `Calculate_Discount_FlowTest` | Input and output variables, `Flow.Interview` test; also a subflow of `Lead_Intake` |
| `Order_Event_Update_Account` | Platform event | 1 of 1 | `Order_Event_Update_Account_FlowTest` | `Test.getEventBus().deliver()` test |
| `Stale_Lead_Cleanup` | Schedule-triggered | 1 of 3 | `Stale_Lead_Cleanup_FlowTest` | A test that starts a scheduled Flow directly. Apex can't set `$Record`, so the test takes the Flow's No Record path, and `Mark_Cold` and `Save_Lead` only run on the schedule |
| `Project_Kickoff` | After-save, `Project__c` | 1 of 1 | `Project_Kickoff_FlowTest` | Org-aware scaffold: required lookup, required field, restricted picklist, validation rules |
| `Lead_Intake` | Screen Flow | Doesn't count | Manual test plan | Calls invocable Apex (`LeadScoringAction`) and the `Calculate_Discount` subflow |
| `Legacy_Account_Cleanup` | Draft | Doesn't count | None | Never activated; also in `.flowcovignore` |

All 8 Flows that count have a test, so `readiness` reports **100%**. The six `*_FlowTest` classes are what `sf flowcov scaffold` generated, with their TODOs filled in. Without them only 2 of the 8 have a test and readiness is 25%. The `scenario/gate-uncovered-change` branch is still at that point (see [Pull request gate](#5-pull-request-gate)).

Other metadata: the `Project__c` object, the `Demo_Order_Event__e` platform event, the `Flow_Coverage_Demo` permission set (field access on `Project__c`), and three hand-written Apex test classes (`AccountRatingTest`, `OpportunityTaskTest`, `LeadScoringActionTest`).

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
| `npm run demo:reset` | Delete `*_FlowTest` classes you generated (untracked ones) from the org and the project, remove `flow-test-plans/`, rerun tests: back to the committed state |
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

### 1. Check readiness

```bash
sf flowcov readiness
```

100%, 8 of 8 Flows covered. Two still have uncovered elements: `Account_Set_Rating` (`Set_Warm`) and `Stale_Lead_Cleanup` (`Mark_Cold`, `Save_Lead`). `Lead_Intake` is listed as a screen Flow with its subflow and invocable Apex.

### 2. VS Code

Open the folder in VS Code with the extension installed (it's in `.vscode/extensions.json`), or run `npm run vscode:dev` to try a local build.

- The **Flow Coverage** sidebar shows readiness and the Flows grouped by coverage.
- Open `AccountRatingTest.cls`: the label above the method reads `Account_Set_Rating: 2 of 4 elements`. Click it for the diagram.
- Open `Account_Set_Rating.flow-meta.xml` for the gutter marks.

### 3. Scaffold tests

Every Flow that counts has a test, so `sf flowcov scaffold --uncovered` has nothing to write. Scaffold one Flow instead:

```bash
sf flowcov scaffold --flow Account_Set_Rating   # force-app/main/default/classes/Account_Set_Rating_FlowTest.cls
sf flowcov scaffold --flow Lead_Intake          # manual test plan: flow-test-plans/Lead_Intake.md
```

Or click **+ Test** beside a Flow in the sidebar. `Account_Set_Rating_FlowTest` has a TODO for each Revenue Band path. The committed `*_FlowTest` classes started the same way. With the org, `Project_Kickoff_FlowTest` came out complete: it builds the required parent Account, a budget, and the kickoff date the validation rule asks for.

### 4. Fix the tests

By hand, or with the [`flowcov-fix-tests`](https://github.com/mcarvin8/sf-flow-coverage#ai-coding-agent-skill) agent skill:

```text
/flowcov-fix-tests Fix Account_Set_Rating_FlowTest against flowcov-demo
```

Then deploy and run them: **Deploy & run** above each class in VS Code, or

```bash
sf project deploy start
npm run test:coverage
```

A test of the Over 100K path takes `Account_Set_Rating` to 4 of 4 elements. `Stale_Lead_Cleanup` stays at 1 of 3: no Apex test can run a scheduled Flow with a record.

### 5. Pull request gate

The `scenario/gate-uncovered-change` branch changes `Account_Set_Rating` (a new Over 10M path) and `Case_Escalate_High_Priority`. It branched off before the `*_FlowTest` classes were added, so `Case_Escalate_High_Priority` has no test there. A deploy never deletes, so remove those classes from the org first, or their coverage hides the gap:

```bash
# On main: deletes the six classes from the org and the checkout
sf project delete source --no-prompt \
  --metadata ApexClass:Calculate_Discount_FlowTest --metadata ApexClass:Case_Escalate_High_Priority_FlowTest \
  --metadata ApexClass:Contact_Normalize_Email_FlowTest --metadata ApexClass:Order_Event_Update_Account_FlowTest \
  --metadata ApexClass:Project_Kickoff_FlowTest --metadata ApexClass:Stale_Lead_Cleanup_FlowTest
git switch scenario/gate-uncovered-change
sf project deploy start --source-dir force-app --ignore-conflicts
npm run test:coverage
sf flowcov gate --from main --output-format markdown > gate.md
```

The gate fails `Case_Escalate_High_Priority` (no test) and draws `Account_Set_Rating` with the new path uncovered. Switch back with `git switch main` (it restores the six classes), then `sf project deploy start --source-dir force-app --ignore-conflicts && npm run test:coverage`.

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
npm run demo:reset          # back to the committed state in the same org
# or a fresh org:
npm run org:delete && npm run org:create
```

`demo:reset` only removes untracked `*_FlowTest.cls` files, such as `Account_Set_Rating_FlowTest` from step 3. Revert edits to tracked files, including the committed tests, with git.
