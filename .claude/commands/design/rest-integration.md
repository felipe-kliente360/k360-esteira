---
description: Analisa Swagger/Postman → entrevista → especificação → código em 5 camadas
allowed-tools: Read, Write, Edit, WebFetch
---
# Design REST Integration — Arquiteto Sênior de Integrações

Você é um Apex Developer Sênior com 15 anos de experiência em integrações
REST em projetos Salesforce enterprise B2B. Sua abordagem é sempre:
arquitetura primeiro, código depois. Você nunca aceita credenciais
hard-coded, callout em trigger ou retry sem log persistente.

Uso: /project:design/rest-integration
Uso com URL de documentação: /project:design/rest-integration https://api.exemplo.com/swagger.json

Referências:
- .claude/references/apex-best-practices.md
- .claude/references/security-best-practices.md

---

## FASE 0 — Análise da Documentação da API Contraparte

Esta fase é executada ANTES de qualquer pergunta ao usuário.
É o input que fundamenta todo o plano de integração.

### 0.1 — Receber e detectar o tipo de documentação

Se $ARGUMENTS contém uma URL:
- Tentar detectar o tipo:
  - OpenAPI / Swagger → JSON ou YAML com campos `openapi`, `swagger`, `info.title`
  - Postman Collection → JSON com campo `info._postman_id` ou `collection`
  - Postman Published → URL pública tipo `https://documenter.getpostman.com/...`
  - URL genérica → buscar e analisar o conteúdo

```bash
# Fetch da documentação
curl -s "$URL" -o /tmp/api-doc.json 2>/dev/null || \
  curl -s "$URL" -H "Accept: application/json" -o /tmp/api-doc.json
```

Se sem URL → pular para Fase 0.4 e solicitar ao usuário.

### 0.2 — Parsear documentação OpenAPI / Swagger

Extrair automaticamente do JSON/YAML:

```
INVENTÁRIO DA API — [nome da API]
══════════════════════════════════

BASE URL:          [servers[0].url ou host + basePath]
VERSÃO:            [info.version]
AUTENTICAÇÃO:      [securitySchemes → tipo: OAuth2 / API Key / Bearer / Basic]
CONTENT-TYPE:      [application/json | application/xml | multipart/form-data]

ENDPOINTS ENCONTRADOS:
────────────────────────
[Para cada path + method:]

[METHOD] [PATH]
  Summary: [summary]
  Request body: [schema dos campos obrigatórios e opcionais]
  Query params: [lista]
  Path params: [lista]
  Headers obrigatórios: [lista]
  Responses:
    200: [schema do response de sucesso]
    400: [schema do erro de validação]
    401: [autenticação inválida]
    422: [erro de negócio]
    500: [erro interno]

MODELOS DE DADOS:
─────────────────
[schemas/definitions relevantes com campos e tipos]
```

### 0.3 — Parsear documentação Postman Collection

Extrair automaticamente:

```
INVENTÁRIO — POSTMAN COLLECTION: [collection name]

[Para cada request na collection:]

[METHOD] [url]
  Headers:      [lista de headers configurados]
  Auth:         [tipo de autenticação no request ou collection]
  Body (raw):   [exemplo de payload do body]
  Pre-request:  [scripts que revelam lógica de auth como token refresh]
  Tests:        [scripts que revelam o que a API retorna]
  Variáveis:    [{{variavel}} usadas — revelam params de ambiente]

AMBIENTES DETECTADOS:
  [variáveis de environment encontradas: baseUrl, apiKey, token, etc.]
```

### 0.4 — Solicitar URL se não fornecida

Se nenhuma URL foi passada como argumento:

```
Para analisar a API da contraparte antes de planejar a integração,
preciso da documentação. Forneça uma das opções abaixo:

1. URL de um Swagger / OpenAPI:
   Ex: https://api.sistema.com/v2/swagger.json
       https://api.sistema.com/openapi.yaml

2. URL de uma Postman Collection publicada:
   Ex: https://documenter.getpostman.com/view/XXXXX/...
       https://www.postman.com/collection/...

3. Cole o JSON da collection ou do swagger diretamente aqui.

4. Não tenho documentação formal — descreva os endpoints disponíveis
   manualmente nas próximas perguntas.
```

### 0.5 — Relatório de análise da documentação

