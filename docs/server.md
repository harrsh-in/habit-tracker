# Running the server

Work on the server after it is live. The steps for a release are in [api-release.md](api-release.md).

Sign in with SSH first, then run the commands on the server.

## Rules

- Never add `ports:` to `postgres` or `redis`. The ports of `api` and `web` always start with `127.0.0.1:`, as Docker opens any other port past the firewall.
- Never set `trustProxy` in `api/src/app.ts` to `true`. An attacker could then invent an address for each request and pass the rate limits.
- If Cloudflare Turnstile is down, sign-up, sign-in and codes fail. Users who are signed in are not affected.

## Logs

```bash
docker logs --tail=100 nudge-api
```

"Code email was not sent" means that users cannot verify their email or reset their password.

## Open the database

```bash
docker exec -it nudge-postgres sh -c 'psql -U "$POSTGRES_USER" "$POSTGRES_DB"'
docker exec -it nudge-redis redis-cli
```

For a desktop program, make a tunnel. Run both commands on your computer. The first one prints the address for the second one:

```bash
ssh <server> "docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' nudge-postgres"
ssh -N -L 5433:<address>:5432 <server>
```

## Backups

The `backup` service saves Postgres once a day and deletes a backup after 30 days. Redis needs no backup.

Look at them once a week, as nothing sends a message when one fails:

```bash
docker exec nudge-backup restic snapshots
docker logs --tail=20 nudge-backup
```

Test a restore. It uses a separate database and does not touch the real one:

```bash
docker exec nudge-backup sh -c 'createdb restored && restic dump latest nudge.dump | pg_restore --exit-on-error --no-owner -d restored'
docker exec nudge-backup psql -d restored -c 'SELECT count(*) FROM users;'
docker exec nudge-backup dropdb restored
```

After a real restore, before the API starts:

1. Run `UPDATE sync_counters SET change = change + 1000000;`. Without it the phones miss new changes.
2. Delete again the accounts that were deleted since that backup (GDPR).

## Block a user

On your computer, run `bash scripts/manage.sh` and choose "Block a user" or "Unblock a user".

A blocked user cannot log in or use the API. Their phone logs out and erases the data of the account at its next request, unsent changes included. An offline phone keeps it until then. The data on the server stays. A request to delete the account still has to be done, by hand.

## Delete an account by hand

For a user who asks by email. Answer within 30 days.

1. Check that the email comes from the address of the account. If in doubt, write to that address and wait for a yes.
2. Open the database and run this. It must say `DELETE 1`. It cannot be undone:

   ```sql
   DELETE FROM users WHERE email = '<email in small letters>';
   ```

3. Empty Redis, which holds a copy of the logins. Nobody is logged out, but codes that were just sent stop working:

   ```bash
   docker exec nudge-redis redis-cli FLUSHALL
   ```

4. Tell the user that it is done, then delete the emails.
