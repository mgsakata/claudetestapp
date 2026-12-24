# Deploying

The site runs as one container behind Caddy, with Postgres, on the server's shared
`platform` Docker network.

## Addresses

The demos share `artificiallysmart.com` with the home page and the other projects, so Caddy
sends only these paths here, unchanged, to `claudetestapp-web:8000`:

- `/godzilla`, `/biosphere`, `/dogs` and `/snowflakes`, and everything under each

The domain's Caddy setup is shared and lives in the `lane-pusher` repository, in
`deploy/Caddyfile`. This app's own `/`,
`/admin/` and `/static/` are not routed: they would clash with the other projects, and the
demos don't use them. The "Home" link in the demos' menu opens the `artificiallysmart.com`
home page. A new demo needs its path added to the Caddy setup.

## First time

1. Clone the repository on the server and create an empty Postgres database and role for it.
2. Create `.env` in the checkout, readable only by you (`chmod 600 .env`):

   | Name | Value |
   |---|---|
   | `SECRET_KEY` | `python3 -c "import secrets; print(secrets.token_urlsafe(50))"` |
   | `DEBUG` | `False` |
   | `ALLOWED_HOSTS` | `artificiallysmart.com` |
   | `DATABASE_URL` | `postgresql://<role>:<password>@postgres:5432/<database>` |

3. Run `deploy/deploy.sh`.
4. Install the domain's Caddy setup by following `docs/DEPLOY.md` in `lane-pusher`.

## Every change after that

Run `deploy/deploy.sh`. Pushing to `main` does not deploy by itself.
