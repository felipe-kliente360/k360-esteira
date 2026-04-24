# Pre-Coding Design Checklist

Rodar automaticamente antes de entregar qualquer mockup LWC.
Corrigir itens reprovados antes de gerar o arquivo final.

---

## Estados

- [ ] Estado `populated` está presente com dados realistas (nunca lorem ipsum)?
- [ ] Estado `empty` está presente com illustration SLDS + call-to-action acionável?
      → Se dispensado explicitamente pelo usuário: OK pular
- [ ] Estado `loading` está presente com `slds-spinner` ou skeleton?
      → Se dispensado explicitamente pelo usuário: OK pular
- [ ] Estado `error` está presente com mensagem útil + ação de recuperação?
      → Se dispensado explicitamente pelo usuário: OK pular
- [ ] Todos os estados têm etiqueta visual acima ("Estado: populated")?

## Hierarquia de Ações

- [ ] Ação primária usa `slds-button_brand`?
- [ ] Ações secundárias usam `slds-button_neutral`?
- [ ] Ações destrutivas usam `slds-button_destructive`?
- [ ] Não há dois botões `brand` lado a lado?

## Microcopy

- [ ] Labels de campo são específicos (não "Field 1", "Label")?
- [ ] Mensagens de empty state são acionáveis (não só "No data")?
- [ ] Mensagens de erro dizem o que aconteceu + o que fazer?
- [ ] Nenhum "Click here" ou "Learn more" solto sem contexto?
- [ ] Nenhum placeholder genérico (lorem ipsum, foo, bar, test)?

## Ícones

- [ ] Todos os ícones vêm da biblioteca SLDS (utility, standard, action, doctype, custom)?
- [ ] Nenhum emoji usado como ícone funcional?
- [ ] Ícones de objeto usam a sprite `standard-sprite`?
- [ ] Ícones de ação usam a sprite `action-sprite`?
- [ ] Ícones de utility usam a sprite `utility-sprite`?

## Dados e Formatação

- [ ] Valores monetários formatados com locale (R$ 145.000,00 ou $ 145,000.00)?
- [ ] Datas formatadas de forma consistente (DD/MM/YYYY ou Month DD, YYYY)?
- [ ] Percentuais com símbolo (85%)?
- [ ] Números grandes com separador de milhar?
- [ ] Nomes de registro são realistas (não "Test Account 1")?

## Tokens e Styling

- [ ] Zero cores hexadecimais hard-coded (#XXXXXX)?
- [ ] Zero valores rem/px fora de utility classes (exceto no scaffolding de página)?
- [ ] Apenas tokens `--slds-g-*` (SLDS 2) ou `--lwc-*` (SLDS 1) para custom CSS?
- [ ] SLDS CDN importado no `<head>`?
- [ ] `<body>` tem classe `slds-scope`?

## Layout e Responsividade

- [ ] Se form factor incluir mobile: usou `slds-size_1-of-1` em mobile e `slds-size_X-of-Y` em desktop?
- [ ] Se form factor for mobile: evitou `lightning-datatable` (não mobile-ready)?
- [ ] Se form factor for mobile: adicionou `<meta name="viewport">` no `<head>`?
- [ ] Grid usa `slds-grid` + `slds-gutters`?
- [ ] Não usou `float`, `position:absolute` para layout (exceto scaffolding de página)?

## Design Rationale

- [ ] Blueprint/base component escolhido está documentado no rodapé?
- [ ] Variantes aplicadas estão justificadas?
- [ ] Suposições feitas estão listadas?
- [ ] Perguntas em aberto para produto/dev estão listadas?
- [ ] Alternativas descartadas estão documentadas (1-2 frases cada)?
- [ ] Alertas de limitação estão presentes (ex: mobile-readiness)?

## Geral

- [ ] Nenhum arquivo .js com imports de 'lwc', @api, @wire, @track?
- [ ] Nenhum outro design system (Bootstrap, Tailwind, Material) importado?
- [ ] HTML é auto-contido (sem dependências externas além do SLDS CDN)?
- [ ] Contexto Salesforce correto usado (record page, modal, list view, etc.)?
- [ ] Componente emoldurado no scaffolding de página quando contexto foi definido?

---

## Como reportar falhas

Para cada item reprovado, incluir na seção de Design Rationale:
```
⚠️ CHECKLIST: [item] — [motivo da falha ou dispensa explícita do usuário]
```

Nunca entregar mockup com itens reprovados sem registro no Design Rationale.
