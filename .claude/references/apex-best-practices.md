# Apex Best Practices — Referência para Skills

Referência interna usada pelos skills review-apex, plan-apex-tests e generate-apex-tests.
Baseada no Salesforce Apex Developer Guide e melhores práticas 2025.

---

## Governor Limits (limites por transação síncrona)

| Recurso | Limite | Como evitar |
|---|---|---|
| SOQL queries | 100 | Mover queries para fora de loops, usar Map/Set para batching |
| SOQL rows retornados | 50.000 | Usar LIMIT e filtros seletivos |
| DML statements | 150 | Coletar registros em List, fazer DML único fora do loop |
| DML rows | 10.000 | Processar em batches via Batch Apex |
| CPU time | 10.000ms | Evitar loops aninhados, prefer SOQL sobre iterações |
| Heap size | 6MB | Limpar variáveis grandes após uso, evitar objetos aninhados |
| Callouts HTTP | 100 | Usar Queueable/Future para callouts em lote |
| Future methods | 50 | Preferir Queueable com encadeamento |

Limites assíncronos (Batch, Future, Queueable, Scheduled):
- CPU time: 60.000ms
- Heap: 12MB
- SOQL: 200

---

## Padrão Trigger Handler (obrigatório no projeto)

```apex
// 1. Trigger — APENAS chama o handler, zero lógica
trigger ContratoTrigger on Contrato__c (
    before insert, before update, before delete,
    after insert, after update, after delete, after undelete
) {
    ContratoTriggerHandler.run();
}

// 2. Handler — roteia eventos, controla recursão
public class ContratoTriggerHandler {
    private static Boolean hasRun = false; // controle de recursão

    public static void run() {
        if (hasRun) return;
        hasRun = true;

        if (Trigger.isBefore) {
            if (Trigger.isInsert) beforeInsert(Trigger.new);
            if (Trigger.isUpdate) beforeUpdate(Trigger.new, Trigger.oldMap);
        }
        if (Trigger.isAfter) {
            if (Trigger.isInsert) afterInsert(Trigger.new, Trigger.newMap);
            if (Trigger.isUpdate) afterUpdate(Trigger.new, Trigger.oldMap);
        }
    }

    private static void beforeInsert(List<Contrato__c> novos) {
        ContratoService.validar(novos);
        ContratoService.calcularValores(novos);
    }

    private static void afterInsert(List<Contrato__c> novos, Map<Id, Contrato__c> novosMap) {
        ContratoService.notificarEquipe(novosMap.keySet());
    }
}

// 3. Service — lógica de negócio pura, bulkificada
public class ContratoService {
    public static void validar(List<Contrato__c> contratos) {
        for (Contrato__c c : contratos) {
            if (c.DataFim__c < c.DataInicio__c) {
                c.DataFim__c.addError('Data de fim deve ser posterior à data de início');
            }
        }
    }

    public static void calcularValores(List<Contrato__c> contratos) {
        // Exemplo de SOQL fora de loop usando Map
        Set<Id> accountIds = new Set<Id>();
        for (Contrato__c c : contratos) {
            if (c.Account__c != null) accountIds.add(c.Account__c);
        }
        Map<Id, Account> accountsMap = new Map<Id, Account>(
            [SELECT Id, Desconto_Padrao__c FROM Account WHERE Id IN :accountIds]
        );
        for (Contrato__c c : contratos) {
            Account acc = accountsMap.get(c.Account__c);
            if (acc != null) c.Desconto__c = acc.Desconto_Padrao__c;
        }
    }
}
```

---

## Segurança Apex — Hierarquia de Enforcement (2025)

### Recomendação atual do Salesforce

**Opção 1 — USER_MODE (mais recente, recomendado)**
Enforça CRUD + FLS + Sharing em SOQL e DML:
```apex
// SOQL em user mode
List<Account> accounts = [SELECT Id, Name FROM Account WITH USER_MODE];

// DML em user mode
Database.insert(records, AccessLevel.USER_MODE);
Database.update(records, AccessLevel.USER_MODE);
```

**Opção 2 — stripInaccessible (FLS em leitura)**
Para quando user mode não é aplicável (ex: triggers que rodam em system context por design):
```apex
SObjectAccessDecision decision = Security.stripInaccessible(
    AccessType.READABLE,
    [SELECT Id, Name, Campo_Sensivel__c FROM Contrato__c WHERE Id IN :ids]
);
List<Contrato__c> contratos = (List<Contrato__c>) decision.getRecords();
```

**Opção 3 — Schema methods (legacy, ainda válido)**
```apex
// Verificar antes de DML
if (!Schema.sObjectType.Contrato__c.isCreateable()) {
    throw new AuraHandledException('Sem permissão para criar contratos');
}
```

