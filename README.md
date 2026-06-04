# bambú code — Reto Técnico Rails

Repositorio base para el reto técnico de 90 minutos para la posición de Ingeniero de Desarrollo Web (Mid Rails).

## Prerrequisitos

Antes del día del reto, asegúrate de tener instalado:

- **Ruby 3.4.x** (revisa `.ruby-version`)
- **Rails 8.1.x** (`gem install rails`)
- **PostgreSQL** corriendo localmente, con un usuario que pueda crear bases de datos
- **Git** y una cuenta de GitHub

## Setup

```bash
bundle install
rails db:create db:migrate db:seed
rails s
```

El servidor debe arrancar en `http://localhost:3000`.

## Qué viene pre-cargado

- Modelo `Customer` con 5 registros de ejemplo (ver `db/seeds.rb`).
- Controller `app/controllers/customers_controller.rb` con código existente que vas a revisar como parte del reto (Parte 2 del enunciado).
- `.github/workflows/ci.yml` con el template default de Rails 8.

## Qué vas a construir

Ver `RETO.md` para las instrucciones completas del reto.

## Importante

El endpoint `GET /customers/:id` falla actualmente con `NameError: uninitialized constant Order`. **Esto es intencional** — los modelos `Order` y `LineItem` no existen aún, y construirlos es parte del reto. Una vez que los crees, el controller legacy va a funcionar (o casi — léelo bien antes de declararlo "arreglado").
