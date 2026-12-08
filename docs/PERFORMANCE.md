# Desempenho

Meta: 60/120 fps estáveis, sem trabalho quando nada muda na tela.

## Regras

1. **Derive uma vez.** Estatísticas, agrupamentos e ordenações ficam em view
   models (`ui/*/view_models`), que só recalculam quando um repositório
   notifica. Rebuilds por tema, animação ou rolagem reutilizam o cache.
2. **Reconstrua pouco.** Ler um repositório via `context.tasks` não registra
   dependência. Escute só onde precisa (`ListenableBuilder` ou
   `ViewModelBuilder`), o mais baixo possível na árvore.
3. **Nenhuma animação ociosa.** Um ticker contínuo força um frame a cada
   vsync.
   - A onda de progresso para em 0% e 100% e com Reduzir animações.
   - Formas decorativas são estáticas. `SpinningShape` só aparece em estados
     vazios, isolada.
4. **Isole o que repinta.** Use `RepaintBoundary` em ondas, gráficos,
   calendário, formas giratórias e no fundo da `HeroSurface`, para que a
   animação não repinte o resto da tela.
5. **Pinte com o painter.** Animações por frame usam `CustomPainter` ou
   `AnimatedBuilder` com `child`, não `setState` na página.
6. **Formas baratas.** `polarPath` usa tabelas de seno e cosseno
   pré-calculadas e cache LRU (128) de caminhos para formas canônicas. Formas
   em transição não são cacheadas, porque cada frame é único.
7. **Persistência fora do frame.** Repositórios gravam em write-behind
   (`unawaited`) e nunca esperam o disco para atualizar a UI.
8. **Recorte com propósito.** `Clip.antiAlias` só onde a tinta ou a forma
   precisam acompanhar o contorno. Não use `Opacity` sobre subárvores
   animadas: prefira `FadeTransition` ou alfa na cor.
9. **Páginas mantidas vivas.** As quatro telas principais ficam em um
   `PageView` com keep-alive: trocar de tela não reconstrói nem refaz
   derivações. A barra inferior escuta só a posição das páginas e fica isolada
   em um `RepaintBoundary`.
10. **Abertura sem espera artificial.** A animação de abertura roda em
   paralelo com o carregamento e é pulada com Reduzir animações.
11. **`const` sempre que possível.** Os lints `prefer_const_*` estão ativos.
12. **Tema pronto antes do primeiro frame.** Ajustes e a cor do sistema
   (papel de parede ou cor de destaque) são lidos juntos em `main`, com
   limite de 300 ms para a cor. Esquemas (`AppTheme.scheme`) e temas
   (`AppTheme.build`) ficam em cache: mudar um ajuste que não é de cor reusa
   o mesmo `ThemeData` e não dispara a transição de tema (250 ms).

## Como medir

```bash
fvm flutter run --profile          # nunca meça em debug
```

- DevTools → Performance: procure frames acima de 16 ms (UI ou raster).
- DevTools → "Track widget rebuilds": a página não deve reconstruir enquanto
  só uma animação local roda.
- "Highlight repaints": apenas a área animada deve piscar.

## Antes de abrir um PR

- [ ] Nenhum `AnimationController.repeat()` sem condição de parada.
- [ ] Derivações novas em view model, não no `build`.
- [ ] Listas longas usam builders (`SliverList.builder` / `ListView.builder`).
- [ ] `fvm flutter analyze` limpo e `fvm flutter test` verde.