### Sharing keywords
```apex
public with sharing class ContratoController {
    // Enforça sharing rules (OWD + regras de compartilhamento)
    // NÃO enforça CRUD/FLS automaticamente
}

public without sharing class ContratoIntegrationService {
    // Desativa sharing — justificar no comentário
    // Usado em integrações e jobs que precisam de acesso total
}

public inherited sharing class ContratoUtility {
    // Herda sharing do chamador — padrão para classes de utilidade
}
```

### Injeção SOQL — nunca concatenar input do usuário
```apex
// ERRADO — vulnerável a SOQL injection
String query = 'SELECT Id FROM Account WHERE Name = \'' + userInput + '\'';
List<Account> accounts = Database.query(query);

// CORRETO — usar bind variable
String query = 'SELECT Id FROM Account WHERE Name = :userInput';
List<Account> accounts = Database.query(query);

// CORRETO — usar String.escapeSingleQuotes se concatenação for inevitável
String safeInput = String.escapeSingleQuotes(userInput);
```

---

## Padrões de Teste (obrigatórios)

### Estrutura da classe de teste
```apex
@isTest
private class NomeClasseTest {

    @testSetup          // Roda UMA vez antes de todos os métodos
    static void setup() {
        // Criar dados com TestDataFactory
        // NUNCA com SeeAllData=true
    }

    @isTest
    static void testCenario_descricao() {
        // Arrange — buscar ou criar dados adicionais ao @testSetup
        Account acc = [SELECT Id FROM Account LIMIT 1];

        // Act — sempre dentro de startTest/stopTest para reset de governor limits
        Test.startTest();
        List<Contrato__c> resultado = NomeClasse.metodo(acc.Id);
        Test.stopTest();

        // Assert — sempre com mensagem descritiva
        System.assertNotEquals(null, resultado, 'Resultado não deve ser null');
        System.assertEquals(3, resultado.size(), 'Deve retornar exatamente 3 contratos');
    }
}
```

### Regras de ouro para testes
- `SeeAllData=false` sempre (padrão implícito — nunca usar true)
- `@testSetup` para dados reutilizados por múltiplos métodos
- `Test.startTest()` / `Test.stopTest()` resets governor limits — usar sempre
- `System.runAs()` para testar segurança e sharing
- Bulk: sempre testar com 200 registros (limite de trigger em DML único)
- Callouts: sempre usar `Test.setMock(HttpCalloutMock.class, ...)`
- Assertions: verificar tipo + conteúdo, não apenas "não é null"
- Cobrir: positivo + negativo + edge case + bulk = cobertura real

### Mock de callout
```apex
// Dentro da classe de teste
private class MockSucesso implements HttpCalloutMock {
    public HTTPResponse respond(HTTPRequest req) {
        HTTPResponse res = new HTTPResponse();
        res.setStatusCode(200);
        res.setBody('{"id":"123","status":"ok"}');
        res.setHeader('Content-Type', 'application/json');
        return res;
    }
}

@isTest
static void testCallout_respostaSucesso() {
    Test.setMock(HttpCalloutMock.class, new MockSucesso());
    Test.startTest();
    String resultado = IntegracaoService.enviar('dados');
    Test.stopTest();
    System.assertEquals('123', resultado, 'Deve retornar o ID da integração');
}
```

### TestDataFactory — padrão do projeto
```apex
@isTest
public class TestDataFactory {
    public static List<Account> criarAccounts(Integer n, Boolean inserir) {
        List<Account> lista = new List<Account>();
        for (Integer i = 0; i < n; i++) {
            lista.add(new Account(
                Name = 'Empresa Teste ' + i,
                Type = 'Customer'
            ));
        }
        if (inserir) insert lista;
        return lista;
    }
    // Um método por objeto principal do projeto
    // Sempre com parâmetro Boolean inserir para controle de DML
    // Dados realistas, nunca "test" ou lorem ipsum
}
```

---

## Tratamento de Exceções

```apex
// Controllers (@AuraEnabled)
@AuraEnabled
public static List<Contrato__c> getContratos(Id accountId) {
    try {
        return ContratoService.buscarAtivos(accountId);
    } catch (ContratoService.ContratoException e) {
        // Exceção de negócio — mensagem para o usuário
        throw new AuraHandledException(e.getMessage());
    } catch (Exception e) {
        // Exceção técnica — não expor detalhes ao usuário
        System.debug(LoggingLevel.ERROR, 'Erro em getContratos: ' + e.getMessage() + '\n' + e.getStackTraceString());
        throw new AuraHandledException('Ocorreu um erro inesperado. Entre em contato com o suporte.');
    }
}

// Exception customizada (em Service ou domínio relevante)
public class ContratoException extends Exception {}

// Uso
if (contrato.Status__c == 'Expirado') {
    throw new ContratoException('Contrato expirado não pode ser renovado.');
}
```

---

## Nomenclatura (padrão do projeto — CLAUDE.md)

