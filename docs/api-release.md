# Release of the server

How to put the API (`api/`) and the web pages (`web/`) on the server. Do part 1 once, in order. Do part 2 for every release.

Other work: [running the server](server.md) and [the Android app](release.md).

## How it works

- You run one script on your computer. It builds and starts everything on the server over SSH.
- The server needs Docker with Compose, nginx, and an SSH login that may use Docker. No code of this repository has to be there.
- The secrets come from Infisical on your computer.
- Requests go from Cloudflare to nginx on the server, then to the API or the web pages. Nobody but Cloudflare gets an answer.

## 1. Once, before the first release

### Step 1: Cloudflare

In the dashboard of `harrsh.com`. The settings below, except DNS and the certificate, count for every site of the domain.

- [x] DNS: `A` records for `nudge` and `api-nudge` with the address of the server, "Proxied" on.
- [x] SSL/TLS mode: "Full (strict)".
- [x] SSL/TLS > Origin Server > Create Certificate, for `nudge.harrsh.com` and `api-nudge.harrsh.com`.
- [x] SSL/TLS > Origin Server > Authenticated Origin Pulls: on.
- [ ] "Always Use HTTPS": on.
- [ ] Bot Fight Mode: off. It can block the app.

### Step 2: secrets

Local work reads the Infisical environment `dev`, the server only `prod`.

- [ ] Make the environment `dev` as a copy of `prod`. Local commands fail without it. Keep the database and Redis passwords the same as long as the local Docker volume exists, as Postgres keeps the one it was made with.
- [ ] Make a private R2 bucket for the backups, and a token that can read and write only that bucket.
- [ ] Fill these in `prod`:

| Name                                               | Value                                                                                            |
| -------------------------------------------------- | ------------------------------------------------------------------------------------------------ |
| `POSTGRES_PASSWORD`, `REDIS_PASSWORD`              | New ones, each from `openssl rand -hex 32`                                                       |
| `DATABASE_URL`, `REDIS_URL`                        | With the new passwords and the hosts `postgres` and `redis`, not `127.0.0.1`                     |
| `BETTER_AUTH_SECRET`                               | A new one from `openssl rand -hex 32`. Do not change it later, as that signs everybody out       |
| `BETTER_AUTH_URL`                                  | `https://api-nudge.harrsh.com`                                                                   |
| `TURNSTILE_SITE_KEY`, `TURNSTILE_SECRET_KEY`       | The real keys. Test keys start with `1x`, `2x` or `3x`                                           |
| `RESEND_API_KEY`                                   | A key that can only send, for the one domain                                                     |
| `EMAIL_FROM`                                       | An address of the domain from step 3                                                             |
| `ORIGIN_CERTIFICATE`, `ORIGIN_KEY`                 | The certificate and key from step 1. Cloudflare shows the key only once                          |
| `RESTIC_REPOSITORY`                                | `s3:https://<account>.r2.cloudflarestorage.com/<bucket>`                                         |
| `RESTIC_PASSWORD`                                  | From `openssl rand -hex 32`. Keep a copy in a password manager: without it no backup can be read |
| `BACKUP_ACCESS_KEY_ID`, `BACKUP_SECRET_ACCESS_KEY` | The R2 token                                                                                     |