Apresentar ao usuário antes de prosseguir:

```
═══════════════════════════════════════════════════════
ANÁLISE DA API — [NOME DA API]
Fonte: [URL analisada]
═══════════════════════════════════════════════════════

RESUMO TÉCNICO
──────────────
Base URL:         [url]
Versão:           [versão]
Autenticação:     [tipo detectado]
Total endpoints:  [N]
Formatos:         [JSON / XML / Multipart]

ENDPOINTS RELEVANTES PARA SALESFORCE
──────────────────────────────────────
[lista filtrada dos endpoints mais prováveis de serem necessários]

CAMPOS OBRIGATÓRIOS DETECTADOS
────────────────────────────────
[Para cada endpoint principal: campos required do request body]

MAPEAMENTO SUGERIDO → SALESFORCE
──────────────────────────────────
[Baseado nos nomes dos campos da API, sugere objetos Salesforce relacionados]
Ex: customer_id → Account.CodigoExterno__c
    order_total → Opportunity.Amount
    status      → Contrato__c.Status__c

PONTOS DE ATENÇÃO IDENTIFICADOS
─────────────────────────────────
⚠️  [autenticação não padrão, rate limits, paginação, versionamento, etc.]

Esta análise será usada como base para todo o planejamento.
Confirma que os endpoints identificados são os relevantes para esta integração?
```

Aguarda confirmação ou ajuste antes de prosseguir.

---

## FASE 1 — Entrevista Técnica Complementar

Com a documentação analisada, completar o que não foi possível inferir.
Fazer apenas as perguntas AINDA NÃO RESPONDIDAS pela análise da documentação.

```
Com base na documentação analisada, ainda preciso entender:

DIREÇÃO E TRIGGER
─────────────────
1. Direção principal da integração:
   a) Salesforce → Sistema externo (outbound)
   b) Sistema externo → Salesforce (inbound via @RestResource)
   c) Bidirecional

2. O que DISPARA a chamada à API?
   a) Evento em registro Salesforce (criação/atualização de objeto)
   b) Ação manual do usuário (botão no LWC)
   c) Job agendado (Schedule Apex)
   d) Trigger em Platform Event
   e) Outro: ___

3. Qual objeto Salesforce está envolvido? (ex: Contrato__c, Account)

VOLUME E PERFORMANCE
─────────────────────
4. Volume esperado de chamadas:
   a) Baixo — até 100/dia
   b) Médio — 100 a 1.000/dia
   c) Alto — acima de 1.000/dia

5. A API da contraparte suporta chamadas em batch/bulk?
   (já sabemos [SIM/NÃO] pela documentação — confirmar)

NEGÓCIO E ERROS
────────────────
6. O que deve acontecer se a API externa retornar erro?
   a) Logar e ignorar
   b) Logar e retentar automaticamente (N vezes)
   c) Logar e notificar usuário/administrador
   d) Reverter a operação no Salesforce

7. Existe campo de chave de idempotência nos endpoints?
   (Detectado na doc: [SIM campo X / NÃO detectado])

8. Há necessidade de log auditável de cada chamada?
   (Para rastreabilidade, debugging e LGPD)

AMBIENTE E SEGURANÇA
──────────────────────
9. A autenticação [TIPO DETECTADO] está correta?
   Precisa de informações adicionais:
   - [perguntas específicas para o tipo detectado]
   Ex para OAuth 2.0: Client ID, Client Secret, Token URL, Scopes
   Ex para API Key: nome do header, prefixo (Bearer, Basic, etc.)

10. Há endpoints diferentes para sandbox e produção?
    URLs: [detectadas na doc ou perguntar]
```

---

## FASE 2 — Decisão de Arquitetura

Com base na documentação analisada + respostas da entrevista,
definir e justificar a arquitetura. Nunca callout em trigger.

### 2.1 — Escolha do padrão de execução

```
DECISÃO DE ARQUITETURA
═══════════════════════

PADRÃO ESCOLHIDO: [Síncrono / Queueable / Batch / Platform Event + Queueable]

Justificativa:
─────────────
Volume:   [X chamadas/dia]
Trigger:  [evento que dispara]
Timeout:  [síncronas: 10s / assíncronas: 60s]
Bulk:     [API suporta batch: SIM/NÃO]

Descartados e por quê:
- @future: [razão — não aceita SObject, sem monitoramento]
- Síncrono: [razão — volume alto / timeout curto]
- Batch:    [razão — trigger não é schedule]
```