| Tipo | Padrão | Exemplos |
|---|---|---|
| Classe | PascalCase | `ContratoController`, `ClienteService` |
| Trigger | NomeObjeto + Trigger | `ContratoTrigger`, `AccountTrigger` |
| Handler | NomeObjeto + TriggerHandler | `ContratoTriggerHandler` |
| Service | NomeObjeto + Service | `ContratoService`, `NotificacaoService` |
| Teste | NomeClasse + Test | `ContratoServiceTest` |
| Mock | NomeClasse + Mock | `IntegracaoServiceMock` |
| Interface | I + NomeInterface | `IContratoRepository` |
| Exception customizada | NomeContexto + Exception | `ContratoException` |
| Método | camelCase, verbo + substantivo | `buscarAtivos()`, `calcularDesconto()` |
| Variável | camelCase | `contratoAtivo`, `accountsMap` |
| Constante | UPPER_SNAKE_CASE | `STATUS_ATIVO`, `MAX_TENTATIVAS` |


---

## REST API Integration — Padrões (design/rest-integration)

### Regras invioláveis
- NUNCA callout direto em Trigger → usar After Save Flow ou Queueable
- NUNCA credencial, token ou API key no código → sempre Named Credential
- NUNCA URL hard-coded → sempre `callout:NomeCredencial/endpoint`
- SEMPRE timeout configurado → `req.setTimeout(30000)` no mínimo
- SEMPRE log persistente em Custom Object para auditoria
- SEMPRE retry com backoff exponencial para HTTP 5xx e 429

### Limites de callout por contexto

| Contexto | Callouts | Timeout | CPU |
|---|---|---|---|
| Síncrono (trigger, controller) | 100 | 10s | 10s |
| @future | 100 | 60s | 60s |
| Queueable | 100 | 60s | 60s |
| Batch (execute) | 100 por chunk | 60s | 60s |
| Scheduled | 100 | 60s | 60s |

### Hierarquia de padrões de execução

```
Ação do usuário + resposta imediata necessária
    → Síncrono (controller @AuraEnabled)
    → Usar Continuation se tempo > 5s (evita timeout de UI)

Trigger em objeto / evento de negócio
    → Queueable (via After Save Flow ou Trigger Handler)
    → NUNCA chamado diretamente do Trigger

Volume alto / processamento agendado
    → Batch Apex (execute com AllowsCallouts)

Desacoplamento total / alta resiliência
    → Platform Event → Queueable subscriber

Rate limit da API externa < volume Salesforce
    → Chunking no Queueable + backoff
```

### Padrão de Named Credential (2025)

```
External Credential (guarda secrets):
  Setup → Security → External Credentials
  Tipo: OAuth 2.0 / Per User / Custom Headers

Named Credential (referência no código):
  Setup → Security → Named Credentials
  URL: https://api.sistema.com
  External Credential: NomeAPI_EC

Uso no Apex:
  req.setEndpoint('callout:NomeAPI_NC/v1/contratos');
  ← NUNCA: 'https://api.sistema.com/v1/contratos?token=SECRET'
```

### Estrutura de classes para integração (5 camadas)

```
HttpService.cls
    Única responsabilidade: chamadas HTTP
    Zero lógica de negócio
    Métodos: get(), post(), put(), delete()

[Nome]RequestWrapper.cls / [Nome]ResponseWrapper.cls
    Mapeia campos Salesforce ↔ API externa
    Lógica de transformação (datas, moeda, status)
    Método estático fromSObject() para construção

[Nome]Service.cls (with sharing)
    Orquestra: busca dados → monta request → chama HttpService
    Registra log em IntegracaoLog__c
    Lança IntegracaoException com mensagem útil

[Nome]Queueable.cls (implements Queueable, Database.AllowsCallouts)
    Processa em chunks (CHUNK_SIZE = 10 padrão)
    Encadeia próximos chunks
    Retry com backoff via Schedule

IntegracaoLog__c (Custom Object)
    Campos: Contrato__c, HttpStatus__c, Resposta__c,
            Sucesso__c, DataHora__c, Tentativa__c
```

### Retry com backoff exponencial

```apex
// Tentativa 1 → falhou → aguarda 2min → Tentativa 2
// Tentativa 2 → falhou → aguarda 4min → Tentativa 3
// Tentativa 3 → falhou → log final + notificação admin
Integer delayMinutes = (Integer) Math.pow(2, tentativa); // 2, 4, 8...
System.scheduleBatch(new RetryBatch(ids, tentativa + 1), 'Retry', delayMinutes);
```

### Parsing seguro de JSON

```apex
// Tipado — para schemas conhecidos (preferir)
ResponseWrapper resp = (ResponseWrapper) JSON.deserialize(body, ResponseWrapper.class);

// Untyped — para schemas variáveis ou campos extras inesperados
Map<String, Object> data = (Map<String, Object>) JSON.deserializeUntyped(body);
String id = (String) data.get('id');

// Nunca confiar que HTTP 200 = sucesso de negócio
// Verificar response body para application-level errors
if (res.getStatusCode() == 200 && resp.status == 'error') {
    throw new IntegracaoException('Erro de negócio: ' + resp.message);
}
```
