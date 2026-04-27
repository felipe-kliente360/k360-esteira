---
description: Code review LWC: @wire, SLDS tokens, performance, ARIA, estados de loading/error
argument-hint: [componente]
allowed-tools: Read, Bash
---
# Review LWC — Code Review de Lightning Web Components

Code review completo de LWC antes do PR: performance, segurança,
padrões SLDS, acessibilidade, comunicação e qualidade do código.

Uso: /project:review/lwc
Uso para componente específico: /project:review/lwc nomeComponente

Referências:
- .claude/references/lwc-best-practices.md
- .claude/references/slds-components-catalog.md
- .claude/references/slds-tokens-quickref.md

---

## FASE 1 — Identificar escopo

Se $ARGUMENTS informado, revisa aquele componente.
Se não, lista componentes LWC modificados na branch:
```bash
git diff develop --name-only | grep "lwc/"
```

---

## FASE 2 — Análise por categoria

Classifica achados em:
- 🔴 BLOCKER — impede o merge
- 🟡 WARNING — deve corrigir nesta sprint
- 🔵 SUGGESTION — melhoria recomendada

### 2.1 @wire vs Imperativo

Verificar:
- `@wire` em método que faz DML (deve ser imperativo) → 🔴 BLOCKER
- `@AuraEnabled` sem `cacheable=true` usado em `@wire` → 🔴 BLOCKER
- Imperativo chamado no `connectedCallback` sem motivo para não usar `@wire` → 🟡 WARNING
- Múltiplos `@wire` que poderiam ser consolidados em um Apex → 🔵 SUGGESTION
- Ausência de `refreshApex` após DML que invalida cache → 🟡 WARNING

```javascript
// ERRADO — @wire em método que não é cacheable
@wire(salvarContrato, { id: '$recordId' }) // DML não pode ser @wire!

// CORRETO — imperativo para DML
async handleSave() {
    await salvarContrato({ dados: this.form });
    await refreshApex(this.wiredContratos); // atualiza o cache
}
```

### 2.2 SLDS e Styling

Verificar nos arquivos `.html` e `.css`:
- Cor hex hard-coded (ex: `#FF0000`, `color: red`) → 🔴 BLOCKER
- `rem` ou `px` fora de utility classes → 🟡 WARNING
- Bootstrap, Tailwind, jQuery importados → 🔴 BLOCKER
- Tokens SLDS 1 (`--lwc-*`) em org com SLDS 2 (Cosmos) → 🟡 WARNING
- CSS que acessa internals de base components (ex: `.slds-combobox__dropdown`) → 🟡 WARNING
- Uso de `!important` → 🟡 WARNING

Verificar no `.html`:
- Componentes `lightning-*` disponíveis mas não usados (HTML nativo equivalente) → 🔵 SUGGESTION
- Ícones custom onde SLDS icon cobriria → 🔵 SUGGESTION

### 2.3 Performance

Verificar no `.js`:
- `querySelector` para mostrar/esconder → deveria usar `lwc:if` → 🟡 WARNING
- `querySelector` para manipular DOM diretamente → 🟡 WARNING
- `connectedCallback` com múltiplas calls imperativas → 🟡 WARNING
- Biblioteca de terceiros desnecessária importada → 🟡 WARNING
- Render de listas sem `key` no `for:each` → 🔴 BLOCKER (causa rerenders)

Verificar no `.html`:
- Dados grandes sempre renderizados mesmo quando não visíveis → 🟡 WARNING
  (deve usar `lwc:if` para renderizar condicionalmente)
- `for:each` em lista que pode ter centenas de itens sem paginação → 🟡 WARNING

### 2.4 Acessibilidade

Verificar no `.html`:
- `<button>` sem texto visível e sem `aria-label` → 🔴 BLOCKER
- `<img>` sem `alt` → 🔴 BLOCKER
- Input custom sem `label` associado → 🟡 WARNING
- Cores de status comunicadas apenas por cor (sem ícone ou texto) → 🟡 WARNING
- Elementos que simulam botão/link sem `role` adequado → 🟡 WARNING