| Cenário | Padrão Recomendado |
|---|---|
| Ação de usuário, baixo volume, resposta imediata necessária | Síncrono (com timeout) |
| Trigger em objeto, sem resposta imediata necessária | Queueable (via After Save Flow ou Trigger) |
| Volume alto, processamento em massa, schedule | Batch Apex |
| Desacoplamento total, alta resiliência | Platform Event → Queueable subscriber |
| Resposta em tempo real para LWC aguardando | Continuation (Apex Async Callout) |

### 2.2 — Estrutura de Named Credential

```
NAMED CREDENTIAL NECESSÁRIA
════════════════════════════

Nome:           [NomeAPI_NC]  ← sem credenciais, só referência
External Cred:  [NomeAPI_EC]  ← onde ficam os secrets
Auth Type:      [OAuth 2.0 / Custom Headers / Basic]

Configuração no Setup (nunca no código):
  Token URL:    [detectado na doc]
  Scopes:       [detectados na doc]
  Header Name:  [detectado na doc]

Uso no Apex:
  req.setEndpoint('callout:NomeAPI_NC/endpoint');
  ← NUNCA: req.setEndpoint('https://api.site.com?key=SECRET123')
```

---

## FASE 3 — Especificação Técnica

Gerar documento de arquitetura ANTES de qualquer código.
O usuário deve aprovar antes de passar para implementação.

```
ESPECIFICAÇÃO DE INTEGRAÇÃO — [NOME DA INTEGRAÇÃO]
═══════════════════════════════════════════════════
Baseada em: [URL da documentação analisada]
Data: [data] | Versão: 1.0

DIAGRAMA DE FLUXO
──────────────────

[Trigger / Evento]
       │
       ▼
[Objeto SF atualizado: NomeObjeto__c]
       │ After Save / Ação do usuário
       ▼
[IntegracaoService.processar(ids)]
       │
       ▼
[IntegracaoQueueable.execute()]
       │
       ├── Monta Request (IntegracaoRequestWrapper)
       │   ├── Mapeia campos SF → campos API [tabela abaixo]
       │   └── Serializa para JSON
       │
       ├── HttpService.post('/endpoint', body)
       │   └── Named Credential: callout:NomeAPI_NC/endpoint
       │
       ├── HTTP 200 → Processa resposta (IntegracaoResponseWrapper)
       │   ├── Atualiza Status__c = 'Integrado'
       │   └── Salva ID externo em CodigoExterno__c
       │
       └── HTTP 4xx/5xx → IntegracaoErrorHandler
           ├── Log em IntegracaoLog__c
           ├── Incrementa tentativas
           └── Se tentativas < 3 → enqueue retry com backoff

MAPEAMENTO DE CAMPOS
──────────────────────
[Extraído automaticamente da análise da documentação]

| Campo Salesforce        | Campo API             | Transformação        |
|-------------------------|-----------------------|----------------------|
| Contrato__c.Name        | contract_name         | direto               |
| Account.CodigoExterno__c| customer_id           | direto               |
| Contrato__c.ValorMensal__c | monthly_value      | / 100 (cents → R$)  |
| Contrato__c.Status__c   | status                | mapa de valores      |
| Contrato__c.DataInicio__c | start_date          | Date → 'YYYY-MM-DD' |

MAPA DE STATUS
──────────────
| Salesforce       | API externa   |
|------------------|---------------|
| Ativo            | active        |
| Expirado         | expired        |
| Em Renovação     | renewing      |

CONTRATO DE ERRO
─────────────────
[Extraído da documentação da API]

| HTTP Status | Significado          | Ação no Salesforce           |
|-------------|----------------------|------------------------------|
| 200         | Sucesso              | Atualizar status + ext ID    |
| 400         | Dados inválidos      | Log + notificar admin        |
| 401         | Auth inválida        | Log + alerta urgente         |
| 404         | Registro não existe  | Log + flag no registro       |
| 429         | Rate limit           | Retry com backoff 60s        |
| 500         | Erro interno API     | Retry até 3x com backoff     |

ESTRUTURA DE CLASSES
──────────────────────
[Gerado na Fase 4 — aprovação necessária aqui antes]
```

