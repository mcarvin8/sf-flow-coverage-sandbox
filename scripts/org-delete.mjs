// Delete the demo scratch org, to free a scratch org slot on the Dev Hub.
//
//   npm run org:delete
//   npm run org:delete -- --alias demo2
import { options, sf, step } from './lib.mjs';

const { alias } = options();
step(`Deleting scratch org '${alias}'`);
sf(['org', 'delete', 'scratch', '--target-org', alias, '--no-prompt']);
