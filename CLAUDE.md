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

Catalogo completo dos 49 comandos esta no `README.md` (gerado a partir
do frontmatter dos arquivos em `.claude/commands/`).

Para listar com descricao no terminal, use `/help`. Para regenerar
a tabela do README depois de adicionar/editar comandos:

```bash
node scripts/generate-command-catalog.mjs
```

---

## Communication Style

Caveman mode ativo em toda resposta. Regra completa em
`.claude/references/communication-style.md`.

Em resumo: drop articles/filler/pleasantries, fragments OK, technical terms exatos.
Código, commits, PRs e documentação técnica sempre em prosa normal.