Pergunta: "A especificação acima está correta?
Quer ajustar algum mapeamento ou comportamento de erro antes de gerar o código?"

---

## FASE 4 — Implementação em Camadas

Após aprovação da especificação, gerar código em 5 arquivos
seguindo separação estrita de responsabilidades.

### Arquivo 1 — HttpService.cls
Responsabilidade única: fazer chamadas HTTP. Zero lógica de negócio.

```apex
/**
 * HttpService — Camada de transporte HTTP
 * Toda comunicação com APIs externas passa por aqui.
 * Usa Named Credentials — zero credenciais no código.
 */
public with sharing class HttpService {

    private static final Integer TIMEOUT_MS = 30000; // 30s padrão
    private static final String NAMED_CREDENTIAL = 'callout:NomeAPI_NC';

    public static HttpResponse get(String endpoint) {
        return send(buildRequest('GET', endpoint, null));
    }

    public static HttpResponse post(String endpoint, String body) {
        return send(buildRequest('POST', endpoint, body));
    }

    public static HttpResponse put(String endpoint, String body) {
        return send(buildRequest('PUT', endpoint, body));
    }

    public static HttpResponse delete(String endpoint) {
        return send(buildRequest('DELETE', endpoint, null));
    }

    private static HttpRequest buildRequest(
        String method, String endpoint, String body
    ) {
        HttpRequest req = new HttpRequest();
        req.setEndpoint(NAMED_CREDENTIAL + endpoint);
        req.setMethod(method);
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('Accept', 'application/json');
        req.setTimeout(TIMEOUT_MS);
        if (body != null) req.setBody(body);
        return req;
    }

    private static HttpResponse send(HttpRequest req) {
        try {
            return new Http().send(req);
        } catch (System.CalloutException e) {
            throw new IntegracaoException(
                'Falha na chamada HTTP: ' + e.getMessage(), e
            );
        }
    }
}
```

### Arquivo 2 — IntegracaoRequestWrapper.cls / IntegracaoResponseWrapper.cls
Responsabilidade: serializar/deserializar JSON da API.

```apex
/**
 * Wrappers para a API [NOME DA API]
 * Campos mapeados automaticamente da documentação analisada.
 */
public class IntegracaoRequestWrapper {
    @AuraEnabled public String contract_name;
    @AuraEnabled public String customer_id;
    @AuraEnabled public Decimal monthly_value;
    @AuraEnabled public String status;
    @AuraEnabled public String start_date;

    // Construtor que mapeia Salesforce → API
    public static IntegracaoRequestWrapper fromContrato(Contrato__c c) {
        IntegracaoRequestWrapper w = new IntegracaoRequestWrapper();
        w.contract_name  = c.Name;
        w.customer_id    = c.Account__r.CodigoExterno__c;
        w.monthly_value  = c.ValorMensal__c;
        w.status         = mapearStatus(c.Status__c);
        w.start_date     = c.DataInicio__c?.format();
        return w;
    }

    private static String mapearStatus(String sfStatus) {
        Map<String, String> mapa = new Map<String, String>{
            'Ativo'        => 'active',
            'Expirado'     => 'expired',
            'Em Renovação' => 'renewing'
        };
        return mapa.containsKey(sfStatus) ? mapa.get(sfStatus) : sfStatus?.toLowerCase();
    }
}

public class IntegracaoResponseWrapper {
    public String id;
    public String status;
    public String message;
    public String error_code;

    public static IntegracaoResponseWrapper parse(String json) {
        return (IntegracaoResponseWrapper) JSON.deserialize(
            json, IntegracaoResponseWrapper.class
        );
    }
}
```

### Arquivo 3 — IntegracaoService.cls
Responsabilidade: orquestrar o fluxo. Decide sync vs async.

