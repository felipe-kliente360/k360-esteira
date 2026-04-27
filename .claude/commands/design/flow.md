---
description: Planeja Flow antes do Flow Builder: tipo, elementos, bulkification, conflitos
allowed-tools: Read, Write
---
# Design Flow Architecture — Planejamento de Automação

Planeja a arquitetura de um Flow ou conjunto de automações ANTES de
abrir o Flow Builder, mapeando tipo, trigger, elementos, performance
e conflitos potenciais.

Uso: /project:design/flow

Referências: .claude/references/flow-best-practices.md

---

## FASE 1 — Coleta de requisitos

Perguntar ao usuário:

```
1. Qual processo de negócio será automatizado?
   (ex: notificar equipe quando contrato estiver próximo do vencimento)

2. O que DISPARA a automação?
   - Criação de registro?
   - Atualização de campo específico?
   - Data/hora agendada?
   - Ação do usuário (botão, tela)?
   - Evento de integração?

3. O que a automação PRECISA FAZER?
   (listar ações na ordem desejada)

4. Em qual objeto principal ela opera?

5. Existe alguma condição para que ela rode?
   (ex: "apenas quando Status = Ativo" ou "sempre")

6. Há campos ou objetos relacionados envolvidos?
   (ex: precisa ler dados da Account relacionada?)

7. É um processo simples ou tem múltiplas ramificações?
```

---

## FASE 2 — Consultar automações existentes via MCP

Antes de propor, verificar o que já existe na org para o mesmo objeto:
```bash
# Flows existentes por objeto
sf data query \
  --query "SELECT ApiName, Label, ProcessType, TriggerType, Status FROM FlowDefinitionView WHERE TriggerType != null ORDER BY ApiName LIMIT 100" \
  --target-org k360-dev
```

Ler metadados do retrieve:
```bash
# Flows existentes
find force-app -name "*.flow-meta.xml" | head -30

# Workflow Rules (legado)
find force-app -name "*.workflow-meta.xml" | head -20

# Triggers Apex no mesmo objeto
grep -r "on Contrato__c\|on Account\|on Opportunity" force-app --include="*.trigger" -l
```

Identificar:
- Quantos flows já existem no objeto alvo
- Se algum flow/trigger já faz algo similar
- Order of execution relevante para o novo flow

---

## FASE 3 — Decisão de tipo e timing

Com base nos requisitos, definir e justificar:

### Decisão 1 — Tipo de Flow
```
ANÁLISE DE TIPO
───────────────
Requisito: [descrição do que precisa ser feito]

Candidatos avaliados:
→ Record-Triggered (Before Save): [aplicável? sim/não — por quê]
→ Record-Triggered (After Save):  [aplicável? sim/não — por quê]
→ Schedule-Triggered:             [aplicável? sim/não — por quê]
→ Screen Flow:                    [aplicável? sim/não — por quê]
→ Autolaunched (subflow):         [aplicável? sim/não — por quê]

Escolhido: [tipo] — [justificativa em 1-2 linhas]
```

### Decisão 2 — Before Save vs After Save (se Record-Triggered)
```
Ações necessárias:
- Atualizar campo do próprio registro? → Before Save
- Criar registro relacionado?          → After Save
- Enviar email/notificação?            → After Save
- Chamar Apex?                         → After Save
- Precisar do ID do registro?          → After Save (ID só existe após save)

Escolhido: [Before/After Save] — [justificativa]
```

---

## FASE 4 — Diagrama do Flow

Gerar representação textual do fluxo:

