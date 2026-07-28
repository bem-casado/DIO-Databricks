[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateScript({ Test-Path -LiteralPath $_ -PathType Leaf })]
    [string] $TemplatePath,

    [Parameter(Mandatory = $true)]
    [ValidateScript({ Test-Path -LiteralPath $_ -PathType Leaf })]
    [string] $ParametersPath,

    [switch] $AllowExampleValues
)

$ErrorActionPreference = 'Stop'

function Read-JsonFile {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Path
    )

    try {
        return Get-Content -LiteralPath $Path -Raw | ConvertFrom-Json
    }
    catch {
        throw "JSON inválido em '$Path': $($_.Exception.Message)"
    }
}

function Test-JsonProperty {
    param(
        [Parameter(Mandatory = $true)]
        [object] $InputObject,

        [Parameter(Mandatory = $true)]
        [string] $Name
    )

    return $null -ne $InputObject.PSObject.Properties[$Name]
}

$template = Read-JsonFile -Path $TemplatePath
$parameters = Read-JsonFile -Path $ParametersPath

if (-not (Test-JsonProperty -InputObject $template -Name '$schema')) {
    throw 'O ARM Template não contém $schema.'
}

if ($template.contentVersion -ne '1.0.0.0') {
    throw 'contentVersion deve ser 1.0.0.0.'
}

$requiredParameters = @(
    'location',
    'projectName',
    'environment',
    'monthlyBudgetAmount',
    'budgetStartDate',
    'alertEmail',
    'tags'
)

foreach ($parameterName in $requiredParameters) {
    if (-not (Test-JsonProperty -InputObject $template.parameters -Name $parameterName)) {
        throw "Parâmetro obrigatório ausente no template: $parameterName"
    }

    if (-not (Test-JsonProperty -InputObject $parameters.parameters -Name $parameterName)) {
        throw "Valor ausente no arquivo de parâmetros: $parameterName"
    }
}

$requiredResourceTypes = @(
    'Microsoft.DataFactory/factories',
    'Microsoft.OperationalInsights/workspaces',
    'Microsoft.Insights/actionGroups',
    'Microsoft.Insights/diagnosticSettings',
    'Microsoft.Insights/metricAlerts',
    'Microsoft.Consumption/budgets'
)

$resourceTypes = @($template.resources | ForEach-Object { $_.type })
foreach ($resourceType in $requiredResourceTypes) {
    if ($resourceType -notin $resourceTypes) {
        throw "Recurso obrigatório ausente: $resourceType"
    }
}

$budget = $template.resources |
    Where-Object { $_.type -eq 'Microsoft.Consumption/budgets' } |
    Select-Object -First 1

$requiredNotifications = @(
    'actual80Percent',
    'actual100Percent',
    'forecast100Percent'
)

foreach ($notificationName in $requiredNotifications) {
    if (-not (Test-JsonProperty -InputObject $budget.properties.notifications -Name $notificationName)) {
        throw "Notificação de orçamento ausente: $notificationName"
    }
}

$email = $parameters.parameters.alertEmail.value
if (-not $AllowExampleValues -and $email -match '@example\.com$') {
    throw 'Substitua o e-mail de exemplo ou execute o teste com -AllowExampleValues.'
}

$budgetStartDate = $parameters.parameters.budgetStartDate.value
$parsedDate = [datetime]::MinValue
if (-not [datetime]::TryParse($budgetStartDate, [ref] $parsedDate)) {
    throw 'budgetStartDate não contém uma data ISO 8601 válida.'
}

Write-Host 'ARM Template válido para o escopo estrutural deste projeto.'
Write-Host "Recursos encontrados: $($resourceTypes.Count)"
Write-Host "Notificações de orçamento: $($requiredNotifications.Count)"
