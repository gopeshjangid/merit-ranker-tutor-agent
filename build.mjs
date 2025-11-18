import * as esbuild from 'esbuild';

console.log('🔨 Building with esbuild (bundled mode)...');

await esbuild.build({
  entryPoints: ['src/server.ts'],
  outfile: 'dist/server.js',
  platform: 'node',
  target: 'node22',
  format: 'esm',
  sourcemap: true,
  bundle: true,  // ✅ This bundles everything and fixes imports
  minify: false,
  treeShaking: true,
  external: [
    // Keep these as external dependencies (from node_modules)
    '@aws-sdk/*',
    '@langchain/*',
    'fastify',
    '@fastify/*',
    'pino',
    'pino-pretty',
    'redis',
    'ioredis',
    'dotenv',
  ],
  logLevel: 'info',
});

console.log('✅ Build completed successfully');
console.log('📦 Output: dist/server.js');
