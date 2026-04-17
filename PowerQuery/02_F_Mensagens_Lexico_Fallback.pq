// =====================================================================
// F_Mensagens - FALLBACK LÉXICO (funciona em QUALQUER licença Power BI)
// Usa léxicos de palavras PT-BR positivas/negativas + intensificadores/negação
// Retorna Score normalizado [0,1] compatível com a regra:
//   <0.33 = Negativo | 0.33-0.66 = Neutro | >=0.66 = Positivo
// =====================================================================
let
    CaminhoBase = "W:\PROJETOS\Cursor\BI_sentimentos\Dados\",

    // ---------- LÉXICOS ----------
    PalavrasPositivas = {
        "excelente","ótimo","otimo","bom","boa","adoro","adorei","amei","amo",
        "recomendo","satisfeita","satisfeito","feliz","fantástico","fantastico",
        "maravilhoso","perfeito","perfeita","rápido","rapido","rápida","rapida",
        "fácil","facil","gostei","gosto","parabéns","parabens","obrigada",
        "obrigado","agradável","agradavel","eficiente","prestativa","prestativo",
        "educada","educado","intuitiva","intuitivo","útil","util","nota 10",
        "superou","qualidade","funcional","resolvido","resolveram","resolveu",
        "elogiar","elogio","ágil","agil","atenciosa","atencioso","cumpre",
        "melhor","incrível","incrivel","sensacional","top","show","legal"
    },

    PalavrasNegativas = {
        "péssimo","pessimo","ruim","horrível","horrivel","terrível","terrivel",
        "cancelar","cancelei","frustrante","frustrado","inaceitável","inaceitavel",
        "demora","demorou","atrasou","atraso","grosseiro","grosseira","trava",
        "inutilizável","inutilizavel","errada","errado","erro","problema",
        "problemas","sem solução","sem solucao","reclamar","reclamação","reclamacao",
        "absurda","absurdo","piorou","caiu","multa","quebrado","cansei",
        "divergente","indevidamente","procon","advogado","fraco","decepção",
        "decepcao","pior","lento","lenta","falha","falhou","bug","bugado",
        "insatisfeito","insatisfeita","nunca mais","não indicar","nao indicar",
        "caro","cara","esperava mais","médio","medio","regular","nada de especial"
    },

    Intensificadores = {"muito","muita","super","bastante","extremamente","totalmente"},
    Negadores = {"não","nao","nunca","nenhum","nenhuma","jamais","sem"},

    // ---------- CARGA ----------
    Fonte = Csv.Document(
        File.Contents(CaminhoBase & "F_Mensagens.csv"),
        [Delimiter=";", Encoding=65001, QuoteStyle=QuoteStyle.Csv]
    ),
    Cabecalho = Table.PromoteHeaders(Fonte, [PromoteAllScalars=true]),

    Tipada = Table.TransformColumnTypes(Cabecalho, {
        {"IdMensagem", Int64.Type},
        {"Data", type date},
        {"IdCliente", type text},
        {"Cliente", type text},
        {"Canal", type text},
        {"Produto", type text},
        {"TextoMensagem", type text}
    }),

    // ---------- NORMALIZAÇÃO ----------
    ComNormalizado = Table.AddColumn(Tipada, "TextoNormalizado",
        each Text.Lower(Text.Trim(Text.Clean([TextoMensagem] ?? ""))),
        type text),

    // ---------- TOKENIZAÇÃO ----------
    ComTokens = Table.AddColumn(ComNormalizado, "Tokens",
        each List.Select(
            Text.SplitAny([TextoNormalizado], " ,.;:!?""()[]{}-"),
            each Text.Length(_) > 0
        )
    ),

    // ---------- FUNÇÃO DE SCORING ----------
    fnScore = (tokens as list) as number =>
        let
            n = List.Count(tokens),
            indices = List.Numbers(0, n),
            pontos = List.Transform(indices, (i) =>
                let
                    palavra = tokens{i},
                    anterior = if i > 0 then tokens{i-1} else "",
                    anterior2 = if i > 1 then tokens{i-2} else "",
                    ehNegada = List.Contains(Negadores, anterior)
                            or List.Contains(Negadores, anterior2),
                    ehIntensificada = List.Contains(Intensificadores, anterior),
                    ehPositiva = List.Contains(PalavrasPositivas, palavra),
                    ehNegativa = List.Contains(PalavrasNegativas, palavra),
                    valorBase = if ehPositiva then 1
                               else if ehNegativa then -1
                               else 0,
                    valorIntensificado = valorBase * (if ehIntensificada then 1.5 else 1),
                    valorFinal = valorIntensificado * (if ehNegada then -1 else 1)
                in valorFinal
            ),
            total = List.Sum(pontos),
            totalPalavrasAvaliadas = List.Count(List.Select(pontos, each _ <> 0)),
            scoreBruto = if totalPalavrasAvaliadas = 0 then 0
                        else total / totalPalavrasAvaliadas,
            // Normaliza de [-1.5, 1.5] para [0, 1]
            scoreNormalizado = Number.Round((scoreBruto + 1.5) / 3, 3),
            scoreLimitado = List.Max({0, List.Min({1, scoreNormalizado})})
        in scoreLimitado,

    ComScore = Table.AddColumn(ComTokens, "SentimentScore",
        each fnScore([Tokens]), type number),

    // ---------- EXTRAÇÃO DE FRASES-CHAVE (léxico + substantivos significativos) ----------
    fnKeyPhrases = (tokens as list) as text =>
        let
            stopwords = {"a","o","as","os","de","da","do","das","dos","em","no","na",
                        "nos","nas","e","é","um","uma","para","por","com","sem","que",
                        "se","meu","minha","seu","sua","eu","você","voce","me","te",
                        "ser","estar","foi","são","sao","mais","mas","também","tambem",
                        "já","ja","só","so","muito","muita","bem","aqui","ali","isso",
                        "isto","aquilo","este","esta","esse","essa","não","nao","sim"},
            significativas = List.Select(tokens, each
                Text.Length(_) > 3
                and not List.Contains(stopwords, _)
                and (List.Contains(PalavrasPositivas, _)
                    or List.Contains(PalavrasNegativas, _)
                    or Text.Length(_) > 5)
            ),
            unicas = List.Distinct(significativas),
            top5 = List.FirstN(unicas, 5)
        in Text.Combine(top5, ", "),

    ComKeyPhrases = Table.AddColumn(ComScore, "KeyPhrases",
        each fnKeyPhrases([Tokens]), type text),

    // ---------- CLASSIFICAÇÃO ----------
    ComClassificacao = Table.AddColumn(ComKeyPhrases, "Sentimento",
        each if [SentimentScore] < 0.33 then "Negativo"
             else if [SentimentScore] < 0.66 then "Neutro"
             else "Positivo",
        type text),

    ComOrdem = Table.AddColumn(ComClassificacao, "OrdemSentimento",
        each if [Sentimento] = "Negativo" then 1
             else if [Sentimento] = "Neutro" then 2
             else 3,
        Int64.Type),

    // ---------- CAMPOS DE CALENDÁRIO AUXILIARES ----------
    ComAno = Table.AddColumn(ComOrdem, "Ano", each Date.Year([Data]), Int64.Type),
    ComMes = Table.AddColumn(ComAno, "Mes", each Date.Month([Data]), Int64.Type),
    ComAnoMes = Table.AddColumn(ComMes, "AnoMes",
        each Text.From(Date.Year([Data])) & "-" & Text.PadStart(Text.From(Date.Month([Data])),2,"0"),
        type text),

    // ---------- LIMPEZA FINAL ----------
    Final = Table.RemoveColumns(ComAnoMes, {"TextoNormalizado","Tokens"})
in
    Final
