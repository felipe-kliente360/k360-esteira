# sf-project-template — esteira de desenvolvimento Kliente 360

Template completo para projetos Salesforce com Antigravity (ou VS Code),
Claude Code, GitHub Actions CI/CD e MCP. Inclui comandos prontos,
referências de design SLDS e configuração de CI/CD para deploy automatizado.

---

## Índice

1. [Pré-requisitos](#pré-requisitos)
2. [Como usar este template](#como-usar-este-template)
3. [Setup após clonar](#setup-após-clonar)
4. [CI/CD — GitHub Actions](#cicd--github-actions)
5. [Estrutura do projeto](#estrutura-do-projeto)
6. [CLAUDE.md e AGENTS.md — memória do projeto](#claudemd-e-agentsmd--memória-do-projeto)
7. [Comandos Claude — como funcionam](#comandos-claude--como-funcionam)
8. [Skills de Design — design/](#skills-de-design--design)
9. [Skills auto-invocáveis — `.claude/skills/`](#skills-auto-invocáveis--claudeskills)
10. [MCP — acesso à org em tempo real](#mcp--acesso-à-org-em-tempo-real)
11. [O manifest e o retrieve](#o-manifest-e-o-retrieve)
12. [IDE + Claude Code vs Navegador Salesforce](#ide--claude-code-vs-navegador-salesforce)
13. [Referência completa de comandos](#referência-completa-de-comandos)

---

## Pré-requisitos

| Ferramenta | Mac | Windows |
|---|---|---|
| Node.js 18+ | `brew install node` | `winget install OpenJS.NodeJS` |
| Claude Code | `brew install --cask claude-code` | `winget install Anthropic.ClaudeCode` |
| Salesforce CLI | `brew install @salesforce/sf` | `winget install Salesforce.SalesforceCLI` |
| GitHub CLI | `brew install gh` | `winget install GitHub.cli` |
| Antigravity | `brew install --cask antigravity` | `winget install Google.Antigravity` |
| Java 21 | `brew install openjdk@21` | `winget install Microsoft.OpenJDK.21` |

Conta Claude.ai com plano **Pro** ou **Max** obrigatória para o Claude Code.
Java 21 é necessário para o Apex Language Server na IDE — ativa autocomplete Apex e detecção de erros em tempo real.

---

## Como usar este template

### Opção 1 — GitHub CLI (recomendado)
```bash
gh repo create Kliente-360/NOME-DO-PROJETO \
  --template Kliente-360/sf-project-template \
  --private \
  --clone

cd NOME-DO-PROJETO
```

### Opção 2 — GitHub Web
1. Acesse o repositório no GitHub
2. Clique em **"Use this template"** → **"Create a new repository"**
3. Nomeie o novo repositório e crie
4. Clone localmente:
```bash
gh repo clone Kliente-360/NOME-DO-PROJETO
cd NOME-DO-PROJETO
```

> Após criar, edite os placeholders antes do primeiro setup:
> - `CLAUDE.md` — emails das orgs e objetos principais
> - `sfdx-project.json` — troque `NOME-DO-PROJETO` pelo nome real do projeto

---

## Setup após clonar

```bash
# 1. Abre na IDE
antigravity .   # ou: code .

# 2. Abre terminal integrado e inicia Claude Code
# Cmd+` (Mac) ou Ctrl+` (Windows)
claude

# 3. Edita os 3 arquivos com dados reais do projeto:
#    - CLAUDE.md:          emails das orgs, objetos principais
#    - AGENTS.md:          confirmar regras do time se necessário
#    - sfdx-project.json:  trocar "NOME-DO-PROJETO" pelo nome real

# 4. Roda o setup completo
> /project:run/setup-completo
```

O comando `/project:run/setup-completo` orquestra automaticamente 7 etapas:
instala ferramentas → configura Git → cria repositório no GitHub →
autentica as orgs Salesforce → configura secrets de CI/CD →
faz retrieve da org de produção → ativa o MCP Server.

---

## CI/CD — GitHub Actions

Três workflows automáticos em `.github/workflows/`:

| Workflow | Quando executa | O que faz |
|---|---|---|
| `validate-pr.yml` | Todo PR aberto | Autentica na k360-dev, valida deploy + testes. Bloqueia merge se falhar |
| `deploy-staging.yml` | Merge na branch `staging` | Deploy automático no sandbox de homologação |
| `deploy-prod.yml` | Merge na branch `main` | Pausa para aprovação manual, depois deploy em produção |

### Secrets necessários

Configurar em **Settings → Secrets and variables → Actions**:

| Secret | Como gerar |
|---|---|
| `SF_AUTH_URL_DEV` | `sf org display --target-org k360-dev --verbose` |
| `SF_AUTH_URL_STAGING` | `sf org display --target-org k360-homol --verbose` |
| `SF_AUTH_URL_PROD` | `sf org display --target-org k360-prod --verbose` |

Copiar o campo **Sfdx Auth Url** do output de cada comando.

### Fluxo de branches

```
feature/* → develop → staging → main
               ↓           ↓        ↓
           CI valida   sandbox    produção
```

---

## Estrutura do projeto

```
meu-projeto/
├── .claude/
│   ├── commands/                ← 50 comandos Claude prontos (11 grupos)
│   │   ├── run/                 ← orquestradores (sequências completas)
│   │   ├── setup/               ← configuração inicial
│   │   ├── day/                 ← rotina diária
│   │   ├── git/                 ← controle de versão
│   │   ├── deploy/              ← deploy e CI/CD
│   │   ├── mcp/                 ← acesso à org em tempo real
│   │   ├── design/              ← skills de design pré-coding
│   │   ├── review/              ← skills de code review
│   │   ├── test/                ← skills de testes
│   │   ├── doc/                 ← skills de documentação
│   │   └── analyze/             ← análise de impacto e diagnóstico
│   ├── skills/                  ← 15 skills auto-invocáveis (review, test, design, analyze, doc)
│   ├── references/              ← base de conhecimento de skills + commands
│   │   ├── apex-best-practices.md
│   │   ├── data-model-best-practices.md
│   │   ├── flow-best-practices.md
│   │   ├── lwc-best-practices.md
│   │   ├── pre-coding-design-checklist.md
│   │   ├── salesforce-page-templates.md
│   │   ├── security-best-practices.md
│   │   ├── slds-components-catalog.md
│   │   ├── slds-tokens-quickref.md
│   │   ├── authoring-commands.md   ← guia: criar novo command
│   │   ├── authoring-skills.md     ← guia: criar nova skill
│   │   ├── permissions-model.md    ← precedência settings.json vs allowed-tools
│   │   ├── multi-org-mcp.md        ← adicionar segundo MCP server (sandbox/scratch)
│   │   ├── manifest-wildcard-caveats.md ← tipos que `*` em package.xml não cobre (StandardValueSet, etc.)
│   │   └── communication-style.md  ← compartilhado entre CLAUDE.md e AGENTS.md
│   ├── mcp.json                 ← configuração MCP (Salesforce DX)
│   └── settings.json            ← permissions, hooks (SessionStart) do Claude Code
├── .github/
│   ├── workflows/
│   │   ├── validate-pr.yml      ← CI: guards + lint + valida PR (target-aware)
│   │   ├── deploy-staging.yml   ← CD: deploy automático no sandbox
│   │   ├── deploy-prod.yml      ← CD: deploy em produção (aprovação manual)
│   │   └── release.yml          ← cria tag + release notes (semver via Conventional)
│   ├── ISSUE_TEMPLATE/          ← bug, feature, design, security
│   ├── pull_request_template.md ← checklist obrigatório do PR
│   ├── CODEOWNERS               ← reviewers automáticos por área
│   ├── branch-protection.yml    ← regras de proteção declarativas (versionadas)
│   └── dependabot.yml           ← updates automáticos
├── force-app/main/default/
│   ├── lwc/                     ← Lightning Web Components
│   ├── classes/                 ← Apex Classes e Testes (inclui TestDataFactory seed)
│   ├── triggers/                ← Apex Triggers
│   ├── objects/                 ← Custom Objects e Fields
│   ├── flows/                   ← Flows e automações
│   ├── permissionsets/          ← Permission Sets
│   └── profiles/                ← Profiles
├── manifest/
│   └── package.xml              ← tipos de metadado para retrieve/deploy
├── scripts/
│   ├── apex/                    ← scripts Apex anônimos
│   ├── __tests__/               ← testes node:test dos scripts mjs
│   ├── check-mcp-target.mjs     ← guard MCP (pre-commit + pre-push + CI)
│   └── generate-command-catalog.mjs ← gera tabelas do README a partir de frontmatter
├── .husky/
│   ├── pre-commit               ← MCP guard + lint-staged (Husky 9 syntax)
│   └── pre-push                 ← MCP guard + auth files check + script tests
├── docs/
│   ├── releases/                ← release notes técnicas + executivas (skill doc:release-notes)
│   └── tecnica/                 ← documentação técnica de componentes (skill doc-tecnica)
├── CLAUDE.md                    ← instruções para Claude Code (editar!)
├── AGENTS.md                    ← regras para agentes Antigravity (editar!)
├── sfdx-project.json
├── package.json                 ← lwc-jest, ESLint, Prettier
├── .editorconfig
├── .prettierrc
├── .eslintrc.json
├── .gitignore
└── .forceignore                 ← exclui .claude/, docs/, manifest/, scripts/ do deploy
```

> `.claude/`, `docs/`, `manifest/` e `scripts/` ficam no `.forceignore` — nunca são deployados para a org Salesforce.

---

## CLAUDE.md e AGENTS.md — memória do projeto

### CLAUDE.md
Arquivo lido automaticamente pelo Claude Code toda vez que é iniciado no terminal.
Funciona como a **memória permanente do projeto** — Claude sempre sabe os padrões
sem precisar de repetição a cada conversa.

**O que configurar nele:**
- Aliases e emails das orgs (dev, staging, produção)
- Padrões de API name (objetos, campos, Apex, LWC, Flows)
- Arquitetura Apex obrigatória (Trigger → Handler → Service)
- Objetos principais da org (atualizar após o primeiro retrieve)
- Regras de teste (cobertura mínima, proibições)
- Configuração do MCP
- Regras do time (Git, branches, conventional commits)
- Estilo de comunicação do agente

### AGENTS.md
Arquivo lido pelos agentes nativos do **Google Antigravity** (Editor View e Manager View).
Define o que os agentes podem e não podem fazer, como usar múltiplos agentes
em paralelo e quais são as regras do projeto.

**Diferença prática:**

| Arquivo | Lido por | Melhor para |
|---|---|---|
| `CLAUDE.md` | Claude Code no terminal | Trabalho autônomo, deploy, sf CLI, múltiplos arquivos |
| `AGENTS.md` | Agentes do Antigravity | Edições inline, Manager View, tarefas paralelas |

Ambos são versionados no template e clonados junto com o projeto.
Edite os placeholders (emails das orgs, nome do projeto) após criar o repositório.

---

## Comandos Claude — como funcionam

Os comandos vivem em `.claude/commands/` como arquivos `.md`.
São instruções em linguagem natural que o Claude Code lê e executa.

**Como chamar:**
```bash
# No terminal do Claude Code
> /project:nome-do-comando

# Com argumento
> /project:day/nova-feature minha-feature
```

**Prefixos e o que significam:**

| Prefixo | Tipo | Quando usar |
|---|---|---|
| `run/` | Orquestrador | Inicia um fluxo completo de múltiplos passos |
| `setup/` | Configuração | Uma vez por projeto, na ordem do `/project:run/setup-completo` |
| `deploy-` | Deploy | Ciclo de staging até produção |
| `git-` | Git | Controle de versão e histórico |
| `github-` | GitHub | PRs, CI/CD, revisões |
| `mcp-` | MCP | Consultas diretas à org em tempo real |
| `run/org-diagnostico` | Orquestrador | Orquestra diagnóstico completo (3 etapas) |
| `design/lwc` | Design/Skill | Mockup visual SLDS pré-coding |
| *(sem prefixo)* | Rotina diária | Início do dia, feature, sync, fim do dia |

---

## Skills de Design — design/

O grupo `design/` contém skills de planejamento que rodam **antes de escrever código**.
Cada skill entrevista o usuário, produz um artefato de decisão para aprovação,
e só então avança para implementação ou geração de código.

| Skill | O que produz | Referências internas |
|---|---|---|
| `design/lwc` | Mockup HTML com todos os estados SLDS + design rationale | slds-components-catalog, slds-tokens-quickref, salesforce-page-templates, pre-coding-design-checklist |
| `design/data-model` | ERD textual + especificação de objetos, campos e relacionamentos + checklist de limites | data-model-best-practices |
| `design/flow` | Diagrama textual do Flow + análise de bulkification + mapeamento de conflitos com automações existentes | flow-best-practices |
| `design/permissions` | Arquitetura Profiles "thin" + Permission Sets + PSGs + matriz de acesso objeto × papel + OWD | security-best-practices |
| `design/rest-integration` | Analisa Swagger/Postman → entrevista técnica → decisão de padrão → especificação → código em 5 camadas | apex-best-practices, security-best-practices |

Todas as skills de design consultam os arquivos em `.claude/references/` como base de conhecimento.
Esses arquivos ficam no `.forceignore` — nunca são deployados para a org.

---

## Skills auto-invocáveis — `.claude/skills/`

Além dos commands (invocação explícita via `/`), o template inclui **15 skills**
em `.claude/skills/<nome>/SKILL.md` que o Claude **invoca automaticamente** quando
o contexto da conversa casa com a `description` do frontmatter.

**Diferença chave:**
- **Commands** (`.claude/commands/`) — usuário digita `/project:review/apex` explicitamente.
  Ideais para workflows determinísticos, alto risco (deploy), orquestradores.
- **Skills** (`.claude/skills/`) — Claude detecta o contexto e aplica a capacidade
  sem o usuário precisar lembrar do slash. Ideais para review, design, test, análise.

Os dois caminhos **coexistem** — para todo skill auto-invocável, o command equivalente
permanece disponível para invocação explícita.

| Skill | Auto-invocada quando | Command equivalente |
|---|---|---|
| `review-apex` | Edição/revisão de `.cls`/`.trigger`, pré-PR Apex | `/project:review/apex` |
| `review-lwc` | Edição em `force-app/main/default/lwc/**`, pré-PR LWC | `/project:review/lwc` |
| `review-flow` | Edição em `force-app/main/default/flows/**`, pré-PR Flow | *(use skill direto)* |
| `review-data-model` | Edição em `force-app/main/default/objects/**`, pré-PR schema | *(use skill direto)* |
| `review-security` | Menção a "segurança", "FLS", "OWD", "LGPD", edição Profile/PS | `/project:review/security` |
| `test-plan` | "Quais cenários testar?", antes de gerar test class | `/project:test/plan` |
| `test-generate` | "Cria teste para X", Apex novo sem `*Test.cls` | `/project:test/generate` |
| `test-data-factory` | TestDataFactory ausente, menção a fábrica de dados | `/project:test/data-factory` |
| `design-lwc` | "Novo componente", "design da tela", mockup pré-coding | `/project:design/lwc` |
| `design-data-model` | "Criar objeto", "novo schema", modelagem ERD | `/project:design/data-model` |
| `design-flow` | "Criar Flow", "automação", "Process Builder" | `/project:design/flow` |
| `design-permissions` | "Permission set", "perfis", arquitetura de acessos | `/project:design/permissions` |
| `design-rest-integration` | "Integrar API", "Swagger", "Postman", callout REST | `/project:design/rest-integration` |
| `analyze-impact` | "Vai quebrar?", "se eu mudar X", refactor de existente | `/project:analyze/impact` |
| `doc-tecnica` | "Documentar essa classe", handoff para outro time | `/project:doc/tecnica` |

Workflows críticos (deploy, setup, day, git, run, mcp) **não têm skills equivalentes** —
seguem só como commands para garantir invocação deliberada.

Skills carregam apenas o preâmbulo (description) no contexto até serem ativadas
(progressive disclosure). Adicionar/editar uma skill: criar/editar `.claude/skills/<nome>/SKILL.md`
com frontmatter `name`, `description` (trigger preciso), `allowed-tools`.

---

## MCP — acesso à org em tempo real

MCP (Model Context Protocol) é um protocolo aberto da Anthropic que conecta
o Claude Code diretamente à org Salesforce em tempo real.

**Sem MCP:** Claude sugere API names genéricos baseado em suposições.
**Com MCP:** Claude consulta sua org, vê os campos e objetos reais, e escreve código preciso.

### Configuração (`.claude/mcp.json`)
```json
{
  "mcpServers": {
    "salesforce-dev": {
      "command": "sf",
      "args": ["mcp", "start"],
      "env": { "SF_TARGET_ORG": "k360-dev" }
    }
  }
}
```

### Regras de uso
- MCP conecta apenas na `k360-dev` — nunca em staging ou produção
- Consultas de leitura são livres
- Operações de escrita (DML) exigem confirmação explícita
- Para verificar se está ativo: dentro do Claude Code, digitar `/mcp`

---

## O manifest e o retrieve

### O manifest (package.xml)

O `manifest/package.xml` é a lista dos tipos de metadado que o time quer
trazer da org ou enviar para ela. Funciona como uma **lista de compras**:
você define os tipos, o Salesforce CLI busca todos os itens daqueles tipos.

O arquivo incluído neste template cobre os tipos mais comuns —
código, configurações, segurança, automações, layouts e relatórios —
excluindo componentes de pacotes de terceiros (AppExchange).

Para gerar um manifest baseado no que já existe na sua org:
```bash
sf project generate manifest --from-org k360-prod --output-dir manifest
```

### O retrieve — o que vem e o que não vem

Pense na org Salesforce como um prédio. O retrieve traz a **planta do prédio**
— tudo que foi construído e configurado. Não traz os **móveis**
— os dados que vivem dentro dele.

#### O que VEM no retrieve

| Categoria | O que é |
|---|---|
| **Código** | Apex Classes, Triggers, LWC, Aura Components |
| **Automações** | Flows, Workflow Rules, Process Builders |
| **Objetos e campos** | Custom Objects, Custom Fields, Record Types, Validation Rules |
| **Telas e layouts** | Page Layouts, FlexiPages, App Builder |
| **Segurança** | Profiles, Permission Sets, Sharing Rules |
| **Configuração** | Custom Labels, Custom Metadata, Custom Settings |
| **Integrações** | Named Credentials, Connected Apps, Remote Site Settings |
| **Relatórios** | Report Types, Dashboards |
| **Comunicação** | Email Templates |

#### O que NÃO VEM no retrieve

| O que fica na org | Por quê |
|---|---|
| Registros de dados | Leads, Oportunidades, Contas, Casos — são dados, não configuração |
| Usuários cadastrados | Dados operacionais, não metadado |
| Histórico de atividades | Emails, notas, reuniões dos usuários |
| Arquivos e anexos | Documentos enviados por usuários |
| Pacotes AppExchange | Pertencem ao fornecedor, não ao cliente |
| Setup único de org | My Domain, SSO, Email Deliverability |

### Por que isso importa

**Para o analista funcional:** o retrieve é o "estado atual" da org em arquivos.
Dá para ver tudo que foi configurado, quando foi alterado e comparar versões.

**Para o gestor de projetos:** o primeiro retrieve é o ponto zero do projeto —
a fotografia da org antes de qualquer mudança. A partir daí, tudo fica no GitHub
com histórico completo de quem fez, o quê e quando.

---

## IDE + Claude Code vs Navegador Salesforce

Nem tudo no Salesforce pode — ou deve — ser feito pela IDE.

> **Se existe um arquivo no retrieve → IDE.**
> **Se é dado, usuário, licença ou instalação de pacote → navegador.**

### Fazer na IDE com Claude Code

Tudo que o retrieve trouxe pode ser editado na IDE e deployado de volta via CI/CD.
Fluxo: **escreve na IDE → commit → PR → CI/CD valida → deploy automático**.

| O que desenvolver | Exemplos |
|---|---|
| Lógica de negócio | Apex Classes, Triggers, Services, Batch jobs |
| Telas e componentes | LWC, Aura, FlexiPages |
| Automações | Flows, Validation Rules, Formulas |
| Configuração | Custom Objects, Fields, Layouts, Record Types |
| Segurança | Profiles, Permission Sets, Sharing Rules |
| Integrações | Named Credentials, Connected Apps, Platform Events |
| Infraestrutura | Custom Labels, Custom Metadata, Custom Settings |
| Design de componentes | Mockups SLDS pré-coding com `/project:design/lwc` |

### Fazer no navegador Salesforce

| O que fazer no navegador | Por quê não vai pela IDE |
|---|---|
| Criar e editar registros | Dados operacionais |
| Gerenciar usuários e licenças | Salesforce não permite via deploy |
| Instalar pacotes AppExchange | Exclusivo do navegador |
| Configurar My Domain e SSO | Setup único e sensível de org |
| Data Import e Data Loader | Carga e migração de dados em massa |
| Relatórios e dashboards do cliente | Criados pelos usuários via Report Builder |
| Ativar features (Einstein, Chatter) | Requer assistentes visuais do setup |

---

## Referência completa de comandos

> Esta seção é **gerada automaticamente** a partir do frontmatter dos arquivos
> em `.claude/commands/`. Para regenerar após adicionar/editar comandos:
>
> ```bash
> node scripts/generate-command-catalog.mjs
> ```

<!-- COMMAND-CATALOG:START -->

### 🎯 run/ — Orquestradores

| Comando | O que faz |
|---|---|
| `/project:run/deploy-completo` | Deploy completo: CI check → staging → revisão PR → produção |
| `/project:run/dia-completo` | Rotina do dia: início → desenvolvimento → sync → fim |
| `/project:run/novo-projeto <nome-do-projeto>` | Novo projeto: clona template → configura → setup completo |
| `/project:run/org-diagnostico` | Orquestra empresa-contexto → org-metadata → analyze/org-diagnostico |
| `/project:run/setup-completo` | Setup inicial: ferramentas → Git → GitHub → orgs → secrets → retrieve → MCP |

### 🛠️ setup/ — Configuração Inicial

| Comando | O que faz |
|---|---|
| `/project:setup/branch-protection` | Aplica regras de proteção via gh api - require PR, status checks, reviews |
| `/project:setup/empresa-contexto` | Coleta contexto estratégico e prioridades em docs/empresa-contexto.md |
| `/project:setup/git` | Configura Git com identidade, branch padrão e aliases (st, co, lg, undo) |
| `/project:setup/github` | Cria repositório privado, branches develop/staging, proteções de branch |
| `/project:setup/mcp` | Instala @salesforce/mcp e configura .claude/mcp.json |
| `/project:setup/org-metadata` | Retrieve completo + relatórios + Repomix em docs/org-completo.xml |
| `/project:setup/retrieve-org` | Manifest --from-org, retrieve completo, diagnóstico de qualidade |
| `/project:setup/salesforce` | Autentica k360-dev, k360-homol e k360-prod via browser |
| `/project:setup/secrets` | Gera Auth URLs e salva SF_AUTH_URL_* no GitHub |
| `/project:setup/tools` | Instala Homebrew/winget, Node.js, Claude Code, sf CLI, gh CLI, Antigravity, Java 21 |

### 📅 day/ — Rotina Diária

| Comando | O que faz |
|---|---|
| `/project:day/fim` | Mostra diff, sugere commit Conventional, faz push |
| `/project:day/inicio` | git pull develop, log 24h, checkout na branch, merge develop |
| `/project:day/nova-feature <nome-da-feature>` | Cria branch feature/NOME sincronizada com develop |
| `/project:day/status` | Branch atual, PRs abertos, últimos runs do CI/CD, próxima ação |
| `/project:day/sync` | Stash → pull develop → merge na branch → stash pop → resolve conflitos |

### 🔀 git/ — Controle de Versão

| Comando | O que faz |
|---|---|
| `/project:git/abrir-pr` | Analisa commits, gera título e descrição, cria PR via gh CLI |
| `/project:git/desfazer` | Soft reset, checkout ou revert com confirmação antes de ações destrutivas |
| `/project:git/historico` | Histórico em árvore, por arquivo, por autor ou por data |
| `/project:git/hotfix <nome-do-hotfix>` | Cria branch hotfix/NOME direto de main, plano de fix e backport para develop |
| `/project:git/resolver-conflito` | Analisa as duas versões em conflito, resolve mantendo ambas funcionalidades |

### 🚀 deploy/ — Deploy e CI/CD

| Comando | O que faz |
|---|---|
| `/project:deploy/ci-status` | Lista runs, mostra logs de falha, sugere correção, re-executa pipeline |
| `/project:deploy/pr-revisar` | Lista PRs, mostra diff, analisa vs CLAUDE.md, aprova ou solicita mudanças |
| `/project:deploy/prod` | Confirmação explícita → PR staging→main → aprovação manual → produção |
| `/project:deploy/rollback` | Reverte para o último deploy validado (quick deploy ou revert+redeploy) |
| `/project:deploy/staging` | CI verde no develop → PR develop→staging → acompanha deploy |
| `/project:deploy/validate-prod` | Validate (check-only) em k360-prod sem deploy. Pré-flight do PR staging→main |

### 🧠 mcp/ — Acesso à Org em Tempo Real

| Comando | O que faz |
|---|---|
| `/project:mcp/query [soql-ou-pergunta]` | Consulta objetos, campos, SOQL, cobertura de testes em tempo real |
| `/project:mcp/status` | Verifica conexão MCP, testa query, re-autentica se necessário |
| `/project:mcp/switch-target` | Troca SF_TARGET_ORG do MCP server com validação anti-prod (não pode apontar para staging/prod) |

### 🎨 design/ — Design Pré-Coding

| Comando | O que faz |
|---|---|
| `/project:design/data-model` | ERD textual + especificação de objetos, campos, relacionamentos + checklist de limites |
| `/project:design/flow` | Planeja Flow antes do Flow Builder: tipo, elementos, bulkification, conflitos |
| `/project:design/lwc` | Mockup visual SLDS pré-coding: requisitos → componentes → HTML com estados |
| `/project:design/permissions` | Profiles thin + Permission Sets + PSGs + matriz objeto × papel + OWD |
| `/project:design/rest-integration` | Analisa Swagger/Postman → entrevista → especificação → código em 5 camadas |

### 🔬 review/ — Code Review

| Comando | O que faz |
|---|---|
| `/project:review/apex [arquivo-ou-classe]` | Code review Apex: bulkification, governor limits, CRUD/FLS, trigger handler |
| `/project:review/lwc [componente]` | Code review LWC: @wire, SLDS tokens, performance, ARIA, estados de loading/error |
| `/project:review/security [modo:completo|apex|profiles|sharing|lgpd]` | Auditoria de segurança: CRUD/FLS, OWD+Sharing, Apex security, LGPD |

### 🧪 test/ — Testes

| Comando | O que faz |
|---|---|
| `/project:test/coverage-check` | Roda apex run test local e falha se classe ficar abaixo de 85% |
| `/project:test/data-factory` | Cria/atualiza TestDataFactory.cls baseado nos campos obrigatórios reais da org |
| `/project:test/generate [arquivo-ou-classe]` | Gera classe de teste com @testSetup, mocks, System.runAs, cobertura ≥85% |
| `/project:test/plan [arquivo-ou-classe]` | Plano de cenários (positivo/negativo/edge/bulk/segurança/callouts) antes de codar |

### 📚 doc/ — Documentação

| Comando | O que faz |
|---|---|
| `/project:doc/release-notes` | Release notes desde a última tag: dev log técnico + relatório executivo |
| `/project:doc/tecnica [arquivo-ou-classe]` | Documentação técnica: propósito, dependências, fluxo de dados, limitações, histórico |

### 🔎 analyze/ — Análise

| Comando | O que faz |
|---|---|
| `/project:analyze/impact <arquivo-ou-api-name>` | Mapeia dependências antes de modificar campo/classe/componente. Estima esforço e risco |
| `/project:analyze/org-diagnostico` | Lê empresa-contexto.md + org-completo.xml → 3 documentos: executivo, técnico, C-level |

<!-- COMMAND-CATALOG:END -->