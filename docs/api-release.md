# Release of the server

Everything to do before the API in `api/` and the web pages in `web/` run in production. The steps for the Android app are in [release.md](release.md). Run commands from `api/` unless a step says otherwise.

## Facts

| Thing          | Value                                                                                                                                |
| -------------- | ------------------------------------------------------------------------------------------------------------------------------------ |
| Services       | `api/docker-compose.yml`: `postgres`, `redis`, `api`, `web`, `proxy` and `backup`                                                    |
| Deploy         | From the root: `bash scripts/manage.sh`, then "Deploy to the server"                                                                 |
| Checks         | `GET /live`: the API runs. `GET /health`: Postgres and Redis answer too. 200 or 500, public, at most 30 requests a minute per address  |
| Start check    | The API stops if Postgres cannot be reached, a migration is missing, or Redis does not answer within `REDIS_STARTUP_RETRY_WINDOW_MS` |
| Migrations     | `api/drizzle/`. The deploy applies them, the API does not. It finds the folder from the working directory                            |
| Logs           | JSON on standard output                                                                                                              |

## 1. Decide

- [x] The public addresses: `https://api-nudge.harrsh.com` for the API, `https://nudge.harrsh.com` for the web pages.
- [x] The server runs at Hostinger in India. It needs Docker with Compose, and an SSH login that may use Docker. Nothing of this repository has to be on it.
- [x] The backups are kept in Cloudflare R2.
- [ ] Who gets a message when the server is down.

## 2. Must do

### Network

Both addresses go through the Cloudflare proxy to port 443 of the server, where the `proxy` service answers (`api/proxy/Caddyfile`). It refuses everybody but Cloudflare.

In the Cloudflare dashboard of `harrsh.com`:

