# Layout das Páginas — Especificação Visual

**Canvas padrão**: 1280 × 720 px (16:9)
**Grid**: 12 colunas × 8 linhas (cada célula ≈ 106×90 px)
**Paleta semântica**: Verde `#2ECC71` (Positivo) · Laranja `#F39C12` (Neutro) · Vermelho `#E74C3C` (Negativo)

---

## 🎛️ Barra Global de Slicers (topo de todas as páginas)

Altura: 60 px · Fundo: `#FFFFFF` · Borda inferior 1 px `#E5E5E5`

| Posição | Elemento | Campo | Estilo |
|---|---|---|---|
| X=20, Y=15, W=220, H=40 | Slicer horizontal | `D_Calendario[AnoMesNome]` | Lista suspensa |
| X=250, Y=15, W=200, H=40 | Slicer horizontal | `F_Mensagens[Canal]` | Lista |
| X=460, Y=15, W=200, H=40 | Slicer horizontal | `F_Mensagens[Produto]` | Lista |
| X=670, Y=15, W=200, H=40 | Slicer horizontal | `F_Mensagens[Sentimento]` | Botões com cores |
| X=1080, Y=15, W=180, H=40 | Botão "Limpar filtros" | — | Ação: Limpar segmentações |

> **Dica**: crie uma **página "Slicers"** e **sincronize** (Exibir > Sincronizar Segmentações) para todas as páginas. Use o painel **Seleção** para bloqueá-las na mesma posição.

---

## 📄 Página 1 — Visão Geral

**Objetivo**: Painel C-level, 1 olhada = diagnóstico.

```
┌─────────────────────────────────────────────────────────────────┐
│  [SLICERS]                                                      │  60
├─────────┬─────────┬─────────┬─────────┬─────────────────────────┤
│  KPI 1  │  KPI 2  │  KPI 3  │  KPI 4  │   Donut % Sentimentos   │
│ Msgs    │ Score   │ % Pos   │ % Neg   │                         │ 200
│         │ Médio   │         │         │                         │
├─────────┴─────────┴─────────┴─────────┤                         │
│                                        │                         │
│      Linha temporal — Score Médio      │                         │
│      por AnoMesNome                    │                         │ 340
│                                        │                         │
├────────────────────────────────────────┴─────────────────────────┤
│                                                                  │
│   Coluna 100% empilhada — Mix de Sentimentos por Mês            │ 260
│                                                                  │
└──────────────────────────────────────────────────────────────────┘
```

### Visuais

| # | Tipo | Posição (X,Y,W,H) | Campos |
|---|---|---|---|
| 1 | **Cartão** | 20,90,180,140 | Valor: `[Qtde Mensagens]` · Título: "Mensagens" |
| 2 | **Cartão** | 210,90,180,140 | Valor: `[KPI Score Médio Formatado]` · Título: "Score Médio" · Cor dinâmica `[Cor Semáforo]` |
| 3 | **Cartão** | 400,90,180,140 | Valor: `[% Positivo]` · Formato %  · Cor `#2ECC71` |
| 4 | **Cartão** | 590,90,180,140 | Valor: `[% Negativo]` · Formato %  · Cor `#E74C3C` |
| 5 | **Rosca (donut)** | 780,90,480,400 | Legenda: `Sentimento` · Valores: `[Qtde Mensagens]` · Cores fixas por categoria (formato condicional por Sentimento) |
| 6 | **Gráfico de linhas** | 20,240,750,250 | Eixo X: `D_Calendario[AnoMesNome]` · Eixo Y: `[Score Médio]` · Linha de referência em 0.5 · Tooltip customizado |
| 7 | **Colunas 100% empilhadas** | 20,500,1240,200 | Eixo: `D_Calendario[AnoMesNome]` · Legenda: `Sentimento` · Valor: `[Qtde Mensagens]` |

### Formatação condicional

