import { defineConfig } from 'tsup';

export default defineConfig({
  entry: {
    index: 'src/index.ts',
    'apply-migrations': 'scripts/apply-migrations.ts',
    'manage-user': 'scripts/manage-user.ts',
    'grant-pro': 'scripts/grant-pro.ts',
  },
  format: ['esm'],
  outDir: 'dist',
  clean: true,
  target: 'node26',
  sourcemap: true,
});