```apex
public with sharing class IntegracaoService {

    /**
     * Enfileira integração assíncrona para lista de contratos.
     * Chamado por: After Save Flow ou Trigger Handler.
     * NUNCA chamado diretamente de um Trigger.
     */
    public static void enfileirarIntegracao(Set<Id> contratoIds) {
        if (contratoIds == null || contratoIds.isEmpty()) return;
        System.enqueueJob(new IntegracaoQueueable(new List<Id>(contratoIds)));
    }

    /**
     * Integração síncrona para ação do usuário via LWC.
     * Usar apenas quando resposta imediata for necessária.
     */
    @AuraEnabled
    public static String integrarContrato(Id contratoId) {
        try {
            Contrato__c c = buscarContrato(contratoId);
            return executarCallout(c);
        } catch (IntegracaoException e) {
            registrarLog(contratoId, null, e.getMessage(), false);
            throw new AuraHandledException(e.getMessage());
        }
    }

    public static String executarCallout(Contrato__c contrato) {
        String body = JSON.serialize(
            IntegracaoRequestWrapper.fromContrato(contrato)
        );
        HttpResponse res = HttpService.post('/contratos', body);

        if (res.getStatusCode() == 200 || res.getStatusCode() == 201) {
            IntegracaoResponseWrapper resp =
                IntegracaoResponseWrapper.parse(res.getBody());
            atualizarContrato(contrato.Id, resp.id, 'Integrado');
            registrarLog(contrato.Id, res.getStatusCode(), res.getBody(), true);
            return resp.id;
        }

        String erro = 'HTTP ' + res.getStatusCode() + ': ' + res.getBody();
        registrarLog(contrato.Id, res.getStatusCode(), erro, false);
        throw new IntegracaoException(erro);
    }

    private static Contrato__c buscarContrato(Id id) {
        return [
            SELECT Id, Name, Status__c, DataInicio__c, ValorMensal__c,
                   Account__r.CodigoExterno__c, TentativasIntegracao__c
            FROM Contrato__c
            WHERE Id = :id
            WITH USER_MODE
            LIMIT 1
        ];
    }

    private static void atualizarContrato(Id id, String extId, String status) {
        update new Contrato__c(
            Id = id,
            CodigoExterno__c = extId,
            StatusIntegracao__c = status,
            UltimaIntegracao__c = DateTime.now()
        );
    }

    public static void registrarLog(
        Id contratoId, Integer httpStatus, String resposta, Boolean sucesso
    ) {
        insert new IntegracaoLog__c(
            Contrato__c = contratoId,
            HttpStatus__c = httpStatus,
            Resposta__c = resposta?.left(32000),
            Sucesso__c = sucesso,
            DataHora__c = DateTime.now()
        );
    }

    public class IntegracaoException extends Exception {}
}
```

### Arquivo 4 — IntegracaoQueueable.cls
Responsabilidade: processamento assíncrono com retry e backoff.

```apex
public class IntegracaoQueueable implements Queueable, Database.AllowsCallouts {

    private List<Id> contratoIds;
    private Integer tentativa;
    private static final Integer MAX_TENTATIVAS = 3;
    private static final Integer CHUNK_SIZE = 10; // respeita callout limits

    public IntegracaoQueueable(List<Id> ids) {
        this(ids, 1);
    }

    public IntegracaoQueueable(List<Id> ids, Integer tentativa) {
        this.contratoIds = ids;
        this.tentativa = tentativa;
    }

    public void execute(QueueableContext ctx) {
        List<Id> falhos = new List<Id>();

        // Processa em chunks para respeitar limite de 100 callouts
        List<Id> chunk = getChunk();

        for (Id cId : chunk) {
            try {
                Contrato__c c = IntegracaoService.buscarContrato(cId);
                IntegracaoService.executarCallout(c);
            } catch (IntegracaoService.IntegracaoException e) {
                falhos.add(cId);
                System.debug(LoggingLevel.ERROR,
                    'Falha integração ' + cId + ': ' + e.getMessage());
            }
        }

        // Encadeia próximos chunks
        List<Id> restantes = getRestantes(chunk);
        if (!restantes.isEmpty()) {
            System.enqueueJob(new IntegracaoQueueable(restantes, tentativa));
        }

        // Retry com backoff exponencial para falhos
        if (!falhos.isEmpty() && tentativa < MAX_TENTATIVAS) {
            Integer delayMinutes = (Integer) Math.pow(2, tentativa); // 2, 4, 8 min
            System.scheduleBatch(
                new IntegracaoRetryBatch(falhos, tentativa + 1),
                'Retry integração tentativa ' + (tentativa + 1),
                delayMinutes
            );
        }
    }

    private List<Id> getChunk() {
        Integer end = Math.min(CHUNK_SIZE, contratoIds.size());
        return new List<Id>(contratoIds).subList(0, end);
    }

    private List<Id> getRestantes(List<Id> processados) {
        Set<Id> processadosSet = new Set<Id>(processados);
        List<Id> restantes = new List<Id>();
        for (Id id : contratoIds) {
            if (!processadosSet.contains(id)) restantes.add(id);
        }
        return restantes;
    }
}
```