- **KPI Score Médio**: Formato > Valor > Cor do texto = **Regras**: `<0.33` vermelho, `<0.66` laranja, ≥`0.66` verde.
- **Donut**: atribua cor por categoria (clique na fatia → cor fixa).
- **Linha temporal**: marcador colorido via medida `[Cor Semáforo]`.

---

## 📄 Página 2 — Canais & Categorias

**Objetivo**: identificar canais/produtos mais problemáticos.

```
┌────────────────────────────────────────────────────────────────┐
│  [SLICERS]                                                     │
├────────────────────────────────┬───────────────────────────────┤
│                                │                               │
│   Barras horizontais           │   Barras horizontais          │
│   Canal x Score Médio          │   Produto x % Negativo        │
│   (ordenado desc)              │   (ordenado desc)             │
│                                │                               │
├────────────────────────────────┴───────────────────────────────┤
│                                                                │
│       MATRIZ / HEATMAP — Canal x Produto                       │
│       Valor: Score Médio (plano de fundo com gradiente         │
│       vermelho→laranja→verde 0→0.5→1)                          │
│                                                                │
└────────────────────────────────────────────────────────────────┘
```

### Visuais

| # | Tipo | Posição | Campos |
|---|---|---|---|
| 1 | Barras H | 20,90,620,280 | Eixo: `Canal` · Valor: `[Score Médio]` · Cor de dados: gradiente via `[Score Médio]` (vermelho→verde) |
| 2 | Barras H | 660,90,600,280 | Eixo: `Produto` · Valor: `[% Negativo]` · Cor fixa `#E74C3C` |
| 3 | Matriz | 20,380,1240,320 | Linhas: `Canal` · Colunas: `Produto` · Valores: `[Score Médio]` · Plano de fundo condicional gradiente 3 cores |

### Formatação do heatmap (matriz)

No campo `[Score Médio]` da matriz:
1. **Formato condicional** → **Cor de plano de fundo**
2. **Formatar por**: Escala de cores
3. Mínimo=0 (vermelho `#E74C3C`) · Centro=0.5 (laranja `#F39C12`) · Máximo=1 (verde `#2ECC71`)

---

## 📄 Página 3 — Clientes Críticos

**Objetivo**: ranking + ação. Clique em um cliente → drill-through para página de detalhe.

```
┌───────────────────────────────────────────────────────────────┐
│  [SLICERS]                                                    │
├──────────────┬──────────────┬─────────────────────────────────┤
│  KPI         │  KPI         │   Gráfico dispersão (scatter)   │
│  # Críticos  │  Score Min   │   X: Qtde Mensagens             │
│              │  Cliente     │   Y: Score Médio                │
│              │              │   Tamanho: Qtde Msgs            │
├──────────────┴──────────────┤   Cor: Sentimento predominante  │
│                             │                                 │
│  TABELA RANKING             │                                 │
│  Cliente | Msgs | %Neg |    │                                 │
│  Score | Rank                │                                 │
│                             │                                 │
└─────────────────────────────┴─────────────────────────────────┘
```

### Visuais

| # | Tipo | Posição | Campos |
|---|---|---|---|
| 1 | Cartão | 20,90,180,120 | `[Qtde Clientes Críticos]` |
| 2 | Cartão | 210,90,280,120 | Texto: `[Título Drill Cliente]` |
| 3 | Dispersão | 520,90,740,320 | X: `[Qtde Mensagens]` · Y: `[Score Médio]` · Detalhes: `Cliente` · Tamanho: `[Qtde Mensagens]` |
| 4 | Tabela | 20,220,480,490 | Colunas: `Cliente`, `[Qtde Mensagens]`, `[% Negativo]`, `[Score Médio]`, `[Ranking Cliente por Negatividade]` — ordenar por Ranking ASC |
| 5 | Tabela detalhe | 520,420,740,290 | `Data`, `Canal`, `Produto`, `TextoMensagem`, `Sentimento` (com ícone) |

### Formatação

