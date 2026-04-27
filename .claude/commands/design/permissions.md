---
description: Profiles thin + Permission Sets + PSGs + matriz objeto × papel + OWD
allowed-tools: Read, Write
---
# Design Permissions — Arquitetura de Profiles e Permission Sets

Projeta a estrutura de Profiles e Permission Sets para um projeto
seguindo o modelo recomendado pelo Salesforce em 2025:
Profiles "thin" como baseline + Permission Sets granulares por capacidade.

Uso: /project:design/permissions

Referências: .claude/references/security-best-practices.md

---

## FASE 1 — Coleta de requisitos

Perguntar ao usuário:

```
1. Quais são os papéis/funções de usuário que vão usar o Salesforce?
   (ex: Consultor, Gerente Comercial, Admin de Suporte, Integração API)

2. Para cada papel, quais objetos eles precisam acessar?
   (ex: Consultor vê Contratos e Accounts, mas não mexe em configurações)

3. Existem campos sensíveis que apenas alguns papéis podem ver?
   (ex: apenas Gerente vê o campo ValorMensal__c)

4. Os dados de cada usuário devem ser visíveis para outros? (OWD)
   (ex: vendedor vê apenas seus contratos, ou os do time todo?)

5. Quantos usuários aproximadamente em cada papel?

6. Há usuários de integração ou sistemas externos?
   (precisam de perfil/permissões específicas)
```

---

## FASE 2 — Consultar estrutura atual via MCP

```bash
# Profiles existentes
sf data query \
  --query "SELECT Id, Name, UserType FROM Profile ORDER BY Name LIMIT 50" \
  --target-org k360-dev

# Permission Sets existentes (não de managed packages)
sf data query \
  --query "SELECT Id, Name, Label, IsOwnedByProfile FROM PermissionSet WHERE IsOwnedByProfile = false AND NamespacePrefix = null ORDER BY Name LIMIT 100" \
  --target-org k360-dev

# Permission Set Groups existentes
sf data query \
  --query "SELECT Id, DeveloperName, MasterLabel FROM PermissionSetGroup ORDER BY DeveloperName LIMIT 50" \
  --target-org k360-dev
```

Ler metadados do retrieve:
```bash
find force-app -name "*.profile-meta.xml" -o -name "*.permissionset-meta.xml" | head -30
```

---

## FASE 3 — Proposta de arquitetura

### 3.1 — Princípios aplicados

```
MODELO PROPOSTO — Princípios
──────────────────────────────
1. Profiles "thin": apenas configurações de sistema, sem object/field permissions
2. Permission Sets granulares: uma PS por "capacidade" de negócio
3. Permission Set Groups: agrupam PSs para mapear papéis reais
4. Least Privilege: cada papel recebe o mínimo necessário para fazer seu trabalho
5. Nunca Modify All Data em perfis não-admin
6. Usuários de integração têm perfil e PSs dedicados
```

### 3.2 — Profile(s) recomendado(s)

```
PROFILES
─────────
Profile: Kliente360_Standard
  → Todos os usuários comuns usam este perfil
  → Configurações:
     - Login hours: 7h-23h (seg-sex), 8h-20h (fim de semana)
     - Default app: Sales (ou o app principal do cliente)
     - Locale: Portuguese (Brazil)
     - Time zone: America/Sao_Paulo
     - Sem object permissions (tudo via Permission Sets)
     - API Enabled: FALSE (por padrão — ativar via PS se necessário)

Profile: Kliente360_Integration
  → Usuários de sistemas de integração externos
  → Configurações:
     - API Enabled: TRUE
     - Login hours: sem restrição (integrações 24/7)
     - IP Ranges: restrito ao IP do sistema externo
     - Sem interface de login humano
```

### 3.3 — Permission Sets propostos

```
PERMISSION SETS GRANULARES
───────────────────────────
(uma PS por "capacidade" — podem ser combinadas livremente)

OBJETOS — Acesso básico:
PS_Contrato_Leitura
  → Contrato__c: Read, View All Fields básicos
  → Account: Read (necessário para ver Account relacionada)

PS_Contrato_Edicao
  → Contrato__c: Read + Edit + Create
  → Campos editáveis: Status__c, DataFim__c, ValorMensal__c

PS_Contrato_Financeiro
  → Contrato__c: FLS Read em campos financeiros sensíveis
    (ValorMensal__c, Desconto__c, CustoServico__c)
  → Apenas para papéis com acesso financeiro

PS_Opportunity_Full
  → Opportunity: Read + Create + Edit + Delete
  → Standard fields + custom fields do projeto

SISTEMA:
PS_API_Access
  → API Enabled: TRUE
  → Para usuários que precisam de acesso API

PS_RelatoriosAvancados
  → Create and Customize Reports
  → Create and Customize Dashboards
  → View All Reports (se necessário)

PS_SetupLimitado
  → Manage Users (para onboarding de novos usuários)
  → Manage Permission Sets (para atribuição)
  → SEM Modify All Data, SEM Customize Application
```

