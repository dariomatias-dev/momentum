# Design system

O Momentum usa **Material 3 Expressive** com identidade própria: azul como
única cor de marca, formas orgânicas que mudam de forma e movimento com molas.
Os tokens e componentes ficam no pacote `packages/app_ui` (importado como
`package:app_ui/app_ui.dart`). Nenhuma tela define cor, raio ou duração
"solta": tudo vem daqui.

## Princípios

1. **Um herói por tela.** Cada tela tem no máximo uma superfície de destaque
   (`HeroSurface`). O resto é calmo: cartões brancos sobre um fundo levemente
   azulado.
2. **Forma comunica.** Prioridade, estado e conquista são ditos por forma +
   cor + texto, nunca só por cor.
3. **Movimento tem causa.** Animações respondem a uma ação ou mudança de
   estado. Nada gira ou pulsa sozinho sem motivo.
4. **Toda ação tem retorno.** Toque gera resposta visual imediata. Ações com
   efeito geram um toast, e ações destrutivas oferecem "Desfazer".
5. **Sem emojis na interface.** Use ícones Material (`*_rounded`).

## Cor

Arquivo: `app_ui/lib/src/theme/app_theme.dart`.

- **Semente padrão:** `#0B57D0` (azul), estilo `PaletteStyle.fidelity`, que
  preserva a cor da marca. O usuário pode trocar a paleta e o estilo em Ajustes,
  ou usar a cor dinâmica do Android.
- **Tema padrão:** segue o sistema (`ThemePreference.system`).
- **Superfícies** (extensão `AppSurfaces` em `ColorScheme`):

| Token | Claro | Escuro | Uso |
|---|---|---|---|
| `canvas` | `surfaceContainerLow` | `surface` | fundo das telas |
| `card` | `surfaceContainerLowest` (branco) | `surfaceContainer` | cartões e listas |
| `recessed` | campo afundado | campo afundado | inputs |

- **Hábitos** ganham uma paleta tonal própria a partir de um matiz
  (`HabitColors.hues`). Na tela de detalhe, só os papéis de destaque do hábito
  são misturados ao tema; as superfícies continuam neutras.
- **Erro** (`error`/`errorContainer`) só para atraso, urgência e exclusão.

### HeroSurface

`app_ui/lib/src/components/hero_surface.dart`. Superfície de destaque em camadas:

1. Gradiente diagonal na mesma família de cor (matiz −6° → +16°, mais escuro
   no fim), sem misturar papéis diferentes.
2. Brilho radial suave no canto superior esquerdo.
3. Duas formas da marca grandes, em 6–9% de opacidade, vazando das bordas.
4. No claro, sombra ambiente tingida com a cor da marca.

Tons: `HeroTone.brand` (Hoje, Estatísticas) e `HeroTone.soft` (resumo de
Hábitos). Use `HeroSurface.foreground(cs, tone)` para a cor do conteúdo.

## Marca

- **Logo:** `AppLogo` (`app_ui/lib/src/components/app_logo.dart`) desenha o ícone do
  app (cookie de 9 lóbulos com check) em Flutter, nítido em qualquer tamanho
  e na cor do tema. Use sempre que o app fala de si: abertura, boas-vindas,
  rodapé de Ajustes.
- **Abertura:** a splash nativa (Android 12+ e anteriores) e a do Flutter
  usam o mesmo fundo (`canvas`) e o logo de 96 dp centralizado, então a troca
  é imperceptível. Em seguida o check se desenha e o nome sobe, em cerca de
  750 ms, em paralelo com o carregamento dos dados. Com Reduzir animações, a
  abertura é pulada.
- **Ícone do launcher:** `#0B57D0` sobre `#DBE1FF`, com versão monocromática
  para ícones temáticos.

## Tipografia

Arquivo: `app_ui/lib/src/theme/app_typography.dart`. Fonte **Roboto Flex**
(variável, empacotada em `packages/app_ui/assets/fonts/`, família
`packages/app_ui/RobotoFlex`).

- Display e headline: peso 600 com espaçamento apertado. Números de destaque
  usam `.emphasized` (wght 720, wdth 108).
- Títulos de página: `headlineMedium` na app bar compacta
  (`ExpressiveSliverAppBar`).
- Texto secundário: `onSurfaceVariant`. Nunca use opacidade abaixo de 0,6
  sobre texto.

## Forma

