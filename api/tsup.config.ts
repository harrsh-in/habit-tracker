import { defineConfig } from 'tsup';

export default defineConfig({
  entry: {
    index: 'src/index.ts',
    'apply-migrations': 'scripts/apply-migrations.ts',
    'block-user': 'scripts/block-user.ts',
  },
  format: ['esm'],
  outDir: 'dist',
  clean: true,
  target: 'node26',
  sourcemap: true,
});
