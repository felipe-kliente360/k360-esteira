# Salesforce Security Best Practices — Referência para Skills

Referência interna para as skills review-security e design-permissions.
Baseada no Salesforce Security Implementation Guide 2025.

---

## Modelo de Segurança — 4 Camadas

```
CAMADA 1 — OBJETO (CRUD)
  Quem pode criar, ler, editar, deletar registros de um objeto?
  Configurado em: Profiles + Permission Sets

CAMADA 2 — CAMPO (FLS)
  Quem pode ver/editar campos específicos dentro de um objeto?
  Configurado em: Profiles + Permission Sets
  ⚠️ Apex bypassa FLS por padrão — deve ser enforçado no código

CAMADA 3 — REGISTRO (Sharing)
  Quais registros específicos um usuário pode ver?
  Configurado em: OWD + Role Hierarchy + Sharing Rules + Manual Sharing

CAMADA 4 — APEX (Código)
  Verificações programáticas em código customizado
  Ver: apex-best-practices.md → seção Segurança
```

---

## Camada 1 — CRUD (Object-Level Security)

| Permissão | O que permite |
|---|---|
| Read | Ver registros do objeto |
| Create | Criar novos registros |
| Edit | Modificar registros existentes |
| Delete | Deletar registros |
| View All | Ver todos os registros (ignora sharing) |
| Modify All | Ver e editar todos os registros (ignora sharing) |

**Regra:** `View All` e `Modify All` devem ser concedidos apenas a admins.
Usuários comuns nunca devem ter `Modify All` em objetos de negócio.

---

## Camada 2 — FLS (Field-Level Security)

| Opção | Resultado |
|---|---|
| Visible + Editable | Usuário vê e pode editar o campo |
| Visible + Read-Only | Usuário vê mas não pode editar |
| Hidden | Usuário não vê o campo em nenhum contexto |

**Campos sensíveis comuns que devem ter FLS restrito:**
- Dados pessoais (CPF, RG, data de nascimento)
- Dados financeiros (número de conta, valor de salário)
- Dados de saúde (diagnóstico, medicação)
- Credenciais e tokens de integração

**Apex bypassa FLS por padrão:**
```apex
// ERRADO — Apex roda em system mode, bypassa FLS
List<Account> accs = [SELECT Id, Salario__c FROM Account];

// CORRETO — USER_MODE enforça FLS automaticamente
List<Account> accs = [SELECT Id, Salario__c FROM Account WITH USER_MODE];
```

---

## Camada 3 — Record Sharing

### OWD (Org-Wide Defaults) — postura base de acesso

| Configuração | Quem vê os registros |
|---|---|
| Public Read/Write | Todos os usuários |
| Public Read Only | Todos veem, só dono edita |
| Private | Só dono + hierarquia acima |
| Controlled by Parent | Herda do objeto pai (Master-Detail) |

**Regra de ouro:** Começar com **Private** para objetos sensíveis e abrir
acesso via Sharing Rules. Mais fácil adicionar acesso do que remover.

### Role Hierarchy
- Usuários em papéis acima veem registros dos papéis abaixo
- Automático quando OWD não é Public
- Não afeta objetos com "Grant Access Using Hierarchies" desabilitado

### Sharing Rules — abrindo acesso além da hierarquia

| Tipo | Quando usar |
|---|---|
| Owner-based | Compartilhar registros de usuários de um perfil/grupo |
| Criteria-based | Compartilhar registros que atendam critérios de campo |

**Limitações:**
- Sharing Rules só abrem acesso — nunca restringem
- Para restringir além do OWD: usar Restriction Rules (licença específica)
- Sharing Rules não funcionam com objetos em "Public Read/Write"

### Manual Sharing
- Dono do registro pode compartilhar individualmente
- Não recomendado para fluxos de negócio — difícil de auditar
- Indicado apenas para exceções pontuais

---

## Profiles vs Permission Sets — Modelo Recomendado 2025

### Direção do Salesforce: Profiles "thin" + Permission Sets granulares

**Profiles (baseline mínimo):**
- Login hours e login IP ranges
- Default record types
- Page layouts
- Default app
- Configurações de sistema (API enabled, etc.)
- Evitar conceder object/field permissions via Profile

