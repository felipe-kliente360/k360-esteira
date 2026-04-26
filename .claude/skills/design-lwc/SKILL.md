---
name: design-lwc
description: Generate SLDS HTML mockup before coding LWC (visual sign-off, all states empty/loading/error/populated). Use when user mentions "novo componente", "criar LWC", "design componente", "mockup", "preciso de uma tela", or wants visual proposal before implementation.
allowed-tools: Read, Write
---

# Design LWC — Auto-invoked Visual Mockup Pre-Coding

Mockup HTML de alta fidelidade SLDS para validacao de layout/composicao/estados
ANTES de codar. Nao gera LWC funcional — gera artefato de sign-off para
PO/designer/dev.

Quando aplicar:
- Usuario pede componente novo sem ter mockup
- "Como ficaria a tela X?", "design da pagina Y"
- Antes de criar `force-app/main/default/lwc/<nome>/`

Workflow completo: `/project:design/lwc`

Referencias: `.claude/references/slds-tokens-quickref.md`,
`.claude/references/slds-components-catalog.md`,
`.claude/references/salesforce-page-templates.md`,
`.claude/references/pre-coding-design-checklist.md`

---

## Coleta (max 2 rodadas)

1. Proposito funcional (1-2 frases)
2. Contexto Salesforce: Record page (qual objeto?) / List view / App page / Modal / Experience Cloud / Standalone
3. Versao SLDS: SLDS 2 (DEFAULT, recomendado) / SLDS 1 (so se solicitado)
4. Form factor: desktop / mobile / ambos
5. Estados: populated (OBRIGATORIO) + empty/loading/error (default ON, desativar so se pedido)

## Mapeamento padrao

Antes de gerar HTML, propor:
- Blueprint / base component SLDS
- Variantes (`variant="brand"`, etc.)
- Utility classes (`slds-grid`, `slds-size_*`, `slds-p-*`)

## Regras MUST

- Apenas classes `slds-*`, base components `lightning-*`, styling hooks `--slds-*`
- Import SLDS via CDN oficial
- Todos estados empilhados verticalmente com etiqueta ("Estado: populated")
- Scaffolding correto se contexto Salesforce definido
- Dados fake REALISTAS do dominio:
  - Opportunity: "Acme Corp - Enterprise License", R$ 145.000, "Negotiation/Review"
  - Account: "TechBrasil Ltda", "Technology", 500 funcionarios
  - Case: #00012345, "Falha na integracao via API", High
- NUNCA lorem ipsum
- Tokens SLDS para cor/spacing/tipografia
- Zero hex hard-coded, zero rem/px fora de utility

## Regras MUST NOT

- Nao gerar `.js` com imports `lwc`, `@api`, `@wire`, `@track`
- Nao usar Bootstrap/Tailwind/Material/Ant Design
- Nao inventar cores/spacings fora do catalogo SLDS
- Nao usar tokens SLDS 1 (`--lwc-*`) em alvo SLDS 2
- Nao entregar sem empty/loading/error (salvo dispensa)

## Estrutura HTML

```html
<head>
  <link rel="stylesheet" href="[SLDS CDN]" />
</head>
<body class="slds-scope">
  <header><!-- titulo + objeto SF + versao SLDS --></header>
  <section data-state="populated">...</section>
  <section data-state="empty">...</section>
  <section data-state="loading">...</section>
  <section data-state="error">...</section>
  <footer class="design-rationale">
    <!-- Blueprint, variantes, suposicoes, perguntas em aberto, alternativas -->
  </footer>
</body>
```

## Design Rationale (rodape)

1. Blueprint/base component + link doc oficial
2. Variantes aplicadas + justificativa
3. Suposicoes feitas
4. Perguntas em aberto para PO/dev
5. Componentes SLDS alternativos descartados
6. Alertas de limitacao (ex: "lightning-datatable nao e mobile-ready")

## Checklist pre-entrega

Rodar `.claude/references/pre-coding-design-checklist.md`. Reportar falhas e corrigir.

## Saida

Salvar como arquivo HTML unico:
`/mnt/user-data/outputs/mockup-[nome-componente].html` ou
`docs/design/mockup-[nome-componente].html` (se pasta existir)
