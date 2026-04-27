---
description: Auditoria de segurança: CRUD/FLS, OWD+Sharing, Apex security, LGPD
argument-hint: [modo:completo|apex|profiles|sharing|lgpd]
allowed-tools: Read, Bash
---
# Review Security — Auditoria de Segurança Salesforce

Faz auditoria completa de segurança da org ou de um componente específico,
verificando as 4 camadas do modelo de segurança Salesforce.

Uso: /project:review/security           (auditoria completa)
Uso: /project:review/security apex      (foca em código Apex)
Uso: /project:review/security profiles  (foca em Profiles e Permission Sets)
Uso: /project:review/security sharing   (foca em OWD e Sharing Rules)

Referências: .claude/references/security-best-practices.md

---

## FASE 1 — Definir escopo

Com base em $ARGUMENTS, define o foco:
- Sem argumento → auditoria completa das 4 camadas
- `apex`     → Camada 4 (código)
- `profiles` → Camada 1+2 (CRUD + FLS em Profiles e Permission Sets)
- `sharing`  → Camada 3 (OWD + Role Hierarchy + Sharing Rules)
- `lgpd`     → Dados pessoais e conformidade

---

## FASE 2 — Coleta de dados via MCP

Consultar a org via MCP para coletar evidências reais:

```bash
# Usuários ativos sem login recente (30+ dias)
sf data query \
  --query "SELECT Id, Name, Username, Profile.Name, LastLoginDate FROM User WHERE IsActive = true AND LastLoginDate < LAST_N_DAYS:30 ORDER BY LastLoginDate ASC NULLS FIRST LIMIT 50" \
  --target-org k360-dev

# Contagem de System Admins ativos
sf data query \
  --query "SELECT COUNT(Id) FROM User WHERE Profile.Name = 'System Administrator' AND IsActive = true" \
  --target-org k360-dev

# Permission Sets atribuídas por usuário
sf data query \
  --query "SELECT Assignee.Name, PermissionSet.Name FROM PermissionSetAssignment WHERE PermissionSet.IsOwnedByProfile = false ORDER BY Assignee.Name LIMIT 100" \
  --target-org k360-dev
```

Ler metadados do retrieve para análise estática:
```bash
# Profiles
find force-app -name "*.profile-meta.xml" | head -20

# Permission Sets
find force-app -name "*.permissionset-meta.xml" | head -20

# Apex com without sharing
grep -r "without sharing" force-app --include="*.cls" -l

# Apex sem with sharing
grep -rL "with sharing\|without sharing\|inherited sharing" force-app --include="*.cls"

# Dynamic SOQL
grep -r "Database.query\|Database.countQuery" force-app --include="*.cls" -n

# Sem USER_MODE em AuraEnabled
grep -r "@AuraEnabled" force-app --include="*.cls" -A5 | grep -v "USER_MODE\|stripInaccessible"
```

---

## FASE 3 — Análise por camada

### Camada 1+2 — CRUD e FLS (Profiles e Permission Sets)

Verificar nos arquivos de Profile e Permission Set:
- System Admin: quantidade de usuários com esse perfil
- "Modify All Data" ou "View All Data" em perfis não-admin
- Permissões excessivas para o papel de negócio descrito
- Objetos com Create/Delete em perfis que deveriam ter só Read
- Campos sensíveis visíveis em perfis que não deveriam ver
- Permission Sets com escopo muito amplo (deveriam ser granulares)
- Modelo Profiles "thin" + Permission Sets vs permissões todas no Profile

### Camada 3 — Sharing (OWD + Sharing Rules)

Ler configurações do retrieve:
```bash
find force-app -name "*.sharingRules-meta.xml" | head -20
cat force-app/main/default/settings/Security.settings-meta.xml 2>/dev/null
```

Verificar:
- Objetos sensíveis com OWD Public Read/Write (deveria ser Private)
- Sharing Rules sem critério de negócio documentado
- Guest users (Experience Cloud) com acesso além do necessário
- Ausência de Sharing Rules onde há OWD Private mas acesso legítimo necessário

### Camada 4 — Apex

Para cada classe Apex:
- `without sharing` sem comentário justificando → 🟡 WARNING
- Controller `@AuraEnabled` sem `WITH USER_MODE` ou `stripInaccessible` → 🔴 BLOCKER
- `@RestResource` sem verificação CRUD antes de DML → 🔴 BLOCKER
- `Database.query(` com variável de input do usuário concatenada → 🔴 BLOCKER (SOQL Injection)
- Classe sem keyword sharing (herda sistema, não usuário) → 🟡 WARNING

### LGPD / Dados Pessoais

Identificar campos que contêm dados pessoais:
```bash
grep -r "CPF\|RG\|Passaporte\|Nascimento\|Endereco\|Salario\|Banco\|Conta\|Cartao" \
  force-app --include="*.field-meta.xml" -l
```

Verificar:
- Campos pessoais têm FLS restrito?
- Campos sensíveis usam tipo "Encrypted Text"?
- Existe processo documentado de exclusão de dados?

---

## FASE 4 — Relatório de auditoria

```
═══════════════════════════════════════════════════════
AUDITORIA DE SEGURANÇA — [ORG_ALIAS]
Data: [data] | Escopo: [completa/apex/profiles/sharing]
═══════════════════════════════════════════════════════

RESUMO EXECUTIVO
────────────────
Achados críticos:    X
Achados de atenção:  Y
Achados informativos:Z
Status geral: APROVADO ✅ / ATENÇÃO 🟡 / CRÍTICO 🔴

CAMADA 1+2 — CRUD e FLS
─────────────────────────
🔴 [CRÍTICO] 12 usuários com perfil System Administrator ativo
   Recomendado: máx 3-5 admins. Auditar e reclassificar.

🟡 [ATENÇÃO] Profile "Sales User" tem Delete em Opportunity
   Vendedores tipicamente não devem deletar oportunidades.
   Remover permissão Delete e criar aprovação se necessário.

CAMADA 3 — SHARING
────────────────────
🟡 [ATENÇÃO] Objeto Contrato__c tem OWD "Public Read/Write"
   Contratos de todos os clientes visíveis a todos os usuários.
   Recomendado: OWD Private + Sharing Rules por equipe/região.

CAMADA 4 — APEX
─────────────────
🔴 [CRÍTICO] ContratoController.getContratos() — linha 23
   @AuraEnabled sem WITH USER_MODE. FLS não enforçado.
   Usuários podem ver campos que não têm permissão no Profile.

🔴 [CRÍTICO] SearchController.buscar() — linha 67
   Dynamic SOQL com input do usuário concatenado.
   Vulnerável a SOQL Injection.

LGPD
─────
🟡 [ATENÇÃO] Campo CPF__c em Contact — tipo Text simples
   Dado pessoal identificador em campo não criptografado.
   Recomendado: migrar para tipo Encrypted Text.

PRÓXIMOS PASSOS PRIORIZADOS
─────────────────────────────
1. (Imediato) Corrigir SOQL Injection em SearchController
2. (Esta sprint) Adicionar USER_MODE em todos os @AuraEnabled
3. (Próxima sprint) Revisar e reduzir quantidade de System Admins
4. (Próximo mês) Migrar OWD de Contrato__c para Private
```

---

## FASE 5 — Correção assistida (opcional)

Para achados de código (Camada 4), perguntar:
"Quer que eu corrija os achados críticos no código agora?"

Se sim, aplica correções em ordem de severidade com confirmação.
Para achados declarativos (Profiles, OWD), gerar instruções passo a passo
de como configurar no Setup do navegador Salesforce.
