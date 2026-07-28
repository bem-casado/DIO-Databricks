targetScope = 'resourceGroup'

@description('Região dos recursos.')
param location string = resourceGroup().location

@description('Nome curto do projeto, usado na nomenclatura dos recursos.')
@minLength(3)
@maxLength(20)
param projectName string = 'dio-adf-cost'

@description('Ambiente lógico.')
@allowed([
  'dev'
  'test'
  'prod'
])
param environment string = 'dev'

@description('Valor do orçamento mensal na moeda da assinatura.')
@minValue(1)
param monthlyBudgetAmount int = 10

@description('Primeiro dia do mês no formato ISO 8601, por exemplo 2026-07-01T00:00:00Z.')
param budgetStartDate string

@description('E-mail que recebe os alertas operacionais e financeiros.')
param alertEmail string

@description('Tags adicionais aplicadas aos recursos compatíveis.')
param tags object = {
  owner: 'student'
  managedBy: 'arm-bicep'
}

var suffix = uniqueString(resourceGroup().id, projectName, environment)
var factoryName = 'adf-${projectName}-${environment}-${suffix}'
var logAnalyticsName = 'log-${projectName}-${environment}-${suffix}'
var actionGroupName = 'ag-${projectName}-${environment}'
var budgetName = 'budget-${projectName}-${environment}'
var commonTags = union(tags, {
  environment: environment
  project: projectName
})

resource dataFactory 'Microsoft.DataFactory/factories@2018-06-01' = {
  name: factoryName
  location: location
  identity: {
    type: 'SystemAssigned'
  }
  tags: commonTags
  properties: {
    publicNetworkAccess: 'Enabled'
  }
}

resource logAnalytics 'Microsoft.OperationalInsights/workspaces@2022-10-01' = {
  name: logAnalyticsName
  location: location
  tags: commonTags
  properties: {
    retentionInDays: 30
    sku: {
      name: 'PerGB2018'
    }
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource actionGroup 'Microsoft.Insights/actionGroups@2023-01-01' = {
  name: actionGroupName
  location: 'global'
  tags: commonTags
  properties: {
    groupShortName: 'adf${environment}'
    enabled: true
    emailReceivers: [
      {
        name: 'Responsavel pelo projeto'
        emailAddress: alertEmail
        useCommonAlertSchema: true
      }
    ]
  }
}

resource diagnosticSettings 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  name: 'send-to-log-analytics'
  scope: dataFactory
  properties: {
    workspaceId: logAnalytics.id
    logs: [
      {
        category: 'PipelineRuns'
        enabled: true
      }
      {
        category: 'ActivityRuns'
        enabled: true
      }
      {
        category: 'TriggerRuns'
        enabled: true
      }
    ]
    metrics: [
      {
        category: 'AllMetrics'
        enabled: true
      }
    ]
  }
}

resource failedPipelineAlert 'Microsoft.Insights/metricAlerts@2018-03-01' = {
  name: 'alert-${factoryName}-pipeline-failed'
  location: 'global'
  tags: commonTags
  properties: {
    description: 'Notifica quando uma execução de pipeline do Data Factory falha.'
    severity: 2
    enabled: true
    scopes: [
      dataFactory.id
    ]
    evaluationFrequency: 'PT5M'
    windowSize: 'PT5M'
    criteria: {
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
      allOf: [
        {
          criterionType: 'StaticThresholdCriterion'
          name: 'FailedPipelineRuns'
          metricName: 'PipelineFailedRuns'
          metricNamespace: 'Microsoft.DataFactory/factories'
          operator: 'GreaterThan'
          threshold: 0
          timeAggregation: 'Total'
          skipMetricValidation: false
        }
      ]
    }
    autoMitigate: true
    actions: [
      {
        actionGroupId: actionGroup.id
      }
    ]
  }
}

resource monthlyBudget 'Microsoft.Consumption/budgets@2023-05-01' = {
  name: budgetName
  properties: {
    amount: monthlyBudgetAmount
    category: 'Cost'
    timeGrain: 'Monthly'
    timePeriod: {
      startDate: budgetStartDate
      endDate: '2035-12-31T00:00:00Z'
    }
    notifications: {
      actual80Percent: {
        enabled: true
        operator: 'GreaterThanOrEqualTo'
        threshold: 80
        thresholdType: 'Actual'
        contactEmails: [
          alertEmail
        ]
        contactRoles: [
          'Owner'
        ]
      }
      actual100Percent: {
        enabled: true
        operator: 'GreaterThanOrEqualTo'
        threshold: 100
        thresholdType: 'Actual'
        contactEmails: [
          alertEmail
        ]
        contactRoles: [
          'Owner'
        ]
      }
      forecast100Percent: {
        enabled: true
        operator: 'GreaterThanOrEqualTo'
        threshold: 100
        thresholdType: 'Forecasted'
        contactEmails: [
          alertEmail
        ]
        contactRoles: [
          'Owner'
        ]
      }
    }
  }
}

output dataFactoryName string = dataFactory.name
output dataFactoryResourceId string = dataFactory.id
output logAnalyticsWorkspaceName string = logAnalytics.name
output budgetResourceId string = monthlyBudget.id

