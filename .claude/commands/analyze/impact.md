---
description: Mapeia dependências antes de modificar campo/classe/componente. Estima esforço e risco
argument-hint: <arquivo-ou-api-name>
allowed-tools: Bash, Read
---
# Analyze Impact — Análise de Impacto de Mudanças

Antes de modificar um componente existente, mapeia todas as
dependências e responde: "Se eu mudar X, o que pode quebrar?"

Usa os metadados do retrieve + MCP + grep nos arquivos locais.

Uso: /project:analyze/impact NomeCampo__c
Uso para classe: /project:analyze/impact NomeClasse
Uso para objeto: /project:analyze/impact NomeObjeto__c --objeto

---

## FASE 1 — Identificar tipo do alvo

Baseado em $ARGUMENTS e sufixos:
- `__c` no final → Custom Field ou Custom Object
- `.cls` ou sem sufixo mas igual a arquivo `.cls` → Apex Class
- Componente em `/lwc/` → LWC Component
- `__mdt` → Custom Metadata Type
- `__e` → Platform Event

Se ambíguo, pergunta ao usuário.

---

## FASE 2 — Busca local nos metadados

### Para Campo Custom (Campo__c em Objeto__c):

```bash
TARGET="NomeCampo__c"
OBJETO="NomeObjeto__c"

echo "=== APEX CLASSES ==="
grep -r "$TARGET" force-app --include="*.cls" -n

echo "=== APEX TRIGGERS ==="
grep -r "$TARGET" force-app --include="*.trigger" -n

echo "=== LWC HTML ==="
grep -r "$TARGET" force-app --include="*.html" -n

echo "=== LWC JS ==="
grep -r "$TARGET" force-app --include="*.js" -n

echo "=== FLOWS ==="
grep -r "$TARGET" force-app --include="*.flow-meta.xml" -n

echo "=== VALIDATION RULES ==="
grep -r "$TARGET" force-app --include="*.object-meta.xml" -n

echo "=== PAGE LAYOUTS ==="
grep -r "$TARGET" force-app --include="*.layout-meta.xml" -n

echo "=== PERMISSION SETS ==="
grep -r "$TARGET" force-app --include="*.permissionset-meta.xml" -n

echo "=== PROFILES ==="
grep -r "$TARGET" force-app --include="*.profile-meta.xml" -n

echo "=== EMAIL TEMPLATES ==="
grep -r "$TARGET" force-app --include="*.email" -n

echo "=== REPORT TYPES ==="
grep -r "$TARGET" force-app --include="*.reportType-meta.xml" -n

echo "=== CUSTOM METADATA ==="
grep -r "$TARGET" force-app --include="*__mdt.*.md-meta.xml" -n
```

### Para Apex Class:

```bash
CLASS="NomeClasse"

echo "=== Quem chama esta classe ==="
grep -r "$CLASS" force-app --include="*.cls" --include="*.trigger" -n | grep -v "$CLASS.cls"

echo "=== LWC que importam desta classe ==="
grep -r "$CLASS" force-app --include="*.js" -n

echo "=== Flows que chamam Apex desta classe ==="
grep -r "$CLASS" force-app --include="*.flow-meta.xml" -n
```

### Para LWC Component:

```bash
COMPONENT="nomeComponente"

echo "=== Páginas FlexiPage que usam este componente ==="
grep -r "$COMPONENT" force-app --include="*.flexipage-meta.xml" -n

echo "=== Outros LWC que compõem este componente ==="
grep -r "$COMPONENT" force-app --include="*.html" -n

echo "=== App Pages e Record Pages ==="
grep -r "$COMPONENT" force-app --include="*.app-meta.xml" -n
```

---

## FASE 3 — Consulta MCP para dependências na org

```
Via MCP: Quais Flows ativos na org referenciam [COMPONENTE]?
Via MCP: Quais Validation Rules no objeto [OBJETO] referenciam [CAMPO]?
Via MCP: Quais relatórios e dashboards usam o campo [CAMPO]?
Via MCP: Quais List Views filtram ou exibem [CAMPO]?
Via MCP: Quais páginas de registro (FlexiPages) incluem [COMPONENTE]?
```

---

## FASE 4 — Consolidar e classificar impactos

### Classificação por risco:

🔴 **ALTO RISCO** — mudança quebrará se não for atualizado junto:
- Apex Class que referencia o campo/objeto diretamente em SOQL
- Trigger que usa o campo em lógica de negócio
- Flow que lê ou escreve o campo
- Validation Rule que valida o campo

🟡 **MÉDIO RISCO** — pode afetar comportamento ou UX:
- LWC que exibe o campo
- Page Layout que inclui o campo
- Lista de valores (Picklist) referenciada em outros lugares
- Permission Set com FLS no campo

🔵 **BAIXO RISCO** — mudança cosmética ou indireta:
- Relatórios que usam o campo (precisam ser atualizados)
- Dashboard que agrega o campo
- Email Template que menciona o campo

---

## FASE 5 — Relatório de impacto

```
═══════════════════════════════════════════════════════
ANÁLISE DE IMPACTO — [COMPONENTE]
Tipo: [Campo/Classe/LWC/Objeto]
Data: [data]
═══════════════════════════════════════════════════════

RESUMO
──────
Referências encontradas: X (Y alto risco, Z médio, W baixo)
Estimativa de esforço para mudança segura: [estimativa]

🔴 ALTO RISCO — atualizar obrigatoriamente junto
──────────────────────────────────────────────────
1. ContratoTriggerHandler.cls (linha 45, 78, 102)
   → SOQL: SELECT [campo] FROM Contrato__c
   → Lógica de negócio usa o valor do campo na linha 78
   AÇÃO: Atualizar SOQL e lógica, atualizar teste ContratoTriggerHandlerTest

2. Flow: Contrato_CalcularValorTotal
   → Elemento "Get Records" referencia o campo
   → Elemento "Assignment" atribui valor ao campo
   AÇÃO: Abrir Flow Builder e atualizar elementos

🟡 MÉDIO RISCO — verificar e atualizar se necessário
──────────────────────────────────────────────────
3. LWC: contratoCard (contratoCard.html linha 23)
   → Exibe o campo em {{contrato.Campo__c}}
   AÇÃO: Verificar se o novo nome/tipo ainda é compatível com o template

4. Page Layout: Contrato__c-Contrato Layout
   → Campo presente na seção "Informações do Contrato"
   AÇÃO: Verificar se campo ainda faz sentido no layout

🔵 BAIXO RISCO — atualizar quando possível
──────────────────────────────────────────
5. Report: "Contratos por Status" — usa campo como coluna
   AÇÃO: Atualizar relatório após mudança

ESTIMATIVA DE IMPACTO
──────────────────────
Arquivos a modificar: [lista]
Testes a atualizar: [lista]
Itens no navegador Salesforce: [lista]

Estimativa total: ~X horas de desenvolvimento + Y de teste

ORDEM RECOMENDADA DE ATUALIZAÇÃO
──────────────────────────────────
1. Fazer mudança no campo/classe
2. Atualizar ContratoTriggerHandler + teste
3. Atualizar Flow no sandbox
4. Atualizar LWC contratoCard
5. Verificar Page Layout
6. Atualizar relatórios
7. Testar end-to-end no sandbox
8. Deploy via /project:deploy/staging
```

---

## FASE 6 — Plano de ação (opcional)

Pergunta: "Quer que eu gere as tarefas no Notion para essa mudança?"

Se sim, usa o MCP do Notion para criar tarefas por componente afetado,
com estimativa e dependências de ordem.