- [ ] DNS: an `A` record for `api-nudge` and one for `nudge`, each with the address of the server and "Proxied" on.
- [ ] SSL/TLS > Origin Server > Create Certificate, for `nudge.harrsh.com` and `api-nudge.harrsh.com`. Copy the certificate to `ORIGIN_CERTIFICATE` and the key to `ORIGIN_KEY`. The key is shown only once.
- [ ] SSL/TLS > Origin Server > Authenticated Origin Pulls: on. Copy the text of [the certificate of Cloudflare](https://developers.cloudflare.com/ssl/origin-configuration/authenticated-origin-pull/set-up/global/) to `ORIGIN_PULL_CA`. It is not a secret, and not the same as the one above.
- [x] SSL/TLS mode "Full (strict)". It is on for the whole domain.
- [ ] "Always Use HTTPS" on, as the app sends passwords and tokens. Bot Fight Mode off, as it can block the requests of the app and has no exception for a host name. Both count for every site of the domain.

On the server:

- [x] `trustProxy` in `api/src/app.ts` trusts only private addresses, where the `proxy` service is, so each user has a rate limit of their own. Never set it to `true`: an attacker could then invent an address for each request and pass the limit.
- [x] Only `proxy` has a port. Postgres and Redis are on the network `nudge-data`, which has no internet. Never add `ports:` to another service, as Docker opens them past the firewall `ufw`.
- [ ] Firewall: only 443 and the SSH port are open.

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

Every path that works without a session needs a Turnstile token in the `x-captcha-response` header: sign-up, sign-in and all code paths. A token works once and for 5 minutes, so each request needs a new one. `/live` and `/health` have no check, as an uptime service cannot solve one.

- [x] The widget in Cloudflare: hostname `harrsh.com`, which covers `api-nudge.harrsh.com`, without `localhost`. Mode Managed. Pre-clearance off.
- [ ] `TURNSTILE_SECRET_KEY` is the real key. The test keys of Cloudflare start with `1x`, `2x` or `3x` and let everybody in, or nobody.
- [ ] If Cloudflare is down, sign-up, sign-in and codes fail with 500. Users who are signed in are not affected.
- [x] If Have I Been Pwned is down, a new password is saved after 3 tries within 10 seconds, with `is_password_checked` set to false in `accounts`. Nothing checks it again yet.
- [ ] Every new public page with a form has the widget too, and the server checks its token. The pages in `web/` have no form.

### Secrets

- [ ] Make a separate Infisical environment for local work, such as `dev`. Now local work and production both read `prod`, so they share passwords. The scripts take it from `INFISICAL_ENV`.
- [ ] Make new values for production: `POSTGRES_PASSWORD`, `REDIS_PASSWORD` and `BETTER_AUTH_SECRET`. Make each with `openssl rand -hex 32`.
- [ ] Never change `BETTER_AUTH_SECRET` without need. A new value signs everybody out.
- [ ] `RESEND_API_KEY`: a key with sending access only, limited to the one domain.
- [ ] Make a private R2 bucket. `RESTIC_REPOSITORY` is `s3:https://<account>.r2.cloudflarestorage.com/<bucket>`. `BACKUP_ACCESS_KEY_ID` and `BACKUP_SECRET_ACCESS_KEY`: an R2 token that can read and write that bucket only.
- [ ] `RESTIC_PASSWORD`: make it with `openssl rand -hex 32`, and keep a copy in a password manager. Without it no backup can be read.

### Environment

`docker-compose.yml` sets `NODE_ENV` and `HOST`, and does not pass on `ALLOW_INSECURE_ORIGINS`. The rest comes from Infisical.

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

- [x] The `backup` service makes an encrypted backup of Postgres each day and deletes it after 30 days, as the privacy policy says. Redis needs no backup.
- [ ] Look at the backups after the first deploy, and once a week. Nothing sends a message when one fails:

```bash
docker exec nudge-backup restic snapshots
docker logs --tail=20 nudge-backup
```

- [ ] Restore one backup into an empty database, then delete that database. A backup that was never restored does not count:

```bash
docker exec nudge-backup sh -c 'createdb restored && restic dump latest nudge.dump | pg_restore --exit-on-error --no-owner -d restored'
docker exec nudge-backup psql -d restored -c 'SELECT count(*) FROM users;'
docker exec nudge-backup dropdb restored
```

- [ ] A deleted account must be gone for good (GDPR). After a real restore, delete again the accounts that were deleted since the backup.
- [ ] After a restore, run `UPDATE sync_counters SET change = change + 1000000;` before the API starts. The restored numbers are lower than the ones the phones have already read, so without this the phones miss new changes.

### Delete an account by hand

For an email that asks for it, as `https://nudge.harrsh.com/delete-account` says. Answer within 30 days.

- The email must come from the address of the account. If in doubt, write to that address and wait for a yes.
- Delete the user, which deletes all its rows. It must say `DELETE 1`:

```bash
docker exec -it nudge-postgres sh -c 'psql -U "$POSTGRES_USER" "$POSTGRES_DB"'
DELETE FROM users WHERE email = '<email in small letters>';
```

- Then empty Redis, which holds a copy of the logins: `docker exec nudge-redis redis-cli FLUSHALL`. Nobody is logged out, but codes that were just sent stop working.
- Tell the user that it is done, then delete the emails.

### Abuse

Already in place: Turnstile, rate limits per address, 3 tries per code, codes that end after 5 minutes, hashed passwords and codes, signed tokens, and a check of the `Origin` header for browsers.

- [x] The sync routes have their own limit, 120 requests a minute for each user, counted in the memory of one API process.
- [x] Every route outside `/api/auth` that reads or writes user data checks the session, and uses only the user id from that session.

### Watch

- [ ] An uptime check calls `/health` every minute and sends a message when it fails.
- [ ] Logs are kept in one place, with a fixed time after which they are deleted. They hold IP addresses.
- [ ] A message for log lines with `"level":"error"` or `"level":"fatal"`. "Code email was not sent" means that users cannot verify or reset.

## 3. Before the app offers sign-in

- [x] Turnstile in the app. It does not run in a native app, so the app opens `GET /turnstile` in a WebView. The page sends `{"isReady"}`, then `{"token"}` or `{"error"}` as JSON to a JavaScript channel named `TurnstileChannel`.
- [ ] Try the check on a phone with the real server and the real widget, in light and dark. Local work uses the test keys, which always pass.
- [x] `web/public/privacy.html` names what the server keeps, habits and notes included, Resend and Cloudflare, the backups, and the hard delete of an account.
- [ ] Add to the policy, once they are decided: how long logs are kept.
- [ ] Habits and notes can be health data (Article 9 of the GDPR), which can need an explicit consent before the first sync. Ask a lawyer.
- [ ] Data safety form in Play Console: add name, email address, user IDs, and the habits and notes ([release.md](release.md)).
- [ ] App access form in Play Console: make a test account with a verified email for Google ([release.md](release.md)).
- [x] A button in the app that deletes the account: Settings > Account details > Delete account. The server erases the rows of the user, the password and the sessions. It keeps no soft-deleted copy.
- [x] A web page where a user can ask to delete the account without the app: `https://nudge.harrsh.com/delete-account`. Google Play requires both ways.
- [ ] Its link in the Data safety form.

## 4. Every release

- [ ] From the root: `bash scripts/check.sh`. Every step must pass.
- [ ] `pnpm audit --prod` shows no known vulnerability.
- [ ] `pnpm outdated`, and new images: update the version and the digest in `docker-compose.yml`, `Dockerfile` and `../web/Dockerfile`. A new main version of Postgres needs a data upgrade, not only a new image.
- [ ] From the root: `bash scripts/manage.sh`, then "Deploy to the server". It builds this folder on the server over SSH, makes a backup, applies the migrations and starts the new version. It stops at the first step that fails. `pnpm run migration:apply` is for the local database only.
- [ ] Run the test below.

### Test on the real address

| Step                                                      | Expected                                            |
| --------------------------------------------------------- | --------------------------------------------------- |
| `GET /live`                                               | 200                                                 |
| `GET /health`                                             | 200                                                 |
| `curl -k https://<address of the server>`                 | An SSL error, no page                               |
| Open `https://nudge.harrsh.com` and each link at its foot | The pages open, and the email address can be read   |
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
- [`X-Forwarded-For`](https://developers.cloudflare.com/fundamentals/reference/http-headers/), [Bot Fight Mode](https://developers.cloudflare.com/bots/get-started/bot-fight-mode/), [origin pulls](https://developers.cloudflare.com/ssl/origin-configuration/authenticated-origin-pull/) and [hidden email addresses](https://developers.cloudflare.com/waf/tools/scrape-shield/email-address-obfuscation/), Cloudflare
- [Security, Better Auth](https://better-auth.com/docs/reference/security) and [Rate limit, Better Auth](https://better-auth.com/docs/concepts/rate-limit)
- [Add a domain, Resend](https://resend.com/docs/add-a-domain)
- [Turnstile in mobile apps](https://developers.cloudflare.com/turnstile/get-started/mobile-implementation/), [token check](https://developers.cloudflare.com/turnstile/get-started/server-side-validation/) and [test keys](https://developers.cloudflare.com/turnstile/troubleshooting/testing/), Cloudflare
- [Account deletion, Google](https://support.google.com/googleplay/android-developer/answer/13327111)
