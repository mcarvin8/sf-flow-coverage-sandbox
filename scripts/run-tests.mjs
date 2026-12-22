// Run every local test with code coverage, which is what records Flow coverage, then show readiness.
// Deployments don't record Flow coverage, even ones that run tests.
//
//   npm run test:coverage
//   npm run test:coverage -- --alias demo2
import { options, sf, step } from './lib.mjs';

const { alias } = options();
step(`Running local tests with code coverage in '${alias}'`);
const testCode = sf(
  ['apex', 'run', 'test', '--test-level', 'RunLocalTests', '--code-coverage', '--wait', '30', '--target-org', alias],
  { allowFailure: true },
);
if (testCode !== 0) {
  console.log('\nSome tests failed. Flow coverage is still recorded for the tests that passed.');
}
step('Readiness');
sf(['flowcov', 'readiness', '--target-org', alias], { allowFailure: true });
