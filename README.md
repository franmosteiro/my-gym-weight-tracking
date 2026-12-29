# Mis pesos

App personal para llevar clases de fuerza, marcas y pesos por porcentaje. Rails 8, SQLite, Hotwire, Tailwind y daisyUI.

- **Calcular:** peso y discos por lado para cualquier % del RM.
- **Ejercicios vinculados:** los secundarios estiman su RM con un % del de su principal (sentadilla, press banca o peso muerto) hasta que guardas un récord propio. Se cambia en la ficha de cada uno.
- **Clases:** primero los ejercicios, después los pesos. Avisa si hay un posible récord.
- **Foto de la clase:** se reduce en el navegador a unos cientos de KB y se guarda en la base de datos, junto a la clase.
- **Progreso:** evolución, mejora y ritmo mensual de cada ejercicio.

## Arrancar

Necesita Ruby (versión en `.ruby-version`).

```sh
bin/setup    # instala, crea la base de datos, importa las marcas y arranca en http://localhost:3000
```

Las siguientes veces, `bin/dev`. Para entrar desde otro dispositivo de la misma red hace falta contraseña:

```sh
APP_PASSWORD=la-que-quieras bin/dev -b 0.0.0.0
```

Los datos y las fotos están en `storage/development.sqlite3`. Ese archivo no va a git: haz copia de él.

## Comprobar

```sh
bin/rails spec
bundle exec rubocop
```
