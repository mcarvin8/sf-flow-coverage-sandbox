// Put the demo back to its starting point: 2 of 8 counted Flows covered.
//
// Deletes the test classes `sf flowcov scaffold` wrote (untracked *_FlowTest.cls files) from the org and the
// project, removes the manual test plans, and runs local tests again so the org's coverage matches.
// Tracked files are left alone: revert your own edits with git.
//
//   npm run demo:reset
//   npm run demo:reset -- --alias demo2
import { existsSync, rmSync } from 'node:fs';
import { basename } from 'node:path';
import { capture, options, sf, step } from './lib.mjs';

const { alias } = options();

const untracked = capture('git', ['ls-files', '--others', '--exclude-standard', '--', 'force-app'])
  .split(/\r?\n/)
  .filter((file) => file.endsWith('_FlowTest.cls'));

if (untracked.length === 0) {
  step('No generated test classes to remove');
} else {
  const classes = untracked.map((file) => basename(file, '.cls'));
  step(`Deleting ${classes.length} generated test classes from '${alias}' and the project`);
  const metadata = classes.flatMap((name) => ['--metadata', `ApexClass:${name}`]);
  const code = sf(['project', 'delete', 'source', ...metadata, '--target-org', alias, '--no-prompt', '--wait', '30'], {
    allowFailure: true,
  });
  if (code !== 0) {
    console.log('\nCould not delete them from the org (were they deployed?). Removing the local files only.');
  }
  for (const file of untracked) {
    for (const path of [file, `${file}-meta.xml`]) {
      if (existsSync(path)) rmSync(path);
    }
  }
}

if (existsSync('flow-test-plans')) {
  step('Removing flow-test-plans/');
  rmSync('flow-test-plans', { recursive: true });
}

step('Running local tests with code coverage, so the org forgets the deleted tests\' coverage');
sf(['apex', 'run', 'test', '--test-level', 'RunLocalTests', '--code-coverage', '--wait', '30', '--target-org', alias]);
sf(['flowcov', 'readiness', '--target-org', alias], { allowFailure: true });
