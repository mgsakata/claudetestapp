# Deploying

The site runs as one container behind Caddy, with Postgres, on the server's shared
`platform` Docker network.

## First time

1. Point the site's DNS record at the server. The address is set in `deploy/Caddyfile`.
2. Clone the repository on the server and create an empty Postgres database and role for it.
3. Create `.env` in the checkout, readable only by you (`chmod 600 .env`):

   | Name | Value |
   |---|---|
   | `SECRET_KEY` | `python3 -c "import secrets; print(secrets.token_urlsafe(50))"` |
   | `DEBUG` | `False` |
   | `ALLOWED_HOSTS` | the site's address, such as `play.artificiallysmart.com` |
   | `DATABASE_URL` | `postgresql://<role>:<password>@postgres:5432/<database>` |

4. Run `deploy/deploy.sh`.
5. Copy `deploy/Caddyfile` into Caddy's sites folder as `claudetestapp.caddy`, then validate
   and reload Caddy.
6. Only if you want `/admin/`:
   `docker compose -f deploy/compose.yml exec web python manage.py createsuperuser`

## Every change after that

Run `deploy/deploy.sh`. Pushing to `main` does not deploy by itself.
