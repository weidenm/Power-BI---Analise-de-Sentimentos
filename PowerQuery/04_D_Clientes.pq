// =====================================================================
// D_Clientes - Dimensão de clientes
// =====================================================================
let
    CaminhoBase = "W:\PROJETOS\Cursor\BI_sentimentos\Dados\",
    Fonte = Csv.Document(
        File.Contents(CaminhoBase & "D_Clientes.csv"),
        [Delimiter=";", Encoding=65001, QuoteStyle=QuoteStyle.Csv]
    ),
    Cabecalho = Table.PromoteHeaders(Fonte, [PromoteAllScalars=true]),
    Tipada = Table.TransformColumnTypes(Cabecalho, {
        {"IdCliente", type text},
        {"Cliente", type text},
        {"Segmento", type text},
        {"UF", type text},
        {"DataCadastro", type date}
    })
in
    Tipada
