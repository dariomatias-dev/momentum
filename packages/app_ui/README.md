# app_ui

Design system do Momentum: tokens, tema, tipografia, movimento, formas e
componentes visuais. Não conhece tarefas, hábitos, armazenamento nem o
`AppScope` do app, então qualquer tela ou outro app Flutter pode usá-lo.

```dart
import 'package:app_ui/app_ui.dart';
```

## Conteúdo

| Pasta | O que tem |
| --- | --- |
| `lib/src/theme/` | `AppTheme` (esquema a partir de uma semente ou matiz), `AppShapes`, superfícies em camadas, `AppTypography` |
| `lib/src/motion/` | molas (`SpringCurve`), tokens e `MotionScope` (reduzir animações) |
| `lib/src/shapes/` | `MShape` e `PolarShapeBorder`, formas morfáveis |
| `lib/src/feedback/` | `AppToast`, diálogos de confirmação, `HapticScope` e `context.haptic` |
| `lib/src/components/` | logo, switch, chips, grupos segmentados, gráficos, progresso ondulado, FAB menu, efeitos e micro-movimento |
| `assets/fonts/` | Roboto Flex |

## Integração

O app decide as preferências e o pacote só as respeita:

```dart
HapticScope(
  enabled: settings.haptics,
  child: MotionScope(reduceMotion: settings.reduceMotion, child: app),
)
```

## Testes

```bash
fvm flutter test                      # unidade e widget
fvm flutter test test/golden --update-goldens  # regenerar a galeria
```
