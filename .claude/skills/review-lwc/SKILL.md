---
name: review-lwc
description: LWC code review (@wire vs imperativo, SLDS tokens, performance, ARIA, estados loading/error/empty). Use when user asks to review LWC, edits files in force-app/main/default/lwc/**, mentions "componente", "LWC", "lightning component" + revisar/verificar, or before opening PR with LWC changes.
allowed-tools: Read, Bash, Edit
---

# Review LWC — Auto-invoked Component Review

Code review de Lightning Web Components: performance, seguranca, padroes
SLDS, acessibilidade, comunicacao entre componentes, qualidade.

Quando aplicar:
- Edicoes em `force-app/main/default/lwc/**/*.{html,js,css}`
- Usuario pede "revisa esse componente", "esta certo?", "review LWC"
- Pre-PR de mudanca em LWC
- Apos criar componente novo

Workflow interativo completo: `/project:review/lwc [componente]`

Referencias: `.claude/references/lwc-best-practices.md`,
`.claude/references/slds-components-catalog.md`,
`.claude/references/slds-tokens-quickref.md`

---

## Escopo

```bash
git diff develop --name-only | grep "lwc/"
```

## Categorias

### 1. @wire vs Imperativo
- `@wire` em metodo que faz DML -> BLOCKER
- `@AuraEnabled` sem `cacheable=true` usado em `@wire` -> BLOCKER
- DML sem `refreshApex` apos -> WARNING
- Imperativo em `connectedCallback` sem motivo -> WARNING

### 2. SLDS / Styling
- Cor hex hard-coded (`#FF0000`, `red`) -> BLOCKER
- Bootstrap/Tailwind/jQuery importados -> BLOCKER
- `rem`/`px` fora de utility classes -> WARNING
- CSS acessando internals de base components -> WARNING
- `!important` -> WARNING
- Tokens SLDS 1 (`--lwc-*`) em org SLDS 2 -> WARNING

### 3. Performance
- `for:each` sem `key` -> BLOCKER (causa rerenders)
- `querySelector` para mostrar/esconder (deveria ser `lwc:if`) -> WARNING
- Lista grande sem paginacao -> WARNING
- Render de dados grandes sempre visiveis -> WARNING

### 4. Acessibilidade
- `<button>` sem texto e sem `aria-label` -> BLOCKER
- `<img>` sem `alt` -> BLOCKER
- Input custom sem label -> WARNING
- Status comunicado so por cor -> WARNING

### 5. Comunicacao
- `window`/`document` para comunicacao global -> BLOCKER
- CustomEvent em camelCase (deve ser kebab-case) -> WARNING
- CustomEvent sem `detail` estruturado -> WARNING
- `@api` expondo o que deveria ser privado -> WARNING

### 6. UX / Erros
- `.catch()` vazio sem feedback -> BLOCKER
- Sem estado loading -> WARNING
- Sem estado erro -> WARNING
- Sem estado empty -> SUGGESTION
- Stack trace exposto ao usuario -> WARNING

### 7. Arquitetura
- Arquivo `.js` >300 linhas -> WARNING (dividir)
- Logica de negocio no JS (deveria Apex) -> WARNING
- `@track` em objeto/array (obsoleto API 39+) -> SUGGESTION

## Padroes

```javascript
// CustomEvent kebab-case com detail estruturado
this.dispatchEvent(new CustomEvent('contrato-selected', {
    detail: { contratoId: this.contrato.Id }
}));

// DML imperativa com refresh
async handleSave() {
    await salvarContrato({ dados: this.form });
    await refreshApex(this.wiredContratos);
}
```

## Relatorio

```
LWC REVIEW — c/[componente]
BLOCKERS (X) | WARNINGS (Y) | SUGGESTIONS (Z)
STATUS: APROVADO / BLOQUEADO
```

Oferecer correcao dos BLOCKERS com diff + confirmacao.
