# ExemploK360_* — Referencia Permanente

Este diretorio (`force-app-exemplos/`) contem componentes seed do template como
**referencia viva** para padroes Apex/LWC/Trigger/Integracao.

**Nao apagar. Nao deploya na org.**

---

## Por que existe um package directory separado

`sfdx-project.json` declara `force-app-exemplos` como segundo `packageDirectory`.
`.forceignore` bloqueia o caminho inteiro — `sf project deploy/retrieve` ignora
todos os arquivos daqui. Os exemplos ficam visiveis no repo, no IDE e nas skills,
mas **nunca** chegam na org do cliente.

Workflows GitHub Actions (`validate-pr.yml`, `deploy-staging.yml`,
`deploy-prod.yml`) usam `--source-dir force-app` explicitamente — outra camada
de protecao.

## Convencao de nomenclatura

Prefixo `ExemploK360_` (Apex/Trigger/Object/PermissionSet) ou `exemploK360`
(LWC). Garante que:
- Nenhuma classe real do projeto colide com exemplos
- Busca global (`grep ExemploK360`) acha so referencia
- Identificadores ficam obvios em qualquer contexto

---

## Exemplo 1 — Controller LWC

Padrao: `@AuraEnabled(cacheable=true)` + `WITH USER_MODE` + `AuraHandledException`.

| Arquivo | Camada |
|---------|--------|
| `ExemploK360_CardController.cls` | Apex Controller |
| `ExemploK360_CardControllerTest.cls` | Test class (4 cenarios) |
| `../lwc/exemploK360Card/` | LWC consumindo o controller |

## Exemplo 2 — Integracao REST 5 Camadas

Padrao da skill `design-rest-integration`.

| Arquivo | Camada | Responsabilidade |
|---------|--------|------------------|
| `ExemploK360_ApiHttpService.cls` | 1. Transporte | HttpRequest/Response, timeout, headers, NamedCredential |
| `ExemploK360_ApiWrappers.cls` | 2. DTOs | Request/Response wrappers + mapa de status |
| `ExemploK360_ApiService.cls` | 3. Orquestracao | SOQL, decisao sync/async, log forense |
| `ExemploK360_ApiQueueable.cls` | 4. Async | Chunk 10, retry exponencial, max 3 tentativas |
| `ExemploK360_ApiException.cls` | Exception | Customizada para tratamento granular |
| `../objects/ExemploK360_IntegracaoLog__c/` | 5. Logs | Custom Object com 8 campos para auditoria |
| `../permissionsets/PS_ExemploK360_ApiUser.permissionset-meta.xml` | Permissions | CRUD no log + acesso as classes |
| `ExemploK360_ApiServiceTest.cls` | Tests | HttpCalloutMock (sucesso, fatal, retryable, bulk) |

## Exemplo 3 — Trigger → Handler → Service

Padrao obrigatorio do CLAUDE.md (zero logica em trigger).

| Arquivo | Camada |
|---------|--------|
| `../triggers/ExemploK360_AccountTrigger.trigger` | Trigger thin (1 linha) |
| `ExemploK360_AccountTriggerHandler.cls` | Handler com flag de recursao |
| `ExemploK360_AccountService.cls` | Logica de negocio bulkificada |
| `ExemploK360_AccountTriggerHandlerTest.cls` | Test class (positivo + bulk + recursao) |

---

## Como usar como referencia

1. Quando criar componente real, abra o exemplo equivalente lado a lado
2. Copie o padrao (estrutura, anotacoes, comentarios)
3. Renomeie sem o prefixo `ExemploK360_` — o componente real vai pra `force-app/`

Skills que se beneficiam destes exemplos:
- `review-apex`, `review-lwc`, `review-data-model`
- `test-generate`, `test-plan`, `test-data-factory`
- `design-rest-integration`, `design-lwc`, `design-data-model`

## Como deployar os exemplos (raro — debug)

Se precisar rodar os exemplos numa org pessoal de dev:

```bash
# Comentar a linha "force-app-exemplos/" no .forceignore
sf project deploy start --source-dir force-app-exemplos --target-org k360-dev

# Lembrar: requer Named Credential ExemploK360_API_NC criada manualmente
# (Setup → Security → Named Credentials → URL: https://api.exemplo.com)
```

**Nunca deployar exemplos em staging ou prod.**
