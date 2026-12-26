# Web pages, server and API setup

## Web and server

- `https://nudge.harrsh.com` has the start page, the privacy policy and how to delete an account. Plain HTML on the same server as the API, with no React or other framework (user choice). No JavaScript, no cookies and nothing from other sites, as the privacy policy says so.
- The web pages use the width of a wide screen (user choice): up to 1320px, with the heading on the left and its text on the right. The text grows with the screen, so a line stays at about 85 characters.
- The user deletes the account in the app, at once. Without the app only an email to the contact address is possible, which is done by hand and takes longer (user choice). There is no form for it. A request by email deletes the whole account, never only a part of the data (user choice), so the Data safety form of Google Play says No to deleting data without the account.
- The server is at Hostinger in India. Other sites run on it too, so the nginx that was already there has port 443 for all of them (user choice) and refuses everybody but Cloudflare (Authenticated Origin Pulls). That nginx also serves the web pages, from `/var/www/nudge`, with no container for them. The deploy in `scripts/manage.sh` does everything: containers, web pages and the nginx files of `api/nginx/` (user choice). Everything else runs from `api/docker-compose.yml`, with ports on `127.0.0.1` only. The Cloudflare proxy is in front, not a tunnel (user choice).
- A deploy builds on the server over SSH from this computer, so no code and no Infisical login has to be there.
- Backups go to Cloudflare R2 (user choice), encrypted with restic, and are deleted after 30 days, as the privacy policy says.

## API

- The public address of the API is `https://api-nudge.harrsh.com` (user choice).
- Postgres and Redis never get a port on the server. They are reached from inside it only (user choice).
- No CORS plugin is used: the app is not a browser, and CORS does not keep attackers out.
- A build with no flag, such as the bundle for Google Play, uses the public address. The scripts that run the app from the command line use `http://localhost:8000` (user choice).
- Docker images are the latest version of Postgres and Redis, pinned by digest.
- TypeScript stays below 6.1 while typescript-eslint does not support newer.
- Migrations are in `api/drizzle/`, found from the working directory, so run API commands inside `api/`.
- The forced update is set in Infisical with `IS_FORCE_UPDATE_ENABLED` and `MIN_ANDROID_VERSION`. It takes effect with "Restart the API with new settings" in `scripts/manage.sh`, which builds nothing (user choice).
- Secrets come from Infisical, path `/`. Local work uses the environment `dev`, the server only `prod` (user choice). Both have the host names of the server, and `api/scripts/run-local.sh` points local commands to the Docker services on this computer.
