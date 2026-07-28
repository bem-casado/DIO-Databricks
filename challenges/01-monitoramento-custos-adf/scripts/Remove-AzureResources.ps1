[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
param(
    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string] $SubscriptionId,

    [ValidateNotNullOrEmpty()]
    [string] $ResourceGroupName = 'rg-dio-adf-cost-dev'
)

$ErrorActionPreference = 'Stop'

if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
    throw 'Azure CLI não encontrado. Instale-o antes de usar este script.'
}

az account show --only-show-errors | Out-Null
if ($LASTEXITCODE -ne 0) {
    throw 'Nenhuma sessão Azure ativa. Execute az login antes de continuar.'
}

az account set --subscription $SubscriptionId --only-show-errors
if ($LASTEXITCODE -ne 0) {
    throw 'Não foi possível selecionar a assinatura informada.'
}

$resolvedGroup = az group show `
    --name $ResourceGroupName `
    --query name `
    --output tsv `
    --only-show-errors

if ($LASTEXITCODE -ne 0 -or $resolvedGroup -ne $ResourceGroupName) {
    throw "O grupo de recursos '$ResourceGroupName' não foi encontrado na assinatura selecionada."
}

if (-not $PSCmdlet.ShouldProcess(
    "grupo de recursos $ResourceGroupName",
    'excluir permanentemente o grupo e todos os recursos contidos nele'
)) {
    return
}

az group delete `
    --name $ResourceGroupName `
    --yes `
    --no-wait `
    --only-show-errors

if ($LASTEXITCODE -ne 0) {
    throw 'Não foi possível iniciar a remoção do grupo de recursos.'
}

Write-Host "Remoção iniciada para '$ResourceGroupName'. A operação continua em segundo plano."

