# Release of the server

Everything to do before the API in `api/` runs in production. The steps for the Android app are in [release.md](release.md). Run commands from `api/` unless a step says otherwise.

## Facts

| Thing          | Value                                                                                                                                |
| -------------- | ------------------------------------------------------------------------------------------------------------------------------------ |
| Start command  | `pnpm run build`, then `node dist/index.js`                                                                                          |
| Needs          | Node 26 or newer, Postgres 19, Redis 8                                                                                               |
| Liveness check | `GET /live` returns `{"status":"ok"}`. It does not check Postgres or Redis                                                           |
| Start check    | The API stops if Postgres cannot be reached, a migration is missing, or Redis does not answer within `REDIS_STARTUP_RETRY_WINDOW_MS` |
| Migrations     | `api/drizzle/`. They do not run on their own. The API finds the folder from the working directory                                    |
| Logs           | JSON on standard output                                                                                                              |

## 1. Decide

- [x] The public address: `https://api-nudge.harrsh.com`.
- [ ] Where the server runs. Then add a DNS record for `api-nudge.harrsh.com` that points to it.
- [ ] How the API is started and updated. The repository has no Dockerfile for the API and no deployment yet. `api/docker-compose.yml` has only Postgres and Redis.
- [ ] Who gets a message when the server is down.

## 2. Must do

### Network

- [ ] HTTPS only, with a reverse proxy or the platform in front of the API. The app sends passwords and tokens.
- [ ] Set `trustProxy` in `api/src/app.ts` to the IP address or range of that proxy, never to `true`. Without it, every user has the address of the proxy, so all users share one rate limit and one person can block sign-in for everybody. With `true`, an attacker can invent an address for each request and pass the limit.
- [ ] The API port is reachable only through the proxy, not directly from the internet.
- [ ] Postgres and Redis have no port on the server. `docker-compose.yml` already keeps them on the internal network `nudge-data`. Never add `ports:` there.
- [ ] The API container joins `nudge-data`, and also a normal network. The internal one has no internet, which Resend, Turnstile and Have I Been Pwned need.
- [ ] Firewall: only the HTTPS and SSH ports are open.

### Work on Postgres and Redis from inside the server

No port is needed. Sign in to the server over SSH, then:

```bash
docker exec -it nudge-postgres sh -c 'psql -U "$POSTGRES_USER" "$POSTGRES_DB"'
docker exec -it nudge-redis redis-cli
```

For a desktop program, make an SSH tunnel from your computer to the address of the container. The address can change when the container is made again:

```bash
ssh <server> "docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' nudge-postgres"
ssh -N -L 5433:<address>:5432 <server>
```

### Turnstile

Every path that works without a session needs a Turnstile token in the `x-captcha-response` header: sign-up, sign-in and all code paths. A token works once and for 5 minutes, so each request needs a new one. `/live` has no check, as an uptime service cannot solve one.

- [x] The widget in Cloudflare: hostname `harrsh.com`, which covers `api-nudge.harrsh.com`, without `localhost`. Mode Managed. Pre-clearance off.
- [ ] `TURNSTILE_SECRET_KEY` is the real key. The test keys of Cloudflare start with `1x`, `2x` or `3x` and let everybody in, or nobody.
- [ ] If Cloudflare is down, sign-up, sign-in and codes fail with 500. Users who are signed in are not affected.
- [x] If Have I Been Pwned is down, a new password is saved after 3 tries within 10 seconds, with `is_password_checked` set to false in `accounts`. Nothing checks it again yet.
- [ ] Every new public page with a form, such as the one to delete an account, has the widget too, and the server checks its token.

### Secrets

- [ ] Make a separate Infisical environment for local work, such as `dev`. Now local work and production both read `prod`, so they share passwords. The scripts take it from `INFISICAL_ENV`.
- [ ] Make new values for production: `POSTGRES_PASSWORD`, `REDIS_PASSWORD` and `BETTER_AUTH_SECRET`. Make each with `openssl rand -hex 32`.
- [ ] Never change `BETTER_AUTH_SECRET` without need. A new value signs everybody out.
- [ ] `RESEND_API_KEY`: a key with sending access only, limited to the one domain.

### Environment

| Variable                        | Production value                                                                                                         |
| ------------------------------- | ------------------------------------------------------------------------------------------------------------------------ |
| `NODE_ENV`                      | `production`. It gives JSON logs and disables `pnpm run db:drop`                                                         |
| `HOST`                          | `0.0.0.0` in a container. The default `127.0.0.1` cannot be reached from outside it                                      |
| `BETTER_AUTH_URL`               | `https://api-nudge.harrsh.com`                                                                                           |
| `DATABASE_URL`, `REDIS_URL`     | The internal host names, not `127.0.0.1`                                                                                 |
| `ALLOW_INSECURE_ORIGINS`        | Not set, or `false`. The API then refuses to start with an `http://` address                                             |
| `DATABASE_POOL_MAX`             | Connections of one API process. All processes together stay below `max_connections` of Postgres, which is 100 by default |
| `DATABASE_STATEMENT_TIMEOUT_MS` | A query that takes longer is stopped                                                                                     |
| `REDIS_MAXMEMORY`               | Below the 256 MB limit of the container, such as `192mb`                                                                 |
| `REDIS_STARTUP_RETRY_WINDOW_MS` | How long the API waits for Redis at the start, such as after a reboot                                                    |
| `LOG_LEVEL`                     | `info`                                                                                                                   |

### Email

