# Arquitetura

O Momentum segue a **arquitetura recomendada pelo Flutter** ([guia oficial](https://docs.flutter.dev/app-architecture)):
MVVM em camadas, organizado por funcionalidade. A escolha foi pelo porte do
app: um app local, sem backend, com quatro telas principais e muita lógica
derivada (estatísticas, sequências, agrupamentos). Clean Architecture completa
(interfaces para cada repositório, um caso de uso por ação) adicionaria
cerimônia sem ganho real aqui; o MVVM do Flutter mantém as mesmas fronteiras
com menos código.

## Camadas

```
┌──────────────────────────────────────────────────────────────┐
│ ui/        Views (widgets)  ──observa──▶  ViewModels          │
│            ui/core: view model base, mapeamentos de domínio   │
├──────────────────────────────────────────────────────────────┤
│ domain/    Modelos imutáveis · regras puras (Insights)        │
│            · casos de uso que atravessam repositórios          │
├──────────────────────────────────────────────────────────────┤
│ data/      Repositórios (fonte da verdade, ChangeNotifier)    │
│            · serviços (persistência JSON, key-value store)     │
└──────────────────────────────────────────────────────────────┘
          app/  composição: injeção de dependências e MaterialApp

packages/app_ui  design system (tokens, tema, movimento, formas,
                 componentes). Não conhece tarefas, hábitos nem dados.
```

Regra de separação: componente sem dependência do domínio vai para
`app_ui`; componente que conhece `Task`, `Habit` ou o `AppScope` fica na
funcionalidade. Página não declara widgets visuais grandes; ela compõe.

O fluxo de dados é unidirecional:

1. A **view** chama um método de intenção do repositório (`toggle`, `add`,
   `remove`…) ou altera uma entrada do view model (filtro, busca).
2. O **repositório** atualiza o estado em memória, notifica e persiste em
   segundo plano (write-behind, sem bloquear a UI).
3. O **view model** escuta os repositórios, invalida o estado derivado e o
   recalcula sob demanda.
4. A **view** reconstrói a partir de `viewModel.state`.

## Estrutura de pastas

```
lib/
├── main.dart                  ponto de entrada; carrega ajustes antes do 1º frame
├── app/
│   ├── momentum_app.dart      MaterialApp, temas, cor dinâmica, splash
│   └── app_scope.dart         escopo de dependências (InheritedWidget) + hápticos
├── domain/
│   ├── models/                Task, Habit, Recurrence, AppSettings: imutáveis, só dados
│   ├── insights.dart          regras de negócio puras (progresso, sequências, score)
│   ├── achievements.dart      marcos (sequências, tarefas, dias perfeitos)
│   ├── reminders.dart         plano de notificações a partir dos dados
│   ├── backup.dart            formato do arquivo de backup (JSON v1)
│   └── use_cases/             DataMaintenance (exemplo, apagar, backup), ReminderSync
├── data/
│   ├── repositories/          Task, Habit, Settings, NotificationPermissions
│   ├── services/              storage, notificações, permissão, arquivos de backup
│   └── seed/                  dados de exemplo
├── ui/
│   ├── core/
│   │   ├── presentation/      domínio → ícones, formas, cores e tema
│   │   ├── widgets/           fluxos que dependem do app (permissão de notificação)
│   │   └── view_model.dart    base ViewModel + ViewModelBuilder
│   └── <feature>/             today · tasks · habits · stats · settings · shell (PageView + barra)
│       ├── view_models/       estado derivado da tela
│       └── widgets/           páginas e componentes da funcionalidade
│                              `<feature>_page.dart` só monta a tela; seções,
│                              heróis e cartões ficam em arquivos próprios
│                              (`today_hero`, `today_sections`, `stats_sections`,
│                              `habit_card`, `habits_summary`, `splash_screen`,
│                              `settings_sections`, `settings_actions`…)
└── utils/                     datas e ids

packages/app_ui/
├── lib/app_ui.dart            barrel: tudo que o app usa sai daqui
├── lib/src/
│   ├── theme/                 AppTheme, AppShapes, superfícies, tipografia, breakpoints
│   ├── motion/                molas, tokens, MotionScope
│   ├── shapes/                MShape, PolarShapeBorder
│   ├── feedback/              AppToast, diálogos, HapticScope
│   └── components/            botões, switch, listas, gráficos, progresso…
├── assets/fonts/              Roboto Flex
└── test/                      testes e goldens dos componentes
```

## Responsabilidades

| Peça | Faz | Não faz |
|---|---|---|
| **Modelo** (`domain/models`) | Guarda dados imutáveis, serialização JSON, `copyWith` | Conhecer cores, ícones ou widgets |
| **Insights** (`domain/insights.dart`) | Calcula progresso, sequências, taxa, score de momentum | Ler armazenamento ou estado global |
| **Repositório** (`data/repositories`) | É a fonte da verdade em memória, expõe intenções, notifica, persiste | Formatar texto ou derivar dados de tela |
| **Serviço** (`data/services`) | Lê e grava documentos; tolera dados corrompidos | Manter estado |
| **ViewModel** (`ui/*/view_models`) | Deriva e mantém em cache o que a tela mostra; guarda entradas da tela (filtro, busca) | Receber `BuildContext` ou criar widgets |
| **View** (`ui/*/widgets`) | Layout, animação, feedback (toasts, hápticos) | Calcular estatísticas ou ordenar listas de domínio |

Para telas sem lógica derivada (editores), a view usa o repositório
diretamente. Um view model ou cache de derivação entra quando há cálculo a
manter entre rebuilds (o detalhe do hábito usa `HabitDetailStats`).

### Componentes, não funções

Pedaços de interface são classes `StatelessWidget` ou `StatefulWidget`, nunca
métodos ou funções que devolvem `Widget`. Assim cada pedaço tem seu próprio
`Element`, reconstrói sozinho, pode ser `const` e aparece no inspetor.

Funções que devolvem widget só valem como builders: `itemBuilder` de lista
ou um contador que escalona animações de entrada. Mesmo assim, devolvem um
componente, sem montar árvore própria.

## Regras de dependência

Estas regras são verificadas por `test/architecture_test.dart`:

- `domain/models` não importa Flutter UI, `ui/`, `data/` nem `app/`.
  Usa apenas `dart:` e `flutter/foundation.dart` (`@immutable`).
- `data/` não importa `ui/` nem `app/`.
- `ui/core/` não importa nenhuma funcionalidade (`ui/today`, `ui/tasks`…).
- `packages/app_ui` não importa `package:momentum`; tema, movimento e formas
  não voltam para `lib/ui/core/`.
- View models não recebem `BuildContext`.

Ícones, formas e cores de valores de domínio (prioridade, categoria, ícone e
forma de hábito, paleta) ficam em extensões na camada de UI
(`ui/core/presentation/model_visuals.dart` e `ui/core/presentation/theme_visuals.dart`).
Os modelos guardam apenas chaves estáveis (`iconKey`, `shapeKey`, `argb`).

## Injeção de dependências

`main.dart` cria o `MomentumStorage`. `MomentumApp` cria os repositórios e os
expõe via `AppScope`. As views os obtêm por extensões de contexto:

```dart
context.tasks      // TaskRepository
context.habits     // HabitRepository
context.settings   // SettingsRepository
context.scope.data        // DataMaintenance (caso de uso)
context.scope.reminders   // ReminderSync
context.scope.backupFiles // BackupFiles (salvar e abrir arquivos)
```

`AppScope.of` usa `getInheritedWidgetOfExactType`, que não registra
dependência, então ler um repositório nunca reconstrói a árvore. Quem precisa
reagir a mudanças escuta explicitamente (`ListenableBuilder` ou
`ViewModelBuilder`).

## Criando um view model

```dart
class FooViewModel extends ViewModel<FooState> {
  FooViewModel(this._tasks) : super([_tasks]); // fontes observadas

  final TaskRepository _tasks;

  @override
  FooState compute() => FooState(/* derivação pura a partir de _tasks */);
}

// Na view:
ViewModelBuilder<FooViewModel>(
  create: (context) => FooViewModel(context.tasks),
  builder: (context, vm) => FooView(state: vm.state),
);
```

`state` só é recalculado depois que uma fonte muda e alguém o lê. Rebuilds
causados por animação, tema ou rolagem reutilizam o cache.

## Persistência

- `MomentumStorage` grava documentos JSON com chaves versionadas
  (`momentum.v1.tasks`, `momentum.v1.habits`, `momentum.v1.settings`).
- Um documento corrompido gera log e volta a valores vazios ou padrão: o app
  nunca quebra na inicialização.
- Os ajustes são carregados antes de `runApp`, então o primeiro frame já usa o
  tema certo (sem flash claro→escuro).
- O `KeyValueStore` abstrai o `SharedPreferencesAsync`. Os testes usam uma
  implementação em memória.

## Permissão de notificação

`NotificationPermissionService` (`data/services`) lê e pede a permissão com
`permission_handler` e devolve `granted`, `denied`, `permanentlyDenied` ou
`notApplicable`. `NotificationPermissions` guarda o último estado e é
atualizado ao abrir o app, ao voltar do segundo plano (`PermissionWatcher`) e
antes de ativar qualquer lembrete (`ensureNotifications`).

| Situação | Comportamento |
|---|---|
| Ainda não pedida | Folha explicando o motivo; "Continuar" abre o pedido do sistema |
| Negada no pedido | Lembretes ficam desligados; toast com "Tentar de novo" |
| Bloqueada | Diálogo com "Abrir configurações"; ao voltar com permissão, os lembretes são ativados |
| Revogada depois | Ajustes mostram "Notificações bloqueadas no sistema" com atalho |
| Sem suporte (testes, desktop) | Tratada como permitida |

No iOS, o `Podfile` define `PERMISSION_NOTIFICATIONS=1` para o
`permission_handler`.

## Lembretes

`Reminders.plan` (domínio, puro) transforma tarefas, hábitos e ajustes em uma
lista de `Reminder`: hábitos com horário viram avisos semanais por dia da
semana; tarefas com lembrete viram avisos únicos no horário (ou 09:00 do dia
de prazo), limitados aos 40 próximos; o resumo semanal sai domingo às 19:00.

`ReminderSync` escuta os repositórios e, com debounce de 600 ms, chama
`NotificationService.replaceAll` com o plano inteiro. Não há estado
incremental: reagendar tudo é barato e nunca deixa aviso órfão.
`LocalNotificationService` usa `flutter_local_notifications` em modo inexato
(sem permissão de alarme exato). Os testes usam `NoopNotificationService`.

## Backup

`BackupCodec` grava `{app: "momentum", version: 1, exportedAt, tasks, habits}`
e valida na leitura, lançando `FormatException` com mensagem para o usuário.
Ajustes não entram no backup. Importar substitui tarefas e hábitos após
confirmação. `BackupFiles` isola o seletor de arquivos do sistema.

## Recorrência

Concluir uma tarefa recorrente cria a próxima ocorrência (`seriesId` liga a
série) com checklist zerado. Reabrir remove a ocorrência aberta criada por ela,
então desfazer é simétrico.

## Testes

| Arquivo | Cobre |
|---|---|
| `test/domain_test.dart` | regras de `Insights`, modelos, formas |
| `test/features_test.dart` | recorrência, contadores, folgas, backup, lembretes, conquistas |
| `test/features_ui_test.dart` | view model de Hoje e fluxo de backup |
| `test/permissions_test.dart` | cenários de permissão de notificação |
| `packages/app_ui/test/` | tema, formas, hápticos, componentes e galeria em golden |
| `test/app_test.dart` | fluxos de widget (criar e concluir tarefa, menu do FAB) |
| `test/architecture_test.dart` | regras de dependência entre camadas |
| `test/golden/` (tag `golden`) | capturas de tela de referência com fontes reais |
