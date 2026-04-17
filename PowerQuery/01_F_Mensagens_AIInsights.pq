// =====================================================================
// F_Mensagens com AI Insights (Text Analytics)
// REQUISITO: Capacidade Premium, PPU ou Embedded com AI Insights habilitado
// Aplicar em: Home > Transformar Dados > Nova Consulta (Consulta Vazia)
//            Cole este script no Editor Avançado
// =====================================================================
let
    // 1. Ajuste este caminho para a pasta onde está o CSV
    CaminhoBase = "W:\PROJETOS\Cursor\BI_sentimentos\Dados\",

    Fonte = Csv.Document(
        File.Contents(CaminhoBase & "F_Mensagens.csv"),
        [Delimiter=";", Encoding=65001, QuoteStyle=QuoteStyle.Csv]
    ),
    Cabecalho = Table.PromoteHeaders(Fonte, [PromoteAllScalars=true]),

    // 2. Tipagem
    Tipada = Table.TransformColumnTypes(Cabecalho, {
        {"IdMensagem", Int64.Type},
        {"Data", type date},
        {"IdCliente", type text},
        {"Cliente", type text},
        {"Canal", type text},
        {"Produto", type text},
        {"TextoMensagem", type text}
    }),

    // 3. Limpeza de texto (trim + normalização mínima)
    TextoLimpo = Table.AddColumn(Tipada, "TextoLimpo",
        each Text.Trim(Text.Clean([TextoMensagem] ?? "")), type text),

    // 4. AI Insights: Pontuação de Sentimento
    //    Botão: "Pontuação de Sentimento" > Texto: [TextoLimpo] > Idioma: "pt"
    //    O Power Query gera automaticamente esta chamada:
    ComSentimento = Table.AddColumn(TextoLimpo, "SentimentScore",
        each AzureML.Invoke(
            "SentimentScores",
            [text = [TextoLimpo], language = "pt"]
        ), type number),

    // 5. AI Insights: Frases-Chave (retorna lista)
    ComKeyPhrases = Table.AddColumn(ComSentimento, "KeyPhrasesList",
        each AzureML.Invoke(
            "KeyPhrases",
            [text = [TextoLimpo], language = "pt"]
        )),

    // 6. Explode a lista em string separada por vírgula (para slicer/word cloud)
    ComKeyPhrasesText = Table.AddColumn(ComKeyPhrases, "KeyPhrases",
        each Text.Combine(List.Transform([KeyPhrasesList] ?? {}, Text.From), ", "),
        type text),

    // 7. Classificação categórica
    ComClassificacao = Table.AddColumn(ComKeyPhrasesText, "Sentimento",
        each if [SentimentScore] = null then "Indefinido"
             else if [SentimentScore] < 0.33 then "Negativo"
             else if [SentimentScore] < 0.66 then "Neutro"
             else "Positivo",
        type text),

    // 8. Campo auxiliar de ordenação
    ComOrdem = Table.AddColumn(ComClassificacao, "OrdemSentimento",
        each if [Sentimento] = "Negativo" then 1
             else if [Sentimento] = "Neutro" then 2
             else if [Sentimento] = "Positivo" then 3
             else 0,
        Int64.Type),

    // 9. Remove colunas técnicas da lista (mantém só texto final)
    Final = Table.RemoveColumns(ComOrdem, {"KeyPhrasesList"})
in
    Final
