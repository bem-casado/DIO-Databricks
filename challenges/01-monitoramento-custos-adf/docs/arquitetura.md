# Arquitetura e decisões

## Escopo

A solução concentra todos os componentes no mesmo grupo de recursos. Isso simplifica:

- segregação dos custos do laboratório;
- aplicação de tags;
- visualização no Cost Management;
- remoção integral do ambiente ao final do exercício.

## Componentes

### Azure Data Factory

O Data Factory V2 é criado com identidade gerenciada de sistema. A identidade permite uma evolução posterior para conexões sem credenciais estáticas.

O template não cria pipelines ou fontes de dados. Essa escolha mantém o projeto focado em governança, observabilidade e custos, que são o objetivo deste desafio.

### Log Analytics e diagnóstico

As configurações de diagnóstico enviam:

- execuções de pipelines;
- execuções de atividades;
- execuções de gatilhos;
- métricas agregadas.

A retenção do workspace está configurada em 30 dias para um ambiente educacional. Em produção, o período deve seguir requisitos de auditoria, segurança e custo.

### Alertas operacionais

O alerta de métrica observa `PipelineFailedRuns`. Quando o total for maior que zero na janela de cinco minutos, o Action Group envia uma mensagem ao e-mail parametrizado.

Esse alerta é operacional. Ele não substitui os avisos financeiros do orçamento.

### Orçamento

O orçamento é aplicado ao grupo de recursos inteiro. Assim, qualquer recurso adicional criado no mesmo escopo também participa do limite.

As notificações foram separadas em:

- consumo real de 80%;
- consumo real de 100%;
- previsão de 100%.

## Limites da validação offline

A compilação do Bicep e a análise estrutural do ARM Template detectam erros de sintaxe, parâmetros ausentes e componentes obrigatórios. Elas não verificam:

- permissões RBAC;
- disponibilidade regional;
- registro de provedores;
- envio efetivo de e-mails;
- geração real das métricas;
- custo final do serviço.

Esses pontos dependem de uma assinatura e só podem ser comprovados por uma implantação.

