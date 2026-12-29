---
name: rubric
description: Corrige un módulo del curso contra la rúbrica de su SPEC.md y devuelve puntaje estimado, evidencia y qué arreglar primero. Usar cuando el usuario pide revisar, corregir o puntuar un módulo, o pregunta si una entrega aprueba.
argument-hint: "[m1..m8] (opcional; por defecto, el módulo de la carpeta actual)"
---

# /rubric

1. Resolvé el módulo:
   - si `$ARGUMENTS` trae `m1`…`m8`, usá la carpeta `mN-*/` de la raíz del
     repo;
   - si no, usá la carpeta `mN-*/` en la que estás o que contiene el
     directorio actual;
   - si no se puede saber, preguntá cuál.
2. Delegá la corrección al subagente `rubric-reviewer` (herramienta Agent,
   `subagent_type: "rubric-reviewer"`). Pasale la ruta absoluta del módulo y
   pedile el informe completo en su formato. No corrijas vos: la regla del
   repo es no autorevisarse.
3. Mostrale al usuario el informe tal cual, sin resumirlo.
4. No edites nada después. Si el usuario quiere arreglar algo, eso es una
   sesión de módulo aparte (ver `AGENTS.md`).
5. Agregá en `PROGRESS.md`, en la sección del módulo, una línea:
   `- YYYY-MM-DD /rubric: <X>/100, <n> faltantes` (es el único archivo que
   se toca).