`POSTGRES_USER` and `POSTGRES_DB` are needed too. The optional ones are in the [README](../README.md#setup), and their defaults are fine.

### Step 3: email

- [ ] In Resend, verify the sending domain with the SPF and DKIM records it shows.
- [ ] Add a DMARC record.
- [ ] Check that the sending limit of the Resend plan is enough.

### Step 4: nginx

Run these from the root of this repository. `<server>` is the SSH name of the server.

- [x] Copy the certificate and the key from Infisical to the server:

```bash
infisical run --env=prod --silent --log-level=warn -- sh -c 'printf "%s\n" "$ORIGIN_CERTIFICATE"' | ssh <server> 'cat > /etc/ssl/cloudflare/nudge.harrsh.com.pem'
infisical run --env=prod --silent --log-level=warn -- sh -c 'printf "%s\n" "$ORIGIN_KEY"' | ssh <server> 'umask 077 && cat > /etc/ssl/cloudflare/nudge.harrsh.com.key'
```

- [x] Copy the site and switch it on. If nginx finds an error, the site is switched off again and the other sites keep running. After a change to `api/nginx/nudge.conf`, run both commands again:

```bash
scp api/nginx/nudge.conf <server>:/etc/nginx/sites-available/nudge
ssh <server> 'ln -sf ../sites-available/nudge /etc/nginx/sites-enabled/nudge && nginx -t && systemctl reload nginx || rm /etc/nginx/sites-enabled/nudge'
```

A new server also needs `authenticated_origin_pull_ca.pem` in `/etc/ssl/cloudflare/` ([Cloudflare](https://developers.cloudflare.com/ssl/origin-configuration/authenticated-origin-pull/set-up/global/)), and its addresses in `/etc/nginx/snippets/cloudflare-real-ip.conf`.

### Step 5: firewall

- [ ] Allow only SSH and the web ports. Allow SSH before you turn the firewall on, or you lock yourself out.

### Step 6: deploy and test

- [ ] Do part 2.
- [ ] Do the full test at the end of this page.
- [ ] Send a code to Gmail and to Outlook. It must not land in spam.
- [ ] Look at the first backup and test a restore ([server.md](server.md#backups)).

### Step 7: get a message when something fails

- [ ] Decide who gets the messages.
- [ ] An uptime service calls `https://api-nudge.harrsh.com/health` every minute.
- [ ] A message for log lines with `"level":"error"` or `"level":"fatal"`.
- [ ] Decide where logs are kept and for how long, as they hold IP addresses. Then write the time in `web/public/privacy.html`.

## 2. Every release

1. Run the checks. Every step must pass:

   ```bash
   bash scripts/check.sh
   (cd api && pnpm audit --prod)
   ```

2. Look for updates with `pnpm outdated` in `api/`. For new images, change the version and digest in `api/docker-compose.yml`, `api/Dockerfile` and `web/Dockerfile`. A new main version of Postgres also needs a data upgrade.
3. Deploy. Choose "Deploy to the server" and type the SSH name of the server:

   ```bash
   bash scripts/manage.sh
   ```

   It builds, makes a backup, applies the migrations and starts the new version. It stops at the first step that fails.

4. Open <https://api-nudge.harrsh.com/health>. It must answer 200, which means that the API, Postgres and Redis work.
5. Open <https://nudge.harrsh.com> and each link at its foot.
6. Log in with the app.

## 3. Before the app offers sign-in

- [ ] Try the Turnstile check on a phone with the real server, in light and dark.
- [ ] Ask a lawyer if habits and notes need an explicit consent before the first sync. They can be health data (Article 9 of the GDPR).
- [ ] Play Console: fill the Data safety form and give Google a test account ([release.md](release.md#play-console)).

## Play Integrity

The server can refuse a sign-up, login or code request that does not come from the app from Google Play. The app side is in [release.md](release.md#play-integrity).

1. In the linked Google Cloud project, make a service account and a JSON key for it.
2. In Infisical `prod`, put the whole JSON into `PLAY_INTEGRITY_SERVICE_ACCOUNT`. Never put it in git.
3. Set `PLAY_INTEGRITY_MODE` in `prod` to `log` and deploy. Nothing is refused yet.
4. Log in with the app from a Play internal testing release. The log must have no "Integrity check failed" for it, and no "Integrity check was skipped".
5. Set `PLAY_INTEGRITY_MODE` to `enforce` and deploy. Versions of the app without the check can then no longer log in.

While Google cannot be asked, or the daily quota is used up, requests pass.

## Purchases and their notifications

The server checks each purchase with Google Play, and pulls the changes (renewal, cancel, refund) from Pub/Sub, so Google needs no address of the server.

In the Google Cloud project:

- [ ] Enable the APIs "Google Play Android Developer API" and "Cloud Pub/Sub API".
- [ ] Make a topic.
- [ ] On the topic, give `google-play-developer-notifications@system.gserviceaccount.com` the role Pub/Sub Publisher.
- [ ] Make a pull subscription for the topic, with an acknowledgement deadline of 60 seconds. Set it to never expire.
- [ ] Make a service account and a JSON key for it.
- [ ] On the subscription, give the service account the role Pub/Sub Subscriber.

In Play Console:

- [ ] Users and permissions: invite the email of the service account, with "View financial data" and "Manage orders and subscriptions".
- [ ] Monetisation setup: turn on real-time developer notifications with the name of the topic, for subscriptions, voided purchases and all one-time products.

On the server:

- [ ] In Infisical `prod`, put the whole JSON into `PLAY_BILLING_SERVICE_ACCOUNT`. Never put it in git.
- [ ] Put `projects/<project>/subscriptions/<name>` into `PLAY_NOTIFICATIONS_SUBSCRIPTION`.
- [ ] Before the first deploy with purchases, delete all data of the server once, as its one migration changed. Run this on the server, then deploy at once. **It erases every account and all synced data for good**, and phones that are logged in erase their synced data:

  ```bash
  docker exec nudge-postgres sh -c 'psql -U "$POSTGRES_USER" "$POSTGRES_DB" -c "DROP SCHEMA public CASCADE; CREATE SCHEMA public; DROP SCHEMA IF EXISTS drizzle CASCADE;"'
  docker exec nudge-redis redis-cli FLUSHALL
  ```

- [ ] Deploy. From an hour after the start, the server deletes every account older than 48 hours with no purchase, no granted Pro and no block. So give Pro to each account you want to keep (`bash scripts/manage.sh`) within that time.
- [ ] "Send test notification" in Play Console. The log must say "A notification without a purchase came".
- [ ] "Give Pro to a user" and "Remove Pro from a user" in `scripts/manage.sh`, on an account of your own. Neither has run against the server yet.
- [ ] A day later, the log must have no "Notifications failed".

Without `PLAY_NOTIFICATIONS_SUBSCRIPTION` nothing is pulled and no account is deleted. While Pub/Sub or Google Play cannot be asked, no account is deleted either.

For the review of Google Play, make the reviewer account with "Make the reviewer account" in `scripts/manage.sh`, and enter its login under "App access".

## Force an app update

The server can lock every app older than a version. It is off until you turn it on.

1. Check that the newer version is live in Google Play for everybody. **A version that is not live locks every user out**, with no way to update.
2. In Infisical `prod`, set `MIN_ANDROID_VERSION` to the oldest version you still take, such as `3.1.0` (the `version` of `mobile/pubspec.yaml`, without the number after `+`), and `IS_FORCE_UPDATE_ENABLED` to `true`.
3. Run `bash scripts/manage.sh` and choose "Restart the API with new settings". A plain `docker restart` keeps the old values.
4. <https://api-nudge.harrsh.com/app-config> must show the new values.

To undo it, set `IS_FORCE_UPDATE_ENABLED` to `false` and restart the same way. A locked app opens again the next time it is opened.

## Full test

Do it after the first deploy, and after a change to sign-in, nginx or the network.

| Step                                                      | Expected                                            |
| --------------------------------------------------------- | --------------------------------------------------- |
| `curl -k https://<address of the server>`                 | An error, no page                                   |
| Connect to the Postgres and Redis ports from outside      | Refused                                             |
| Open the address with `http://`                           | It moves to `https://` or is refused                |
| `GET /sync/pull?after=0` without a login                  | 401, `UNAUTHORIZED`                                 |
| Sign up without a Turnstile token                         | 400, `MISSING_RESPONSE`                             |
| Sign up with a new email, then enter the code             | The code arrives and the login works                |
| Sign up with `Password1!` in the app                      | A warning, and "Use it anyway" makes the account    |
| Sign up again with the same email                         | 422, `USER_ALREADY_EXISTS`                          |
| Sign in 4 times quickly with a wrong password             | 401 three times, then 429                           |
| The same, with another `X-Forwarded-For` header each time | Still 429                                           |
| Sign in from a second network at that time                | Not 429                                             |
| Change the email in the app                               | The code arrives at the new address                 |
| Reset the password                                        | The code arrives, and the old login no longer works |
| Delete the account                                        | 200, and signing in gives 401                       |

## Sources

- Cloudflare: [origin pulls](https://developers.cloudflare.com/ssl/origin-configuration/authenticated-origin-pull/set-up/global/), [Bot Fight Mode](https://developers.cloudflare.com/bots/get-started/bot-fight-mode/), [Turnstile test keys](https://developers.cloudflare.com/turnstile/troubleshooting/testing/)
- Resend: [add a domain](https://resend.com/docs/add-a-domain)
- Fastify: [`trustProxy`](https://fastify.dev/docs/latest/Reference/Server/#trustproxy)
