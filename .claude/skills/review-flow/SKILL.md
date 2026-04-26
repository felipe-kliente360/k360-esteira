---
name: review-flow
description: Salesforce Flow XML code review — bulkification (DML em loop), conflitos com triggers Apex/Process Builder, recursao, error handling (Fault Path), naming conventions. TRIGGER quando usuario edita force-app/main/default/flows/**/*.flow-meta.xml, OU pede explicitamente "review/revisar/verificar/audita Flow XML", OU pre-PR com mudancas em arquivos .flow-meta.xml. NAO disparar para mencao casual a "fluxo de trabalho", "flow de processo", ou conceitos de Flow Builder em outros contextos.
allowed-tools: Read, Bash, Edit
---

# Review Flow — Auto-invoked Flow Review

Code review de Salesforce Flow (.flow-meta.xml): bulkification, ordem de
execucao, conflitos com triggers e Process Builders, recursao, error
handling, governor limits, naming.

Quando aplicar:
- Edicoes em `force-app/main/default/flows/**/*.flow-meta.xml`
- Usuario pede "revisa esse flow", "esta correto?", "review Flow"
- Pre-PR de mudanca em automacao
- Apos editar Flow no Flow Builder e fazer retrieve

Workflow design pre-coding: `/project:design/flow`

Referencia: `.claude/references/flow-best-practices.md`

---

## Escopo

```bash
git diff develop --name-only | grep "\.flow-meta\.xml$"
```

## Categorias

### 1. Bulkification e Governor Limits — BLOCKER quando errado
- DML element em loop (Create/Update/Delete dentro de For Each) -> BLOCKER
- Get Records dentro de loop -> BLOCKER
- Sem `<storeOutputAutomatically>` em Get Records de muitos resultados -> WARNING
- Apex Action em loop sem bulk -> BLOCKER
- Loops aninhados sobre Get Records grande -> WARNING (CPU/heap)

### 2. Conflitos e Ordem de Execucao
- Mais de 1 Record-Triggered Flow `Before Save` no mesmo objeto sem ordem (`triggerOrder`) -> BLOCKER
- Workflow Rule + Process Builder + Flow simultaneos no mesmo objeto -> BLOCKER (migrar)
- Process Builder ainda ativo no objeto -> WARNING (deprecated 2024+)
- Trigger Apex + Record-Triggered Flow sem coordenacao explicita -> WARNING
- Flow modifica campo que dispara seu proprio trigger -> BLOCKER (recursao)

### 3. Tipo e Timing
- Before Save Flow fazendo Get/DML (deve ser After Save) -> BLOCKER
- After Save Flow so atualizando o proprio record (deve ser Before Save) -> WARNING (performance)
- Schedule-Triggered Flow sem batch size -> WARNING
- Autolaunched Flow chamado de Trigger sem `recordTriggerType` -> WARNING

### 4. Error Handling
- Sem `Fault Path` em Get/Create/Update/Delete/Apex Action -> BLOCKER
- Fault Path engole erro sem registrar -> BLOCKER
- `Custom Error` sem mensagem util -> WARNING
- Erro tecnico exposto ao usuario final -> WARNING

### 5. Naming e Manutenibilidade
- Flow API Name sem prefixo do objeto (ex: `Update_Status` vs `Conta_Atualizar_Status`) -> WARNING
- Element labels genericos (`Decision1`, `Update_Records`) -> WARNING
- Sem Description em elements criticos -> SUGGESTION
- Variaveis sem Description -> SUGGESTION
- Status `<status>Active</status>` em Flow nao testado -> BLOCKER

### 6. Performance / Limites
- Flow >50 elements -> WARNING (refatorar em subflows)
- Get Records sem filtro seletivo -> WARNING
- Loop sobre colecao >2000 -> WARNING (governor limit)
- Schedule Flow rodando >24h -> BLOCKER
- Apex CPU time alto via Action chain -> WARNING

### 7. Seguranca e CRUD/FLS
- `<runInMode>SystemModeWithoutSharing</runInMode>` sem justificativa -> WARNING
- Flow expondo dados sensiveis em screen sem Permission Set check -> BLOCKER
- Get Records cross-org via External Service sem tratamento -> WARNING

## Padroes corretos (referencia)

```xml
<!-- Record-Triggered Before Save (validacao/calculo barato) -->
<recordTriggerType>Update</recordTriggerType>
<triggerType>RecordBeforeSave</triggerType>

<!-- Fault Path obrigatoria em Get/DML -->
<recordLookups>
    <name>BuscarConta</name>
    <connector><targetReference>Decision_Encontrou</targetReference></connector>
    <faultConnector><targetReference>RegistrarErro</targetReference></faultConnector>
    ...
</recordLookups>

<!-- Naming consistente -->
<fullName>Conta_Atualizar_Score_AfterSave</fullName>
<label>Conta — Atualizar Score Após Save</label>
```

## Formato do relatorio

```
FLOW REVIEW — [arquivo]
═══════════════════════
TIPO: Record-Triggered (Before/After Save) | Autolaunched | Schedule | Screen
OBJETO: [api name]
ATIVO: sim/nao

BLOCKERS (X)   — listar com elemento + descricao + correcao sugerida
WARNINGS (Y)   — idem
SUGGESTIONS (Z) — idem

CONFLITOS DETECTADOS:
- Outros Flows no mesmo objeto e timing
- Triggers Apex no mesmo objeto
- Process Builder/Workflow Rule pendentes de migracao

STATUS: APROVADO / BLOQUEADO
```

Apos relatorio, oferecer correcao automatizada dos BLOCKERS com diff XML
e confirmacao item-a-item — Flow XML e fragil, sempre confirmar.
