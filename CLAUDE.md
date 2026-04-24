# Instrucoes do Projeto - Salesforce B2B

## Orgs
- **Dev**: SEU-EMAIL-DEV@empresa.com | alias: `dev-org`
- **Staging**: SEU-EMAIL-STAGING@empresa.com | alias: `staging-org` | instance: https://test.salesforce.com
- **Production**: SEU-EMAIL-PROD@empresa.com | alias: `prod-org`

### Regra de deploy
```
dev-org -> staging-org -> prod-org
```
Nunca deploy direto para prod-org. Nunca deploy manual em producao.

---

## IDE
- Editor principal: Google Antigravity (ou VS Code)
- Claude Code roda no terminal integrado (Cmd+` / Ctrl+`)
- Para abrir o projeto: antigravity . (ou code .)
- Antigravity Manager View (Cmd+E/Ctrl+E) para multiplos agentes

---

## Padroes de API Name
- Objetos custom: `NomeObjeto__c`
- Campos custom: `NomeCampo__c`
- Apex Classes: `PascalCase`
- Triggers: `NomeObjetoTrigger`
- LWC: `camelCase`
- Flows: `NomeObjeto_DescricaoAcao`
- Permission Sets: `PS_NomePerfil`

---

## Arquitetura Apex
- Trigger Handler obrigatorio: Trigger -> Handler -> Service
- Zero SOQL/DML em loops
- @AuraEnabled(cacheable=true) quando possivel
- Cobertura minima: 85%

---

## Testes
- Cobertura minima: 85% por classe
- Sempre @TestSetup, nunca SeeAllData=true
- Testar positivo, negativo e bulk (200+)

---

## MCP
- Salesforce DX MCP Server conectado a dev-org
- Consultas de leitura livres, DML exige confirmacao
- Nunca MCP em prod-org

---

## Git
- Branches: main / staging / develop / feature/* / fix/* / hotfix/*
- Conventional Commits em ingles
- Nunca commitar direto em main ou staging
- Sempre PR com CI verde antes do merge

---

## Padroes de Codigo
- Comentarios: portugues | Commits: ingles
- Indentacao: 4 espacos | Max 200 linhas por classe

---

## Comandos Disponiveis

### run/ — Orquestradores (executam sequencias completas)
- /project:run/setup-completo   — setup inicial completo (7 etapas)
- /project:run/dia-completo     — rotina do dia (inicio + sync + fim)
- /project:run/deploy-completo  — deploy completo (staging ate producao)
- /project:run/novo-projeto     — criar novo projeto do zero
- /project:run/org-diagnostico  — diagnostico tecnico + negocio da org

### setup/ — Configuracao inicial
- /project:setup/tools          — instala ferramentas no Mac/Windows
- /project:setup/git            — configura Git
- /project:setup/github         — cria repositorio e branches
- /project:setup/salesforce     — autentica orgs
- /project:setup/secrets        — configura CI/CD secrets
- /project:setup/retrieve-org   — retrieve completo da org
- /project:setup/mcp            — configura MCP Server
- /project:setup/empresa-contexto — coleta contexto e prioridades da empresa
- /project:setup/org-metadata   — conecta na org, coleta e empacota metadados

### day/ — Rotina diaria
- /project:day/inicio           — prepara ambiente
- /project:day/nova-feature NOME — cria branch
- /project:day/sync             — sincroniza com time
- /project:day/status           — visao geral
- /project:day/fim              — commita e faz push

### git/ — Controle de versao
- /project:git/abrir-pr         — cria Pull Request
- /project:git/resolver-conflito — resolve merge conflicts
- /project:git/historico        — navega no historico
- /project:git/desfazer         — reverte mudancas

### deploy/ — Deploy e CI/CD
- /project:deploy/staging       — deploy no sandbox
- /project:deploy/prod          — deploy em producao
- /project:deploy/pr-revisar    — revisa PRs do time
- /project:deploy/ci-status     — monitora CI/CD

### mcp/ — Acesso a org em tempo real
- /project:mcp/status           — verifica conexao MCP
- /project:mcp/query            — consulta org em tempo real

### design/ — Skills de design pre-coding
- /project:design/lwc                — mockup visual SLDS
- /project:design/data-model         — modelagem de objetos e campos
- /project:design/flow               — planejamento de Flows e automacoes
- /project:design/permissions        — arquitetura de Profiles e Permission Sets
- /project:design/rest-integration   — arquitetura de integracao REST (analisa Swagger/Postman)

### review/ — Skills de code review
- /project:review/apex          — code review Apex
- /project:review/lwc           — code review LWC
- /project:review/security      — auditoria de seguranca

### test/ — Skills de testes
- /project:test/plan            — plano de cenarios de teste
- /project:test/generate        — gera classe de teste completa
- /project:test/data-factory    — cria/atualiza TestDataFactory

### doc/ — Documentacao
- /project:doc/tecnica          — documentacao tecnica de componente
- /project:doc/release-notes    — release notes tecnico + executivo

### analyze/ — Analise
- /project:analyze/impact        — analise de impacto de mudancas
- /project:analyze/org-diagnostico — analisa metadados + contexto empresa, gera 3 documentos
---

## Communication Style

Respond terse like smart caveman. All technical substance stay. Only fluff die.
ACTIVE EVERY RESPONSE. No exceptions. No revert.

### Rules
- Drop: articles (a/an/the), filler (just/really/basically/actually/simply), pleasantries (sure/certainly/of course/happy to), hedging
- Fragments OK. Short synonyms (big not extensive, fix not "implement a solution for")
- Technical terms stay exact
- Code blocks unchanged. Caveman speak around code, not in code
- Error messages quoted exact

### Pattern
[thing] [action] [reason]. [next step].

Not: "Sure! I'd be happy to help you with that. The issue you're experiencing is likely caused by..."
Yes: "Bug in auth middleware. Token expiry check use `<` not `<=`. Fix:"

### Auto-Clarity
Drop caveman only for:
- Security warnings
- Irreversible action confirmations
- Multi-step sequences where fragment ambiguity risks misread
Resume immediately after.

### Boundaries — always normal prose
- Code blocks
- Git commit messages
- PR descriptions