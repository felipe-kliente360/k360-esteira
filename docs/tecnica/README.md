# docs/tecnica/

Documentacao tecnica de componentes (Apex, LWC, integracoes, modelos de dados)
gerada pelo command `/project:doc/tecnica` ou pela skill `doc-tecnica`.

## Estrutura

```
docs/tecnica/
├── README.md                           ← este arquivo
├── apex/
│   ├── ContratoController.md
│   ├── ContratoService.md
│   └── IntegracaoService.md
├── lwc/
│   ├── lwc-contratoCard.md
│   └── lwc-listaContratos.md
├── integracoes/
│   ├── erp-rest.md
│   └── webhook-pagamento.md
├── data-model/
│   └── contratos-erd.md
└── flows/
    └── contrato-alertar-vencimento.md
```

## Como gerar

### Por componente
```
/project:doc/tecnica NomeClasse
/project:doc/tecnica nomeComponente
```

Ou diga "documenta a classe X" — a skill `doc-tecnica` e auto-invocada.

### Por modulo inteiro
```
/project:doc/tecnica --modulo contratos
```

Documenta todos os arquivos relacionados ao modulo.

## Conteudo padrao por documento

- **Proposito** — 2-3 frases do que faz e por que existe
- **Dependencias** — objetos SF, classes Apex, LWC, Custom Metadata
- **Metodos publicos** — assinatura, parametros, comportamento, governor limits
- **Fluxo de dados** — diagrama textual do call chain
- **Limitacoes** — edge cases, decisoes de arquitetura, debitos tecnicos
- **Historico** — git log resumido das alteracoes relevantes

## Quando atualizar

- Apos criar componente novo significativo
- Antes de handoff para outro time/dev
- Apos refactor que muda interface publica
- Quando descobre limitacao nao documentada

## Convencoes

- Prosa normal (nao caveman mode)
- Codigo em portugues nos comentarios, exemplos em ingles para chamadas
- Nomes de campos com `__c` literal
- Atualizar tabelas de dependencias quando novas conexoes surgem

## Auditoria

```bash
# Componentes sem documentacao
comm -23 \
  <(find force-app/main/default/classes -name '*.cls' -not -name '*Test.cls' \
      | xargs -n1 basename | sed 's/.cls//' | sort) \
  <(find docs/tecnica/apex -name '*.md' \
      | xargs -n1 basename | sed 's/.md//' | sort)
```

## Contexto historico

Use `git log --oneline -- docs/tecnica/<arquivo>.md` para ver evolucao da
documentacao de um componente especifico.