**Permission Sets (acesso aditivo):**
- CRUD de objetos específicos
- FLS de campos específicos
- System permissions específicas (Manage Reports, etc.)
- Modulares: uma PS por "capacidade" de negócio

**Permission Set Groups:**
- Agrupam múltiplas Permission Sets
- Mapeam para uma "função" real (ex: Vendedor, Gestor Comercial)
- Facilitam onboarding e offboarding

**MutingPermissionSet:**
- Remove permissões de um Permission Set Group
- Útil para restrições pontuais sem criar Profile novo

### Exemplo de arquitetura recomendada

```
Profile: "Kliente360_Standard"
  → Login hours: 8h-20h
  → Default app: Sales
  → Sem object permissions

PS: PS_Contrato_Leitura     → Read em Contrato__c + FLS campos básicos
PS: PS_Contrato_Edicao      → Read+Edit em Contrato__c + FLS campos de edição
PS: PS_Relatorio_Avancado   → View Reports, Create Dashboards
PS: PS_API_Access            → API Enabled, Manage Connected Apps

PSG: PSG_Consultor           → PS_Contrato_Leitura + PS_Relatorio_Avancado
PSG: PSG_Gerente_Comercial   → PS_Contrato_Edicao + PS_Relatorio_Avancado + PS_API_Access
```

---

## Checklist de Segurança — Auditoria de Org

### Perfis e Permissões
- [ ] Número de System Admins justificado (máx 3-5 em orgs médias)?
- [ ] Algum perfil não-admin tem "Modify All Data"?
- [ ] Algum perfil não-admin tem "View All Data"?
- [ ] Permissões excessivas em perfis padrão (Standard User, etc.)?
- [ ] Permission Sets granulares ou permissões todas no Profile?
- [ ] Usuários inativos com permissões ainda ativas?

### Campos Sensíveis
- [ ] Campos de dados pessoais (CPF, RG) têm FLS restrito?
- [ ] Campos financeiros sensíveis têm FLS restrito?
- [ ] Campos de integração (tokens, senhas) estão Encrypted ou Hidden?

### Sharing e OWD
- [ ] Objetos sensíveis têm OWD Private?
- [ ] Sharing Rules documentadas com justificativa de negócio?
- [ ] Guest users (Experience Cloud) têm acesso mínimo?
- [ ] "Grant Access Using Hierarchies" desabilitado onde não necessário?

### Código Apex
- [ ] Controllers @AuraEnabled usam WITH USER_MODE ou stripInaccessible?
- [ ] REST Resources (@RestResource) verificam CRUD antes de DML?
- [ ] Classes sem "with sharing" têm comentário justificando?
- [ ] Dynamic SOQL usa bind variables (nunca concatenação de input)?

### Connected Apps e Integrações
- [ ] Connected Apps têm escopos mínimos (não "full access")?
- [ ] Named Credentials usam OAuth 2.0 (não usuario/senha)?
- [ ] External Credentials rotacionadas regularmente?
- [ ] Remote Site Settings limitados aos domínios necessários?

---

## LGPD / Dados Pessoais no Salesforce

Campos que tipicamente contêm dados pessoais (LGPD):

| Campo | Objeto | Classificação LGPD |
|---|---|---|
| CPF, RG, Passaporte | Contact, Lead | Dado pessoal identificador |
| Data de nascimento | Contact, Lead | Dado pessoal |
| Endereço residencial | Contact, Lead | Dado pessoal |
| Informações médicas | Custom | Dado pessoal sensível |
| Dados bancários | Custom | Dado pessoal financeiro |
| Localização GPS | Custom | Dado pessoal |

**Recomendações LGPD no Salesforce:**
- Usar Custom Field com tipo "Encrypted Text" para CPF/dados bancários
- Documentar no CLAUDE.md quais campos são dados pessoais
- Criar Permission Set específica para acesso a dados pessoais sensíveis
- Não armazenar dados pessoais em campos de texto livre
- Implementar processo de exclusão de dados (Right to be Forgotten)
