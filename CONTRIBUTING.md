# Guía de contribución

## Ramas
    main      versiones terminadas, con etiqueta
    develop   trabajo terminado y probado
    feature/  fix/  chore/  docs/   nacen de develop actualizado

main y develop no reciben commits directos, solo merges (los hooks de .githooks lo vigilan).
No se usa `push --force` en ramas ya subidas.
Un error hallado antes de fusionar se arregla en la misma rama; uno en código ya fusionado, en su propia rama fix/.

## Commits
Formato convencional, en inglés e imperativo: feat, fix, docs, test, chore, ci, refactor, release.
Ejemplo: `fix: show product names in invoice PDF`.
`git add` con rutas explícitas y `git status` antes de cada commit.

## Antes de unir una rama a develop
- [ ] `git status` limpio
- [ ] `flutter analyze` y `flutter test` en verde
- [ ] CI de la rama en verde (pestaña Actions)
- [ ] `git ls-files | grep "\.g\.dart$"` vacío (el código generado no se sube)
- [ ] Sin secretos (ver la comprobación del .gitignore)
- [ ] Si cambia lo que se ve: probado en un celular real
- [ ] Documentación y CHANGELOG al día

## Unir
    git checkout develop
    git pull --ff-only
    git merge --no-ff nombre-rama -m "Merge nombre-rama into develop"
    git push
    git branch -d nombre-rama
    git push origin --delete nombre-rama

Resumen: `git log --oneline --graph --first-parent`.

## Procedimientos
**Cambiar el esquema de la base de datos:** subir `kSchemaVersion`, agregar el paso en `onUpgrade`,
probar la migración y anotarlo en el CHANGELOG.

**Actualizar Flutter:** rama `chore/flutter-X.Y.Z`; cambiar `flutter-version` en `.github/workflows/ci.yml`,
corregir los avisos nuevos y esperar el CI en verde.

**Aceptar un PR de Dependabot:** con su CI en verde, unir en local:
    git fetch origin
    git checkout develop && git pull --ff-only
    git merge --no-ff origin/dependabot/pub/NOMBRE -m "Merge dependabot/pub/NOMBRE into develop"
    git push
Un PR en rojo por pedir un SDK más nuevo no es un error tuyo: déjalo abierto o ciérralo.

**Publicar una versión** (no por cada rama):
    git checkout develop && git pull --ff-only
    git checkout -b chore/release-X.Y.Z
    # 1. cambiar version: en pubspec.yaml (el +N sube en cada envío a Play)
    # 2. agregar la entrada en CHANGELOG.md
    # 3. analizar, probar, commit "release: prepare vX.Y.Z", push, CI en verde
    git checkout develop && git merge --no-ff chore/release-X.Y.Z -m "Merge chore/release-X.Y.Z into develop"
    git push
    git checkout main && git pull --ff-only
    git merge --no-ff develop -m "release: vX.Y.Z"
    git push origin main
    # esperar el CI de main en verde y SOLO ENTONCES:
    git tag -a vX.Y.Z -m "Version X.Y.Z: descripción corta. Ver CHANGELOG.md"
    git push origin vX.Y.Z
    git checkout develop

## Secretos
Nunca se suben llaves de firma (`*.jks`, `key.properties`), credenciales ni `.env`.
Si uno llega al repositorio, se da por comprometido y se cambia.
