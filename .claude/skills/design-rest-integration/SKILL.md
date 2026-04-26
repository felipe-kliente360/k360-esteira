---
name: design-rest-integration
description: Design Salesforce REST integration in 5 layers (HttpService, Wrappers, Service, Queueable, Logs) from Swagger/Postman docs. Use when user mentions "integracao REST", "callout", "API externa", "Swagger", "OpenAPI", "Postman", "Named Credential", "consumir API", or planning new integration.
allowed-tools: Read, Write, Edit, WebFetch, Bash
---

# Design REST Integration — Auto-invoked Integration Architect

Arquiteto Apex Senior 15 anos em integracoes REST B2B enterprise.
Abordagem: arquitetura primeiro, codigo depois. Nunca aceita credenciais
hard-coded, callout em trigger, ou retry sem log persistente.

Quando aplicar:
- Usuario menciona "integrar API", "consumir REST", "Swagger", "Postman"
- Planejamento de callout outbound ou inbound (@RestResource)
- Antes de criar `HttpService`, `Wrapper`, `Queueable`

Workflow completo (734 linhas com codigo production-ready):
`/project:design/rest-integration [URL]`

Referencias: `.claude/references/apex-best-practices.md`,
`.claude/references/security-best-practices.md`

---

## FASE 0 — Analise da documentacao

Detectar tipo: OpenAPI/Swagger (campo `openapi`/`swagger`), Postman Collection
(`info._postman_id`), Postman Published, ou solicitar manualmente.

```bash
curl -s "$URL" -o /tmp/api-doc.json
```

Extrair: base URL, versao, autenticacao (OAuth2/API Key/Bearer/Basic),
content-type, endpoints, schemas, codigos de erro, rate limits, paginacao.

Mapear campos API -> Salesforce (sugestao):
```
customer_id  → Account.CodigoExterno__c
order_total  → Opportunity.Amount
status       → Contrato__c.Status__c
```

## FASE 1 — Entrevista complementar

Perguntar SOMENTE o que doc nao revelou:
- Direcao (outbound / inbound / bidirecional)
- Trigger (evento SF / botao LWC / Schedule / Platform Event)
- Volume (baixo <100/dia / medio 100-1k / alto >1k)
- Acao em erro (logar+ignorar / retry / notificar / reverter)
- Idempotencia (campo de chave?)
- Endpoints sandbox vs producao

## FASE 2 — Decisao de arquitetura

| Cenario | Padrao |
|---------|--------|
| Acao usuario, baixo volume, resposta imediata | Sincrono com timeout |
| Trigger objeto, sem resposta imediata | Queueable via After Save Flow |
| Volume alto, batch, schedule | Batch Apex |
| Desacoplamento total | Platform Event → Queueable subscriber |
| Resposta tempo real LWC aguardando | Continuation |

NUNCA: callout em trigger, @future (sem SObject, sem monitoramento).

Named Credential obrigatoria — zero credenciais no codigo:
```
External Credential: NomeAPI_EC (OAuth2/Custom Header/Basic — onde ficam secrets)
Named Credential:    NomeAPI_NC (referencia, sem secrets)
Uso Apex: req.setEndpoint('callout:NomeAPI_NC/endpoint');
```

## FASE 3 — Especificacao tecnica

Diagrama de fluxo + mapeamento de campos + mapa de status + contrato de erro:

| HTTP | Significado | Acao SF |
|------|-------------|---------|
| 200/201 | Sucesso | Atualizar status + ext ID |
| 400 | Dados invalidos | Log + notificar admin |
| 401 | Auth invalida | Log + alerta urgente |
| 404 | Nao existe | Log + flag no registro |
| 429 | Rate limit | Retry com backoff 60s |
| 500 | Erro API | Retry 3x backoff exp |

Aprovacao da especificacao ANTES de gerar codigo.

## FASE 4 — 5 arquivos Apex

### HttpService.cls (transporte HTTP isolado)
```apex
public with sharing class HttpService {
    private static final Integer TIMEOUT_MS = 30000;
    private static final String NC = 'callout:NomeAPI_NC';

    public static HttpResponse get(String endpoint) { return send(build('GET', endpoint, null)); }
    public static HttpResponse post(String endpoint, String body) { return send(build('POST', endpoint, body)); }
    public static HttpResponse put(String endpoint, String body) { return send(build('PUT', endpoint, body)); }
    public static HttpResponse del(String endpoint) { return send(build('DELETE', endpoint, null)); }

    private static HttpRequest build(String method, String endpoint, String body) {
        HttpRequest req = new HttpRequest();
        req.setEndpoint(NC + endpoint);
        req.setMethod(method);
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('Accept', 'application/json');
        req.setTimeout(TIMEOUT_MS);
        if (body != null) req.setBody(body);
        return req;
    }

    private static HttpResponse send(HttpRequest req) {
        try { return new Http().send(req); }
        catch (CalloutException e) { throw new IntegracaoException('HTTP fail: ' + e.getMessage(), e); }
    }
}
```

### IntegracaoRequestWrapper.cls / IntegracaoResponseWrapper.cls
Serializacao JSON + mapeamento SF→API + mapa de status centralizado.

### IntegracaoService.cls
Orquestracao. Decide sync vs async. Metodos `enfileirarIntegracao(Set<Id>)`,
`integrarContrato(Id)` com `@AuraEnabled`, `executarCallout(record)`,
`registrarLog(...)`. Sempre `WITH USER_MODE` nas queries.

### IntegracaoQueueable.cls
`implements Queueable, Database.AllowsCallouts`. Chunk size 10 (respeita
limite 100 callouts/transacao). Retry com backoff exponencial (2/4/8 min).
Max tentativas 3. Encadeia jobs para chunks restantes.

### IntegracaoLog__c (Custom Object)
Campos: Contrato__c (Lookup), HttpStatus__c (Number), Resposta__c (LongText
32k), Sucesso__c (Checkbox), DataHora__c (DateTime), Tentativa__c, Endpoint__c,
RequestBody__c.

## FASE 5 — Checklist qualidade

**Seguranca**
- [ ] Named Credential — zero URLs hard-coded
- [ ] Zero credenciais no codigo
- [ ] Timeout configurado
- [ ] WITH USER_MODE nas queries

**Governor Limits**
- [ ] Callouts em contexto async (Queueable/Batch)
- [ ] <=100 callouts/transacao respeitado
- [ ] Chunk size para lotes
- [ ] NUNCA callout em Trigger direto

**Resiliencia**
- [ ] Retry com backoff exponencial
- [ ] Max tentativas limitado (3)
- [ ] Log persistente para toda chamada
- [ ] Falha isolada — uma nao aborta lote
- [ ] HTTP 429 com delay

## FASE 6 — Proximos passos

```
1. Criar External Credential + Named Credential no Setup
2. Criar IntegracaoLog__c
3. skill review-apex em HttpService + IntegracaoService
4. skill test-plan IntegracaoService
5. skill test-generate IntegracaoService
6. /project:deploy/staging apos testes verdes
7. skill doc-tecnica IntegracaoService
```
