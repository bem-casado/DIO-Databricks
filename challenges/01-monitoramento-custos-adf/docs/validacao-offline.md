# Validação offline

## O que é validado

O script `tests/Test-ArmTemplate.ps1`:

- interpreta o template e o arquivo de parâmetros como JSON;
- confirma a presença do schema e da versão de conteúdo;
- verifica os recursos mínimos esperados;
- valida os parâmetros obrigatórios;
- impede o uso do e-mail de exemplo como se fosse configuração real;
- confirma a existência das três notificações do orçamento.

O workflow do GitHub Actions também:

- executa o linter do Bicep;
- compila `main.bicep` em um ARM Template;
- não executa `az login`;
- não cria recursos.

## Execução

```powershell
./tests/Test-ArmTemplate.ps1 `
  -TemplatePath ./infra/azuredeploy.json `
  -ParametersPath ./infra/parameters.example.json `
  -AllowExampleValues
```

O parâmetro `-AllowExampleValues` é usado apenas porque o arquivo versionado contém um e-mail propositalmente fictício.

## ARM Template Test Toolkit

Quem já possuir o ARM-TTK pode executar uma validação adicional:

```powershell
Import-Module ./arm-ttk/arm-ttk.psd1
Test-AzTemplate -TemplatePath ./infra
```

O ARM-TTK avalia boas práticas. Ele não implanta recursos nem substitui uma validação de pré-voo conectada ao Azure.

## O que não é evidência de execução

Uma validação estática bem-sucedida não comprova:

- implantação;
- geração de custos;
- disparo de alerta;
- recebimento de e-mail;
- funcionamento de um pipeline.

Por esse motivo, este projeto não apresenta essas ações como realizadas.

