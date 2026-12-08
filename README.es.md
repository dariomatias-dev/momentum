<br>
<div align="center">
<img src="https://img.shields.io/badge/Flutter-3.50.1-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter: 3.50.1">
<img src="https://img.shields.io/badge/Dart-SDK%20^3.14.0-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart: SDK ^3.14.0">
<img src="https://img.shields.io/badge/Material%203-Expressive-0B57D0?style=for-the-badge&logo=materialdesign&logoColor=white" alt="Material 3 Expressive">
<img src="https://img.shields.io/badge/Arquitectura-MVVM%20en%20capas-green?style=for-the-badge" alt="Arquitectura: MVVM en capas">
<img src="https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Android">
</div>
<br>

<p align="center">
<a href="README.md">English</a> · <a href="README.pt-BR.md">Português (BR)</a> · <strong>Español</strong>
</p>

<h1 align="center">Momentum</h1>

<p align="center">
Tareas, hábitos y progreso diario en una app Flutter local construida con <strong>Material 3 Expressive</strong>.
<br>
<a href="#sobre-el-proyecto"><strong>Explora la documentación »</strong></a>
</p>

## Índice

- [Sobre el proyecto](#sobre-el-proyecto)
- [Vista previa](#vista-previa)
- [Funcionalidades](#funcionalidades)
- [Tecnologías](#tecnologías)
- [Arquitectura](#arquitectura)
- [Primeros pasos](#primeros-pasos)
- [Comandos](#comandos)
- [Pruebas](#pruebas)
- [Documentación](#documentación)
- [Autor](#autor)

## Sobre el proyecto

Momentum reúne tareas y hábitos en un solo lugar y convierte el día en
progreso visible: una puntuación semanal de ritmo, rachas de hábitos y un mapa
de actividad.

La app es totalmente local, sin cuenta y sin red. La interfaz sigue
**Material 3 Expressive** con identidad propia:

- **Formas que se transforman:** botones, checks e indicadores cambian de
  forma con resortes físicos.
- **Movimiento con causa:** cada animación responde a una acción y respeta
  "Reducir animaciones".
- **Respuesta en cada acción:** toasts, "Deshacer", confirmaciones y
  hápticos.
- **Rendimiento como requisito:** estado derivado en caché, ninguna animación
  ociosa y repintados aislados.

La interfaz está en portugués de Brasil.

## Vista previa

<div align="center">
<img src="test/golden/00_splash.png" width="200" alt="Apertura"/>
<img src="test/golden/01_today.png" width="200" alt="Hoy"/>
<img src="test/golden/02_tasks.png" width="200" alt="Tareas"/>
<img src="test/golden/03_habits.png" width="200" alt="Hábitos"/>
<img src="test/golden/04_habit_detail.png" width="200" alt="Detalle del hábito"/>
<img src="test/golden/05_stats.png" width="200" alt="Estadísticas"/>
<img src="test/golden/07_task_editor.png" width="200" alt="Nueva tarea"/>
<img src="test/golden/09_settings.png" width="200" alt="Ajustes"/>
<img src="test/golden/12_today_dark.png" width="200" alt="Hoy en tema oscuro"/>
</div>

> Las capturas son las pruebas golden de `test/golden/` y se regeneran con
> cada cambio visual.

## Funcionalidades

| Funcionalidad | Descripción |
| --- | --- |
| Hoy | Progreso del día con crédito parcial para checklists y contadores, hábitos programados, tareas en orden manual o automático (retraso, hora, prioridad). Por la noche, una tarjeta mueve las tareas abiertas a mañana con un toque; resumen semanal los domingos. |
| Tareas | Grupos por fecha (Atrasadas, Hoy, Mañana…), búsqueda, filtros por estado y categoría. Hora, repetición (cada día, días de la semana, mensual), checklist y recordatorio. Desliza para completar o eliminar, con "Deshacer". |
| Hábitos | Días de la semana configurables, meta numérica ("8 vasos"), días libres que no rompen la racha, recordatorios, búsqueda, filtros y reordenación. Racha actual, récord, tasa a 30 días e historial en calendario editable. |
| Estadísticas | Puntuación semanal de momentum, mejor día y hábito más fuerte, completadas por día, mapa de actividad de 18 semanas, categorías, constancia por hábito y logros (rachas de 7/30/100 días, 100 tareas, días perfectos). |
| Navegación | Barra inferior con indicador que sigue el gesto; desliza hacia los lados para cambiar de pantalla. |
| Ajustes | Tema, paleta y estilo de color, color dinámico, reducir animaciones, hápticos, notificaciones de recordatorios y resumen semanal (con orientación cuando el permiso se deniega o bloquea), copia de seguridad en JSON (exportar e importar), datos de ejemplo y borrar datos. |
| Privacidad | Todo se guarda en el dispositivo, sin cuenta y sin red. |

## Tecnologías

| Función | Tecnología |
| --- | --- |
| Framework | Flutter 3.50.1, Dart SDK ^3.14.0 |
| Componentes | `material_ui` 1.1 (Material 3 Expressive) |
| Color | `dynamic_color` 2.1 (colores del fondo de pantalla en Android 12+) |
| Persistencia | `shared_preferences` 2.5 (documentos JSON versionados) |
| Notificaciones | `flutter_local_notifications` 23 con `timezone` y `flutter_timezone`; `permission_handler` 13 |
| Design system | `packages/app_ui` (paquete local) |
| Copia de seguridad | `file_picker` 13 (guardar y abrir archivos JSON) |
| Localización | `intl` 0.20 (pt-BR) |
| Tipografía | Roboto Flex (fuente variable, incluida) |

## Arquitectura

MVVM en capas, organizado por funcionalidad, como recomienda la
[guía de arquitectura de Flutter](https://docs.flutter.dev/app-architecture):

```
View (widgets) -> ViewModel (estado derivado en caché) -> Repository (fuente de verdad) -> Storage
```

```
lib/
├── app/       composición: MaterialApp, temas, inyección de dependencias
├── domain/    modelos inmutables, reglas de negocio, casos de uso
├── data/      repositorios y servicios de persistencia
├── ui/
│   ├── core/  view model base, mapeos de dominio a visual
│   └── <pantalla>/view_models + widgets
└── utils/

packages/
└── app_ui/    design system: tokens, tema, movimiento, formas, componentes
```

Las reglas entre capas se verifican en `test/architecture_test.dart`.

> Capas, flujo de datos y cómo crear un view model:
> [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) (en portugués)

## Primeros pasos

### Requisitos previos

- [FVM](https://fvm.app). La versión de Flutter está fijada en `.fvmrc`
  (3.50.1).
- Android SDK, para ejecutar en un dispositivo o emulador.

### Instalación

```bash
# Instalar la versión de Flutter del proyecto
fvm install

# Instalar las dependencias
fvm flutter pub get

# Ejecutar la app
fvm flutter run
```

## Comandos

| Comando | Descripción |
| --- | --- |
| `fvm flutter analyze` | Lints, incluido el orden de imports y los imports por paquete. |
| `fvm flutter test --exclude-tags golden` | Pruebas unitarias, de widgets y de arquitectura. |
| `fvm flutter test test/golden` | Compara las pantallas con las capturas de referencia. |
| `fvm flutter test test/golden --update-goldens` | Regenera las capturas tras un cambio visual. |
| `cd packages/app_ui && fvm flutter test` | Pruebas del design system y goldens de la galería de componentes. |
| `fvm flutter run --profile` | Ejecuta en modo profile para medir el rendimiento. |

## Pruebas

| Archivo | Cubre |
| --- | --- |
| `test/domain_test.dart` | Reglas de `Insights`, modelos y formas. |
| `test/features_test.dart` | Recurrencia, contadores, días libres, copia de seguridad, plan de recordatorios, logros y resumen semanal. |
| `test/features_ui_test.dart` | View model de Hoy (planificar mañana, resumen, orden manual) y exportar e importar copia de seguridad. |
| `test/app_test.dart` | Flujos de widgets: crear y completar una tarea, navegar entre pestañas, menú del FAB. |
| `test/permissions_test.dart` | Permiso de notificaciones: primera solicitud, denegado, bloqueado con ajustes del sistema, revocado. |
| `test/architecture_test.dart` | Reglas de dependencia entre capas. |
| `test/golden/` | Capturas de referencia con las fuentes reales (etiqueta `golden`). |

## Documentación

Los documentos técnicos están escritos en portugués.

| Documento | Contenido |
| --- | --- |
| [Arquitectura](docs/ARCHITECTURE.md) | Capas MVVM, flujo de datos, reglas de dependencia y persistencia. |
| [Design system](docs/DESIGN_SYSTEM.md) | Color, tipografía, formas, movimiento, respuesta, componentes y marca. |
| [Rendimiento](docs/PERFORMANCE.md) | Reglas de rendimiento y cómo medir. |

## Autor

Desarrollado por **Dário Matias**:

- **Portafolio**: [dariomatias-dev](https://dariomatias-dev.com)
- **GitHub**: [dariomatias-dev](https://github.com/dariomatias-dev)
- **Email**: [dariomatias.dev@gmail.com](mailto:dariomatias.dev@gmail.com)
- **Instagram**: [@dariomatias_dev](https://instagram.com/dariomatias_dev)
- **LinkedIn**: [linkedin.com/in/dariomatias-dev](https://linkedin.com/in/dariomatias-dev)
