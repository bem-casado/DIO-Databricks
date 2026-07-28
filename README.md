# DIO — Azure Databricks e Data Engineering

Repositório de desafios práticos da formação **Microsoft Azure Databricks** da DIO.

## Projetos

| Projeto | Tema | Status |
| --- | --- | --- |
| [Monitoramento de custos no Azure Data Factory](challenges/01-monitoramento-custos-adf/README.md) | Azure Data Factory, Azure Monitor, Cost Management e ARM/Bicep | Implementação de referência validável sem assinatura Azure |

## Sobre a forma de entrega

O primeiro desafio foi desenvolvido como uma implementação de referência reproduzível. A infraestrutura, os alertas e o orçamento estão declarados como código e podem ser validados sem criar recursos.

Como não houve implantação em uma assinatura Azure:

- não são apresentados prints do Portal Azure como se fossem evidências reais;
- não são informados custos medidos ou execuções que não aconteceram;
- os valores de orçamento são exemplos parametrizáveis;
- os comandos de implantação ficam disponíveis para reprodução futura.

Essa separação permite demonstrar arquitetura, automação e práticas de FinOps sem confundir validação estática com execução em nuvem.

## Referências

- [Formação Microsoft Azure Databricks — DIO](https://www.dio.me/en/curso-microsoft-azure-databricks)
- [Azure Data Factory — documentação](https://learn.microsoft.com/azure/data-factory/)
- [Azure Resource Manager — visão geral de templates](https://learn.microsoft.com/azure/azure-resource-manager/templates/overview)

