import { Module } from '@nestjs/common';

export interface AppEnvironment {
  readonly nodeEnv: 'development' | 'test' | 'production';
  readonly port: number;
  readonly approvedChatGptIdentity?: string;
}

/**
 * Parses only the settings needed to compose the empty Phase-1 application.
 * Connection credentials are intentionally not read here; their adapters are
 * introduced in later phases.
 */
export function readAppEnvironment(env: NodeJS.ProcessEnv = process.env): AppEnvironment {
  const nodeEnv = env.NODE_ENV ?? 'development';
  if (!['development', 'test', 'production'].includes(nodeEnv)) {
    throw new Error('NODE_ENV must be development, test, or production');
  }

  const rawPort = env.PORT ?? '3000';
  const port = Number(rawPort);
  if (!Number.isInteger(port) || port < 1 || port > 65535) {
    throw new Error('PORT must be an integer between 1 and 65535');
  }

  return {
    nodeEnv: nodeEnv as AppEnvironment['nodeEnv'],
    port,
    approvedChatGptIdentity: env.APPROVED_CHATGPT_IDENTITY,
  };
}

@Module({})
export class AppModule {}
