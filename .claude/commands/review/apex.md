---
description: Code review Apex: bulkification, governor limits, CRUD/FLS, trigger handler
argument-hint: [arquivo-ou-classe]
allowed-tools: Read, Bash
---
# Review Apex — Code Review Automatizado

Faz code review completo de código Apex antes do PR, verificando
boas práticas, segurança, performance e conformidade com os padrões
do projeto definidos no CLAUDE.md.

Uso: /project:review/apex
Uso para arquivo específico: /project:review/apex NomeClasse

Referências: .claude/references/apex-best-practices.md

---

## FASE 1 — Identificar escopo

Se $ARGUMENTS foi informado, revisa aquele arquivo.
Se não, lista os arquivos Apex modificados na branch atual:
```bash
git diff develop --name-only | grep -E "\.(cls|trigger)$"
```
Pergunta: "Revisar todos esses arquivos ou um específico?"

---

## FASE 2 — Análise por categoria

Para cada arquivo, analisa as categorias abaixo.
Classifica cada achado como:
- 🔴 BLOCKER: impede o merge — deve ser corrigido antes do PR
- 🟡 WARNING: deve ser corrigido, mas não bloqueia
- 🔵 SUGGESTION: melhoria recomendada

### 2.1 Bulkification e Governor Limits
Verificar:
- SOQL dentro de for loop → 🔴 BLOCKER
- DML dentro de for loop → 🔴 BLOCKER
- Query que pode retornar mais de 50.000 registros sem LIMIT → 🔴 BLOCKER
- Mais de 100 SOQL por transação (contar chamadas encadeadas) → 🔴 BLOCKER
- SOQL em método chamado dentro de loop (indireto) → 🔴 BLOCKER
- Ausência de coleções (List/Set/Map) para processar múltiplos registros → 🟡 WARNING
- Query sem filtro seletivo em objeto com alto volume → 🟡 WARNING
- CPU time risk: loops aninhados em grandes volumes → 🟡 WARNING

Padrão correto:
```apex
// ERRADO — SOQL em loop
for (Account acc : accounts) {
    List<Contact> contacts = [SELECT Id FROM Contact WHERE AccountId = :acc.Id];
}

// CORRETO — SOQL fora do loop com Map
Map<Id, List<Contact>> contactsByAccountId = new Map<Id, List<Contact>>();
Set<Id> accountIds = new Map<Id, Account>(accounts).keySet();
for (Contact c : [SELECT Id, AccountId FROM Contact WHERE AccountId IN :accountIds]) {
    if (!contactsByAccountId.containsKey(c.AccountId)) {
        contactsByAccountId.put(c.AccountId, new List<Contact>());
    }
    contactsByAccountId.get(c.AccountId).add(c);
}
```

### 2.2 Padrão de Arquitetura
Verificar:
- Trigger com lógica de negócio diretamente (não chama Handler) → 🔴 BLOCKER
- Controller LWC (@AuraEnabled) com lógica de negócio inline → 🟡 WARNING
- Ausência de padrão Trigger → Handler → Service → 🟡 WARNING
- Método com mais de 50 linhas → 🟡 WARNING
- Classe com mais de 200 linhas → 🟡 WARNING
- Código duplicado entre classes (mesma lógica em 2+ lugares) → 🟡 WARNING
- Mais de 1 trigger por objeto → 🔴 BLOCKER
- Recursão de trigger sem controle (sem flag estático) → 🔴 BLOCKER

Padrão correto:
```apex
// Trigger (thin) — apenas chama o handler
trigger ContratoTrigger on Contrato__c (before insert, before update, after insert, after update) {
    ContratoTriggerHandler.run();
}

// Handler — roteia para o método correto
public class ContratoTriggerHandler {
    public static void run() {
        if (Trigger.isInsert && Trigger.isBefore) { beforeInsert(Trigger.new); }
        if (Trigger.isUpdate && Trigger.isAfter) { afterUpdate(Trigger.new, Trigger.oldMap); }
    }
    private static void beforeInsert(List<Contrato__c> newContratos) {
        ContratoService.validarContratos(newContratos);
    }
}

// Service — lógica de negócio
public class ContratoService {
    public static void validarContratos(List<Contrato__c> contratos) { ... }
}
```

### 2.3 Segurança (CRUD / FLS / Sharing)
Verificar:
- Classe sem `with sharing` ou `inherited sharing` → 🟡 WARNING
- SOQL sem `WITH USER_MODE` em controller exposto (@AuraEnabled, @RestResource) → 🔴 BLOCKER
- DML sem `AccessLevel.USER_MODE` ou verificação CRUD manual em controller → 🔴 BLOCKER
- Ausência de `Security.stripInaccessible` em dados retornados ao frontend → 🟡 WARNING
- Dynamic SOQL com input do usuário sem escapamento → 🔴 BLOCKER (SOQL Injection)
- `without sharing` sem comentário justificando → 🟡 WARNING

