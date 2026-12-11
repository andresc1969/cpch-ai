# Perfil del proyecto

> Archivo de control: lo escribe el humano. `CLAUDE.md` lo importa en cada sesión. Aquí va lo propio de ESTE proyecto:
> datos y recetas. Las reglas van en `CLAUDE.md`.
>
> **Está en blanco.** Completarlo es el primer paso de la fundación (`README.md`, «El primer día»). Donde diga
> «(por completar)», ningún rol inventa el dato: lo pregunta.

## P1. Qué es

(por completar) — Qué se construye, para quién y qué problema resuelve. Tres o cuatro líneas.

## P2. Pila

(por completar) — Lenguajes, marcos, base de datos, cómo se empaqueta y dónde corre.

## P3. Estructura del repositorio

(por completar) — Dónde vive el código, dónde las pruebas, dónde los datos de prueba. Tiene que coincidir con
`RUTAS_DE_CODIGO` de `orquestacion/proyecto.sh`.

## P4. Requisitos

Lo que tiene que estar instalado en la máquina para trabajar y para verificar. Los instala el humano; ningún modelo
instala nada. Cada fila, con la orden que comprueba que está.

| Herramienta | Versión | Para qué | Cómo se comprueba |
|---|---|---|---|
| git | (por completar) | Todo | `git --version` |
| bash, python3, flock, sha256sum | (por completar) | Hooks y guiones de `orquestacion/` | `python3 --version` |
| Claude Code | (por completar) | Los agentes | `claude --version` |
| Herdr | (por completar) | Los paneles de la orquestación | `herdr agent get <agente>` |
| Navegador de pruebas y su biblioteca (por ejemplo Playwright y Chromium) | (por completar) | Pruebas de pantalla, si el proyecto tiene pantallas | (por completar) |
| (lo propio de la pila) | | | |

## P5. Recetas

Las órdenes exactas, tal como se corren desde la raíz. Las mismas que usa `orquestacion/proyecto.sh`.

- Levantar el proyecto: (por completar)
- Correr la suite entera: (por completar)
- Correr una sola prueba: (por completar)
- Correr las pruebas de pantalla y dónde dejan sus capturas: (por completar)

## P6. Entornos y datos

(por completar) — Qué entornos existen y cuál toca cada rol. Qué datos son de prueba y cuáles reales. Lo que un agente
nunca toca.

## P7. Invariantes del proyecto

(por completar) — Las reglas técnicas que no se rompen aquí (por ejemplo: con qué tipo se representa el dinero, quién
puede escribir en qué base). Si una protege del costo de un error, va también a `CLAUDE.md`.

## P8. Mapa de pantallas

(por completar, si el proyecto tiene pantallas) — Una fila por pantalla o zona, con el nombre que usan por igual el
humano, los planes y las pruebas: así nadie adivina a qué se refiere «el panel de la izquierda». Una fase que agrega o
renombra una pantalla lo dice en su novedad, para que el humano actualice el mapa.

| Nombre | Cómo se llega | Qué hace ahí el usuario | Guion de navegador que la prueba |
|---|---|---|---|
| (por completar) | | | |

## P9. Estado

(por completar) — Qué planes se han cerrado y cuál está en curso. Una línea por plan.
