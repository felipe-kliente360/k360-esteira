# Classes Exemplo — Seed do Template

Este diretorio inclui dois exemplos completos como referencia para times novos.
**Apague-os assim que tiver os primeiros componentes reais do projeto.**

---

## Exemplo 1 — Controller de LWC

Demonstra padrao `@AuraEnabled(cacheable=true)` + `WITH USER_MODE` + `AuraHandledException`.

| Arquivo | Camada |
|---------|--------|
| `ExemploCardController.cls` | Apex Controller |
| `ExemploCardControllerTest.cls` | Test class (4 cenarios) |
| `../lwc/exemploCard/` | LWC consumindo o controller |

## Exemplo 2 — Integracao REST 5 Camadas

Demonstra arquitetura completa de integracao seguindo a skill `design-rest-integration`.

| Arquivo | Camada | Responsabilidade |
|---------|--------|------------------|
| `ExemploApiHttpService.cls` | 1. Transporte | HttpRequest/Response, timeout, headers, NamedCredential |
| `ExemploApiWrappers.cls` | 2. DTOs | Request/Response wrappers + mapa de status |
| `ExemploApiService.cls` | 3. Orquestracao | SOQL, decisao sync/async, log forense |
| `ExemploApiQueueable.cls` | 4. Async | Chunk 10, retry exponencial, max 3 tentativas |
| `ExemploApiException.cls` | Exception | Customizada para tratamento granular |
| `../objects/ExemploIntegracaoLog__c/` | 5. Logs | Custom Object com 8 campos para auditoria |
| `../permissionsets/PS_ExemploApiUser.permissionset-meta.xml` | Permissions | CRUD no log + acesso às classes |
| `ExemploApiServiceTest.cls` | Tests | HttpCalloutMock (sucesso, fatal, retryable, bulk) |

## Exemplo 3 — Trigger → Handler → Service

Demonstra padrao obrigatorio do CLAUDE.md (zero logica em trigger).

| Arquivo | Camada |
|---------|--------|
| `../triggers/ExemploAccountTrigger.trigger` | Trigger thin (1 linha) |
| `ExemploAccountTriggerHandler.cls` | Handler com flag de recursao |
| `ExemploAccountService.cls` | Logica de negocio bulkificada |
| `ExemploAccountTriggerHandlerTest.cls` | Test class (positivo + bulk + recursao) |

### Setup necessario para deploy

Antes do deploy, criar Named Credential `Exemplo_API_NC`:

```bash
# No Setup → Security → Named Credentials → New Legacy
# Label: Exemplo API
# Name: Exemplo_API_NC
# URL: https://api.exemplo.com  (substituir pelo endpoint real)
# Identity Type: Anonymous (ou OAuth2/Basic conforme API)
```

Sem o Named Credential, o deploy passa mas os callouts falham em runtime.

### Como apagar

```bash
# 1. Remover do retrieve
rm -rf force-app/main/default/classes/Exemplo*
rm -rf force-app/main/default/triggers/ExemploAccountTrigger*
rm -rf force-app/main/default/lwc/exemploCard
rm -rf force-app/main/default/objects/ExemploIntegracaoLog__c
rm -f force-app/main/default/permissionsets/PS_ExemploApiUser.permissionset-meta.xml

# 2. Remover --ignore Exemplo dos workflows
sed -i '' 's/ --ignore Exemplo//g' .github/workflows/validate-pr.yml \
  .github/workflows/deploy-staging.yml .github/workflows/deploy-prod.yml

# 3. Destructive deploy para tirar da org (se ja deployou)
# Ver docs Salesforce sobre destructiveChanges.xml
```

> ⚠️ **Importante:** sem o passo 2, `coverage-gate.mjs` continua ignorando
> classes "Exemplo*" — qualquer classe real do projeto que comece com
> esse prefixo escapará da validação de cobertura.

### Por que manter durante o setup

Skills `review-apex`, `review-lwc`, `test-generate`, `design-rest-integration`
referenciam estes padroes. Manter ate o time ter exemplos reais equivalentes
mantem o ciclo de feedback das skills funcional.
