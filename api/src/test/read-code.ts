import type { Email } from '../lib/email';

// The code of the last email that went out.
export const readCode = (emails: Email[]) =>
  /\d{6}/u.exec(emails.at(-1)?.text ?? '')?.[0] ?? '';
