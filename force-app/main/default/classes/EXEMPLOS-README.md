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
| `../objects/ExemploIntegracaoLog__c/` | 5. Logs | Custom Object com 7 campos para auditoria |
| `ExemploApiServiceTest.cls` | Tests | HttpCalloutMock (sucesso, fatal, retryable, bulk) |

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
rm -rf force-app/main/default/lwc/exemploCard
rm -rf force-app/main/default/objects/ExemploIntegracaoLog__c

# 2. Destructive deploy para tirar da org (se ja deployou)
# Ver docs Salesforce sobre destructiveChanges.xml
```

### Por que manter durante o setup

Skills `review-apex`, `review-lwc`, `test-generate`, `design-rest-integration`
referenciam estes padroes. Manter ate o time ter exemplos reais equivalentes
mantem o ciclo de feedback das skills funcional.
