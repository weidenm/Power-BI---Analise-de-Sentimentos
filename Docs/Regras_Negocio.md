# Regras de Negócio — BI de Sentimentos

## 1. Classificação de sentimento

Score é normalizado em `[0, 1]`:

| Faixa | Categoria | Ação sugerida |
|---|---|---|
| `< 0.33` | **Negativo** | Disparar alerta ao time de CX; reabrir ticket se fechado |
| `0.33 ≤ x < 0.66` | **Neutro** | Monitorar; candidato a pesquisa NPS de follow-up |
| `≥ 0.66` | **Positivo** | Incluir em pool de depoimentos; oportunidade de upsell |

## 2. Cliente Crítico

Flag acionada quando **ambas** condições são verdadeiras:

- `% Negativo ≥ 50%` (metade ou mais das mensagens foram negativas)
- `Qtde Mensagens ≥ 2` (evita falsos positivos de cliente com 1 mensagem)

Implementado em `[Flag Cliente Crítico]`.

## 3. Key Phrases (frases-chave)

- Mínimo 3 caracteres após limpeza
- Máximo 5 frases por mensagem (para não poluir o word cloud)
- Remove stopwords e tokens puramente numéricos
- No fallback léxico: prioriza palavras de sentimento (do léxico) + tokens > 5 caracteres

## 4. SLA de dados

| Indicador | Meta |
|---|---|
| Atualização do dataset | Diária (às 06:00) |
| Latência máxima CSV→Dashboard | 15 min |
| Cobertura de scoring | 100% (fallback léxico garante) |
| Precisão target (vs. amostra rotulada) | ≥ 75% (léxico) / ≥ 88% (Text Analytics) |

## 5. Canais suportados

`Email`, `Chat`, `WhatsApp`, `Telefone` (transcrição texto).

Novos canais basta incluir no CSV — o modelo propaga automaticamente.

## 6. Produtos (exemplo)

`Plano Básico`, `Plano Premium`, `Plano Empresarial`. Pode virar dimensão `D_Produto` quando houver atributos (preço, categoria, SKU).

## 7. Privacidade / LGPD

- `TextoMensagem` contém PII (nome, telefone potencialmente) → mascarar antes de publicar em workspace com acesso amplo.
- Exemplo de máscara Power Query:
  ```m
  Text.ReplaceEach = (texto as text) as text =>
      let
          mail = Text.Replace(texto, ".*@.*", "[email]"),
          tel = Text.Replace(mail, "\d{10,11}", "[telefone]")
      in tel
  ```
- RLS recomendado por `Segmento` ou `UF` para gestores regionais.
