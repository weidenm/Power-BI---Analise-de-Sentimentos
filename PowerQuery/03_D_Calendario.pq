// =====================================================================
// D_Calendario - Dimensão de data robusta em português
// =====================================================================
let
    DataInicial = #date(2026, 1, 1),
    DataFinal   = #date(2026, 12, 31),
    Dias = Duration.Days(DataFinal - DataInicial) + 1,
    ListaDatas = List.Dates(DataInicial, Dias, #duration(1,0,0,0)),
    Tabela = Table.FromList(ListaDatas, Splitter.SplitByNothing(), {"Data"}),
    Tipada = Table.TransformColumnTypes(Tabela, {{"Data", type date}}),

    ComAno = Table.AddColumn(Tipada, "Ano", each Date.Year([Data]), Int64.Type),
    ComMes = Table.AddColumn(ComAno, "Mes", each Date.Month([Data]), Int64.Type),
    ComNomeMes = Table.AddColumn(ComMes, "NomeMes", each Date.ToText([Data], "MMMM", "pt-BR"), type text),
    ComAnoMes = Table.AddColumn(ComNomeMes, "AnoMes",
        each Text.From(Date.Year([Data])) & "-" & Text.PadStart(Text.From(Date.Month([Data])),2,"0"),
        type text),
    ComAnoMesNome = Table.AddColumn(ComAnoMes, "AnoMesNome",
        each Date.ToText([Data], "MMM/yyyy", "pt-BR"), type text),
    ComTrimestre = Table.AddColumn(ComAnoMesNome, "Trimestre",
        each "T" & Text.From(Date.QuarterOfYear([Data])), type text),
    ComDiaSemana = Table.AddColumn(ComTrimestre, "DiaSemana",
        each Date.ToText([Data], "dddd", "pt-BR"), type text),
    ComDiaSemanaNum = Table.AddColumn(ComDiaSemana, "DiaSemanaNum",
        each Date.DayOfWeek([Data], Day.Monday) + 1, Int64.Type),
    ComDia = Table.AddColumn(ComDiaSemanaNum, "Dia", each Date.Day([Data]), Int64.Type),
    ComSemanaAno = Table.AddColumn(ComDia, "SemanaAno",
        each Date.WeekOfYear([Data]), Int64.Type)
in
    ComSemanaAno
