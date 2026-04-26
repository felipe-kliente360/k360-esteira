---
description: Setup inicial: ferramentas → Git → GitHub → orgs → secrets → retrieve → MCP
allowed-tools: Bash, Read, Write, Edit
---
# Setup Completo — Configuração Inicial do Projeto

Orquestra todos os comandos de setup na ordem correta.
Executa um por um, aguardando confirmação antes de avançar.

Uso: /project:run/setup-completo

## Instruções de orquestração

Execute os comandos abaixo na ordem exata, aguardando
confirmação do usuário antes de avançar para o próximo.
Se qualquer etapa falhar, pare e informe o erro.

## Sequência de execução

### Etapa 1 de 7 — Ferramentas do Mac
Informa: "Etapa 1/7 — Verificando e instalando ferramentas..."
Execute: /project:setup/tools
Aguarda confirmação antes de continuar.

### Etapa 2 de 7 — Configuração do Git
Informa: "Etapa 2/7 — Configurando Git..."
Execute: /project:setup/git
Aguarda confirmação antes de continuar.

### Etapa 3 de 7 — Repositório GitHub
Informa: "Etapa 3/7 — Criando repositório e branches no GitHub..."
Execute: /project:setup/github
Aguarda confirmação antes de continuar.

### Etapa 4 de 7 — Orgs Salesforce
Informa: "Etapa 4/7 — Autenticando orgs Salesforce..."
Execute: /project:setup/salesforce
Aguarda confirmação antes de continuar.

### Etapa 5 de 7 — Secrets CI/CD
Informa: "Etapa 5/7 — Configurando secrets no GitHub para CI/CD..."
Execute: /project:setup/secrets
Aguarda confirmação antes de continuar.

### Etapa 6 de 7 — Retrieve da Org
Informa: "Etapa 6/7 — Trazendo código da org de produção..."
Execute: /project:setup/retrieve-org
Aguarda confirmação antes de continuar.

### Etapa 7 de 7 — MCP
Informa: "Etapa 7/7 — Ativando MCP Server..."
Execute: /project:setup/mcp

## Checklist final

```
================================================
✅ Setup completo! Projeto pronto para uso.
================================================

Etapa 1/7 — Ferramentas Mac + Antigravity  ✅
Etapa 2/7 — Git configurado                ✅
Etapa 3/7 — Repositório GitHub             ✅
Etapa 4/7 — Orgs Salesforce autenticadas   ✅
Etapa 5/7 — Secrets CI/CD                 ✅
Etapa 6/7 — Retrieve da org               ✅
Etapa 7/7 — MCP ativo                     ✅

Próximo passo: /project:day/inicio
```
