# Monitoramento de custos no Azure Data Factory

Implementação de referência para o desafio **Criando um Monitoramento de Custos no Data Factory**, da formação Microsoft Azure Databricks da DIO.

## Transparência da execução

> Este projeto não foi implantado em uma assinatura Azure. A infraestrutura foi modelada como código e validada estaticamente. Os valores de orçamento são exemplos e não representam custos reais.

O Azure Data Factory exige uma assinatura ativa para criação e execução. Por isso, este repositório diferencia explicitamente:

- **implementado:** arquitetura, ARM Template, Bicep, orçamento, notificações, alerta de falha, diagnóstico, scripts e validação offline;
- **não executado:** provisionamento no Portal Azure, execução de pipelines, geração de consumo e recebimento de notificações reais.

## Objetivo

Preparar uma base reproduzível para:

1. provisionar um Azure Data Factory;
2. centralizar logs no Log Analytics;
3. alertar quando houver falha em pipelines;
4. acompanhar o custo mensal do grupo de recursos;
5. notificar o responsável ao atingir limites do orçamento;
6. permitir implantação e remoção controladas por linha de comando.

## Arquitetura

```mermaid
flowchart LR
    GitHub["GitHub<br/>ARM, Bicep e CI"] --> Validation["Validação offline<br/>JSON + Bicep linter"]
    Validation -. "pronto para implantação" .-> ARM["Azure Resource Manager"]

    subgraph RG["Grupo de recursos do projeto"]
        ADF["Azure Data Factory"]
        Logs["Log Analytics"]
        Action["Action Group"]
        Metric["Alerta de falha<br/>PipelineFailedRuns"]
        Budget["Cost Management<br/>orçamento mensal"]
    end

    ARM --> ADF
    ARM --> Logs
    ARM --> Action
    ARM --> Metric
    ARM --> Budget
    ADF -->|"logs e métricas"| Logs
    ADF -->|"falhas"| Metric
    Metric --> Action
    Budget -->|"80%, 100% e previsão"| Email["E-mail do responsável"]
    Action --> Email
```

Detalhes e decisões estão em [docs/arquitetura.md](docs/arquitetura.md).

## Recursos declarados

| Recurso | Finalidade |
| --- | --- |
| Azure Data Factory V2 | Orquestração de pipelines |
| Log Analytics Workspace | Centralização dos logs de pipelines, atividades e gatilhos |
| Diagnostic Settings | Envio de logs e métricas do Data Factory ao workspace |
| Azure Monitor Action Group | Canal de notificação operacional |
| Metric Alert | Alerta quando `PipelineFailedRuns` for maior que zero |
| Cost Management Budget | Orçamento mensal do grupo de recursos |

O orçamento dispara notificações em três situações:

- 80% do valor mensal consumido;
- 100% do valor mensal consumido;
- previsão de atingir 100% do orçamento.

## Organização e nomenclatura

| Componente | Padrão |
| --- | --- |
| Grupo de recursos | `rg-dio-adf-cost-dev` |
| Data Factory | `adf-dio-adf-cost-dev-<sufixo>` |
| Log Analytics | `log-dio-adf-cost-dev-<sufixo>` |
| Action Group | `ag-dio-adf-cost-dev` |
| Orçamento | `budget-dio-adf-cost-dev` |

O sufixo do Data Factory e do Log Analytics é calculado com `uniqueString`, evitando colisões de nomes.

## Estrutura

```text
01-monitoramento-custos-adf/
├── docs/
│   ├── arquitetura.md
│   ├── estrategia-finops.md
│   └── validacao-offline.md
├── infra/
│   ├── azuredeploy.json
│   ├── bicepconfig.json
│   ├── main.bicep
│   └── parameters.example.json
├── scripts/
│   ├── Deploy-AzureResources.ps1
│   └── Remove-AzureResources.ps1
└── tests/
    └── Test-ArmTemplate.ps1
```

## Validar sem conta Azure

No PowerShell 7:

```powershell
./tests/Test-ArmTemplate.ps1 `
  -TemplatePath ./infra/azuredeploy.json `
  -ParametersPath ./infra/parameters.example.json `
  -AllowExampleValues
```

O GitHub Actions também analisa o ARM Template e compila o Bicep sem autenticar em uma assinatura. Consulte [docs/validacao-offline.md](docs/validacao-offline.md) para entender o alcance dessa validação.

## Implantação opcional

Somente para quem possuir uma assinatura Azure e decidir reproduzir o projeto:

```powershell
./scripts/Deploy-AzureResources.ps1 `
  -SubscriptionId "<subscription-id>" `
  -AlertEmail "responsavel@example.com" `
  -MonthlyBudgetAmount 10
```

O script solicita confirmação antes de criar recursos. Para apenas visualizar as operações:

```powershell
./scripts/Deploy-AzureResources.ps1 `
  -SubscriptionId "<subscription-id>" `
  -AlertEmail "responsavel@example.com" `
  -WhatIf
```

Antes de implantar, consulte a página oficial de preços e substitua o orçamento de exemplo por um limite adequado.

## Remoção opcional

```powershell
./scripts/Remove-AzureResources.ps1 `
  -SubscriptionId "<subscription-id>" `
  -ResourceGroupName "rg-dio-adf-cost-dev"
```

A remoção do grupo de recursos é destrutiva e exige confirmação explícita.

## Matriz de evidências

| Tema do desafio | Evidência no repositório |
| --- | --- |
| Assinatura e grupo de recursos | Script de implantação e documentação de arquitetura |
| Boas práticas de nomenclatura | Tabela de nomes, variáveis do ARM e Bicep |
| Data Factory | `infra/main.bicep` e `infra/azuredeploy.json` |
| Métricas e alertas | Metric Alert, Action Group e Diagnostic Settings |
| Monitoramento de custos | Budget e estratégia FinOps |
| ARM Templates | Template JSON versionado |
| Azure Cloud Shell/CLI | Scripts reproduzíveis com Azure CLI |
| Dashboard | Especificação dos painéis recomendados em `docs/estrategia-finops.md` |
| Evidência de execução | Não apresentada, pois não houve implantação |

## Referências oficiais

- [Criar um Azure Data Factory com Azure CLI](https://learn.microsoft.com/azure/data-factory/quickstart-create-data-factory-azure-cli)
- [Planejar e gerenciar custos do Azure Data Factory](https://learn.microsoft.com/azure/data-factory/plan-manage-costs)
- [ARM Template Test Toolkit](https://learn.microsoft.com/azure/azure-resource-manager/templates/test-toolkit)
- [Bicep linter](https://learn.microsoft.com/azure/azure-resource-manager/bicep/linter)
