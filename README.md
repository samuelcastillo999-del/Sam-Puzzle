# SAM PUZZLE INFINIX

Aplicación Flutter con cuatro modalidades de puzzle.

## Versión 0.2.0

Esta actualización inicial conserva las claves de progreso existentes en `SharedPreferences` y añade:

- Identidad visual inicial SAM PUZZLE INFINIX.
- Acceso a una pantalla de configuración.
- Preferencia de tema claro/oscuro/automático persistida.
- Selección de fotografías desde la galería para el modo Rompecabezas.
- Tableros de imagen 3×3 y 4×4.
- Límite local de tres selecciones de fotografías por día para el modo gratuito.
- Corrección del doble conteo de movimientos en las modalidades existentes.

## Importante: funciones pendientes

La pantalla y los límites Premium son una primera base. Esta versión todavía no incluye facturación de Google Play, validación de suscripción/compra, anuncios AdMob ni colecciones de imágenes predeterminadas. Los tableros 5×5 y 6×6 muestran el aviso Premium, pero el desbloqueo real requiere integrar y validar compras. El contador diario es local y no debe considerarse un control antifraude para una versión comercial.

## Compilar

```bash
flutter pub get
flutter build apk --release
```

El flujo de GitHub Actions del repositorio también genera la plataforma Android si no está incluida en el ZIP.
