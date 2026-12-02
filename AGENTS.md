# AGENTS.md — Aura

App de registro de ciclos para Android. Flutter + Drift/SQLite esquema v7.
Versión en prueba cerrada en Google Play: 1.3.0+10. Repo: Soofiaa/Aura.

## SDK — obligatorio

Usa SIEMPRE C:\tools\flutter-3.44.9\flutter\bin\flutter.bat
(Flutter 3.44.9, Dart 3.12.2).
NO uses el Flutter 3.22.0 del PATH ni el 3.47.9 de
C:\tools\flutter-sdk2\flutter: con 3.47.9
`flutter pub get --enforce-lockfile` falla (exit 65) porque el SDK
exige intl 0.20.3, matcher 0.12.20, meta 1.19.0, test_api 0.7.12 y
vector_math 2.4.4, distintos de los pines del lockfile.
Si --enforce-lockfile falla, detente y reporta el error exacto.
Nunca regeneres pubspec.lock.

## Regla de evidencia — aplica a todos los reportes. No omitir nunca.

1. No afirmes ningún commit, push, corrida de CI, conteo de tests ni
   cambio de archivo sin pegar la salida exacta del comando que lo produjo.
2. Si un comando no se ejecutó, escribe literalmente "no ejecutado" —
   nunca inventes su resultado, su SHA, su URL ni su número.
3. Antes de reportar, corre y pega: git status, git log --oneline -5,
   git branch --show-current y git diff --stat.
4. Un run de CI solo existe si pegas su URL real después de que terminó,
   con el resultado real. Una URL inventada o un 404 no es evidencia.
5. Si un comando falla, pega el error exacto y detente. No regeneres
   pubspec.lock, no cambies de versión ni corrijas en silencio.
6. Si tu reporte anterior y git status no coinciden en la lista de
   archivos, explica la diferencia archivo por archivo antes de commitear.

## Estado (2026-11-12)

- Fase 1 completa: CI en .github/workflows/ci.yml (Flutter 3.44.9,
  windows-latest, pub get --enforce-lockfile + analyze + test).
- Fase 2 completa: commit 5f9c0d0, sin ventana fértil ni ovulación con
  anticonceptivo hormonal activo. Tests locales 1379 (1375 + 4 nuevos);
  el conteo no se reconfirmó desde el log del CI.
- Data Safety: documentación en opción 2, commit b7976ad. La declaración
  en Play Console es manual de Sofia y queda pendiente.
- Manchado completo: commit "fix: un día aislado de flujo ligero no inicia
  un ciclo (manchado)". Regla única en groupPeriodRunsForCycles
  (derivación, período actual, cierre, rango, avisos, Calendario, hoja).
  Tests locales 1396 (1379 + 17 nuevos); el conteo no se reconfirmó desde
  el log del CI.
- Respaldo v7 completo: commit "feat: respaldo v7 incluye ajustes del
  dispositivo". La base y el respaldo pasan a v7; la migración 6 -> 7 no
  toca tablas. Todos los DeviceSettings viajan en el respaldo; un respaldo
  anterior o uno con la sección inválida conserva los ajustes del
  teléfono, y Deshacer los revierte. widgetDiscreto=true por defecto.
  Tests locales 1414 (1396 + 14 nuevos + 4 casos drift generados hacia
  v7); el conteo no se reconfirmó desde el log del CI.
- Limpieza de docs tras v7: commit "docs: guía y AGENTS.md al día con el
  respaldo v7" (guías ES/EN y AU-1 de la especificación).
- Aviso a testers: BORRADOR en docs/aviso_testers_ampliacion.md, commit
  "docs: borrador de aviso a testers para ampliar la prueba cerrada"
  (ES/EN, sin publicar en Pages). Pendiente de aprobación; no se envía
  hasta verificar Data Safety en Play Console.
- Limpieza de docs: actualización de encabezados de anexos, informe y anexo 06 a 1.3.0 (build 9), esquema v7 y 1414 tests.
- Cierre widget + alarmas exactas: commit 6d3f9f2 (widget cuenta hasta earliest) + commit de cierre (hijo de 6d3f9f2) que conecta scheduleModeFor en _scheduleOne usando canScheduleExactNotifications() en reconcile(), y restaura el test de permiso INTERNET en android_manifest_test. Tests locales 1419 (1418 + 1 nuevo de INTERNET).
- 1.4.0 Fase 1 (rama feat/anillo-fases-inicio, NO fusionada a main,
  sin cambio de versión ni de pubspec.lock): anillo de fases del ciclo
  en Inicio. Dominio nuevo lib/domain/cycle_phase_segments.dart (solo
  lee la predicción y fertile_marks; vacío sin predicción o sin ventana
  visible; con anticonceptivo hormonal solo Menstruación y
  Anticonceptivo) y widget lib/widgets/cycle_phase_ring.dart (donut con
  leyenda en texto, ES/EN con tr(), claro y oscuro; no se muestra en
  modo embarazo). Tests locales 1430 (1419 + 11 nuevos); el conteo no
  se reconfirmó desde el log del CI.
