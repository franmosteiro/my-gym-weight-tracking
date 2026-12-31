# Gym Weight Tracker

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

## Deploying on Railway

Railway builds the included `Dockerfile`. The app uses SQLite, so attach a volume to the web service at `/rails/storage`; this keeps the database across deploys. The Free plan provides 0.5 GB of volume space and the service sleeps when idle.

1. Create a Railway project from this GitHub repository and deploy the service using the repository's `Dockerfile`.
2. Attach a volume to the service at `/rails/storage`.
3. Add these service variables:

   | Variable | Value |
   | --- | --- |
   | `SECRET_KEY_BASE` | Generate locally with `openssl rand -hex 64`; keep it private. |
   | `APP_PASSWORD` | A strong password for the app's HTTP Basic prompt. |
   | `RAILWAY_RUN_UID` | `0`, so the process can write to Railway's root-owned volume. |
   | `RAILS_MAX_THREADS` | `2`, to keep memory use modest on the Free instance. |

4. Generate a Railway domain for the service and open it on the phone. Sign in with any username and the `APP_PASSWORD` value.

On the first start, `db:prepare` creates the production database and imports the starter data. To use the existing classes and marks from the local database, transfer a consistent backup after the initial deploy:

```sh
bin/rails db:backup
```

Stop the Railway service, then upload the printed backup path to the attached volume as `production.sqlite3`:

```sh
railway volume files --volume <volume-name> upload <backup-path> /production.sqlite3 --overwrite
```

Start the Railway service again. The database backup is kept in `storage/backups/`, which is ignored by git. Never commit the live database or its backups.

Railway volumes persist data, but Free plan volumes do not get an automatic backup schedule. Create manual volume backups in Railway periodically; `bin/rails db:backup` only backs up the local development database.

## Checks

```sh
bin/rails spec
bundle exec rubocop
```
