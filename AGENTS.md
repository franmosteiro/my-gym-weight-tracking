# Gym Weight Tracker

A personal Rails app. `CLAUDE.md` and `GEMINI.md` are symlinks to this file, so every assistant reads the same instructions.

Spanish is only spoken in the chat with the user. Everything written in the repository is in English: documentation, commit messages, identifiers, specs and anything else. The single exception is what the user reads on screen, which stays in Spanish and lives in `config/locales/es.yml`.

This chat is only for improving the app. The user enters classes, weights and records in the app.

## Percentages

- The RM of squat, bench press and deadlift comes from the latest 3RM with Epley.
- Exercises with a `main_lift` estimate their RM as `main_percentage` of the RM of that lift. The percentages start from published data, lowered where the user's notes are clearly below it. The user approved them.
- A dated record of the exercise itself replaces the estimate. Undated marks of those exercises are only history.
- Without a `main_lift`, the percentage applies to the exercise's own RM or, if it has none, to the main lift of the class.

## Data

- `db/import` is the initial load of exercises and marks. Live data is in the user's database, which is not in git.
- `db/import/original-notes.md` is the source of the undated marks. Do not change its figures.
- The repository is public: no photos, gym name or other people's data.

## Photos

- The photo never leaves the device that took it. `photo_controller.js` only shows it through an object URL, so the user types the exercises with it in view.
- The file input carries no `name`, so nothing is uploaded and nothing is stored. There is no photo table and no photo route.
- Reading the photo is still to come, through OCR on the device. Do not add paid APIs unless asked.

## Access

- The user has chosen Railway for cloud hosting. The app uses a Railway volume mounted at `/rails/storage` for SQLite.
- `APP_PASSWORD` turns on HTTP Basic. Set it in Railway's service variables; without it only local requests get in.
- `SECRET_KEY_BASE` is generated locally and stored only as a Railway secret, never committed.
- Railway's public domain serves the app over HTTPS. The user opens it from the phone and can add it to the home screen.
- The local live database is ignored by git. Preserve it when preparing a Railway import; never reset or reseed it.

## Training plan

The final goal is for the user to train without group classes. The app does not compute the plan: once two or three 6-week cycles are logged, an LLM reads an export of the database and proposes it, like a coach.

- No section, no generator and no new tables until then. What makes the plan possible is logged classes, not more columns.
- The export is still to be written. One read-only JSON of the whole database, not a Markdown copy of it: the tables already hold more structure than prose would.
- The coach reads the planned `workout_items` against the lifted `workout_sets`, the RM history in `marks` and the links between exercises.
- It must not stick to the exercises already tried. It proposes new ones with their reps and loads, and `exercises.equip` keeps those proposals to the gear the user has.
- A cycle ends where `workouts.week` goes back to 1, so it needs no column of its own.

## Code

- No comments in Ruby or JavaScript: if something needs explaining, extract a well-named method.
- `# frozen_string_literal: true` in every Ruby file.
- Writes go in `app/operations` (`VerbNounOperation`, returns `Success` or `Failure`), calculations in `app/calculators`, queries in `app/queries`, view logic in `app/presenters`. No helpers.
- No guards for impossible states and no options nobody uses.
- RuboCop with `sequra-style`: fix the offense, never disable the cop.
- RSpec: name each example after the behaviour it checks, and do not depend on the date.
- Interactivity with Turbo and Stimulus. No React and no JavaScript build step.

## Commits

`type(scope): summary` in English, imperative, 72 characters at most and one topic per commit.

Trunk based: commits go straight to `main`, without branches or pull requests. If the session cannot push to `main`, say so and do not leave branches open without telling the user.

Every commit has the user and the assistant as co-authors. The assistant adds its own line, naming the model that did the work:

```
Co-Authored-By: franmosteiro <472981+franmosteiro@users.noreply.github.com>
```