- 1.4.0 Fase 2 (rama feat/consejos-fase-2, NO fusionada a main, sin
  cambio de versión ni de pubspec.lock): tarjeta "Consejo de bienestar"
  bajo el anillo de Inicio. Catálogo lib/domain/phase_tips.dart (3
  consejos ES/EN por tipo de segmento, 15 en total, solo estilo de vida,
  sin afirmaciones médicas; selección determinista por día de ciclo
  módulo 3) y widget lib/widgets/phase_tip_card.dart, con las mismas
  reglas de visibilidad que el anillo (segmento actual y sin modo
  embarazo). Tests locales 1438 (1430 + 8 nuevos); el conteo no se
  reconfirmó desde el log del CI.
- 1.4.0 Fase 3 (rama feat/identidad-visual-fase-3, NO fusionada a main,
  sin cambio de versión ni de pubspec.lock, sin nuevas dependencias):
  identidad visual lila-rosada + tarjetas consistentes.
  Parte A: lib/utils/colors.dart con primary=0xFF7C4DBE, primarySoft=0xFFE3D7F2,
  background=0xFFFBF7FA, navIndicatorBorder=0xFF9668CE; accentStrong y
  fertile sin cambio; colores de fase como tokens de AuraColors (light/dark)
  y el anillo los lee desde context.aura (sin tabla local). Commit 9a5afe8.
  Parte B: 5 usos de AppColors.primary pasaron a primarySoft (botones con
  texto oscuro); 3 mantenidos en primary (seedColor, AppBar claro, icono de
  error).
  Parte C: lib/widgets/aura_card.dart (AuraCard). Anillo y tarjeta de
  consejos usan AuraCard. stats_screen: _StatCard convertido. add_cycle:
  selector de fecha convertido. calendar_screen, settings_screen (con
  respaldos) y onboarding: sin tarjetas de contenido convertibles (solo
  botones, campos de texto, calendario y secciones planas de ListTile;
  envolverlas cambiaría layout, prohibido).
  Parte D: test/utils/colors_test.dart con valores fijos de
  primary/background/primarySoft actualizados y 6 aserciones nuevas de
  contraste (blanco sobre primary >=4,5; textPrimary sobre primarySoft
  >=4,5; navIndicatorBorder >=3 sobre blanco y card oscuro;
  textSecondary >=4,5 sobre background claro). Todas las existentes
  conservadas. Tests: 1444 (1438 previos + 6 nuevos de colores).
  CI: success en run 46098878145 sobre SHA 9a5afe8
  (https://github.com/Soofiaa/Aura/actions/runs/46098878145).
- Bump 1.4.0+11 (main): commit 3176d376dd3ccc54a1fc117468c56421a530c4b7
  ("chore: versión 1.4.0+11"; pubspec.yaml y lib/utils/app_version.dart),
  sobre 547c92b. Local: pub get --enforce-lockfile OK, analyze sin
  issues, test 1444 en verde. CI del commit de bump: no verificado.
  AAB: build\app\outputs\bundle\release\app-release.aab, 68191012 bytes,
  SHA-256 a09385af22ba7c62d8a3c8999ff2fdda622624dae94df5c83c936c71a5fb11dc
  (certutil). Subida a Play Console: manual, pendiente.
- Rediseño floral Fase 1 (rama feat/floral-inicio, NO fusionada a main,
  sin cambio de versión ni de pubspec.lock): Inicio con rueda de días.
  lib/domain/cycle_day_cells.dart (una celda por día de ciclo, sobre los
  segmentos existentes), lib/widgets/cycle_day_wheel.dart (reemplaza y
  elimina cycle_phase_ring.dart y su test), tokens phase*Strong en
  AuraColors y fondo crema 0xFFFBF6EF. (Las esquinas florales y el
  FloralDivider de este primer commit se eliminaron en el ajuste de
  abajo.) Cormorant
  Garamond: el repo oficial de Google Fonts solo publica la fuente
  variable (CormorantGaramond[wght].ttf), así que va un solo archivo
  (CormorantGaramond-Variable.ttf) y el peso sale del eje wght, no los
  tres estáticos pedidos. Flutter usado: 3.44.8 (el de OneDrive), no
  3.44.9. Tests locales 1457 (1444 − 3 + 16); el conteo no se
  reconfirmó desde el log del CI. Sin verificar en emulador ni en
  teléfono: el aspecto visual de la rueda y las esquinas no se vio.
- Rediseño floral Fase 1, ajuste (misma rama, tras ver la fase en
  pantalla): fuera esquinas, FloralDivider y los dos assets webp (y su
  declaración en pubspec). Inicio en tema claro lleva un degradado
  aurora vertical en código (stops 0 / 0,45 / 1; clave inicio-aurora);
  el oscuro queda plano. La rueda ya no va en AuraCard: huecos y centro
  transparentes sobre el fondo. Las paradas pedidas (0xFFF6D9E3 y
  0xFFE9DFF5) daban 3,71:1 y 3,80:1 con textSecondary, así que se
  aclararon: auroraTop 0xFFFCF4F7 y auroraMid 0xFFF8F5FC (4,51 y 4,52:1);
  auroraBottom 0xFFFBF6EF sin cambio (4,54:1). textPrimary sobre auroraTop
  11,69:1. Tests locales 1462 (1457 + 4 de contraste + 1 de widget: 3
  nuevos − 2 de esquinas); no reconfirmado desde el log del CI.
  Sin verificar en emulador: el aspecto del degradado y de la rueda sin
  tarjeta no se vio.
- Rediseño floral Fase 1, segundo ajuste (misma rama): el aurora vuelve
  al color de la maqueta (auroraTop 0xFFF6D9E3, auroraMid 0xFFE9DFF5,
  auroraBottom 0xFFFBF6EF; stops 0 / 0,45 / 1) y, para sostener el
  contraste, AppColors.textSecondary del tema claro pasa de 0xFF717171 a
  0xFF5C525E (el oscuro no cambia). textSecondary: 5,65:1 sobre auroraTop,
  5,79:1 sobre auroraMid, 6,92:1 sobre auroraBottom; textPrimary 9,60:1 y
  9,83:1 sobre las dos primeras. Ningún otro test fijaba el valor antiguo
  (usan AppColors.textSecondary por referencia). doctor_report.dart tiene
  su propio gris 0xFF717171 para el PDF y NO se tocó. Tests locales 1465
  (1462 + 3: 7 del aurora y de textSecondary, antes 4); no reconfirmado
  desde el log del CI.
- Rediseño floral Fase 1, AppBar suave (misma rama): en auraTheme
  (lib/main.dart) el AppBar deja el primario lila; fondo auroraTop en
  claro y background oscuro (0xFF191419) en oscuro, foregroundColor
  textPrimary del tema, elevation y scrolledUnderElevation 0, sin tinte
  ni sombra. Ningún test fijaba el color anterior. Tests locales 1467
  (1465 + 2 de AppBar en colors_test); no reconfirmado desde el log del
  CI. Flutter usado: 3.44.8 de OneDrive (C:\tools\flutter-3.44.9 no
  existe en este PC).
- Rediseño floral Fase 2 (misma rama, feat/floral-inicio): composición de
  Inicio y navegación flotante. Saludo en Cormorant Garamond sobre el
  degradado aurora, rueda central como héroe (300 dp), predicción como franja
  píldora con línea estimada/confianza debajo (salvo en estados sin rueda,
  donde se conserva la tarjeta completa), fila de acciones lado a lado ("Me llegó
  hoy" / "Registrar día") fijas sobre la píldora de navegación, tarjeta de
  consejos y respaldo. Barra de navegación inferior convertida en barra
  flotante de píldora (margen horizontal 16, inferior 12, radio 28, sombra
  suave). Tests locales 1472 (1467 previos + 5 nuevos en
  home_redesign_fase2_test.dart más ajustes en tests de coherencia y
  predicción); sin verificar en emulador aún.
- Siguiente: ampliar la prueba cerrada.

## Límites por defecto

No cambies la versión, pubspec.lock, lib/ ni .github/workflows/ci.yml
salvo que la fase lo pida explícitamente. No toques el modo embarazo
ni la lógica de ciclos salvo que la fase lo pida. Si un test falla,
repórtalo con nombre y archivo; no lo corrijas en silencio.

## Emulador Android (Windows, rutas por %LOCALAPPDATA%: válidas en ambos PCs)
- AVDs existentes: aura_android15 (Aura, Android 15) y petpal_audit (PetPal).
  NO crear AVDs nuevos sin pedirlo: usa el del proyecto.
- SDK: $env:LOCALAPPDATA\Android\Sdk (ANDROID_HOME ya está configurado en el sistema).
  adb y emulator NO están garantizados en el PATH de la sesión: usa siempre rutas
  completas desde $env:LOCALAPPDATA\Android\Sdk (platform-tools\adb.exe, emulator\emulator.exe).
- Encender sin bloquear la sesión (PowerShell):
  Start-Process "$env:LOCALAPPDATA\Android\Sdk\emulator\emulator.exe" -ArgumentList "-avd", "<AVD>", "-no-boot-anim"
  Esperar: adb wait-for-device + adb shell getprop sys.boot_completed == 1 antes de operar.
- Correr/probar la app: flutter run -d emulator-5554 | flutter test | adb install <apk>
- Ver lo que ve el usuario: adb exec-out screencap -p > <archivo>.png
- Apagar al terminar la tarea, salvo que se pida dejarlo encendido: adb emu kill
- El emulador es entorno de prueba con datos de prueba. Está permitido reinstalar
  y hasta wipear el AVD si hace falta; lo que NUNCA se toca es el teléfono real de Sofia.