- [ ] Verify the sending domain in Resend: add the SPF and DKIM records exactly as shown there.
- [ ] Add a DMARC record.
- [ ] `EMAIL_FROM` uses that verified domain.
- [ ] Send a real code to Gmail and to Outlook. It must not land in spam.
- [ ] Check that the sending limit of the Resend plan is enough.

### Data

- [ ] Daily backup of Postgres, kept on another server and encrypted. Redis needs no backup.
- [ ] Restore one backup into an empty database. A backup that was never restored does not count.
- [ ] A deleted account must be gone for good (GDPR). Delete backups after a fixed time, and name that time in `docs/privacy-policy.md`, which says nothing about backups yet. After a restore, delete again the accounts that were deleted since the backup.
- [ ] After a restore, run `UPDATE sync_counters SET change = change + 1000000;` before the API starts. The restored numbers are lower than the ones the phones have already read, so without this the phones miss new changes.

### Abuse

Already in place: Turnstile, rate limits per address, 3 tries per code, codes that end after 5 minutes, hashed passwords and codes, signed tokens, and a check of the `Origin` header for browsers.

- [x] The sync routes have their own limit, 120 requests a minute for each user, counted in the memory of one API process.
- [x] Every route outside `/api/auth` that reads or writes user data checks the session, and uses only the user id from that session.

### Watch

- [ ] An uptime check calls `/live` every minute and sends a message when it fails.
- [ ] Logs are kept in one place, with a fixed time after which they are deleted. They hold IP addresses.
- [ ] A message for log lines with `"level":"error"` or `"level":"fatal"`. "Code email was not sent" means that users cannot verify or reset.

## 3. Before the app offers sign-in

- [x] Turnstile in the app. It does not run in a native app, so the app opens `GET /turnstile` in a WebView. The page sends `{"isReady"}`, then `{"token"}` or `{"error"}` as JSON to a JavaScript channel named `TurnstileChannel`.
- [ ] Try the check on a phone with the real server and the real widget, in light and dark. Local work uses the test keys, which always pass.
- [x] `docs/privacy-policy.md` names what the server keeps, habits and notes included, Resend and Cloudflare, and the hard delete of an account.
- [ ] Add to the policy, once they are decided: the host of the server and its country, and how long logs and backups are kept.
- [ ] Habits and notes can be health data (Article 9 of the GDPR), which can need an explicit consent before the first sync. Ask a lawyer.
- [ ] Data safety form in Play Console: add name, email address, user IDs, and the habits and notes ([release.md](release.md)).
- [ ] App access form in Play Console: make a test account with a verified email for Google ([release.md](release.md)).
- [x] A button in the app that deletes the account: Settings > Account details > Delete account. The server erases the rows of the user, the password and the sessions. It keeps no soft-deleted copy.
- [ ] A web page where a user can ask to delete the account without the app, and its link in the Data safety form. Google Play requires both ways.

## 4. Every release

- [ ] From the root: `bash scripts/check.sh`. Every step must pass.
- [ ] `pnpm audit --prod` shows no known vulnerability.
- [ ] `pnpm outdated`, and new Postgres and Redis images: update the version and the digest in `docker-compose.yml`. A new main version of Postgres needs a data upgrade, not only a new image.
- [ ] Make a backup, then apply the migrations, then start the new version. The API does not start before the migrations. On the server run `tsx scripts/apply-migrations.ts` in a container on `nudge-data`. `pnpm run migration:apply` is for the local database only.
- [ ] Run the test below.

### Test on the real address

| Step                                                      | Expected                                            |
| --------------------------------------------------------- | --------------------------------------------------- |
| `GET /live`                                               | 200                                                 |
| Open the address with `http://`                           | It moves to `https://` or is refused                |
| `GET /sync/pull?after=0` without a login                  | 401, `UNAUTHORIZED`                                 |
| Sign up without a Turnstile token                         | 400, `MISSING_RESPONSE`                             |
| Sign up with a new email                                  | 200, and the code arrives                           |
| Verify with the code                                      | 200, with the `set-auth-token` header               |
| Sign up with `Password1!` in the app                      | A warning, and "Use it anyway" makes the account    |
| Sign up again with the same email                         | 422, `USER_ALREADY_EXISTS`                          |
| Sign in 4 times quickly with a wrong password             | 401 three times, then 429                           |
| The same, with another `X-Forwarded-For` header each time | Still 429. If not, `trustProxy` is wrong            |
| Sign in from a second network at that time                | Not 429. If it is, `trustProxy` is missing          |
| Change the email in the app                               | The code arrives at the new address                 |
| Reset the password                                        | The code arrives, and the old token no longer works |
| Delete the account                                        | 200, and signing in gives 401                       |
| Connect to the Postgres and Redis ports from outside      | Refused                                             |

## Sources

- [`trustProxy`, Fastify](https://fastify.dev/docs/latest/Reference/Server/#trustproxy)
- [Security, Better Auth](https://better-auth.com/docs/reference/security) and [Rate limit, Better Auth](https://better-auth.com/docs/concepts/rate-limit)
- [Add a domain, Resend](https://resend.com/docs/add-a-domain)
- [Turnstile in mobile apps](https://developers.cloudflare.com/turnstile/get-started/mobile-implementation/), [token check](https://developers.cloudflare.com/turnstile/get-started/server-side-validation/) and [test keys](https://developers.cloudflare.com/turnstile/troubleshooting/testing/), Cloudflare
- [Account deletion, Google](https://support.google.com/googleplay/android-developer/answer/13327111)
