// Shared helpers for the demo scripts. Node only, so they run the same in PowerShell, cmd, and bash.
import { spawnSync } from 'node:child_process';
import { parseArgs } from 'node:util';

export const DEFAULT_DEV_HUB = 'orgfarm-389035cab1';
export const DEFAULT_ALIAS = 'flowcov-demo';
export const PERMISSION_SET = 'Flow_Coverage_Demo';

/** --alias, --dev-hub and --days from the command line, then env vars, then the defaults. */
export function options() {
  const { values } = parseArgs({
    options: {
      alias: { type: 'string', short: 'a' },
      'dev-hub': { type: 'string', short: 'v' },
      days: { type: 'string', short: 'y' },
      'skip-tests': { type: 'boolean' },
    },
  });
  return {
    alias: values.alias ?? process.env.FLOWCOV_ORG ?? DEFAULT_ALIAS,
    devHub: values['dev-hub'] ?? process.env.FLOWCOV_DEV_HUB ?? DEFAULT_DEV_HUB,
    days: values.days ?? process.env.FLOWCOV_DAYS ?? '7',
    skipTests: values['skip-tests'] ?? false,
  };
}

/** Run `sf <args>` with its output on the terminal. Returns the exit code. Arguments must not contain spaces. */
export function sf(args, { allowFailure = false } = {}) {
  console.log(`\n> sf ${args.join(' ')}`);
  // sf is sf.cmd on Windows, which spawn can only start through a shell.
  const result = spawnSync('sf', args, { stdio: 'inherit', shell: process.platform === 'win32' });
  const code = result.status ?? 1;
  if (code !== 0 && !allowFailure) {
    console.error(`\nsf ${args[0]} ${args[1] ?? ''} failed (exit ${code}).`);
    process.exit(code);
  }
  return code;
}

/** Run a command and return its trimmed standard output. */
export function capture(command, args) {
  const result = spawnSync(command, args, { encoding: 'utf8', shell: process.platform === 'win32' });
  return (result.stdout ?? '').trim();
}

export function step(message) {
  console.log(`\n==> ${message}`);
}