Escala de cantos do Material 3 Expressive. Componente usa o papel que o
Material dá a ele; valor fora da escala precisa de motivo documentado.

| Token (`AppShapes`) | Valor | Uso |
|---|---|---|
| `extraSmall` (`inner`) | 4 | tooltips, snackbars, cantos internos de grupos |
| `small` | 8 | chips, tags de prioridade, botão de texto pressionado |
| `medium` | 12 | campos de texto, botão pressionado |
| `large` | 16 | FAB, itens arrastados |
| `largeIncreased` | 20 | cartões e listas agrupadas |
| `extraLarge` | 28 | folhas, diálogos, heróis, barra de navegação |
| `extraLargeIncreased`, `extraExtraLarge` | 32, 48 | superfícies expressivas grandes |
| `full` | pílula | badges e cápsulas de status (sempre pílula), trilhos de progresso |

Durações usam os tokens `Durations` do Flutter (`short1`…`extralong4`) e as
molas de `MotionTokens`; nada de milissegundos soltos em componentes.

**Formas expressivas** (`app_ui/lib/src/shapes/polar_shape.dart`): `MShape` são
curvas polares com 180 amostras. Por isso qualquer forma pode se transformar
em qualquer outra (`PolarShapeBorder` é interpolável) e funciona com
`AnimatedContainer`, `ShapeDecoration` e `Material`.

| Forma | Significado |
|---|---|
| `circle` → `softSquare` → `cookie4` → `burst` | prioridade baixa → urgente |
| `cookie9` | concluído (check) |
| `sunny` | dia completo, recorde |
| demais | identidade de hábitos e ilustrações de estado vazio |

**Botões** mudam de forma ao pressionar (pílula → `medium`) e sempre
recortam a tinta pela forma atual (`clipBehavior: Clip.antiAlias`). Botões de
ícone mantêm uma forma fixa, porque não conseguem recortar a tinta.

## Movimento

Arquivo: `app_ui/lib/src/motion/motion.dart`. Tudo é mola (`SpringCurve`), e a
duração é o tempo natural de acomodação da mola.

| Token | Rigidez / amortecimento | Uso |
|---|---|---|
| `spatialFast` | 900 / 0.78 | pressionar, checks, pequenos saltos |
| `spatial` | 420 / 0.84 | mudança de forma, tamanho, posição |
| `spatialSlow` | 220 / 0.88 | progresso, barras, heróis |
| `effectsFast` / `effects` / `effectsSlow` | 3800 / 1600 / 800, crítico | opacidade e cor (sem ultrapassar o valor final) |

Regras:

- Sempre obtenha a especificação via `Motion.spatial(context)` (e similares).
  Elas respeitam **Reduzir animações** (`MotionScope`) e caem para instantâneo.
- Movimento espacial pode ultrapassar levemente o valor final. Opacidade e
  cor, nunca.
- Entradas em lista: `Entrance` com atraso escalonado. Itens que entram ou
  saem de grupos: `SegmentedGroup` (tamanho + fade, cantos reajustados).
- Animações contínuas só enquanto comunicam algo. A onda de progresso para em
  0% e 100%.

## Navegação

- `AppNavigationBar` (`ui/shell/widgets/`) segue o Material 3: 80 dp, fundo
  `surfaceContainer` plano (sem sombra nem cantos), indicador 64 × 32 em
  `secondaryContainer` e rótulo sempre visível.
- A camada de estado (toque, foco, hover) fica no indicador, como no M3. O
  indicador acompanha as páginas 1:1, estica entre destinos e troca o ícone
  para a versão preenchida ao passar da metade.
- Fim das telas: `BottomClearance` reserva a altura da barra mais o FAB (só
  onde há FAB). O FAB some ao rolar para baixo e volta ao rolar para cima ou
  ao chegar ao fim da lista.
- As telas principais ficam em um `PageView`: arrastar para os lados troca de
  tela. Gestos horizontais internos (deslizar tarefa, listas horizontais) têm
  prioridade. Tocar em um destino distante salta direto, sem passar pelas
  telas intermediárias.
- Telas largas (600 dp ou mais) usam `NavigationRail`, com o botão Criar no
  topo da barra (menu Nova tarefa / Novo hábito) no lugar do FAB. Em altura
  curta (celular deitado) a barra rola.

## Responsividade

