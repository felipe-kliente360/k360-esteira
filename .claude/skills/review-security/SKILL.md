---
name: review-security
description: Salesforce security audit (CRUD/FLS, OWD+Sharing, Apex security, LGPD). Use when user mentions "seguranca", "security", "permissoes", "FLS", "CRUD", "sharing", "OWD", "LGPD", "auditoria", asks if code is secure, edits Profile/PermissionSet/sharingRules XML, or modifies @AuraEnabled/@RestResource.
allowed-tools: Read, Bash, Edit
---

# Review Security — Auto-invoked Security Audit

Auditoria de seguranca cobrindo as 4 camadas Salesforce + LGPD.

Quando aplicar:
- Usuario menciona "seguranca", "auditoria", "permissoes", "FLS", "OWD"
- Pre-deploy producao
- Edicao de Profile, PermissionSet, sharingRules
- Codigo @AuraEnabled, @RestResource sem WITH USER_MODE
- Mencao a "dados pessoais", "LGPD", "compliance"

Workflow completo: `/project:review/security [modo]` onde modo = `apex|profiles|sharing|lgpd|completo`

Referencia: `.claude/references/security-best-practices.md`

---

## Camadas de seguranca Salesforce

### Camada 1+2 — CRUD e FLS (Profiles + Permission Sets)

Verificar:
- System Admins ativos: alvo <=5 (consultar via MCP `SELECT COUNT(Id) FROM User WHERE Profile.Name='System Administrator' AND IsActive=true`)
- "Modify All Data"/"View All Data" em perfil nao-admin -> CRITICO
- Profile "thin" + PSGs (modelo recomendado 2025) vs permissoes no profile
- Campos sensiveis com FLS restrito por perfil

```bash
# Profiles e Permission Sets
find force-app -name "*.profile-meta.xml" -o -name "*.permissionset-meta.xml"
```

### Camada 3 — Sharing (OWD + Sharing Rules)

Verificar:
- Objetos sensiveis (Contrato__c) com OWD Public Read/Write -> CRITICO
- Sharing Rules sem criterio documentado
- Guest users com acesso alem do necessario

```bash
find force-app -name "*.sharingRules-meta.xml"
cat force-app/main/default/settings/Security.settings-meta.xml 2>/dev/null
```

### Camada 4 — Apex

```bash
# Sem with sharing
grep -rL "with sharing\|without sharing\|inherited sharing" force-app --include="*.cls"

# Dynamic SOQL (risco SOQL Injection)
grep -rn "Database.query\|Database.countQuery" force-app --include="*.cls"

# AuraEnabled sem USER_MODE
grep -rn "@AuraEnabled" force-app --include="*.cls" -A5 | grep -v "USER_MODE\|stripInaccessible"

# without sharing sem comentario
grep -rn "without sharing" force-app --include="*.cls"
```

Achados:
- @AuraEnabled sem WITH USER_MODE -> CRITICO (FLS bypass)
- @RestResource sem CRUD check antes de DML -> CRITICO
- Database.query com input usuario concatenado -> CRITICO (SOQL Injection)
- without sharing sem justificativa -> WARNING

### LGPD / Dados pessoais

```bash
grep -r "CPF\|RG\|Nascimento\|Endereco\|Salario\|Cartao" force-app --include="*.field-meta.xml" -l
```

Verificar:
- Campos pessoais com FLS restrito?
- Sensiveis usam tipo `Encrypted Text`?
- Processo documentado de exclusao de dados?

## Padroes corretos

```apex
// User mode (recomendado)
List<Account> accounts = [SELECT Id, Name FROM Account WITH USER_MODE];
Database.insert(records, AccessLevel.USER_MODE);

// stripInaccessible para casos especiais
SObjectAccessDecision decision = Security.stripInaccessible(
    AccessType.READABLE,
    [SELECT Id, Valor__c FROM Contrato__c]
);
```

## Relatorio

```
AUDITORIA SEGURANCA — [escopo]
══════════════════════════════
CAMADA 1+2 — [achados CRUD/FLS]
CAMADA 3   — [achados Sharing]
CAMADA 4   — [achados Apex]
LGPD       — [campos pessoais sem protecao]

PRIORIZACAO
1. (Imediato) [SOQL Injection, FLS bypass]
2. (Sprint)   [USER_MODE em todos AuraEnabled]
3. (Mes)      [Reduzir System Admins]

STATUS: APROVADO / ATENCAO / CRITICO
```

Oferecer correcao automatica dos achados de codigo.
Para achados declarativos (Profile, OWD), gerar instrucoes para Setup.
