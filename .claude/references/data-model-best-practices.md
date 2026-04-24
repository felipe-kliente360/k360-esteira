# Salesforce Data Model Best Practices — Referência para Skills

Referência para a skill design-data-model.
Baseada no Salesforce Object Reference e melhores práticas 2025.

---

## Tipos de Relacionamento

| Tipo | Acoplamento | Cascade Delete | Sharing | Roll-up | Máx por objeto |
|---|---|---|---|---|---|
| Master-Detail | Forte | Sim | Herdado do pai | Sim | 2 |
| Lookup | Fraco | Não (opcional) | Independente | Não | 40 (total) |
| Hierarchical | Fraco | Não | Independente | Não | Só no User |
| Many-to-Many | Forte | Via Junction | Herdado de ambos | Via Junction | 2 Master-Detail |
| External Lookup | Fraco | Não | Independente | Não | Separado |

### Quando usar cada um

**Master-Detail:** Registro filho não faz sentido sem o pai.
Ex: `Contrato__c` → `Account` (contrato sem conta não existe).
Cuidado: cascade delete remove todos os filhos ao deletar o pai.

**Lookup:** Relacionamento opcional ou frouxo.
Ex: `Lead.ConvertedAccountId` — lead pode existir sem Account.

**Many-to-Many via Junction:** Dois objetos com relação N:N.
Ex: `Contrato__c` ↔ `Produto__c` via `ContratoItem__c`.

---

## Limites por Objeto

| Recurso | Limite | Alerta |
|---|---|---|
| Total custom objects por org | 3.000 | Varia por edição |
| Custom fields por objeto | 800 | Verificar campos de managed packages |
| Total relationships por objeto | 40 | Master-Detail + Lookup combinados |
| Master-Detail por objeto | 2 | Não pode aumentar |
| Roll-up Summary fields | 40 | Custoso em performance |
| Validation Rules | 500 | Por objeto |
| Fields em um Record Type | Sem limite declarado | — |
| Child records em Master-Detail | Recomendado: < 10.000 | Performance de queries |
| Lookup Filters | Sem limite declarado | — |

---

## Tipos de Campo — Escolhas comuns

| Necessidade | Tipo recomendado | Evitar |
|---|---|---|
| Identificador externo (código) | Text + External ID | Autonumber (não permite valor manual) |
| Moeda brasileira | Currency (Locale BRL) | Number (sem formatação) |
| Data sem hora | Date | DateTime (complexidade desnecessária) |
| Lista de valores | Picklist | Text (sem controle de valores) |
| Múltipla escolha | Multi-select Picklist | Text (difícil de filtrar) |
| Texto longo | Long Text Area (até 131.072 chars) | Text (limite 255 chars) |
| CPF, dados sensíveis | Encrypted Text | Text simples |
| Fórmula de cálculo | Formula | Flow + campo regular (desnecessário) |
| Contagem de filhos | Roll-up Summary (COUNT) | Formula com SOQL |
| Chave de integração | Text + External ID + Unique | Id do Salesforce |

---

## Anti-Patterns de Data Model

### Objeto "Deus"
❌ Um único objeto com 400+ campos cobrindo múltiplos processos.
✅ Separar em objetos distintos com relacionamentos.

### Campo de Status como Texto Livre
❌ `Status__c` como Text — usuários digitam "ativo", "Ativo", "ATIVO".
✅ `Status__c` como Picklist com valores controlados.

### Relacionamentos em Cadeia Excessiva
❌ `D__c` → `C__c` → `B__c` → `A__c` — 4 níveis de hierarquia.
✅ Máximo 3 níveis em Master-Detail. Rever se o modelo está correto.

### Dados Calculados em Campos Regulares
❌ Campo `TotalContratos__c` populado por Apex manualmente.
✅ Roll-up Summary (se Master-Detail) ou Formula Field.

### IDs Hard-Coded em Campos de Lookup
❌ Campo `EquipeResponsavel__c` com ID fixo de um grupo.
✅ Relacionamento Lookup com Group ou Queue.

### Muitos Custom Fields em Standard Objects
❌ 200 custom fields em Account.
✅ Criar objeto relacionado para dados específicos do negócio.

---

## Checklist de Modelagem

Antes de criar objeto ou campo, verificar:

- [ ] O objeto tem um propósito único e bem definido?
- [ ] O relacionamento com outros objetos está mapeado?
- [ ] Master-Detail ou Lookup? (ver critérios acima)
- [ ] O tipo de campo é o mais adequado para os dados?
- [ ] Campos de dados pessoais estão identificados como tal?
- [ ] O objeto precisa de RecordTypes (múltiplos processos diferentes)?
- [ ] Haverá roll-up summary necessário (só possível com Master-Detail)?
- [ ] O nome da API segue o padrão (sem prefixo de empresa)?
- [ ] O objeto terá mais de 10.000 registros por pai? (performance)
- [ ] Já existe objeto padrão que atende a necessidade?

---

## Objetos Padrão do Salesforce — Referência B2B

| Objeto | API Name | Uso principal |
|---|---|---|
| Conta | Account | Empresa cliente |
| Contato | Contact | Pessoa física na empresa |
| Oportunidade | Opportunity | Negociação/venda em andamento |
| Lead | Lead | Prospecto não qualificado |
| Caso | Case | Ticket de suporte |
| Produto | Product2 | Catálogo de produtos |
| Tabela de Preços | Pricebook2 | Preços por contexto |
| Item de Oportunidade | OpportunityLineItem | Produtos numa oportunidade |
| Contrato | Contract | Contrato formal (padrão SF) |
| Tarefa | Task | Atividade pontual |
| Evento | Event | Reunião/compromisso |

Para negócios B2B complexos da Kliente 360, tipicamente adiciona-se:
- `Contrato__c` (custom) — contratos recorrentes de sustentação
- `Proposta__c` (custom) — propostas comerciais
- `Parceiro__c` (custom) — rede de parceiros
