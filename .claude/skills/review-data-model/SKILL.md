---
name: review-data-model
description: Data model review (custom objects, fields, relationships, picklists, RecordTypes, naming, limites). Use when user asks to review data model, edits files in force-app/main/default/objects/**, mentions "modelo de dados" + "review/revisar", "esta certo o objeto/campo", or before opening PR with object/field changes.
allowed-tools: Read, Bash, Edit
---

# Review Data Model — Auto-invoked Schema Review

Code review de Custom Objects, Custom Fields, Relationships, RecordTypes,
Validation Rules e Picklists em `force-app/main/default/objects/**`.

Foco: nomenclatura consistente, integridade referencial, limites de
plataforma, performance de query, governanca de picklists.

Quando aplicar:
- Edicoes em `force-app/main/default/objects/**/*.{object-meta.xml,field-meta.xml,validationRule-meta.xml,recordType-meta.xml}`
- Usuario pede "revisa esse objeto/campo", "esta certo o schema?"
- Pre-PR de mudanca em modelo de dados
- Apos `/project:design/data-model` antes de implementar

Workflow design pre-coding: `/project:design/data-model`

Referencia: `.claude/references/data-model-best-practices.md`

---

## Escopo

```bash
git diff develop --name-only | grep -E "(objects|recordTypes|validationRules)/.*\.xml$"
```

## Categorias

### 1. Naming e Convencoes — WARNING quando inconsistente
- API Name nao-PascalCase ou com numeros aleatorios -> WARNING
- Sem sufixo `__c` em custom (deveria estar automatico) -> BLOCKER
- Label divergente da API name (gera confusao) -> WARNING
- Plural Label ausente ou copia do singular -> WARNING
- Description vazia em objeto/campo critico -> WARNING

### 2. Tipos de Campo
- Text(255) usado para o que deveria ser Picklist -> WARNING
- Number sem precisao/scale definido -> WARNING
- Currency em vez de Number sem semantica de moeda -> WARNING
- Email/Phone/URL como Text -> WARNING (perde validacao gratuita)
- Long Text Area em campo que sera filtrado/agrupado -> BLOCKER (nao indexavel)
- Formula sem `<formulaTreatBlanksAs>` definido -> SUGGESTION

### 3. Relacionamentos
- `MasterDetail` quando deveria ser `Lookup` (ou vice-versa) — analisar contexto
- Lookup sem `<deleteConstraint>` definido -> WARNING (default Cascade pode quebrar)
- MasterDetail >2 niveis de profundidade -> BLOCKER (limite de plataforma)
- Self-relationship sem prevencao de loop -> WARNING
- Polymorphic relationship sem validacao -> WARNING
- `<relationshipName>` generico (ex: `Object1__r`) -> WARNING

### 4. Limites de Plataforma
- >500 campos custom em um objeto -> WARNING (limite Enterprise 800)
- >25 RecordTypes -> WARNING (manutencao impossivel)
- >2 MasterDetail por objeto -> BLOCKER (limite hard)
- >25 Roll-Up Summary fields -> WARNING (limite hard)
- Picklist com >1000 valores -> BLOCKER (use lookup para Reference Data)

### 5. Required, Default e Validacao
- `<required>true</required>` em campo sem default + sem fonte de criacao -> BLOCKER (quebra import)
- Required em campo so populado por automation -> BLOCKER
- Validation Rule referenciando ID hard-coded -> BLOCKER
- Validation Rule sem `<errorMessage>` clara em portugues -> WARNING
- ErrorConditionFormula com perfil hard-coded -> WARNING (use Custom Permission)

### 6. Picklists
- Picklist global ausente para valor compartilhado em >1 objeto -> WARNING
- Restricted=false em picklist controlada por negocio -> WARNING
- Sem RecordType filtrando picklist quando deveria -> SUGGESTION
- Inactive values misturados com active -> WARNING (poluicao visual)

### 7. RecordType
- RecordType sem layout dedicado -> WARNING
- RecordType ativo sem perfil/PS atribuido -> BLOCKER (ninguem ve o record)
- `<businessProcess>` ausente em RT de Lead/Opportunity/Case -> BLOCKER

### 8. Indexacao e Performance
- Campo de Lookup sem External ID quando integrado -> WARNING
- Campo filtrado em SOQL frequente sem `<externalId>true</externalId>` -> WARNING
- Long Text usado em WHERE clause -> BLOCKER (nao indexado)
- Custom Index ausente em campo critico (>10M registros) -> WARNING

### 9. Sharing e OWD
- Sharing model `Public Read/Write` em objeto com PII -> BLOCKER
- `OWD = Private` sem Sharing Rules definidas -> WARNING
- Master-Detail filhote sem heranca explicita verificada -> SUGGESTION

### 10. Governanca / Manutencao
- Campo sem Description em objeto critico -> WARNING
- Help Text vazio em campo voltado ao usuario -> WARNING
- Campo deprecated sem prefixo `ZZ_` ou flag -> SUGGESTION

## Padroes corretos (referencia)

```xml
<!-- Lookup com deleteConstraint explicito -->
<fields>
    <fullName>Conta__c</fullName>
    <label>Conta</label>
    <referenceTo>Account</referenceTo>
    <relationshipLabel>Contratos</relationshipLabel>
    <relationshipName>Contratos</relationshipName>
    <deleteConstraint>SetNull</deleteConstraint>
    <required>false</required>
    <type>Lookup</type>
</fields>

<!-- Picklist Restricted apontando para Global Value Set -->
<fields>
    <fullName>Status__c</fullName>
    <label>Status</label>
    <type>Picklist</type>
    <valueSet>
        <restricted>true</restricted>
        <valueSetName>StatusContrato</valueSetName>
    </valueSet>
</fields>

<!-- Validation Rule clara -->
<validationRules>
    <fullName>Valor_Obrigatorio_Acima_Limite</fullName>
    <active>true</active>
    <errorConditionFormula>AND(
        ISPICKVAL(Status__c, "Aprovado"),
        ISBLANK(Valor__c)
    )</errorConditionFormula>
    <errorDisplayField>Valor__c</errorDisplayField>
    <errorMessage>Contratos aprovados precisam de valor preenchido.</errorMessage>
</validationRules>
```

## Formato do relatorio

```
DATA MODEL REVIEW — [objeto/campo]
══════════════════════════════════
ESCOPO: [N objetos, M campos, R record types alterados]

BLOCKERS (X)   — impede merge (limite de plataforma, integridade quebrada)
WARNINGS (Y)   — corrigir nesta sprint (naming, perf, manutencao)
SUGGESTIONS (Z) — melhoria recomendada

CHECKLIST DE LIMITES:
- [ ] Custom fields: X/500
- [ ] MasterDetail: Y/2
- [ ] Roll-Up Summary: Z/25
- [ ] RecordTypes: W/25
- [ ] OWD compativel com PII

STATUS: APROVADO / BLOQUEADO
```

Apos relatorio, sugerir correcoes XML especificas — naming, deleteConstraint,
externalId — com diff e confirmacao. NUNCA aplicar mudanca em sharing model
sem confirmacao explicita (pode quebrar visibilidade massivamente).
