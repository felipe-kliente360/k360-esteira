---
name: design-flow
description: Plan Flow architecture before Flow Builder (type, trigger timing, elements, bulkification, conflicts). Use when user mentions "criar Flow", "automacao", "Record-Triggered", "Process Builder", "Workflow", "Schedule Apex", or before opening Flow Builder.
allowed-tools: Read, Write, Bash
---

# Design Flow — Auto-invoked Automation Architecture

Planeja arquitetura de Flow ou conjunto de automacoes ANTES de abrir
o Flow Builder. Define tipo, timing (Before/After Save), elementos,
analise de bulkification e conflitos com automacoes existentes.

Quando aplicar:
- Usuario quer criar automacao no Salesforce
- Mencao a "Flow", "Process Builder", "Workflow Rule", "automation"
- Antes de modificar `*.flow-meta.xml`

Workflow interativo: `/project:design/flow`

Referencia: `.claude/references/flow-best-practices.md`

---

## Requisitos

1. Processo de negocio a automatizar
2. O que DISPARA: criacao, atualizacao de campo, schedule, acao usuario, evento
3. O que precisa FAZER (lista de acoes)
4. Objeto principal
5. Condicoes de execucao
6. Campos/objetos relacionados envolvidos
7. Simples ou multiplas ramificacoes

## Verificar automacoes existentes

```bash
# Flows existentes
find force-app -name "*.flow-meta.xml"

# Workflow Rules legados
find force-app -name "*.workflow-meta.xml"

# Triggers Apex no mesmo objeto
grep -rn "on Contrato__c\|on Account" force-app --include="*.trigger" -l
```

Via MCP (se disponivel):
```
SELECT ApiName, Label, ProcessType, TriggerType, Status
FROM FlowDefinitionView WHERE TriggerType != null
```

## Decisao de tipo

| Cenario | Tipo Flow |
|---------|-----------|
| Atualizar campo do proprio registro | Record-Triggered Before Save |
| Criar registro relacionado | Record-Triggered After Save |
| Enviar email/notificacao | After Save |
| Chamar Apex | After Save |
| Processo agendado | Schedule-Triggered |
| Tela com input do usuario | Screen Flow |
| Reutilizado por outros flows | Autolaunched (subflow) |

Justificar cada escolha em 1-2 linhas, listar candidatos descartados.

## Diagrama textual do Flow

```
FLOW: Contrato_AlertarVencimento
Tipo: Record-Triggered After Save
Objeto: Contrato__c | Trigger: Created or Updated
Entry Condition: DataFim__c changed AND DataFim__c = TODAY+30

START
 │
 ▼
[GET] Account relacionada
 │
 ▼
[GET] Usuario responsavel
 │
 ▼
[DECISION] Gestor existe?
 │      │
 SIM    NAO
 │      │
 ▼      ▼
[SEND EMAIL]  [LOG] Sem gestor
 │      │
 └──┬───┘
    ▼
[CREATE] Task acompanhamento
    │
   END
```

## Bulkification

Verificar:
- GET dentro de loop -> usar operador "In" com collection
- Performance com 200 registros simultaneos
- Numero de SOQL/DML aninhados

## Conflitos

Para cada Flow/Trigger existente no objeto:
- Order of execution: identificar quem roda antes/depois
- Possiveis duplicacoes (workflow + flow novo fazendo a mesma coisa)
- Coordenar com dev se trigger Apex pode duplicar comportamento

## Relatorio final

```
PLANO DE FLOW — [Nome]
══════════════════════
Tipo: [Record-Triggered After Save]
Trigger: [Created or Updated]
Condicao: [entry condition]
Elementos planejados: [lista numerada]

DECISOES TECNICAS
[lista com justificativas]

CONFLITOS IDENTIFICADOS
- Workflow X deve ser desativado antes da ativacao
- Coordenar com dev sobre Trigger Y linha N

PERGUNTAS EM ABERTO
1. Template de email existe?
2. Task atribuida a quem?

PROXIMOS PASSOS
1. Aprovar plano
2. Criar no Flow Builder do sandbox
3. Desativar automacoes substituidas
4. Testar com 200 registros bulk
5. Deploy: /project:deploy/staging
```

Lembrar: Flow e criado no navegador (Flow Builder), nao na IDE.
Apos criar, retrieve traz para versionamento:
```bash
sf project retrieve start --metadata Flow:Nome --target-org staging-org
```