Classes de janela do Material 3 em `app_ui` (`WindowClass`, `Breakpoints`):
compacta (< 600), média (600–839) e expandida (>= 840).

| Tela | Compacta | A partir de 880 dp de conteúdo |
|---|---|---|
| Hoje | uma coluna, hábitos em faixa horizontal | resumo e hábitos (grade) à esquerda, tarefas à direita |
| Tarefas | uma coluna | uma coluna centralizada em 720 dp |
| Hábitos | uma coluna | cartões em colunas (uma a cada 400 dp, até 3) |
| Estatísticas | uma coluna | semana e atividade à esquerda; conquistas, categorias e consistência à direita |
| Ajustes, detalhe do hábito | largura total | `ReadableWidth` (720 dp) |

- Colunas usam `SliverCrossAxisGroup` dentro do mesmo scroll; nada de altura
  fixa em cartões.
- Páginas param de crescer em `Breakpoints.page` (1200 dp) e ficam centradas.
- Folhas inferiores seguem o limite de 640 dp do Material.
- Goldens `tablet_*`, `landscape_*` e `phone_land_*` cobrem 800 × 1280,
  1280 × 800 e 915 × 412.

## Folhas inferiores

- O último elemento usa `sheetBottomGap(context)`: margem de 24 mais a área da
  barra de gestos (sem ela quando o teclado está aberto).
- Editores focam o título só depois da entrada da folha
  (`focusAfterEntrance`), para o teclado não competir com a animação.

## Chips

- Chips para filtro (vários itens, rolagem lateral). Escolha única entre
  poucas opções fixas (tema, estilo da paleta, prioridade) usa
  `ConnectedButtonGroup`.
- Mesma forma em todos os estados (cantos `small`, 8), como no Material 3:
  a seleção aparece pela cor, sem mudar a forma.
- Não selecionado: contorno `outlineVariant`, fundo `card`.
- Selecionado: preenchido com `primary` e texto `onPrimary`.
- Status que não é clicável (sequência, prioridade, "-6 vs. semana") é
  `StatusPill`, nunca chip: chip sempre responde a toque.
- Ícones de chip usam `ChipAvatar`, que acompanha o estado de seleção.
- Chip é para escolher entre opções na hora. O que abre um seletor (data,
  horário, repetição) é `PickerTile`: linha com ícone, valor atual à direita e
  seta, ou botão de limpar quando há valor.

## Switch

`AppSwitch` e `SwitchTile` (`app_ui/lib/src/components/app_switch.dart`):

- Desligado: trilho `recessed` com contorno e polegar circular pequeno.
- Ligado: trilho `primary` e polegar que desliza e vira um cookie com check.
- Pressionado: o polegar cresce. A linha inteira do `SwitchTile` alterna o
  valor.

## Campos de texto

- Tocar fora do campo remove o foco (`onTapOutside: dismissKeyboard`).
- Fechar o teclado remove o foco (`KeyboardFocusGuard`, no `MaterialApp`).
- Rolar listas e folhas com campo fecha o teclado
  (`ScrollViewKeyboardDismissBehavior.onDrag`), e trocar de tela também.

## Feedback

| Situação | Padrão |
|---|---|
| Toque em forma customizada | `ShapeButton`: camada de estado recortada pela forma + leve encolhimento |
| Toque em linha ou cartão | `InkWell` dentro de `Material` com `clipBehavior` |
| Ação concluída | `AppToast.show` (2,5 s) com ícone e tom (`success`/`neutral`) |
| Remoção recuperável | `AppToast.undoable` (4 s) com "Desfazer" → "Restaurado" |
| Ação irreversível | `confirmDestructive`: ícone em forma `burst` sobre `errorContainer`, título centralizado, lista do que será afetado e botão vermelho com ícone |
| Escolha neutra (abrir ajustes, descartar rascunho) | `showConfirmDialog` com `ConfirmTone.neutral` |
| Sair de editor com alterações | `confirmDiscard` |
| Marcos (dia completo, hábito) | `ShapeConfetti`, `BurstOnActivate` + háptico |

Hápticos passam por `context.haptic(...)`, que respeita a preferência do
usuário.

## Conquistas e cartões de Hoje

- Conquistas usam as formas do app por tipo (sequência `sunny`, tarefas
  `cookie12`, dias perfeitos `flower`, hábitos `clover8`). Desbloqueada:
  `tertiaryContainer`; bloqueada: cadeado e anel de progresso.
