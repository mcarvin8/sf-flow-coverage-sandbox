// Create a demo scratch org from the Dev Hub, deploy the project, and record Flow coverage.
//
//   npm run org:create                          # alias flowcov-demo, 7 days, Dev Hub orgfarm-389035cab1
//   npm run org:create -- --alias demo2 --days 1
//   npm run org:create -- --dev-hub my-hub
import { options, PERMISSION_SET, sf, step } from './lib.mjs';

const { alias, devHub, days, skipTests } = options();

step(`Creating scratch org '${alias}' from ${devHub} (${days} days), set as the project's default org`);
sf([
  'org', 'create', 'scratch',
  '--target-dev-hub', devHub,
  '--definition-file', 'config/project-scratch-def.json',
  '--alias', alias,
  '--duration-days', days,
  '--set-default',
  '--wait', '15',
]);

step('Deploying force-app (Flows deploy active, since scratch orgs skip the coverage check)');
sf(['project', 'deploy', 'start', '--target-org', alias, '--wait', '30']);

step(`Assigning the ${PERMISSION_SET} permission set (field access the scaffolded tests need)`);
sf(['org', 'assign', 'permset', '--name', PERMISSION_SET, '--target-org', alias]);

if (skipTests) {
  console.log('\nSkipped the test run. Run `npm run test:coverage` before reading Flow coverage.');
  process.exit(0);
}

step('Running local tests with code coverage, so the org records Flow coverage');
sf(['apex', 'run', 'test', '--test-level', 'RunLocalTests', '--code-coverage', '--wait', '30', '--target-org', alias]);

step('Readiness');
if (sf(['flowcov', 'readiness', '--target-org', alias], { allowFailure: true }) !== 0) {
  console.log('\nReadiness needs the plugin: `npm run plugin:install` or `npm run plugin:link`.');
}
console.log(`\nReady. Open the org with \`sf org open -o ${alias}\`, or open this folder in VS Code.`);
