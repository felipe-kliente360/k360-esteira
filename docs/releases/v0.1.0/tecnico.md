# Release v0.1.0 — Notas Técnicas (SEED)

> ⚠️ **Esta release é exemplo do template.** Mostra o formato esperado dos
> arquivos `tecnico.md` / `executivo.md` / `deploy-runbook.md`. Apague esta
> pasta antes do primeiro release real do projeto, ou use como ponto zero
> ("scaffold inicial entregue") substituindo o conteúdo abaixo.

**Tag:** `v0.1.0`
**Data:** YYYY-MM-DD
**Branch base:** `main`
**Tipo:** initial (scaffold)
**Autor:** time `@dev-team`

---

## Resumo executivo

Scaffold inicial do projeto Salesforce sobre `sf-project-template`. Sem
features de negócio entregues — entrega configuração de plataforma,
pipelines CI/CD e exemplos de referência.

## Componentes entregues

### Apex Classes

| Classe | Tipo | Cobertura | Observação |
|--------|------|-----------|------------|
| `TestDataFactory` | Factory de testes | n/a | Seed reutilizável |
| `ExemploK360_CardController` | Controller LWC | 100% | REFERENCIA — force-app-exemplos/ (nao deploya) |
| `ExemploK360_ApiHttpService` | Integration HTTP layer | 100% via mock | REFERENCIA — force-app-exemplos/ (nao deploya) |
| `ExemploK360_ApiWrappers` | DTOs | 100% | REFERENCIA — force-app-exemplos/ (nao deploya) |
| `ExemploK360_ApiService` | Integration orchestration | >85% | REFERENCIA — force-app-exemplos/ (nao deploya) |
| `ExemploK360_ApiQueueable` | Async wrapper | >85% | REFERENCIA — force-app-exemplos/ (nao deploya) |

### LWC Components

| Componente | Targets | Observação |
|------------|---------|------------|
| `c-exemplo-card` | AppPage, RecordPage, HomePage | REFERENCIA — force-app-exemplos/ (nao deploya) |

### Custom Objects

| Objeto | Campos | Observação |
|--------|--------|------------|
| `ExemploK360_IntegracaoLog__c` | 7 (Account, HttpStatus, Sucesso, DataHora, Tentativa, Endpoint, Resposta) | REFERENCIA — log da integracao de exemplo (nao deploya) |

### Configuração de plataforma

- `.github/workflows/` — 4 workflows (validate-pr, deploy-staging, deploy-prod, release)
- `.claude/` — 50 commands + 15 skills + 15 references
- `.husky/` — pre-commit + pre-push (MCP guard, lint-staged, script tests)
- `manifest/package.xml` — wildcard cobrindo tipos comuns
- `.editorconfig`, `.prettierrc`, `.eslintrc.json` — padrões de formatação

## Mudanças destrutivas

Nenhuma — primeira versão.

## Dependências externas

- Named Credential `ExemploK360_API_NC` (precisa ser criada manualmente no setup
  da org antes de testar a integração de exemplo)
- Salesforce CLI >= 2.x
- Node.js >= 20

## Cobertura de testes

- Total: >85% por classe (gate enforçado em CI via `coverage-gate.mjs`)
- TestDataFactory excluída (factory, sem lógica testável)

## Migrations / data fixes

Nenhum — sem dados em scaffold.

## Riscos conhecidos

- Componentes `ExemploK360_*` vivem em `force-app-exemplos/` (package directory
  separado, listado no `.forceignore`) — nunca deployam. Risco zero de polução
  na org alvo.

## Próximos passos

1. Adicionar componentes reais em `force-app/main/default/`
2. Manter `force-app-exemplos/` como referencia viva — nao apagar
3. Executar `/project:setup/retrieve-org` para sincronizar com a org real
4. Atualizar este `tecnico.md` na próxima release com o conteúdo entregue
