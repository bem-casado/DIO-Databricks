# Estratégia de FinOps

## Escopo de custos

O orçamento acompanha o grupo de recursos completo, e não apenas o Data Factory. Essa abordagem evita que recursos auxiliares fiquem fora da análise.

As tags mínimas são:

| Tag | Uso |
| --- | --- |
| `environment` | Separar desenvolvimento, teste e produção |
| `project` | Agrupar os recursos do desafio |
| `owner` | Identificar a responsabilidade |
| `managedBy` | Indicar que a origem é infraestrutura como código |

## Limites e ações

| Condição | Interpretação | Ação recomendada |
| --- | --- | --- |
| Real ≥ 80% | Orçamento próximo do limite | Revisar execuções, frequência de gatilhos e retenção |
| Real ≥ 100% | Limite mensal atingido | Suspender cargas não essenciais e investigar |
| Previsto ≥ 100% | Tendência de estouro | Ajustar a operação antes do fechamento do mês |

O orçamento não interrompe recursos automaticamente. Ele informa e permite que o responsável tome uma decisão consciente.

## Dashboard recomendado

Em uma implantação real, o dashboard deve reunir:

1. custo acumulado no mês do grupo de recursos;
2. previsão para o fechamento do mês;
3. custo por serviço;
4. execuções de pipeline com sucesso e falha;
5. duração das execuções;
6. volume de atividades e gatilhos.

## Runbook de investigação

Ao receber um alerta:

1. confirmar se o alerta é operacional ou financeiro;
2. identificar o recurso, pipeline ou atividade relacionado;
3. comparar o período com a linha de base;
4. procurar aumento de frequência, volume ou duração;
5. pausar apenas cargas não críticas;
6. registrar a causa e a ação tomada;
7. revisar o orçamento somente quando houver justificativa de negócio.

## Boas práticas

- Evitar o modo de depuração ativo sem necessidade.
- Desabilitar gatilhos durante períodos de manutenção.
- Configurar retenção de logs proporcional ao requisito.
- Remover o grupo de recursos ao final de laboratórios temporários.
- Não usar o orçamento como substituto de alertas operacionais.
- Revisar preços e limites antes de cada implantação.

