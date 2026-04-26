---
description: Mockup visual SLDS pré-coding: requisitos → componentes → HTML com estados
allowed-tools: Read, Write
---
# Design LWC — Mockup Visual Pré-Coding

Gera mockup visual de alta fidelidade de um componente LWC usando SLDS,
para validação de layout, composição e estados ANTES de codar.

Não é código LWC funcional. É artefato de sign-off para PO, designer e dev.

Referências internas: .claude/references/

---

## FASE 1 — Coleta de input

Se o usuário não especificou todos os itens abaixo, perguntar em no máximo
2 rodadas (usar ask_user_input quando possível):

1. Propósito funcional do componente (1-2 frases)
2. Contexto Salesforce:
   - Record page (qual objeto: Account, Opportunity, Case, Contact, custom?)
   - List view
   - App page / dashboard
   - Utility bar
   - Modal
   - Experience Cloud
   - Standalone
3. Versão SLDS:
   - SLDS 2 — Salesforce Cosmos (DEFAULT, recomendado)
   - SLDS 1 — Lightning Blue (legacy, apenas se solicitado)
4. Form factor: desktop / mobile / ambos
5. Estados necessários:
   - populated (OBRIGATÓRIO, sempre presente)
   - empty (default ON)
   - loading (default ON)
   - error (default ON)
   Desativar apenas se usuário dispensar explicitamente.

---

## FASE 2 — Mapeamento de padrão

Antes de gerar HTML, ler .claude/references/slds-components-catalog.md
e propor em texto:

- Blueprint / base component SLDS para o caso de uso
- Variantes (variant="brand", variant="narrow", etc.)
- Utility classes de layout (slds-grid, slds-size_*, slds-p-*, slds-m-*)

Se usuário já foi específico o suficiente → pular confirmação e gerar direto.
Se houver ambiguidade → confirmar antes de gerar.

---

## FASE 3 — Geração do mockup HTML

Ler referências antes de gerar:
- .claude/references/slds-tokens-quickref.md (tokens de cor, spacing, tipografia)
- .claude/references/salesforce-page-templates.md (scaffolding de página)
- .claude/references/pre-coding-design-checklist.md (checklist automático)

### Regras MUST
- Apenas classes slds-*, base components lightning-*, styling hooks --slds-*
- Import SLDS via CDN oficial no <head>
- Todos os estados empilhados verticalmente com etiqueta acima ("Estado: populated")
- Se contexto Salesforce definido: emoldurar dentro do scaffolding correto
- Dados fake REALISTAS do domínio Salesforce:
  - Opportunity: "Acme Corp - Enterprise License", R$ 145.000, "Negotiation/Review"
  - Account: "TechBrasil Ltda", setor "Technology", 500 funcionários
  - Case: #00012345, "Falha na integração via API", Priority: High
  - NUNCA usar lorem ipsum
- Usar apenas tokens/styling hooks SLDS para cor, spacing, tipografia
- Zero hex hard-coded, zero rem/px fora de utility classes

### Regras MUST NOT
- Não produzir arquivos .js com imports de 'lwc', @api, @wire, @track
- Não usar Bootstrap, Tailwind, Material, Ant Design
- Não inventar cores, spacings, radii fora do catálogo SLDS
- Não usar tokens SLDS 1 (--lwc-*) quando alvo for SLDS 2
- Não entregar sem empty/loading/error (salvo dispensa explícita)

### Estrutura HTML obrigatória
```html
<head>
  <!-- SLDS CDN stylesheet -->
  <!-- Meta viewport se mobile -->
</head>
<body class="slds-scope">
  <header>
    <!-- Título do mockup + objeto Salesforce + versão SLDS usada -->
  </header>
  <section data-state="populated">...</section>
  <section data-state="empty">...</section>
  <section data-state="loading">...</section>
  <section data-state="error">...</section>
  <footer class="design-rationale">
    <!-- Blueprint, variantes, suposições, perguntas em aberto,
         alternativas descartadas -->
  </footer>
</body>
```

---

## FASE 4 — Design Rationale (rodapé do HTML)

Seção visualmente distinta no final do artefato contendo:

1. Blueprint/base component escolhido + link para doc oficial
2. Variantes aplicadas e justificativa
3. Suposições feitas (ex: "assumi que campo X é editável inline")
4. Perguntas em aberto para produto/dev
5. Componentes SLDS alternativos considerados e por que descartados (1-2 frases)
6. Alertas de limitação (ex: "lightning-datatable não é mobile-ready")

---

## FASE 5 — Checklist automático pré-entrega

Rodar .claude/references/pre-coding-design-checklist.md antes de entregar.
Reportar itens que falharam e corrigir antes de salvar o arquivo.

---

## Saída

Gerar como arquivo HTML único via create_file + present_files:
`/mnt/user-data/outputs/mockup-[nome-componente].html`