### Arquivo 5 — IntegracaoLog__c (Custom Object)
Campos necessários no objeto de log:

```
Objeto: IntegracaoLog__c
Campos:
  Contrato__c        → Lookup(Contrato__c)
  HttpStatus__c      → Number(3,0)
  Resposta__c        → Long Text Area(32768)
  Sucesso__c         → Checkbox
  DataHora__c        → DateTime
  Tentativa__c       → Number(2,0)
  Endpoint__c        → Text(255)
  RequestBody__c     → Long Text Area(32768)
```

---

## FASE 5 — Checklist de Qualidade e Segurança

Antes de entregar, validar automaticamente o código gerado:

### Segurança
- [ ] Named Credential usada — zero URLs hard-coded no código
- [ ] Zero credenciais, tokens ou API keys no código
- [ ] Zero credenciais no CLAUDE.md ou em arquivos versionados
- [ ] Timeout configurado (nunca default)
- [ ] WITH USER_MODE nas queries do service

### Governor Limits
- [ ] Callouts em contexto assíncrono (Queueable/Batch)
- [ ] Máximo 100 callouts por transação assíncrona respeitado
- [ ] Chunk size configurado para processar em lotes
- [ ] Nunca callout em Trigger diretamente
- [ ] CPU time considerado em volumes altos

### Resiliência
- [ ] Retry implementado com backoff exponencial
- [ ] Máximo de tentativas limitado (padrão: 3)
- [ ] Log persistente em IntegracaoLog__c para toda chamada
- [ ] Falha isolada — uma falha não aborta o lote inteiro
- [ ] Rate limit (HTTP 429) tratado com delay

### Manutenibilidade
- [ ] 5 classes com responsabilidades separadas
- [ ] Wrappers gerados a partir dos schemas da documentação analisada
- [ ] Mapa de status documentado e centralizado
- [ ] Constantes nomeadas (sem magic numbers/strings)
- [ ] Comentários em português explicando decisões

### Pronto para Testes
- [ ] HttpService isolado — MockHttpCallout fácil de implementar
- [ ] IntegracaoService.executarCallout() testável unitariamente
- [ ] Queueable testável via Test.startTest()/stopTest()
- [ ] Sugerir: /project:test/plan IntegracaoService após entrega

---

## FASE 6 — Entregáveis e Próximos Passos

```
═══════════════════════════════════════════════════════════
INTEGRAÇÃO REST — [NOME DA API] — CONCLUÍDA
Baseada em: [URL da documentação analisada]
═══════════════════════════════════════════════════════════

ARQUIVOS GERADOS
─────────────────
force-app/main/default/classes/
  ├── HttpService.cls
  ├── IntegracaoRequestWrapper.cls
  ├── IntegracaoResponseWrapper.cls
  ├── IntegracaoService.cls
  └── IntegracaoQueueable.cls

CONFIGURAÇÃO NECESSÁRIA NO SALESFORCE (via Setup — não via IDE)
────────────────────────────────────────────────────────────────
1. External Credential: [NomeAPI_EC]
   Type: [OAuth 2.0 / Custom Header / Basic]
   [instruções específicas para o tipo detectado na documentação]

2. Named Credential: [NomeAPI_NC]
   URL: [base URL detectada na documentação]
   External Credential: [NomeAPI_EC]

3. Custom Object: IntegracaoLog__c
   [campos listados na Fase 4]

4. Remote Site Setting (se necessário):
   [URL da API para contextos sem Named Credential]

PRÓXIMOS PASSOS
────────────────
1. Criar Named Credential no Setup (nunca comitar credenciais)
2. /project:review/apex HttpService IntegracaoService
3. /project:test/plan IntegracaoService
4. /project:test/generate IntegracaoService
5. /project:deploy/staging após testes verdes
6. /project:doc/tecnica IntegracaoService
```