```
FLOW: Contrato_AlertarVencimento
Tipo: Record-Triggered (After Save)
Objeto: Contrato__c
Trigger: Created or Updated
Entry Condition: DataFim__c muda E DataFim__c = TODAY() + 30 dias
                 (evita rodar em todo save)
Timing: After Save (precisa enviar email — não é campo do próprio registro)

═══════════════════════════════════════════════
START
 │
 ▼
[GET] Buscar Account relacionada
 SELECT Id, Name, OwnerId FROM Account
 WHERE Id = {!Contrato__c.Account__c}
 │
 ▼
[GET] Buscar usuário responsável
 SELECT Id, Email FROM User
 WHERE Id = {!varAccount.OwnerId}
 │
 ▼
[DECISION] Gestor do contrato existe?
 {!varGestor.Id} IS NOT NULL
    │                   │
   SIM                  NÃO
    │                   │
    ▼                   ▼
[SEND EMAIL]         [LOG] Registrar
 Para: varGestor      em Task que
 Template: Alert       nenhum gestor
 Vencimento            foi encontrado
    │                   │
    └─────────┬─────────┘
              │
              ▼
[CREATE] Criar Task de acompanhamento
 Subject: "Contrato vence em 30 dias"
 ActivityDate: TODAY() + 25
 WhatId: {!Contrato__c.Id}
 OwnerId: {!varGestor.Id}
              │
              ▼
            END
═══════════════════════════════════════════════
```

---

## FASE 5 — Análise de Bulkification

Para o flow desenhado, verificar:

```
ANÁLISE DE BULKIFICATION
─────────────────────────

GET Records:
- "Buscar Account": usa Id = {!triggering record field} — OK, 1 query externa
- "Buscar usuário": usa OwnerId da Account — OK, mas em loop se múltiplos objetos

⚠️ RISCO IDENTIFICADO:
Se esse flow processar 200 contratos simultaneamente (ex: import),
o GET de Account e User dentro do flow pode causar problemas.

SOLUÇÃO RECOMENDADA:
Usar GET Records com operador "In" buscando todas as Accounts
de uma vez antes do loop, armazenando em Collection.
```

---

## FASE 6 — Verificação de Conflitos

```
CONFLITOS POTENCIAIS
─────────────────────
Objeto: Contrato__c — flows existentes encontrados:

1. Contrato_AtualizarStatusAuto (Before Save, on update)
   → Não conflita — opera Before Save, nosso é After Save

2. ContratoTrigger.trigger (Apex, after update)
   → ATENÇÃO: Trigger roda ANTES do nosso flow After Save
   → Verificar se o trigger já faz alguma notificação similar
   → Contato com dev: confirmar que não duplica notificação

Workflow Rules legados: 2 encontrados em Contrato__c
   → Workflow_EnvioEmail_Vencimento — POSSÍVEL DUPLICAÇÃO
   → Avaliar se este workflow deve ser DESATIVADO ao ativar o novo flow
```

---

## FASE 7 — Relatório de decisão

```
═══════════════════════════════════════════════════
PLANO DE FLOW — Contrato_AlertarVencimento
═══════════════════════════════════════════════════

RESUMO
──────
Tipo:     Record-Triggered After Save
Objeto:   Contrato__c
Trigger:  Created or Updated
Condição: DataFim__c changed AND DataFim__c = TODAY + 30

ELEMENTOS PLANEJADOS
─────────────────────
1. GET Records — Account relacionada
2. GET Records — Usuário responsável
3. DECISION — Gestor existe?
4. SEND EMAIL — Alerta de vencimento
5. CREATE Records — Task de acompanhamento
6. (Caminho alternativo) LOG — sem gestor

DECISÕES TÉCNICAS
──────────────────
[lista de decisões com justificativas]

CONFLITOS IDENTIFICADOS
────────────────────────
- Workflow_EnvioEmail_Vencimento deve ser desativado antes da ativação
- Coordenar com dev sobre ContratoTrigger linha X

PERGUNTAS EM ABERTO
────────────────────
1. Template de email já existe ou precisa criar?
2. Task deve ser atribuída ao gestor ou à fila de suporte?
3. Precisa alertar 30 E 7 dias antes (dois flows ou um com decisão)?

PRÓXIMOS PASSOS
────────────────
1. Aprovar este plano
2. Criar o Flow no Flow Builder do sandbox
3. Desativar Workflow_EnvioEmail_Vencimento
4. Testar com 200 registros em bulk no sandbox
5. Deploy via: /project:deploy/staging
```

---

## FASE 8 — Aprovação

Perguntar: "O plano está correto? Quer ajustar algum elemento?"

Após aprovação, lembrar que o Flow é criado no navegador (Flow Builder),
não na IDE. Após criar e testar no sandbox, o retrieve trará o flow:
```bash
sf project retrieve start \
  --metadata Flow:Contrato_AlertarVencimento \
  --target-org k360-homol
```
