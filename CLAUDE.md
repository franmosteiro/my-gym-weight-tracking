# Mis pesos

App Rails personal. Responde en español; la interfaz va en español y el código en inglés.

## Registrar una clase: dos entradas

La base de datos está en el ordenador del usuario y no en git, así que las clases que llegan por chat se escriben en `db/import/workouts/<fecha>.json`:

```json
{"date": "2027-01-04", "week": 1, "main": "sentadilla", "notes": "",
 "items": [{"exercise_name": "Sentadilla", "sets": 4, "reps": "6", "pct": 75, "notes": "", "done": []}]}
```

1. **Foto de la pizarra o explicación:** crea el archivo con `done` vacío. Si algo no se lee, falta o es ambiguo, pregunta; no lo inventes. Contesta con el peso y los discos por lado de cada ejercicio con %.
2. **Pesos levantados:** rellena `done` con `{"reps": 6, "kg": 87.5}` por serie. Pregunta lo que falte. Si una serie de 10 reps o menos supera el RM actual según Epley, pregunta si se guarda como marca.
3. **RM confirmado por el usuario:** añade una línea al final de `db/import/marks.json` con `uid` único (`2027-01-04-sentadilla-3rm`), `kind: "rm"`, `reps`, `kg` y `date`. Sin confirmación no se añade: cambia todos los porcentajes.
4. **Ejercicio nuevo:** confirma con el usuario que no es otro nombre de uno existente y añádelo a `db/import/exercises.json`.

Después de cada entrada, `bin/rails training:import` para validar, commit y push. El usuario la recibe con `git pull && bin/rails training:import`.

- `main` es el `id` de `db/import/exercises.json`. Busca ahí el nombre antes de escribir uno nuevo: un nombre desconocido crea un ejercicio.
- `week` va de 1 (descarga) a 6. Omítela si no se sabe.
- `kg` es el total con barra, o el peso de cada mancuerna o kettlebell.
- `db/import/original-notes.md` es la fuente de las marcas sin fecha. No se edita.
- El repo es público: nada de fotos, nombre del gimnasio ni datos de otras personas.

## Plan propio

El objetivo final es que el usuario entrene sin clases dirigidas. Cuando haya al menos un ciclo de 6 semanas registrado (unas 12 clases), dilo y propón un plan basado en lo registrado: ejercicios, volumen, porcentajes por semana y progresión. La sección en la app todavía no existe.

## Código

- Sin comentarios en Ruby ni en JavaScript: si algo necesita explicación, extrae un método con buen nombre.
- `# frozen_string_literal: true` en cada archivo Ruby.
- Escrituras en `app/operations` (`VerbNounOperation`, devuelve `Success` o `Failure`), cálculos en `app/calculators`, consultas en `app/queries`, lógica de vista en `app/presenters`. Sin helpers.
- Sin guardas para estados imposibles ni opciones que nadie usa.
- RuboCop con `sequra-style`: se corrige la ofensa, nunca se desactiva el cop.
- RSpec: cada ejemplo se llama como el comportamiento que prueba y no depende de la fecha.
- Interactividad con Turbo y Stimulus. Sin React ni paso de compilación de JavaScript.

## Commits

`type(scope): summary` en inglés, imperativo, 72 caracteres como máximo y un solo tema por commit.
