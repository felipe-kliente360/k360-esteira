---
name: review-apex
description: Apex code review (bulkification, governor limits, CRUD/FLS, trigger handler, sharing). Use when user asks to review Apex (.cls, .trigger), pre-PR check, "esta correto?", "tem problema?", "code review", "revisa essa classe", or when modifying/creating Apex files.
allowed-tools: Read, Bash, Edit
---

# Review Apex — Auto-invoked Code Review

Faz code review estruturado de Apex Class ou Trigger seguindo padroes
CLAUDE.md (bulkification, governor limits, CRUD/FLS, arquitetura
Trigger->Handler->Service, 200 linhas max, 85% cobertura).

Quando aplicar:
- Usuario menciona "revisar", "review", "verifica", "esta certo" + arquivo Apex
- Usuario pede analise pre-PR de codigo Apex
- Apos editar `.cls` ou `.trigger` significativo
- Antes de commitar mudanca em Apex

Para workflow completo interativo com correcao assistida, executar:
`/project:review/apex [arquivo]`

Referencia detalhada: `.claude/references/apex-best-practices.md`

---

## Escopo

Se arquivo nao especificado, listar Apex modificado:
```bash
git diff develop --name-only | grep -E "\.(cls|trigger)$"
```

## Categorias de analise (classificar achados)

- **BLOCKER** — impede merge
- **WARNING** — corrigir nesta sprint
- **SUGGESTION** — melhoria recomendada

### 1. Bulkification e Governor Limits
- SOQL/DML em for loop -> BLOCKER
- Query >50k registros sem LIMIT -> BLOCKER
- SOQL indireto em loop (metodo chamado dentro) -> BLOCKER
- Query sem filtro seletivo em objeto grande -> WARNING
- Loops aninhados em volume -> WARNING (CPU)

### 2. Arquitetura (CLAUDE.md)
- Trigger com logica direta (sem Handler) -> BLOCKER
- >1 trigger por objeto -> BLOCKER
- Recursao trigger sem flag estatico -> BLOCKER
- @AuraEnabled controller com logica de negocio -> WARNING
- Classe >200 linhas -> WARNING
- Metodo >50 linhas -> WARNING

### 3. Seguranca (CRUD/FLS)
- @AuraEnabled / @RestResource sem `WITH USER_MODE` ou `stripInaccessible` -> BLOCKER
- DML sem `AccessLevel.USER_MODE` em controller exposto -> BLOCKER
- Dynamic SOQL com input usuario sem escapamento -> BLOCKER (SOQL Injection)
- Classe sem `with sharing`/`inherited sharing` -> WARNING
- `without sharing` sem comentario justificando -> WARNING

### 4. Tratamento de Erros
- Catch vazio -> BLOCKER
- Try/catch que engole excecao sem notificar -> BLOCKER
- AuraHandledException sem mensagem util -> WARNING
- Callout sem tratamento de erro -> WARNING

### 5. Qualidade
- IDs hard-coded ('001...', '005...') -> BLOCKER
- Strings de objeto/campo hard-coded vs Schema -> WARNING
- Codigo comentado (dead code) -> WARNING
- System.debug excessivo (>5/metodo) -> SUGGESTION

## Padroes corretos (referencias rapidas)

```apex
// SOQL fora de loop com Map
Set<Id> ids = new Map<Id, Account>(accounts).keySet();
Map<Id, List<Contact>> byAccount = new Map<Id, List<Contact>>();
for (Contact c : [SELECT Id, AccountId FROM Contact WHERE AccountId IN :ids]) { ... }

// User mode (recomendado 2025)
List<Account> a = [SELECT Id, Name FROM Account WITH USER_MODE];
Database.insert(records, AccessLevel.USER_MODE);

// Trigger thin
trigger ContratoTrigger on Contrato__c (before insert) {
    ContratoTriggerHandler.run();
}
```

## Formato do relatorio

```
APEX REVIEW — [arquivo]
═══════════════════════
BLOCKERS (X)  — listar com linha + descricao + correcao sugerida
WARNINGS (Y)  — idem
SUGGESTIONS (Z) — idem
STATUS: APROVADO / BLOQUEADO
```

Apos relatorio, oferecer correcao automatizada dos BLOCKERS com confirmacao item-a-item.