### 2.5 Comunicação entre Componentes

Verificar:
- Evento custom sem `detail` estruturado (passando objeto inteiro) → 🟡 WARNING
- Uso de `window` ou `document` para comunicação global → 🔴 BLOCKER
- PubSub pattern onde Lightning Message Service seria melhor → 🔵 SUGGESTION
- `@api` expondo propriedades que deveriam ser privadas → 🟡 WARNING
- Evento custom com nome em camelCase (deve ser kebab-case) → 🟡 WARNING

```javascript
// ERRADO — evento em camelCase
this.dispatchEvent(new CustomEvent('contratoSelected'));

// CORRETO — kebab-case
this.dispatchEvent(new CustomEvent('contrato-selected', {
    detail: { contratoId: this.contrato.Id }
}));
```

### 2.6 Tratamento de Erros e UX

Verificar no `.js`:
- `.catch()` vazio ou sem feedback para o usuário → 🔴 BLOCKER
- Sem estado de loading enquanto dados carregam → 🟡 WARNING
- Sem estado de erro visível quando `@wire` retorna error → 🟡 WARNING
- `ShowToastEvent` sem `variant` definido → 🔵 SUGGESTION
- Mensagem de erro expõe stack trace para o usuário → 🟡 WARNING

Verificar no `.html`:
- Sem `template if:true={isLoading}` com spinner → 🟡 WARNING
- Sem `template if:true={error}` com mensagem de erro → 🟡 WARNING
- Sem `template if:true={isEmpty}` para estado vazio → 🔵 SUGGESTION

### 2.7 Arquitetura e Manutenibilidade

Verificar:
- Arquivo `.js` com mais de 300 linhas → 🟡 WARNING (dividir componente)
- Lógica de negócio no `.js` que deveria estar no Apex → 🟡 WARNING
- Componente faz mais de uma coisa (viola Single Responsibility) → 🟡 WARNING
- Template com mais de 5 níveis de `lwc:if` aninhados → 🟡 WARNING
- Nomenclatura em inglês (padrão do projeto é camelCase em português) → 🔵 SUGGESTION
- `@track` explícito em objeto/array (obsoleto desde API 39) → 🔵 SUGGESTION

---

## FASE 3 — Relatório

```
═══════════════════════════════════════════════════
LWC CODE REVIEW — c/nomeComponente
Branch: feature/nome | Data: [data]
═══════════════════════════════════════════════════

BLOCKERS (resolver antes do PR)
─────────────────────────────────
🔴 [STYLING] nomeComponente.css linha 12
   Cor hex hard-coded: color: #1A1A1A
   Substituir por: color: var(--slds-g-color-on-surface-1)

🔴 [ACESSIBILIDADE] nomeComponente.html linha 45
   <button> sem aria-label. Usuários de screen reader não saberão a função.
   Adicionar: aria-label="Editar contrato"

WARNINGS (resolver nesta sprint)
──────────────────────────────────
🟡 [PERFORMANCE] nomeComponente.js linha 78
   querySelector para mostrar/esconder div. Usar lwc:if={mostrarDetalhes}.

🟡 [UX] nomeComponente.html — ausência de estado de loading e erro.
   Adicionar: lwc:if={isLoading} com lightning-spinner
              lwc:if={error} com lightning-alert

SUGGESTIONS
────────────
🔵 [REFACTOR] nomeComponente.js — 340 linhas.
   Extrair lógica de formatação para componente filho ou utilitário.

STATUS: BLOQUEADO 🚫 (2 blockers)
Cobertura de testes: não verificada — rodar /project:test/plan
                     para o controller correspondente
```

---

## FASE 4 — Correção assistida

"Quer que eu corrija os BLOCKERs automaticamente?"

Corrige cada item com diff e confirmação antes de aplicar.
Após correções: sugere rodar preview local:
```bash
sf lightning dev component --name nomeComponente --target-org k360-dev
```
