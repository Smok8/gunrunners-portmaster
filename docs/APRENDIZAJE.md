# 📚 Aprendizaje — Gunrunners

Lecciones que deja este port para el taller:

- **Cairo solo al arrancar:** el arte vectorial se rasteriza al inicio y SDL2 compone; enlazar Cairo/pixman/FreeType estáticos con la receta Android de upstream evita arrastrar fontconfig/X11.
- **Traducción sin fork del juego:** diccionario exacto en el renderer (~1.300 cadenas; desconocida = se dibuja tal cual) + datos traducidos al empaquetar. Subtítulos de voz y ayudas TIP son datos, no código: hay que buscarlos aparte (687/687).
- **Rendimiento sostenido ≠ fps inicial:** memoria que solo crece en 1 GB + worker de música a prioridad normal calentando el H700 (throttling). Arreglo: prioridad baja, cachés recortadas solo en PortMaster, vaciar arte por nivel, tope de partículas y log `perf:` cada 10 s con A/B en `conf/`.
- **Metadatos PortMaster:** sin `exp:false` en `port.json` y sin `releasedate`/`players`/descripción en `gameinfo.xml`, la ficha sale sin descripción ni fecha. A la checklist.
- **Auditoría de símbolos:** stub SDL solo para enlazar, dynsym/PLT auditados a cero, GLIBC máx 2.34 y sin GLIBCXX.
