[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Medium')]
param(
    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string] $SubscriptionId,

    [ValidateNotNullOrEmpty()]
    [string] $ResourceGroupName = 'rg-dio-adf-cost-dev',

    [ValidateNotNullOrEmpty()]
    [string] $Location = 'brazilsouth',

    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[^@\s]+@[^@\s]+\.[^@\s]+$')]
    [string] $AlertEmail,

    [ValidateRange(1, 1000000)]
    [int] $MonthlyBudgetAmount = 10
)

$ErrorActionPreference = 'Stop'
$projectPath = Split-Path -Parent $PSScriptRoot
$templatePath = Join-Path $projectPath 'infra/azuredeploy.json'
$budgetStartDate = (Get-Date -Day 1).ToUniversalTime().ToString('yyyy-MM-01T00:00:00Z')

if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
    throw 'Azure CLI não encontrado. Instale-o antes de usar este script.'
}

az account show --only-show-errors | Out-Null
if ($LASTEXITCODE -ne 0) {
    throw 'Nenhuma sessão Azure ativa. Execute az login antes de continuar.'
}

if (-not $PSCmdlet.ShouldProcess(
    "assinatura $SubscriptionId",
    "criar o grupo $ResourceGroupName e implantar os recursos do desafio"
)) {
    return
}

az account set --subscription $SubscriptionId --only-show-errors
if ($LASTEXITCODE -ne 0) {
    throw 'Não foi possível selecionar a assinatura informada.'
}

az group create `
    --name $ResourceGroupName `
    --location $Location `
    --tags project=dio-adf-cost environment=dev managedBy=arm-bicep `
    --only-show-errors | Out-Null

if ($LASTEXITCODE -ne 0) {
    throw 'Falha ao criar ou atualizar o grupo de recursos.'
}

az deployment group create `
    --name 'dio-adf-cost-monitoring' `
    --resource-group $ResourceGroupName `
    --template-file $templatePath `
    --parameters `
        location=$Location `
        alertEmail=$AlertEmail `
        monthlyBudgetAmount=$MonthlyBudgetAmount `
        budgetStartDate=$budgetStartDate `
    --only-show-errors `
    --output table

if ($LASTEXITCODE -ne 0) {
    throw 'A implantação do ARM Template falhou.'
}

Write-Host 'Implantação concluída. Revise o Cost Management e confirme o e-mail do Action Group.'

