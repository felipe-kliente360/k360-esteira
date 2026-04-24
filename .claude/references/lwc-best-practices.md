# LWC Best Practices — Referência para Skills

Referência interna para a skill review-lwc.
Baseada na documentação oficial Salesforce LWC Developer Guide 2025.

---

## @wire vs Imperativo — Regra de decisão

| Cenário | Use |
|---|---|
| Dados de leitura carregados no mount do componente | `@wire` |
| Dados que mudam quando uma propriedade muda | `@wire` (reativo) |
| Ação disparada por evento do usuário (botão, submit) | Imperativo |
| DML (insert, update, delete) | Imperativo (cacheable=true não permitido) |
| Precisa controlar exatamente quando chamar | Imperativo |
| Objetos não suportados pela UI API (Task, Event) | Imperativo |

```javascript
// @wire — para dados lidos no carregamento
import getContratos from '@salesforce/apex/ContratoController.getContratos';

@wire(getContratos, { accountId: '$recordId' })  // $ = reativo
wiredContratos({ data, error }) {
    if (data) this.contratos = data;
    if (error) this.error = error;
}

// Imperativo — para ações do usuário
import salvarContrato from '@salesforce/apex/ContratoController.salvar';

async handleSave() {
    try {
        await salvarContrato({ contrato: this.contrato });
        this.dispatchEvent(new ShowToastEvent({ title: 'Salvo', variant: 'success' }));
    } catch (error) {
        this.dispatchEvent(new ShowToastEvent({ title: error.body.message, variant: 'error' }));
    }
}
```

---

## SLDS e Styling

**Usar apenas:**
- Classes `slds-*` para espaçamento, layout e tipografia
- Tokens `--slds-g-*` (SLDS 2) para CSS custom
- Base components `lightning-*`

**Nunca usar:**
- Hex colors hard-coded
- `rem`/`px` fora de utility classes
- Bootstrap, Tailwind, jQuery, Material UI
- CSS que acessa internals de base components

**SLDS 2 — verificar compatibilidade:**
Se a org usa o tema Salesforce Cosmos (SLDS 2), componentes com tokens
`--lwc-*` (SLDS 1) podem ter regressões visuais. Migrar para `--slds-g-*`.

---

## Performance

**Lazy loading:** Usar `lwc:if` para renderizar seções condicionalmente.
Evitar renderizar tudo e esconder com CSS.

**Evitar DOM manipulation desnecessária:**
LWC usa virtual DOM — deixar o framework gerenciar renders.
Não usar `querySelector` para esconder/mostrar elementos — usar `lwc:if`.

**Limitar @wire simultâneos:**
Múltiplos `@wire` no mesmo componente fazem calls paralelas.
Consolidar quando possível em um único método Apex que retorna o que precisa.

**Images:**
- Fixar dimensões para evitar reflows
- Não carregar imagens grandes para exibir como thumbnail
- Preferir SLDS icons (`lightning-icon`) a custom icons

**Bibliotecas terceiras:**
Evitar ao máximo. jQuery, Bootstrap e similares causam conflito visual
com SLDS e degradam performance. Reavaliare se realmente necessário.

---

## Acessibilidade

**ARIA obrigatório em elementos custom:**
- `aria-label` em botões sem texto visível
- `aria-describedby` para relacionar input com mensagem de erro
- `role` em elementos que simulam componentes nativos
- `aria-live` em regiões que atualizam dinamicamente

**Base components são acessíveis por padrão:**
`lightning-input`, `lightning-button`, `lightning-combobox`, etc.
já implementam acessibilidade. Usar sempre que possível.

**Contraste:**
Usar tokens SLDS — já garantem contraste WCAG AA por padrão.
Nunca hard-code cores que podem falhar em dark mode.

---

## Comunicação entre componentes

| Cenário | Mecanismo |
|---|---|
| Pai → Filho | `@api` property ou chamar método público |
| Filho → Pai | `dispatchEvent(new CustomEvent(...))` |
| Componentes sem hierarquia | Lightning Message Service (LMS) |
| Cross-namespace / App-level | LMS ou pubsub pattern |

```javascript
// Filho dispara evento
handleClick() {
    this.dispatchEvent(new CustomEvent('contratoselected', {
        detail: { contratoId: this.contrato.Id },
        bubbles: true,  // sobe na árvore
        composed: true  // atravessa shadow DOM
    }));
}

// Pai escuta
// HTML: <c-lista oncontratoselected={handleContratoSelected}>
handleContratoSelected(event) {
    this.selectedId = event.detail.contratoId;
}
```

---

## Estrutura de arquivos

```
meu-componente/
├── meuComponente.html      ← template
├── meuComponente.js        ← lógica do componente
├── meuComponente.css       ← estilos (SLDS tokens apenas)
├── meuComponente.js-meta.xml ← configurações de deploy
└── __tests__/
    └── meuComponente.test.js ← testes Jest
```

**Nomeclatura:** camelCase → `contratoCard`, `clienteList`

---

## Padrões que indicam refatoração necessária

- Componente com > 300 linhas de JS → dividir em sub-componentes
- `querySelector` para manipular DOM → usar binding reativo (`this.variavelTemplate`)
- Lógica de negócio no JS do LWC → mover para Apex Service
- `@wire` em dado que precisa de refresh após DML → usar `refreshApex`
- `connectedCallback` com múltiplos `imperative calls` → consolidar em um Apex
- Template com > 5 níveis de `lwc:if` aninhados → dividir componente
