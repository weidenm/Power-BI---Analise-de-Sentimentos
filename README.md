# BI de Sentimentos — Projeto Power BI Completo

> Análise de sentimentos de mensagens de clientes com classificação automática,
> detecção de frases-chave e painel executivo em 4 páginas.

## 📁 Estrutura

```
BI_sentimentos/
├── README.md                       ← Este arquivo (passo-a-passo)
├── Dados/
│   ├── F_Mensagens.csv             ← 50 mensagens de amostra (PT-BR)
│   └── D_Clientes.csv              ← 30 clientes
├── PowerQuery/
│   ├── 01_F_Mensagens_AIInsights.pq      ← Versão com Text Analytics (Premium)
│   ├── 02_F_Mensagens_Lexico_Fallback.pq ← Versão léxica (qualquer licença) ⭐
│   ├── 03_D_Calendario.pq
│   ├── 04_D_Clientes.pq
│   └── 05_F_KeyPhrases.pq
├── DAX/
│   └── Medidas.dax                 ← 30+ medidas organizadas em 8 grupos
├── Modelo/
│   └── ModeloDados.md              ← Diagrama estrela + relacionamentos
├── Layout/
│   └── Layout_Paginas.md           ← Posições (x,y,w,h) de cada visual
├── Tema/
│   └── Tema_Executivo_Sentimentos.json   ← Tema PBI pronto
└── Docs/
    └── Regras_Negocio.md
```

## ✅ Pré-requisitos

- **Power BI Desktop** (versão mais recente) — https://aka.ms/pbidesktopstore
- **Word Cloud** custom visual (opcional, para a Página 4)
- **Licença PPU/Premium** apenas se usar AI Insights (opcional; o fallback léxico cobre tudo)

---

## 🚀 Passo-a-passo de implementação (30 min)

### 1) Preparar o projeto

1. Abra o **Power BI Desktop** → **Arquivo → Novo**.
2. Menu **Exibir → Temas → Procurar Temas** → selecione `Tema/Tema_Executivo_Sentimentos.json`.
3. Salve o arquivo como `BI_Sentimentos.pbix` na pasta raiz.

### 2) Importar os dados (via Power Query)

1. **Página Inicial → Transformar Dados** (abre o Editor do Power Query).
2. Para cada script em `PowerQuery/`, faça:
   - **Nova Fonte → Consulta Nula**
   - Clique com botão direito na consulta → **Editor Avançado**
   - **Cole** o conteúdo do arquivo `.pq`
   - **Renomeie** a consulta conforme a tabela:
     - `02_F_Mensagens_Lexico_Fallback.pq` → `F_Mensagens`
     - `03_D_Calendario.pq` → `D_Calendario`
     - `04_D_Clientes.pq` → `D_Clientes`
     - `05_F_KeyPhrases.pq` → `F_KeyPhrases` (depende de F_Mensagens; crie por último)
3. **⚠️ Ajuste o caminho** nas primeiras linhas de `F_Mensagens` e `D_Clientes`:
   ```m
   CaminhoBase = "W:\PROJETOS\Cursor\BI_sentimentos\Dados\",
   ```
4. Clique **Fechar e Aplicar**.

> 💡 **Para usar AI Insights**: substitua o script `02_...` pelo `01_F_Mensagens_AIInsights.pq`. Você precisa de capacidade PPU/Premium com AI Insights habilitado (Admin → Capacidade → IA).

### 3) Criar relacionamentos

Em **Exibição de Modelo**, arraste:

| De (Muitos) | Coluna | Para (Um) | Coluna |
|---|---|---|---|
| `F_Mensagens` | `IdCliente` | `D_Clientes` | `IdCliente` |
| `F_Mensagens` | `Data` | `D_Calendario` | `Data` |
| `F_KeyPhrases` | `IdMensagem` | `F_Mensagens` | `IdMensagem` |
| `F_KeyPhrases` | `Data` | `D_Calendario` | `Data` |

