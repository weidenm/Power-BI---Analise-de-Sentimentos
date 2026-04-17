# Modelo de Dados — BI de Sentimentos

Esquema **estrela** clássico, otimizado para agregações rápidas e drill-through.

## Diagrama

```
                  ┌──────────────────┐
                  │   D_Calendario   │
                  │──────────────────│
                  │  Data (PK)       │
                  │  Ano, Mes, ...   │
                  └────────┬─────────┘
                           │ 1
                           │
                           │ *
┌───────────────┐  *  ┌────┴─────────┐  *    ┌────────────────┐
│  D_Clientes   ├─────┤  F_Mensagens ├───────┤  F_KeyPhrases  │
│───────────────│  1  │──────────────│  1    │────────────────│
│ IdCliente(PK) │     │ IdMensagem(PK)│      │ IdMensagem(FK) │
│ Cliente       │     │ Data (FK)    │       │ Frase          │
│ Segmento      │     │ IdCliente(FK)│       │ Sentimento     │
│ UF            │     │ Canal        │       │ Score          │
└───────────────┘     │ Produto      │       └────────────────┘
                      │ TextoMensagem│
                      │ SentimentScore│
                      │ Sentimento   │
                      │ KeyPhrases   │
                      └──────────────┘
```

## Tabelas

| Tabela | Tipo | Linhas (amostra) | Chave |
|---|---|---|---|
| `F_Mensagens` | Fato | 50 | IdMensagem |
| `F_KeyPhrases` | Fato auxiliar | ~150-250 | IdMensagem + Frase |
| `D_Clientes` | Dimensão | 30 | IdCliente |
| `D_Calendario` | Dimensão | 365 | Data |

## Relacionamentos

| De | Coluna | Para | Coluna | Cardinalidade | Direção | Ativo |
|---|---|---|---|---|---|---|
| F_Mensagens | IdCliente | D_Clientes | IdCliente | Muitos → Um | Single | ✅ |
| F_Mensagens | Data | D_Calendario | Data | Muitos → Um | Single | ✅ |
| F_KeyPhrases | IdMensagem | F_Mensagens | IdMensagem | Muitos → Um | Single | ✅ |
| F_KeyPhrases | Data | D_Calendario | Data | Muitos → Um | Single | ✅ |

> **Atenção**: marque `D_Calendario` como **Tabela de Data** (Modelagem > Marcar como Tabela de Data > Data).

## Colunas calculadas (opcionais — já vêm do M)

Nada precisa ser criado via DAX; tudo é preparado no Power Query para manter o modelo leve.

## Configurações recomendadas

- `F_Mensagens[OrdemSentimento]` → **Classificar por Coluna** de `Sentimento`.
- `D_Calendario[NomeMes]` → **Classificar por Coluna** de `Mes`.
- `D_Calendario[AnoMesNome]` → **Classificar por Coluna** de `AnoMes`.
- Ocultar colunas técnicas: `OrdemSentimento`, `Mes`, `Ano` (use só nas agregações).

## Hierarquias sugeridas

- **Tempo**: Ano → Trimestre → AnoMesNome → Data
- **Cliente**: Segmento → UF → Cliente
