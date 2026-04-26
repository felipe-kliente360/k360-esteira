---
name: analyze-impact
description: Map dependencies before modifying field/class/component (answers "if I change X, what breaks?"). Use when user mentions "vai quebrar", "impacto", "se eu mudar", "renomear", "remover campo", "deprecar classe", "refactor", or before significant change to existing component.
allowed-tools: Bash, Read
---

# Analyze Impact — Auto-invoked Change Impact Analysis

Mapeia dependencias antes de modificar componente. Responde "Se mudar X,
o que quebra?". Usa metadados retrieve + grep + MCP.

Quando aplicar:
- Usuario quer renomear/remover/refatorar componente existente
- Mencao a "deprecar", "vai quebrar", "consequencia"
- Antes de mudanca significativa em campo/classe/LWC/objeto

Workflow interativo: `/project:analyze/impact <nome>`

---

## Identificar tipo do alvo

Por sufixo ($ARGUMENTS):
- `__c` -> Custom Field ou Custom Object
- `.cls` ou nome igual a `.cls` -> Apex Class
- Em `/lwc/` -> LWC Component
- `__mdt` -> Custom Metadata Type
- `__e` -> Platform Event

Se ambiguo, perguntar.

## Busca local nos metadados

### Custom Field

```bash
TARGET="NomeCampo__c"
for tipo in cls trigger html js flow-meta.xml object-meta.xml \
            layout-meta.xml permissionset-meta.xml profile-meta.xml \
            email reportType-meta.xml; do
  echo "=== $tipo ==="
  grep -rn "$TARGET" force-app --include="*.$tipo"
done
```

### Apex Class

```bash
CLASS="NomeClasse"
echo "=== Quem chama ==="
grep -rn "$CLASS" force-app --include="*.cls" --include="*.trigger" | grep -v "$CLASS.cls"
echo "=== LWC importam ==="
grep -rn "$CLASS" force-app --include="*.js"
echo "=== Flows chamam ==="
grep -rn "$CLASS" force-app --include="*.flow-meta.xml"
```

### LWC Component

```bash
COMP="nomeComponente"
echo "=== FlexiPages ==="
grep -rn "$COMP" force-app --include="*.flexipage-meta.xml"
echo "=== Outros LWC compoem ==="
grep -rn "$COMP" force-app --include="*.html"
echo "=== App Pages / Record Pages ==="
grep -rn "$COMP" force-app --include="*.app-meta.xml"
```

## Consulta MCP (se disponivel)

- Flows ativos na org que referenciam X?
- Validation Rules em [OBJETO] que usam [CAMPO]?
- Reports/Dashboards usando [CAMPO]?
- List Views filtrando [CAMPO]?
- FlexiPages incluindo [COMPONENTE]?

## Classificar por risco

**ALTO (quebra se nao atualizar junto)**
- Apex que referencia campo/objeto em SOQL
- Trigger usando campo em logica
- Flow lendo/escrevendo campo
- Validation Rule validando campo

**MEDIO (afeta UX/comportamento)**
- LWC exibindo campo
- Page Layout incluindo campo
- Picklist value referenciado
- Permission Set com FLS

**BAIXO (cosmetico/indireto)**
- Reports usando campo
- Dashboards agregando
- Email Templates mencionando

## Relatorio

```
ANALISE DE IMPACTO — [componente]
═══════════════════════════════════
Tipo: [Campo/Classe/LWC/Objeto]
Referencias: X (Y alto, Z medio, W baixo)
Estimativa esforco: ~N horas

ALTO RISCO
1. ContratoTriggerHandler.cls (linha 45, 78, 102)
   → SOQL: SELECT [campo] FROM Contrato__c
   AÇÃO: atualizar SOQL + teste

2. Flow: Contrato_CalcularValorTotal
   AÇÃO: abrir Flow Builder e atualizar elementos

MEDIO RISCO
3. LWC: contratoCard linha 23
   AÇÃO: verificar compatibilidade

BAIXO RISCO
4. Report "Contratos por Status"

ORDEM RECOMENDADA
1. Mudar campo/classe
2. Atualizar Apex + testes
3. Atualizar Flow no sandbox
4. Atualizar LWC
5. Verificar Layouts
6. Atualizar reports
7. E2E sandbox
8. /project:deploy/staging
```

Opcional: oferecer gerar tarefas no Notion/Jira via MCP por componente afetado.
