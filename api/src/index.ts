import { buildApp } from './app';
import { parseEnv } from './config';

const env = parseEnv(process.env);
const app = buildApp();

await app.listen({ port: env.PORT, host: env.HOST });
