# =====================================================================
# Iniciar_Projeto.ps1
# Abre o Power BI Desktop e guia a colagem dos scripts em sequência.
# Cada ENTER copia o próximo artefato para a área de transferência.
# =====================================================================

$ErrorActionPreference = "Stop"
$raiz = $PSScriptRoot

function Copiar-Proximo($caminho, $titulo) {
    if (-not (Test-Path $caminho)) {
        Write-Host "[!] Arquivo não encontrado: $caminho" -ForegroundColor Red
        return
    }
    Get-Content -Path $caminho -Raw -Encoding UTF8 | Set-Clipboard
    Write-Host ""
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host " COPIADO: $titulo" -ForegroundColor Green
    Write-Host " ORIGEM : $caminho" -ForegroundColor DarkGray
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host " Cole no Power BI Desktop (Ctrl+V) no local indicado abaixo." -ForegroundColor Yellow
}

Clear-Host
Write-Host ""
Write-Host " +-----------------------------------------------------+" -ForegroundColor Cyan
Write-Host " |       BI DE SENTIMENTOS - ASSISTENTE DE SETUP       |" -ForegroundColor Cyan
Write-Host " +-----------------------------------------------------+" -ForegroundColor Cyan
Write-Host ""
Write-Host " Este script vai copiar cada artefato do projeto para" -ForegroundColor White
Write-Host " a sua area de transferencia, em ordem." -ForegroundColor White
Write-Host ""
Write-Host " Abra o Power BI Desktop e siga as instrucoes." -ForegroundColor White
Write-Host ""

Read-Host " [ENTER] para comecar"

# Etapa 1
Copiar-Proximo (Join-Path $raiz "PowerQuery\04_D_Clientes.pq") "D_Clientes (Power Query M)"
Write-Host ""
Write-Host " PASSO: Power BI > Pagina Inicial > Transformar Dados" -ForegroundColor Yellow
Write-Host "        > Nova Fonte > Consulta Nula" -ForegroundColor Yellow
Write-Host "        > Botao direito na consulta > Editor Avancado > Ctrl+V" -ForegroundColor Yellow
Write-Host "        > Renomeie a consulta para: D_Clientes" -ForegroundColor Yellow
Read-Host " [ENTER] para proximo"

# Etapa 2
Copiar-Proximo (Join-Path $raiz "PowerQuery\03_D_Calendario.pq") "D_Calendario"
Write-Host " PASSO: Nova Consulta Nula > Editor Avancado > Ctrl+V" -ForegroundColor Yellow
Write-Host "        Renomeie para: D_Calendario" -ForegroundColor Yellow
Read-Host " [ENTER] para proximo"

# Etapa 3
Copiar-Proximo (Join-Path $raiz "PowerQuery\02_F_Mensagens_Lexico_Fallback.pq") "F_Mensagens (lexico)"
Write-Host " PASSO: Nova Consulta Nula > Editor Avancado > Ctrl+V" -ForegroundColor Yellow
Write-Host "        Renomeie para: F_Mensagens" -ForegroundColor Yellow
Read-Host " [ENTER] para proximo"

# Etapa 4
Copiar-Proximo (Join-Path $raiz "PowerQuery\05_F_KeyPhrases.pq") "F_KeyPhrases"
Write-Host " PASSO: Nova Consulta Nula > Editor Avancado > Ctrl+V" -ForegroundColor Yellow
Write-Host "        Renomeie para: F_KeyPhrases" -ForegroundColor Yellow
Write-Host "        Clique em Fechar e Aplicar." -ForegroundColor Yellow
Read-Host " [ENTER] para proximo"

# Etapa 5
Copiar-Proximo (Join-Path $raiz "DAX\Medidas.dax") "Medidas DAX (biblioteca completa)"
Write-Host " PASSO: Crie uma tabela vazia '_Medidas' (Inserir Dados)." -ForegroundColor Yellow
Write-Host "        Crie cada medida: Nova medida > colar o bloco." -ForegroundColor Yellow
Write-Host "        Ou use Tabular Editor para colar em lote." -ForegroundColor Yellow
Read-Host " [ENTER] para proximo"

# Etapa 6
Write-Host ""
Write-Host " ETAPA FINAL: APLICAR TEMA" -ForegroundColor Green
$tema = Join-Path $raiz "Tema\Tema_Executivo_Sentimentos.json"
Write-Host " Caminho do tema: $tema" -ForegroundColor DarkGray
Write-Host ""
Write-Host " PASSO: Power BI > Exibir > Temas > Procurar Temas" -ForegroundColor Yellow
Write-Host "        Selecione o JSON acima." -ForegroundColor Yellow
Read-Host " [ENTER] para finalizar"

Write-Host ""
Write-Host " +-----------------------------------------------------+" -ForegroundColor Green
Write-Host " |   SETUP CONCLUIDO! Consulte Layout/Layout_Paginas.md|" -ForegroundColor Green
Write-Host " |   para posicionar os visuais nas 4 paginas.         |" -ForegroundColor Green
Write-Host " +-----------------------------------------------------+" -ForegroundColor Green
Write-Host ""