- Na tabela ranking: **Formato condicional** em `[% Negativo]` → Barras de dados cor `#E74C3C`.
- **Ícone** na coluna Sentimento: Formato Cond. > Ícones > ▲ verde / ● laranja / ▼ vermelho.
- **Drill-through**: ver seção abaixo.

### Drill-through (Página 3b — Detalhe do Cliente)

1. Crie nova página oculta: `Detalhe_Cliente`.
2. No painel **Drill-through** arraste `D_Clientes[Cliente]`.
3. Adicione:
   - Cartão grande: `[Título Drill Cliente]`
   - Cartões: `[Qtde Mensagens]`, `[Score Médio]`, `[% Negativo]`
   - Linha temporal do cliente: `AnoMesNome` × `[Score Médio]`
   - Tabela: todas as mensagens do cliente
4. Adicione botão "← Voltar" (Inserir > Botão > Voltar).

---

## 📄 Página 4 — Análise de Texto

**Objetivo**: explorar conteúdo qualitativo (frases-chave + leitura).

```
┌───────────────────────────────────────────────────────────────┐
│  [SLICERS]                                                    │
├──────────────────────────────┬────────────────────────────────┤
│                              │                                │
│      WORD CLOUD              │   TOP 20 FRASES                │
│      (custom visual)         │   Barras horizontais            │
│      Palavras: Frase         │   Frase x Contagem              │
│      Tamanho: Qtde           │                                │
│      Cor: Sentimento médio   │                                │
│                              │                                │
├──────────────────────────────┴────────────────────────────────┤
│                                                                │
│   TABELA DETALHE DAS MENSAGENS                                 │
│   Data | Cliente | Canal | Produto | Texto | Score |Sentimento│
│                                                                │
└────────────────────────────────────────────────────────────────┘
```

### Visuais

| # | Tipo | Posição | Campos |
|---|---|---|---|
| 1 | **Word Cloud** (custom visual) | 20,90,620,320 | Category: `F_KeyPhrases[Frase]` · Values: `[Qtde Frases]` |
| 2 | Barras H | 660,90,600,320 | Eixo: `F_KeyPhrases[Frase]` (TopN=20) · Valor: `[Qtde Frases]` · Filtro visual TopN |
| 3 | Tabela | 20,420,1240,290 | `Data`, `Cliente`, `Canal`, `Produto`, `TextoMensagem`, `SentimentScore`, `Sentimento` |

### Como instalar o Word Cloud

1. Visuais (···) → **Obter mais visuais** → busca "Word Cloud" (Microsoft).
2. Alternativa **nativa** sem custom visual: use **Treemap** com `Frase` × `[Qtde Frases]` e cor `[Score Médio]`.

### Formatação

- Tabela: wrap de texto na coluna `TextoMensagem` + altura automática de linha.
- Coluna `SentimentScore`: formato cond. barras de dados com escala 3 cores.
- Coluna `Sentimento`: ícone ▲/●/▼.

---

## 🔖 Navegação entre páginas

Adicione uma **barra lateral esquerda** de 50 px com botões (Inserir > Botão > Em branco):

| Ícone | Página | Ação |
|---|---|---|
| 🏠 | Visão Geral | Page Navigation |
| 📊 | Canais | Page Navigation |
| 👥 | Críticos | Page Navigation |
| 💬 | Texto | Page Navigation |

Use ícones Unicode ou baixe do **Flaticon**/**FontAwesome** como PNG.

---

## Dicas de polimento

- **Exibir > Linhas de Grade + Alinhar à Grade** durante a diagramação.
- **Painel Seleção** → renomeie cada visual (facilita manutenção).
- **Modo Foco** habilitado em todos os gráficos.
- **Tooltips customizados**: crie página `Tooltip_Score` (200×100 px) com mini-card + mini-linha e aponte em cada visual.
- **Bookmarks**: crie 3 bookmarks ("Últimos 30d", "Somente Negativo", "Top 10 Críticos") e um botão de navegação.