### 3.4 — Permission Set Groups por papel

```
PERMISSION SET GROUPS — Mapeamento de papéis
─────────────────────────────────────────────

PSG: PSG_Consultor
  Inclui:
  → PS_Contrato_Leitura
  → PS_Opportunity_Full
  → PS_RelatoriosAvancados
  Não inclui: PS_Contrato_Financeiro (consultores não veem valores)

PSG: PSG_Gerente_Comercial
  Inclui:
  → PS_Contrato_Edicao
  → PS_Contrato_Financeiro
  → PS_Opportunity_Full
  → PS_RelatoriosAvancados
  → PS_SetupLimitado

PSG: PSG_Integracao_ERP
  Inclui:
  → PS_Contrato_Edicao (para sincronizar contratos)
  → PS_API_Access
  Aplica-se a: usuário de integração do ERP

SYSTEM ADMINISTRATOR
  → Profile padrão Salesforce
  → Manter com máximo 3-5 usuários
  → Para: Admin principal + 1-2 backups técnicos
```

### 3.5 — OWD recomendado

```
ORG-WIDE DEFAULTS RECOMENDADOS
──────────────────────────────
Objeto          OWD              Justificativa
─────────────── ──────────────── ──────────────────────────────────
Account         Public Read Only  Todos veem contas, só dono edita
Contact         Controlled by Parent (Account)
Opportunity     Private          Oportunidades são sensíveis por segmento
Contrato__c     Private          Contratos têm dados financeiros sensíveis
Case            Public Read Only  Suporte deve ver todos os casos

Sharing Rules a criar:
→ Contrato__c: Critério "Account.Region = 'Sul'" → compartilha com Role "Gerente Sul"
→ Opportunity: Critério "Owner.Profile = 'Consultor'" → compartilha com Role acima
```

---

## FASE 4 — Matriz de acesso

```
MATRIZ DE ACESSO — Objetos × Papéis
═════════════════════════════════════════════════════

                   Consultor  Gerente  Admin   Integração
                   ─────────  ───────  ──────  ──────────
Account            R          R/E      R/E/C   R/E
Contact            R          R/E/C    R/E/C   R/E
Opportunity        R/E/C      R/E/C/D  R/E/C   R
Contrato__c        R          R/E      R/E/C   R/E/C
  ValorMensal__c   —          R/E      R/E     R/E
  Status__c        R          R/E      R/E     R/E
Case               —          R        R/E/C   —

R=Read, E=Edit, C=Create, D=Delete, —=Sem acesso
```

---

## FASE 5 — Checklist de segurança

- [ ] Nenhum perfil não-admin tem Modify All Data?
- [ ] Nenhum perfil não-admin tem View All Data?
- [ ] Profiles são "thin" (sem object permissions)?
- [ ] Permission Sets são granulares (uma por capacidade)?
- [ ] Usuários de integração têm perfil e IP Range dedicados?
- [ ] OWD começa como Private para objetos sensíveis?
- [ ] Campos financeiros/pessoais têm FLS restrito?
- [ ] Total de System Admins ≤ 5?
- [ ] Permission Set Groups mapeiam papéis reais de negócio?
- [ ] Nomenclatura segue padrão PS_, PSG_ do projeto?

---

## FASE 6 — Próximos passos

```
✅ Arquitetura de permissões definida!

Implementação (feita no navegador Salesforce):
1. Setup → Profiles → ajustar Kliente360_Standard
2. Setup → Permission Sets → criar cada PS
3. Setup → Permission Set Groups → criar PSGs
4. Setup → Sharing Settings → ajustar OWD
5. Setup → Users → atribuir PSGs a cada usuário

Após implementar, versionar via retrieve:
/project:setup/retrieve-org (traz profiles e permissionsets)

Validar segurança:
/project:review/security profiles
```
