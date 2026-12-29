# Mis pesos

App Rails personal. Responde en español; la interfaz va en español y el código en inglés.

Este chat sirve solo para mejorar la app. Las clases, los pesos y las marcas los mete el usuario en ella.

## Porcentajes

- El RM de sentadilla, press banca y peso muerto se calcula con Epley desde el último 3RM.
- Los ejercicios con `main_lift` estiman su RM con `main_percentage` del RM de su principal. Los porcentajes parten de datos publicados, bajados donde las notas del usuario quedan claramente por debajo. Los aprobó el usuario.
- Un récord propio con fecha manda sobre la estimación. Las marcas sin fecha de esos ejercicios son solo historial.
- Sin `main_lift`, el % va sobre el RM propio o, si no hay, sobre el principal de la clase.

## Datos

- `db/import` es la carga inicial de ejercicios y marcas. Los datos vivos están en la base de datos del usuario, que no va a git.
- `db/import/original-notes.md` es la fuente de las marcas sin fecha. No se edita.
- El repo es público: nada de fotos, nombre del gimnasio ni datos de otras personas.

## Fotos

- `photo_controller.js` reduce la foto a 1600 px y unos 400 KB antes de subirla, y así también pierde la ubicación. El servidor rechaza lo que no sea un JPEG de menos de 1 MB.
- Se guarda en `workout_photos`, dentro de SQLite: la copia de seguridad es un solo archivo.
- La app no lee la foto. El usuario apunta los ejercicios con ella a la vista. No añadas API de pago sin que lo pida.

## Plan propio

El objetivo final es que el usuario entrene sin clases dirigidas. Con al menos un ciclo de 6 semanas registrado (unas 12 clases), la app debe proponer un plan basado en lo registrado: ejercicios, volumen, porcentajes por semana y progresión. Esa sección todavía no existe.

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

Trunk based: los commits van directos a `main`, sin ramas ni pull requests. Si la sesión no permite subir a `main`, dilo y no dejes ramas abiertas sin avisar.

Cada commit lleva como coautores al usuario y a Claude:

```
Co-Authored-By: franmosteiro <472981+franmosteiro@users.noreply.github.com>
```