- Novas conquistas disparam `ShapeConfetti` em tela cheia e um toast. Marcos já
  atingidos na primeira execução ficam como vistos, sem celebração.
- Cartões dispensáveis de Hoje (planejar amanhã, resumo semanal) compartilham a
  mesma moldura: `ShapeIcon` em `secondaryContainer`, título, botão fechar.
  Dispensar vale para o dia ou a semana.
- Hábito com meta numérica mostra `3/8` dentro da forma e um anel de progresso;
  folga usa a forma em `surfaceContainerHighest` com ícone de guarda-sol, e no
  calendário aparece como contorno.

## Elementos conectados

Tocar em um resumo leva ao que ele resume; a resposta aparece no mesmo
lugar ou a um toque.

| Origem | Efeito |
|---|---|
| Resumo de Hábitos ("0/5 hoje") | filtra Pendentes (toque de novo volta a Todos) |
| Barra do gráfico "Esta semana" | seleciona o dia e a legenda abaixo mostra o total |
| "Maior sequência ativa" | abre o hábito com essa sequência |
| Linha de consistência do hábito | abre o hábito |
| Calendário do hábito | toque marca, segurar marca folga |

## App bar de detalhe

Ação principal como `IconButton.filledTonal` na cor do item; ações
destrutivas ficam no menu "Mais opções" (`OverflowMenuButton`), em `error`,
nunca soltas na barra.

## Componentes compartilhados (`app_ui`)

| Componente | Função |
|---|---|
| `HeroSurface` | superfície de destaque da tela |
| `AppLogo` | logo do app, com animação opcional do check |
| `AppSwitch`, `SwitchTile` | switch expressivo e linha com switch |
| `ChipAvatar` | ícone de chip que acompanha a seleção |
| `PickerTile` | linha que abre um seletor e mostra o valor escolhido |
| `StatusPill`, `IconLabel` | cápsula de status (sequência, prioridade, contagem) e ícone com texto |
| `SwatchButton` | escolha única de cor ou forma, com check (não depende só da cor) |
| `PageKeepAlive` | mantém o estado das páginas do `PageView` |
| `sheetBottomGap` | espaço inferior das folhas, com a barra de gestos |
| `WindowClass`, `Breakpoints`, `ReadableWidth` | classes de janela e largura de leitura |
| `AppAnimatedTheme` | transição de tema sem quebrar chips e app bar no meio da animação |
| `KeyboardFocusGuard`, `dismissKeyboard` | foco e teclado |
| `showReorderSheet` | folha para reordenar itens arrastando pela alça |
| `SegmentedGroup` | lista agrupada com cantos conectados e animação de entrada e saída |
| `SectionHeader`, `EmptyState` | cabeçalho de seção e estado vazio ilustrado |
| `EditorActions` | barra de ações dos editores (Excluir tonal + ação principal) |
| `ShapeButton`, `ShapeCheck`, `ShapeIcon`, `ShapeBlob`, `AnimatedShape` | formas interativas e decorativas |
| `OverflowMenuButton` | menu "Mais opções" da app bar, com itens destrutivos em `error` |
| `ConnectedButtonGroup` | seletor segmentado expressivo |
| `FabMenu` | FAB que vira menu |
| `WavyCircularProgress`, `WavyLinearProgress` | progresso com trilho ondulado |
| `SpringBarChart`, `CalendarHeatmap`, `StackedBar` | gráficos |
| `AppToast`, `confirmDestructive`, `confirmDiscard` | feedback |
| `HapticScope`, `context.haptic` | hápticos que respeitam a preferência do usuário |
| `Entrance`, `Pressable`, `AnimatedNumber`, `RollingText`, `StrikeText`, `PopIn` | micro-movimento |

## Checklist de uma nova tela

- [ ] Cores, raios e durações vêm de tokens.
- [ ] No máximo uma `HeroSurface`.
- [ ] Ícones `*_rounded`, sem emojis.
- [ ] Toda ação tem feedback; remoções têm "Desfazer".
- [ ] Funciona com Reduzir animações, no tema escuro e com fonte grande.
- [ ] Alvos de toque com pelo menos 48 × 48.
- [ ] Campos de texto com `onTapOutside: dismissKeyboard`.
- [ ] Conferida em tablet retrato, paisagem e celular deitado.
- [ ] Folhas terminam com `sheetBottomGap`.
