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

To reach it from the gym, join the computer and the phone to the same private
tailnet and publish the local port over it:

```sh
APP_PASSWORD=choose-one bin/dev
tailscale serve --bg 3000
```

The app answers at `https://<computer>.<tailnet>.ts.net`, with a certificate and
only for your own devices. The tailnet locks the door and the password locks the
app, so keep both: the first page on the phone must ask for the password.

Data and photos live in `storage/development.sqlite3`. That file is not in git, so back it up.

## Checks

```sh
bin/rails spec
bundle exec rubocop
```
