import type { ApiEnv } from '../config';

import { Resend } from 'resend';

export interface Email {
  to: string;
  subject: string;
  text: string;
}

export type SendEmail = (email: Email) => Promise<void>;

export function createEmailSender({
  RESEND_API_KEY: apiKey,
  EMAIL_FROM: from,
}: Pick<ApiEnv, 'EMAIL_FROM' | 'RESEND_API_KEY'>): SendEmail {
  const resend = new Resend(apiKey);

  return async (email) => {
    // Resend returns a failure instead of throwing it.
    const { error } = await resend.emails.send({ from, ...email });
    if (error) throw new Error(`${error.name}: ${error.message}`);
  };
}
