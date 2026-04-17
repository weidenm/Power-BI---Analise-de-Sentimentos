// =====================================================================
// F_KeyPhrases - Tabela explodida de frases-chave (1 linha por frase)
// Base para Word Cloud, Top Frases e slicer textual
// Depende de F_Mensagens já carregada com coluna KeyPhrases
// =====================================================================
let
    Fonte = F_Mensagens,
    SomenteComFrases = Table.SelectRows(Fonte,
        each [KeyPhrases] <> null and Text.Length([KeyPhrases]) > 0),
    SelecaoColunas = Table.SelectColumns(SomenteComFrases, {
        "IdMensagem","Data","IdCliente","Canal","Produto",
        "Sentimento","SentimentScore","KeyPhrases"
    }),
    ListaFrases = Table.TransformColumns(SelecaoColunas, {
        {"KeyPhrases", each Text.Split(_, ", "), type list}
    }),
    Expandida = Table.ExpandListColumn(ListaFrases, "KeyPhrases"),
    Renomeada = Table.RenameColumns(Expandida, {{"KeyPhrases","Frase"}}),
    FraseLimpa = Table.TransformColumns(Renomeada, {
        {"Frase", each Text.Trim(Text.Lower(_ ?? "")), type text}
    }),
    SemVazias = Table.SelectRows(FraseLimpa,
        each [Frase] <> null and Text.Length([Frase]) > 2)
in
    SemVazias