Clique em `D_Calendario` → **Ferramentas de Tabela → Marcar como Tabela de Data** → `Data`.

### 4) Configurar ordenações

| Tabela | Coluna | Classificar Por |
|---|---|---|
| `F_Mensagens` | `Sentimento` | `OrdemSentimento` |
| `D_Calendario` | `NomeMes` | `Mes` |
| `D_Calendario` | `AnoMesNome` | `AnoMes` |

### 5) Criar tabela de medidas

1. **Página Inicial → Inserir Dados** → nome `_Medidas` → uma coluna vazia → **Carregar**.
2. Remova a coluna (fica tabela sem dados, só pra hospedar medidas).
3. Abra `DAX/Medidas.dax` e, para **cada medida**:
   - Clique direito em `_Medidas` → **Nova medida**
   - Cole o bloco (nome + código)
   - Enter
4. Com a tabela selecionada, clique no ícone de fixação para subi-la no topo do painel.

> Dica: use o **Tabular Editor** (gratuito) para colar todas de uma vez via **Scripting**.

### 6) Montar as 4 páginas

Siga `Layout/Layout_Paginas.md` — o arquivo tem posições exatas (X,Y,W,H) e configurações de formato condicional para cada visual.

Ordem recomendada:

1. **Barra de slicers global** (copie e cole em todas as páginas; sincronize)
2. **Página 1 — Visão Geral**
3. **Página 2 — Canais & Categorias**
4. **Página 3 — Clientes Críticos** (+ página oculta `Detalhe_Cliente` com drill-through)
5. **Página 4 — Texto**

### 7) Instalar Word Cloud (Página 4)

- **Visualizações → ··· → Obter mais visuais** → busque "Word Cloud" da Microsoft → **Adicionar**.
- Alternativa nativa: **Treemap** com `F_KeyPhrases[Frase]` × `[Qtde Frases]`.

### 8) Publicar e agendar atualização

1. **Publicar → Meu Workspace**.
2. No Power BI Service: workspace → conjunto de dados → **Configurações** → **Atualização Agendada** → diário.
3. Configure o **Gateway Local** apontando para o CSV (ou migre para SharePoint/SQL).

---

## 🎨 Paleta de cores (referência rápida)

| Uso | Cor | HEX |
|---|---|---|
| Positivo / bom | Verde | `#2ECC71` |
| Neutro | Laranja | `#F39C12` |
| Negativo / alerta | Vermelho | `#E74C3C` |
| Destaque / link | Azul | `#3498DB` |
| Texto principal | Grafite | `#2C3E50` |
| Texto secundário | Cinza | `#7F8C8D` |
| Fundo canvas | Off-white | `#F7F9FB` |

---

## 🧪 Regra de classificação

| Faixa Score | Classificação |
|---|---|
| `< 0.33` | **Negativo** 🔴 |
| `0.33 ≤ x < 0.66` | **Neutro** 🟠 |
| `≥ 0.66` | **Positivo** 🟢 |

---

## 🔁 Substituir amostra por dados reais

O CSV é só para bootstrap. Para produção:

1. Substitua a fonte em `F_Mensagens`:
   ```m
   Fonte = Sql.Database("servidor", "db", [Query="SELECT * FROM dbo.F_Mensagens"]),
   ```
2. Ou aponte para SharePoint Online / Dataverse / Azure SQL.
3. Mantenha os **mesmos nomes de colunas**: `IdMensagem, Data, IdCliente, Cliente, Canal, Produto, TextoMensagem` — todo o resto do pipeline funciona.

---

## 📚 Próximos passos sugeridos

- [ ] Adicionar **detecção de idioma** (AzureML.Invoke "DetectLanguage") antes do scoring
- [ ] Integrar **Azure OpenAI** via `Web.Contents` para sumarização de tickets críticos
- [ ] Criar **alertas no Service** quando `[% Negativo] > 30%` em um dia
- [ ] **Row-Level Security** por Segmento/UF
- [ ] Tooltip page com mini-linha temporal por cliente
