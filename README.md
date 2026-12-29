# Mis pesos

A personal app to track strength classes, records and percentage-based loads. Rails 8, SQLite, Hotwire, Tailwind and daisyUI. The interface is in Spanish.

- **Calculator:** the load and the plates per side for any percentage of a one rep max (RM).
- **Linked exercises:** secondary lifts estimate their RM as a percentage of their main lift (squat, bench press or deadlift) until you save a record of their own. You can change it on each exercise page.
- **Classes:** first the exercises, then the weights. The app points out possible records.
- **Class photo:** pick it and it stays on screen while you type. Nothing is uploaded, so it never leaves the phone.
- **Progress:** history, improvement and monthly pace of each exercise.

## Getting started

You need Ruby (see `.ruby-version`).

```sh
bin/setup    # installs, creates the database, imports the marks and starts at http://localhost:3000
```

After that, use `bin/dev`. Other devices on the same network need a password:

```sh
APP_PASSWORD=choose-one bin/dev -b 0.0.0.0
```

Your classes and marks live in `storage/development.sqlite3`, which is not in git. Copy it somewhere safe now and then:

```sh
bin/rails db:backup    # writes storage/backups/<date>.sqlite3, app running or not
```

## Deploying

Anywhere that builds a Dockerfile and mounts a disk:

```sh
docker build -t mgwt .
docker run -p 3000:3000 -v mgwt:/rails/storage \
  -e SECRET_KEY_BASE=... -e APP_PASSWORD=... mgwt
```

| Variable | What happens without it |
| --- | --- |
| `SECRET_KEY_BASE` | The app does not boot: this repository has no `master.key`. Generate it once with `openssl rand -hex 64` and keep it. |
| `APP_PASSWORD` | Every page answers 403, because only the container itself counts as local. |

Two requirements that are easy to get wrong:

- **`storage/` has to be a persistent volume.** Every class and every weight is one file inside it. On an ephemeral disk you lose the lot on each deploy.
- **Something has to terminate TLS in front.** Production sets `force_ssl` and `assume_ssl`, so it expects a proxy that speaks HTTPS.

Migrations run on boot. To move the data, copy a backup over `storage/production.sqlite3` with the app stopped.

## Checks

```sh
bin/rails spec
bundle exec rubocop
```
