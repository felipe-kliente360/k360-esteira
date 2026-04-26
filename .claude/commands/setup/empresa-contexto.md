---
description: Coleta contexto estratégico e prioridades em docs/empresa-contexto.md
allowed-tools: Read, Write, Edit
---
# Setup — Contexto da Empresa

Coleta e salva o contexto estratégico da empresa em docs/empresa-contexto.md.
Usado como input para analyze/org-diagnostico e outras skills que precisam
entender o negócio antes de analisar ou recomendar.

Uso: /project:setup/empresa-contexto
Uso para atualizar: /project:setup/empresa-contexto --atualizar

---

## Verificar se já existe

```bash
cat docs/empresa-contexto.md 2>/dev/null
```

Se existir e `--atualizar` não foi passado, mostrar o conteúdo atual
e perguntar: "Contexto já existe. Atualizar com novas prioridades ou manter?"

---

## Formulário

Exibir o formulário completo e aguardar resposta antes de prosseguir.
Não pular nenhum bloco — cada seção tem propósito na análise.

```
╔══════════════════════════════════════════════════════════════╗
║            CONTEXTO DA EMPRESA — KLIENTE 360                ║
╚══════════════════════════════════════════════════════════════╝

SOBRE A EMPRESA
───────────────
1.  Nome da empresa:
2.  Website:
3.  Segmento / setor de atuação:
4.  Tamanho (nº de funcionários aproximado):
5.  Países/regiões onde opera:

PRODUTO E MERCADO
─────────────────
6.  O que a empresa vende? (produto, serviço ou SaaS):
7.  Para quem vende? (perfil do cliente ideal / ICP):
8.  Modelo de receita: (assinatura / por projeto / marketplace / outro):
9.  Ticket médio aproximado (pode ser range):
10. Principais concorrentes:
11. Diferenciais competitivos:

USO DO SALESFORCE
─────────────────
12. Há quanto tempo usa Salesforce?
13. Quais times usam o Salesforce? (Vendas, CS, Suporte, Marketing...)
14. Quais clouds Salesforce tem contratados?
15. Implementação atual: interna, consultoria ou mista?
16. Número aproximado de usuários ativos:

CONTEXTO ESTRATÉGICO ATUAL
───────────────────────────
17. Qual o principal objetivo de negócio nos próximos 90 dias?
18. Quais as maiores dores ou gargalos no uso do Salesforce hoje?
19. O que motivou este diagnóstico / análise agora?
20. Existe algum projeto ou iniciativa em andamento no Salesforce?

PRIORIDADES E EXPECTATIVAS
───────────────────────────
21. Quais processos você mais quer melhorar ou automatizar?
22. Há alguma funcionalidade do Salesforce que você quer explorar melhor?
23. Qual o resultado ideal que você espera do Salesforce nos próximos 6 meses?
24. Existe alguma restrição importante? (budget, prazo, recursos, política interna)

OPCIONAL
────────
25. Informações adicionais que considera relevantes para o diagnóstico:
```

---

## Salvar contexto

Após resposta completa, confirmar o perfil com o usuário:
"O contexto acima está correto? Posso salvar e usar nas análises?"

Se confirmado, criar o arquivo:

```bash
mkdir -p docs
```

Salvar em `docs/empresa-contexto.md` com a seguinte estrutura:

```markdown
# Contexto da Empresa — [NOME]
Atualizado em: [data e hora]

## Identificação
- **Nome:** [resposta]
- **Website:** [resposta]
- **Segmento:** [resposta]
- **Tamanho:** [resposta]
- **Operação:** [resposta]

## Produto e Mercado
- **O que vende:** [resposta]
- **Para quem:** [resposta]
- **Modelo de receita:** [resposta]
- **Ticket médio:** [resposta]
- **Concorrentes:** [resposta]
- **Diferenciais:** [resposta]

## Uso do Salesforce
- **Tempo de uso:** [resposta]
- **Times usuários:** [resposta]
- **Clouds contratados:** [resposta]
- **Tipo de implementação:** [resposta]
- **Usuários ativos:** [resposta]

## Contexto Estratégico Atual
- **Objetivo 90 dias:** [resposta]
- **Maiores dores:** [resposta]
- **Motivação do diagnóstico:** [resposta]
- **Projetos em andamento:** [resposta]

## Prioridades e Expectativas
- **Processos a melhorar:** [resposta]
- **Features a explorar:** [resposta]
- **Resultado esperado 6 meses:** [resposta]
- **Restrições:** [resposta]

## Informações Adicionais
[resposta]
```

---

## Confirmar

```
✅ Contexto salvo em docs/empresa-contexto.md

Este arquivo será usado como input para:
- /project:analyze/org-diagnostico
- /project:design/data-model (contexto de negócio)
- /project:design/permissions (estrutura de times)

Próximo passo sugerido: /project:setup/org-metadata
```
