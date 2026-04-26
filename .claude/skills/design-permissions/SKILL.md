---
name: design-permissions
description: Design Profiles thin + Permission Sets + PSGs + access matrix + OWD (Salesforce 2025 best practice). Use when user mentions "perfis", "permission set", "permissoes", "PSG", "OWD", "sharing rules", "acessos", "papeis", or designing security architecture for new project.
allowed-tools: Read, Write, Bash
---

# Design Permissions — Auto-invoked Security Architecture

Projeta arquitetura de Profiles e Permission Sets seguindo modelo recomendado
Salesforce 2025: Profiles "thin" (so config sistema) + Permission Sets
granulares por capacidade + PSGs por papel de negocio.

Quando aplicar:
- Usuario menciona "criar permission set", "dar acesso", "que perfil usar"
- Modelagem de seguranca para projeto/processo novo
- Antes de modificar Profile/PermissionSet/PSG no Setup

Workflow interativo: `/project:design/permissions`

Referencia: `.claude/references/security-best-practices.md`

---

## Coleta

1. Papeis/funcoes de usuario (Consultor, Gerente, Admin Suporte, Integracao API)
2. Para cada papel: objetos que precisa acessar
3. Campos sensiveis com FLS restrito
4. Visibilidade de dados entre usuarios (OWD)
5. Quantidade aproximada por papel
6. Usuarios de integracao / sistemas externos

## Inventario org via MCP

```sql
SELECT Id, Name, UserType FROM Profile ORDER BY Name LIMIT 50

SELECT Id, Name, Label, IsOwnedByProfile FROM PermissionSet
WHERE IsOwnedByProfile = false AND NamespacePrefix = null

SELECT Id, DeveloperName, MasterLabel FROM PermissionSetGroup
```

```bash
find force-app -name "*.profile-meta.xml" -o -name "*.permissionset-meta.xml"
```

## Principios aplicados

1. Profiles "thin": so configuracoes sistema, sem object/field permissions
2. Permission Sets granulares: uma PS por capacidade
3. Permission Set Groups: agrupam PSs por papel real
4. Least Privilege: minimo necessario
5. Nunca Modify All Data em perfil nao-admin
6. Usuarios integracao: perfil + PSs dedicados

## Profiles propostos

```
Profile: Kliente360_Standard
  - Login hours, locale pt_BR, timezone America/Sao_Paulo
  - Default app: Sales
  - SEM object permissions (tudo via PS)
  - API Enabled: FALSE (ativar via PS_API_Access)

Profile: Kliente360_Integration
  - API Enabled: TRUE
  - Login hours: 24/7
  - IP Ranges: restrito ao sistema externo
```

## Permission Sets granulares

```
PS_Contrato_Leitura       — Read Contrato + Read Account
PS_Contrato_Edicao        — Read+Edit+Create + campos editaveis
PS_Contrato_Financeiro    — FLS Read em ValorMensal/Desconto/Custo
PS_Opportunity_Full       — CRUD + custom fields
PS_API_Access             — API Enabled
PS_RelatoriosAvancados    — Create/Customize Reports + Dashboards
PS_SetupLimitado          — Manage Users + Manage PS (sem Modify All Data)
```

## Permission Set Groups por papel

```
PSG_Consultor
  → PS_Contrato_Leitura + PS_Opportunity_Full + PS_RelatoriosAvancados
  Sem PS_Contrato_Financeiro (consultor nao ve valores)

PSG_Gerente_Comercial
  → PS_Contrato_Edicao + PS_Contrato_Financeiro + PS_Opportunity_Full
  + PS_RelatoriosAvancados + PS_SetupLimitado

PSG_Integracao_ERP
  → PS_Contrato_Edicao + PS_API_Access

SYSTEM ADMINISTRATOR — manter max 3-5 usuarios
```

## OWD recomendado

| Objeto | OWD | Justificativa |
|--------|-----|---------------|
| Account | Public Read Only | Todos veem, so dono edita |
| Contact | Controlled by Parent | Herda Account |
| Opportunity | Private | Sensivel por segmento |
| Contrato__c | Private | Dados financeiros |
| Case | Public Read Only | Suporte ve todos |

Sharing Rules:
- Contrato__c: Account.Region = 'Sul' -> compartilha com Role "Gerente Sul"

## Matriz de acesso

```
              Consultor  Gerente  Admin   Integracao
Account       R          R/E      R/E/C   R/E
Contact       R          R/E/C    R/E/C   R/E
Opportunity   R/E/C      R/E/C/D  R/E/C   R
Contrato__c   R          R/E      R/E/C   R/E/C
  ValorMensal —          R/E      R/E     R/E
Case          —          R        R/E/C   —
```

## Checklist seguranca

- [ ] Nenhum nao-admin tem Modify/View All Data
- [ ] Profiles sao "thin"
- [ ] PS granulares (uma por capacidade)
- [ ] Integracao com IP Range dedicado
- [ ] OWD Private para objetos sensiveis
- [ ] FLS restrito em campos financeiros/pessoais
- [ ] Total System Admins <=5
- [ ] Nomenclatura PS_/PSG_ consistente

## Proximos passos

```
1. Setup → Profiles → ajustar Kliente360_Standard
2. Setup → Permission Sets → criar cada PS
3. Setup → Permission Set Groups → criar PSGs
4. Setup → Sharing Settings → ajustar OWD
5. Setup → Users → atribuir PSGs
6. Apos implementar: /project:setup/retrieve-org
7. Validar: skill review-security
```
