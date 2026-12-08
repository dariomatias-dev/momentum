<br>
<div align="center">
<img src="https://img.shields.io/badge/Flutter-3.50.1-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter: 3.50.1">
<img src="https://img.shields.io/badge/Dart-SDK%20^3.14.0-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart: SDK ^3.14.0">
<img src="https://img.shields.io/badge/Material%203-Expressive-0B57D0?style=for-the-badge&logo=materialdesign&logoColor=white" alt="Material 3 Expressive">
<img src="https://img.shields.io/badge/Arquitetura-MVVM%20em%20camadas-green?style=for-the-badge" alt="Arquitetura: MVVM em camadas">
<img src="https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Android">
</div>
<br>

<p align="center">
<a href="README.md">English</a> · <strong>Português (BR)</strong> · <a href="README.es.md">Español</a>
</p>

<h1 align="center">Momentum</h1>

<p align="center">
Tarefas, hábitos e progresso diário em um app Flutter local, com <strong>Material 3 Expressive</strong>.
<br>
<a href="#sobre-o-projeto"><strong>Explore a documentação »</strong></a>
</p>

## Sumário

- [Sobre o projeto](#sobre-o-projeto)
- [Prévia](#prévia)
- [Funcionalidades](#funcionalidades)
- [Tecnologias](#tecnologias)
- [Arquitetura](#arquitetura)
- [Começando](#começando)
- [Comandos](#comandos)
- [Testes](#testes)
- [Documentação](#documentação)
- [Autor](#autor)

## Sobre o projeto

Momentum reúne tarefas e hábitos em um único lugar e transforma o dia em
progresso visível: um score de ritmo semanal, sequências de hábitos e um mapa
de atividade.

O app é totalmente local, sem conta e sem rede. A interface segue o
**Material 3 Expressive** com identidade própria:

- **Formas que se transformam:** botões, checks e indicadores mudam de forma
  com molas físicas.
- **Movimento com causa:** toda animação responde a uma ação e respeita
  "Reduzir animações".
- **Retorno em cada ação:** toasts, "Desfazer", confirmações e hápticos.
- **Desempenho como requisito:** estado derivado em cache, nenhuma animação
  ociosa e repinturas isoladas.

## Prévia

<div align="center">
<img src="test/golden/00_splash.png" width="200" alt="Abertura"/>
<img src="test/golden/01_today.png" width="200" alt="Hoje"/>
<img src="test/golden/02_tasks.png" width="200" alt="Tarefas"/>
<img src="test/golden/03_habits.png" width="200" alt="Hábitos"/>
<img src="test/golden/04_habit_detail.png" width="200" alt="Detalhe do hábito"/>
<img src="test/golden/05_stats.png" width="200" alt="Estatísticas"/>
<img src="test/golden/07_task_editor.png" width="200" alt="Nova tarefa"/>
<img src="test/golden/09_settings.png" width="200" alt="Ajustes"/>
<img src="test/golden/12_today_dark.png" width="200" alt="Hoje no tema escuro"/>
</div>

> As capturas são os testes golden em `test/golden/` e são regeneradas a cada
> mudança visual.

## Funcionalidades

| Funcionalidade | Descrição |
| --- | --- |
| Hoje | Progresso do dia com crédito parcial para checklists e contadores, hábitos agendados, tarefas em ordem manual ou automática (atraso, horário, prioridade). À noite, um cartão move as tarefas abertas para amanhã com um toque; resumo semanal aos domingos. |
| Tarefas | Grupos por prazo (Atrasadas, Hoje, Amanhã…), busca, filtros por estado e categoria. Horário, repetição (todo dia, dias da semana, mensal), checklist e lembrete. Deslize para concluir ou excluir, com "Desfazer". |
| Hábitos | Dias da semana configuráveis, meta numérica ("8 copos"), folgas que não quebram a sequência, lembretes, busca, filtros e reordenação. Sequência atual, recorde, taxa em 30 dias e histórico em calendário editável. |
| Estatísticas | Score semanal de momentum, melhor dia e hábito mais forte, conclusões por dia, mapa de atividade de 18 semanas, categorias, consistência por hábito e conquistas (sequências de 7/30/100 dias, 100 tarefas, dias perfeitos). |
| Navegação | Barra inferior com indicador que acompanha o gesto; troca de tela arrastando para os lados. |
| Ajustes | Tema, paleta e estilo de cor, cor dinâmica, reduzir animações, hápticos, notificações de lembretes e resumo semanal (com orientação quando a permissão é negada ou bloqueada), backup em JSON (exportar e importar), dados de exemplo e apagar dados. |
| Privacidade | Tudo salvo no aparelho, sem conta e sem rede. |

## Tecnologias

| Papel | Tecnologia |
| --- | --- |
| Framework | Flutter 3.50.1, Dart SDK ^3.14.0 |
| Componentes | `material_ui` 1.1 (Material 3 Expressive) |
| Cor | `dynamic_color` 2.1 (cores do papel de parede no Android 12+) |
| Persistência | `shared_preferences` 2.5 (documentos JSON versionados) |
| Notificações | `flutter_local_notifications` 23 com `timezone` e `flutter_timezone`; `permission_handler` 13 |
| Design system | `packages/app_ui` (pacote local) |
| Backup | `file_picker` 13 (salvar e abrir arquivos JSON) |
| Localização | `intl` 0.20 (pt-BR) |
| Tipografia | Roboto Flex (fonte variável, embutida) |

## Arquitetura

MVVM em camadas, organizado por funcionalidade, como recomenda o
[guia de arquitetura do Flutter](https://docs.flutter.dev/app-architecture):

```
View (widgets) -> ViewModel (estado derivado, em cache) -> Repository (fonte da verdade) -> Storage
```

```
lib/
├── app/       composição: MaterialApp, temas, injeção de dependências
├── domain/    modelos imutáveis, regras de negócio, casos de uso
├── data/      repositórios e serviços de persistência
├── ui/
│   ├── core/  view model base, mapeamentos de domínio para visual
│   └── <tela>/view_models + widgets
└── utils/

packages/
└── app_ui/    design system: tokens, tema, movimento, formas, componentes
```

As regras entre camadas são verificadas por `test/architecture_test.dart`.

> Camadas, fluxo de dados e como criar um view model:
> [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)

## Começando

### Pré-requisitos

- [FVM](https://fvm.app). A versão do Flutter está fixada em `.fvmrc`
  (3.50.1).
- Android SDK, para rodar em aparelho ou emulador.

### Instalação

```bash
# Instalar a versão do Flutter do projeto
fvm install

# Instalar as dependências
fvm flutter pub get

# Rodar o app
fvm flutter run
```

## Comandos

| Comando | Descrição |
| --- | --- |
| `fvm flutter analyze` | Lints, incluindo ordem de imports e imports por pacote. |
| `fvm flutter test --exclude-tags golden` | Testes de unidade, widget e arquitetura. |
| `fvm flutter test test/golden` | Compara as telas com as capturas de referência. |
| `fvm flutter test test/golden --update-goldens` | Regenera as capturas após uma mudança visual. |
| `cd packages/app_ui && fvm flutter test` | Testes do design system e goldens da galeria de componentes. |
| `fvm flutter run --profile` | Executa em modo profile para medir desempenho. |

## Testes

| Arquivo | Cobre |
| --- | --- |
| `test/domain_test.dart` | Regras de `Insights`, modelos e formas. |
| `test/features_test.dart` | Recorrência, contadores, folgas, backup, plano de lembretes, conquistas e resumo semanal. |
| `test/features_ui_test.dart` | View model de Hoje (planejar amanhã, resumo, ordem manual) e exportar e importar backup. |
| `test/app_test.dart` | Fluxos de widget: criar e concluir tarefa, navegar pelas abas, menu do FAB. |
| `test/permissions_test.dart` | Permissão de notificação: primeiro pedido, negada, bloqueada com ajustes do sistema, revogada. |
| `test/architecture_test.dart` | Regras de dependência entre camadas. |
| `test/golden/` | Capturas de tela de referência com as fontes reais (tag `golden`). |

## Documentação

| Documento | Conteúdo |
| --- | --- |
| [Arquitetura](docs/ARCHITECTURE.md) | Camadas MVVM, fluxo de dados, regras de dependência e persistência. |
| [Design system](docs/DESIGN_SYSTEM.md) | Cor, tipografia, formas, movimento, feedback, componentes e marca. |
| [Desempenho](docs/PERFORMANCE.md) | Regras de desempenho e como medir. |

## Autor

Desenvolvido por **Dário Matias**:

- **Portfólio**: [dariomatias-dev](https://dariomatias-dev.com)
- **GitHub**: [dariomatias-dev](https://github.com/dariomatias-dev)
- **Email**: [dariomatias.dev@gmail.com](mailto:dariomatias.dev@gmail.com)
- **Instagram**: [@dariomatias_dev](https://instagram.com/dariomatias_dev)
- **LinkedIn**: [linkedin.com/in/dariomatias-dev](https://linkedin.com/in/dariomatias-dev)
