# Gunrunners en español: cuánto texto hay (2026-12-20)

Smok preguntó si tiene español (no, solo inglés) y dijo: «de momento como
viene ya veremos si no es de mucho texto puede valer». Conteo sobre el fuente
clonado v0.11.7 (`work/source/`, commit `a60545f1`):

- **Diálogos de briefing/cutscenes**: 134 frases `say=` en `cutscenes/*.txt`,
  ~709 palabras. Archivos de datos: traducir es editar texto, sin tocar código.
- **Consejos de nivel**: 51 `tip=` en `levels/*.txt`, ~815 palabras. Datos.
- **Nombres de nivel**: 94 `name=`, ~420 palabras (muchos son nombres propios
  tipo «ROOFTOP RUN»; traducibles o dejables).
- **Interfaz/menús**: ~393 cadenas únicas candidatas en `src/frontend/*.cpp`,
  ~1.176 palabras, pero **hardcodeadas en el código**: no hay gettext ni
  sistema de idiomas. Traducirlas exige parche de código (o una tabla de
  traducción propia) y recompilar.

Total realista: **~2.600 palabras** sin nombres de nivel, ~3.000 con ellos.
Comparación: Frogatto fueron ~17.600 palabras. Esto es una sexta parte.

Veredicto: sí vale la pena si el port funciona en la RG. Orden sensato:
primero datos (diálogos + tips, parche pequeño de archivos), y la interfaz
después con parche de código en una v1.1. Las voces (`voices/`, 36 archivos)
quedarían en inglés; son gritos/frases cortas de personaje.