Padrão correto (recomendado 2025):
```apex
// SOQL em user mode — recomendado pelo Salesforce (mais recente)
List<Account> accounts = [SELECT Id, Name FROM Account WITH USER_MODE];

// DML em user mode
Database.insert(records, AccessLevel.USER_MODE);

// Para casos onde user mode não é possível — stripInaccessible
SObjectAccessDecision decision = Security.stripInaccessible(
    AccessType.READABLE,
    [SELECT Id, Name, Valor_Sensivel__c FROM Contrato__c]
);
List<Contrato__c> contratos = (List<Contrato__c>) decision.getRecords();
```

### 2.4 Tratamento de Erros e Exceptions
Verificar:
- Catch vazio (captura exceção sem logar ou tratar) → 🔴 BLOCKER
- Database.insert sem checagem de SaveResult quando parcial é aceito → 🟡 WARNING
- AuraHandledException sem mensagem útil para o usuário → 🟡 WARNING
- Try/catch que engole exceção sem notificação → 🔴 BLOCKER
- Ausência de tratamento de erro em callouts → 🟡 WARNING

Padrão correto:
```apex
// Controllers LWC — AuraHandledException com mensagem útil
try {
    ContratoService.processar(contratoId);
} catch (Exception e) {
    throw new AuraHandledException(
        'Erro ao processar contrato: ' + e.getMessage()
    );
}

// DML com tratamento de resultado parcial
List<Database.SaveResult> results = Database.insert(records, false);
for (Database.SaveResult sr : results) {
    if (!sr.isSuccess()) {
        System.debug(LoggingLevel.ERROR, 'Erro no insert: ' + sr.getErrors());
    }
}
```

### 2.5 Qualidade e Manutenibilidade
Verificar:
- IDs hard-coded (começa com '001', '005', etc.) → 🔴 BLOCKER
- Strings de objeto/campo hard-coded em vez de Schema → 🟡 WARNING
- `System.debug` excessivo em produção (mais de 5 por método) → 🔵 SUGGESTION
- Comentários em inglês (padrão do projeto é português) → 🔵 SUGGESTION
- Variáveis com nome genérico (x, temp, obj, rec) → 🔵 SUGGESTION
- Código comentado (dead code) → 🟡 WARNING
- Ausência de comentários em lógica complexa → 🔵 SUGGESTION
- `@TestVisible` em método privado sem justificativa → 🔵 SUGGESTION

### 2.6 Padrões CLAUDE.md
Verificar conformidade com os padrões definidos no CLAUDE.md do projeto:
- Nomenclatura: PascalCase para classes, camelCase para métodos/variáveis
- Sufixos: Controller, Service, Handler, Test, Mock conforme padrão
- Máximo 200 linhas por classe
- Máximo 1 trigger por objeto

---

## FASE 3 — Relatório de revisão

Gerar relatório estruturado:

```
═══════════════════════════════════════════════
APEX CODE REVIEW — NomeClasse.cls
Branch: feature/nome | Data: [data]
═══════════════════════════════════════════════

BLOCKERS (deve corrigir antes do PR)
─────────────────────────────────────
🔴 [SOQL em loop] linha 45 — método processarContratos()
   SOQL dentro de for loop pode causar LimitException em volumes > 100 registros.
   Mover query para antes do loop usando Set<Id> e Map<Id, Contrato__c>.

🔴 [SEGURANÇA] linha 78 — método getContratosDoCliente()
   @AuraEnabled sem WITH USER_MODE. Expõe dados sem verificação de FLS.
   Adicionar WITH USER_MODE na query ou usar Security.stripInaccessible().

WARNINGS (deve corrigir neste sprint)
──────────────────────────────────────
🟡 [ARQUITETURA] linha 12 — classe ContratoController
   Lógica de negócio no Controller (@AuraEnabled). Mover validação de status
   para ContratoService para manter separação de responsabilidades.

🟡 [RECURSÃO] trigger ContratoTrigger
   Sem controle de recursão. Adicionar flag estático em ContratoTriggerHandler.

SUGGESTIONS (próxima oportunidade)
────────────────────────────────────
🔵 [QUALIDADE] linha 23 — 8 System.debug statements no método principal.
   Reduzir para pontos críticos ou usar LoggingLevel.FINE para filtrar em produção.

APROVADO ✅ / BLOQUEADO 🚫
──────────────────────────
[Status baseado na presença de BLOCKERs]
Cobertura de testes atual: X% (via apex-coverage.csv se disponível)

PRÓXIMOS PASSOS
───────────────
1. Corrigir BLOCKERs listados acima
2. Rodar /project:test/generate após correções
3. Abrir PR após CI verde
```

---

## FASE 4 — Correção assistida (opcional)

Após o relatório, perguntar:
"Quer que eu corrija os BLOCKERs automaticamente?"

Se sim, corrige cada BLOCKER na ordem de severidade,
mostrando o diff antes de aplicar cada mudança.
Pede confirmação item a item.

Após correções: sugere rodar /project:test/plan para
validar que os testes cobrem os cenários afetados.
