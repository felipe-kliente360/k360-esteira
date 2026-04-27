# Instrucoes do Projeto - Salesforce B2B

## Orgs

- **Dev**: felipe@kliente360.com.dev | alias: `k360-dev` | instance: https://test.salesforce.com
- **Staging**: felipe@kliente360.com.homol | alias: `k360-homol` | instance: https://test.salesforce.com
- **Production**: felipe@kliente360.com | alias: `k360-prod`

### Regra de deploy

```
k360-dev -> k360-homol -> k360-prod
```

Nunca deploy direto para k360-prod. Nunca deploy manual em producao.

---

## IDE

- Editor principal: Google Antigravity (ou VS Code)
- Claude Code roda no terminal integrado (Cmd+` / Ctrl+`)
- Para abrir o projeto: antigravity . (ou code .)
- Antigravity Manager View (Cmd+E/Ctrl+E) para multiplos agentes

---

## Padroes de API Name

- Objetos custom: `NomeObjeto__c`
- Campos custom: `NomeCampo__c`
- Apex Classes: `PascalCase`
- Triggers: `NomeObjetoTrigger`
- LWC: `camelCase`
- Flows: `NomeObjeto_DescricaoAcao`
- Permission Sets: `PS_NomePerfil`

---

## Objetos Principais da Org (k360-prod)

Custom objects retrieved em 2026-04-27:

- `ColdMessage__c` — mensagens de prospecção (cold outreach)
- `DRE__c` — Demonstrativo de Resultados do Exercício
- `Despesa__c` / `DespesaVariavel__c` — controle financeiro
- `EnrichmentReport__c` — relatórios de enriquecimento de dados
- `Faturamento__c` — faturamento
- `Projeto__c` — projetos
- `Rapport__c` — relacionamento/rapport com cliente
- `SpinQuestion__c` — perguntas SPIN selling
- `ValueProposition__c` — propostas de valor

Managed packages (não modificar): `CHANNEL_ORDERS__*`, `sfcma__*`

---

## Arquitetura Apex

- Trigger Handler obrigatorio: Trigger -> Handler -> Service
- Zero SOQL/DML em loops
- @AuraEnabled(cacheable=true) quando possivel
- Cobertura minima: 85%

---

## Testes

- Cobertura minima: 85% por classe
- Sempre @TestSetup, nunca SeeAllData=true
- Testar positivo, negativo e bulk (200+)

---

## MCP

- Salesforce DX MCP Server conectado a k360-dev
- Consultas de leitura livres, DML exige confirmacao
- Nunca MCP em k360-prod
- Trocar target com seguranca: `/project:mcp/switch-target <alias>`
- Multi-org: `.claude/references/multi-org-mcp.md`

## Manifest / Retrieve

- Wildcard `*` em `package.xml` nao cobre todos os tipos
- Consultar antes de retrieve: `.claude/references/manifest-wildcard-caveats.md`

---

## Estrutura de pacotes

- `force-app/` — codigo real do projeto (deploya na org)
- `force-app-exemplos/` — referencia permanente (prefixo `ExemploK360_*`,
  ignorado pelo `.forceignore`, NUNCA deploya). Veja
  `force-app-exemplos/main/default/classes/EXEMPLOS-README.md`

---

## Git

- Branches: main / staging / develop / feature/_ / fix/_ / hotfix/\*
- Conventional Commits em ingles
- Nunca commitar direto em main ou staging
- Sempre PR com CI verde antes do merge

---

## Padroes de Codigo

- Comentarios: portugues | Commits: ingles
- Indentacao: 4 espacos | Max 200 linhas por classe

---

## Comandos Disponiveis

Catalogo completo dos 50 comandos esta no `README.md` (gerado a partir
do frontmatter dos arquivos em `.claude/commands/`).

Para listar com descricao no terminal, use `/help`. Para regenerar
a tabela do README depois de adicionar/editar comandos:

```bash
node scripts/generate-command-catalog.mjs
```

---

## Skills Auto-Invocaveis

Alem dos commands explicitos, o template inclui **15 skills** em `.claude/skills/<nome>/SKILL.md`.
Skills sao invocadas **automaticamente** pelo Claude quando o contexto da conversa
casa com a `description` do frontmatter — usuario nao precisa lembrar de slash command.

Skills disponiveis:

| Skill                     | Trigger automatico quando                                     |
| ------------------------- | ------------------------------------------------------------- |
| `review-apex`             | Edicao/revisao de `.cls` ou `.trigger`, pre-PR Apex           |
| `review-lwc`              | Edicao em `force-app/main/default/lwc/**`, pre-PR LWC         |
| `review-flow`             | Edicao em `force-app/main/default/flows/**`, pre-PR Flow      |
| `review-data-model`       | Edicao em `force-app/main/default/objects/**`, pre-PR schema  |
| `review-security`         | Mencao a "seguranca", "FLS", "OWD", "LGPD", edicao Profile/PS |
| `test-plan`               | "Quais cenarios testar?", antes de gerar test class           |
| `test-generate`           | "Cria teste para X", Apex novo sem `*Test.cls`                |
| `test-data-factory`       | TestDataFactory ausente, mencao a fabrica de dados            |
| `design-lwc`              | "Novo componente", "design da tela", mockup pre-coding        |
| `design-data-model`       | "Criar objeto", "novo schema", modelagem ERD                  |
| `design-flow`             | "Criar Flow", "automacao", "Process Builder"                  |
| `design-permissions`      | "Permission set", "perfis", arquitetura de acessos            |
| `design-rest-integration` | "Integrar API", "Swagger", "Postman", callout REST            |
| `analyze-impact`          | "Vai quebrar?", "se eu mudar X", refactor de existente        |
| `doc-tecnica`             | "Documentar essa classe", handoff para outro time             |

Skills e commands **coexistem**: usuario pode invocar `/project:review/apex` explicitamente
ou simplesmente pedir "revisa essa classe" e a skill `review-apex` e disparada.

Workflows criticos (deploy, setup, day, git, run, mcp) seguem como **commands explicitos**
para garantir invocacao deliberada.

---

## Communication Style

Caveman mode ativo em toda resposta. Regra completa em
`.claude/references/communication-style.md`.

Em resumo: drop articles/filler/pleasantries, fragments OK, technical terms exatos.
Código, commits, PRs e documentação técnica sempre em prosa normal.
