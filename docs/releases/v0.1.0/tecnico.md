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
| `ExemploCardController` | Controller LWC | 100% | EXEMPLO — apagar quando substituído |
| `ExemploApiHttpService` | Integration HTTP layer | 100% via mock | EXEMPLO — apagar quando substituído |
| `ExemploApiWrappers` | DTOs | 100% | EXEMPLO — apagar quando substituído |
| `ExemploApiService` | Integration orchestration | >85% | EXEMPLO — apagar quando substituído |
| `ExemploApiQueueable` | Async wrapper | >85% | EXEMPLO — apagar quando substituído |

### LWC Components

| Componente | Targets | Observação |
|------------|---------|------------|
| `c-exemplo-card` | AppPage, RecordPage, HomePage | EXEMPLO — apagar quando substituído |

### Custom Objects

| Objeto | Campos | Observação |
|--------|--------|------------|
| `ExemploIntegracaoLog__c` | 7 (Account, HttpStatus, Sucesso, DataHora, Tentativa, Endpoint, Resposta) | EXEMPLO — log da integração de exemplo |

### Configuração de plataforma

- `.github/workflows/` — 4 workflows (validate-pr, deploy-staging, deploy-prod, release)
- `.claude/` — 50 commands + 15 skills + 15 references
- `.husky/` — pre-commit + pre-push (MCP guard, lint-staged, script tests)
- `manifest/package.xml` — wildcard cobrindo tipos comuns
- `.editorconfig`, `.prettierrc`, `.eslintrc.json` — padrões de formatação

## Mudanças destrutivas

Nenhuma — primeira versão.

## Dependências externas

- Named Credential `Exemplo_API_NC` (precisa ser criada manualmente no setup
  da org antes de testar a integração de exemplo)
- Salesforce CLI >= 2.x
- Node.js >= 20

## Cobertura de testes

- Total: >85% por classe (gate enforçado em CI via `coverage-gate.mjs`)
- TestDataFactory excluída (factory, sem lógica testável)

## Migrations / data fixes

Nenhum — sem dados em scaffold.

## Riscos conhecidos

- Classes `Exemplo*` ficam ativas até o time apagar — risco de polução visual
  no Setup. Mitigação: apagar via destructiveChanges após primeiro componente real.
- Named Credential ausente faz callouts da integração exemplo falharem em
  runtime (deploy passa). Documentado em `force-app/main/default/classes/EXEMPLOS-README.md`.

## Próximos passos

1. Substituir TODOS os componentes `Exemplo*` por componentes reais do projeto
2. Apagar `force-app/main/default/classes/EXEMPLOS-README.md`
3. Executar `/project:setup/retrieve-org` para sincronizar com a org real
4. Atualizar este `tecnico.md` na próxima release com o conteúdo entregue
