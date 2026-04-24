# sf-project-template — Salesforce B2B Project Template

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
9. [MCP — acesso à org em tempo real](#mcp--acesso-à-org-em-tempo-real)
10. [O manifest e o retrieve](#o-manifest-e-o-retrieve)
11. [IDE + Claude Code vs Navegador Salesforce](#ide--claude-code-vs-navegador-salesforce)
12. [Referência completa de comandos](#referência-completa-de-comandos)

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
| `validate-pr.yml` | Todo PR aberto | Autentica na dev-org, valida deploy + testes. Bloqueia merge se falhar |
| `deploy-staging.yml` | Merge na branch `staging` | Deploy automático no sandbox de homologação |
| `deploy-prod.yml` | Merge na branch `main` | Pausa para aprovação manual, depois deploy em produção |

### Secrets necessários

Configurar em **Settings → Secrets and variables → Actions**:

| Secret | Como gerar |
|---|---|
| `SF_AUTH_URL_DEV` | `sf org display --target-org dev-org --verbose` |
| `SF_AUTH_URL_STAGING` | `sf org display --target-org staging-org --verbose` |
| `SF_AUTH_URL_PROD` | `sf org display --target-org prod-org --verbose` |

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
│   ├── commands/                ← 28 comandos Claude prontos
│   │   ├── run/*.md             ← orquestradores (sequências completas)
│   │   ├── setup-*.md           ← configuração inicial
│   │   ├── deploy-*.md          ← deploy e CI/CD
│   │   ├── git-*.md             ← controle de versão
│   │   ├── mcp-*.md             ← acesso à org
│   │   ├── design/lwc.md        ← skill de design SLDS (agora em subpasta)
│   │   └── *.md                 ← rotina diária
│   ├── references/              ← base de conhecimento das skills de design
│   │   ├── slds-components-catalog.md
│   │   ├── slds-tokens-quickref.md
│   │   ├── salesforce-page-templates.md
│   │   └── pre-coding-design-checklist.md
│   └── mcp.json                 ← configuração MCP (Salesforce DX)
├── .github/
│   └── workflows/
│       ├── validate-pr.yml      ← CI: valida todo PR na dev-org
│       ├── deploy-staging.yml   ← CD: deploy automático no sandbox
│       └── deploy-prod.yml      ← CD: deploy em produção (aprovação manual)
├── force-app/main/default/
│   ├── lwc/                     ← Lightning Web Components
│   ├── classes/                 ← Apex Classes e Testes
│   ├── triggers/                ← Apex Triggers
│   ├── objects/                 ← Custom Objects e Fields
│   ├── flows/                   ← Flows e automações
│   ├── permissionsets/          ← Permission Sets
│   └── profiles/                ← Profiles
├── manifest/
│   └── package.xml              ← tipos de metadado para retrieve/deploy
├── scripts/apex/                ← scripts Apex anônimos
├── CLAUDE.md                    ← instruções para Claude Code (editar!)
├── AGENTS.md                    ← regras para agentes Antigravity (editar!)
├── sfdx-project.json
├── .gitignore
└── .forceignore
```

> `.claude/` fica no `.forceignore` — nunca é deployado para a org Salesforce.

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
      "env": { "SF_TARGET_ORG": "dev-org" }
    }
  }
}
```

### Regras de uso
- MCP conecta apenas na `dev-org` — nunca em staging ou produção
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
sf project generate manifest --from-org prod-org --output-dir manifest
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

### 🎯 run/ — Orquestradores

| Comando | O que faz |
|---|---|
| `/project:run/setup-completo` | Setup inicial: ferramentas → Git → GitHub → orgs → secrets → retrieve → MCP |
| `/project:run/dia-completo` | Rotina do dia: início → desenvolvimento → sync → fim |
| `/project:run/deploy-completo` | Deploy: CI check → staging → revisão PR → produção |
| `/project:run/novo-projeto` | Novo projeto: clona template → configura → setup completo |
| `/project:run/org-diagnostico` | Orquestra as 3 etapas: setup/empresa-contexto → setup/org-metadata → analyze/org-diagnostico. Cada etapa também pode ser executada separadamente |

### 🛠️ setup/ — Configuração Inicial

| Comando | O que faz |
|---|---|
| `/project:setup/tools` | Instala Homebrew/winget, Node.js, Claude Code, sf CLI, gh CLI, Antigravity, Java 21 |
| `/project:setup/git` | Configura Git com identidade, branch padrão main e aliases (st, co, lg, undo) |
| `/project:setup/github` | Cria repositório privado, branches develop/staging, proteções de branch |
| `/project:setup/salesforce` | Autentica dev-org, staging-org e prod-org via browser |
| `/project:setup/secrets` | Gera Auth URLs e salva SF_AUTH_URL_* no GitHub |
| `/project:setup/retrieve-org` | Gera manifest com `--from-org`, retrieve completo, diagnóstico de qualidade |
| `/project:setup/mcp` | Instala @salesforce/mcp e configura .claude/mcp.json |
| `/project:setup/empresa-contexto` | Coleta e salva contexto estratégico e prioridades da empresa em `docs/empresa-contexto.md`. Reutilizável para atualizar prioridades sem refazer o diagnóstico completo |
| `/project:setup/org-metadata` | Conecta na org, faz retrieve completo, coleta relatórios (usuários, cobertura, limites, audit trail) e empacota tudo com Repomix em `docs/org-completo.xml` |

### 📅 day/ — Rotina Diária

| Comando | O que faz |
|---|---|
| `/project:day/inicio` | git pull develop, mostra log 24h do time, checkout na branch, merge develop |
| `/project:day/nova-feature NOME` | Cria branch `feature/NOME` sincronizada com develop |
| `/project:day/sync` | Stash → pull develop → merge na branch → stash pop → resolve conflitos |
| `/project:day/status` | Branch atual, PRs abertos, últimos runs do CI/CD, próxima ação |
| `/project:day/fim` | Mostra diff, sugere commit Conventional, faz push |

### 🔀 git/ — Controle de Versão

| Comando | O que faz |
|---|---|
| `/project:git/abrir-pr` | Analisa commits, gera título e descrição automáticos, cria PR via gh CLI |
| `/project:git/resolver-conflito` | Analisa as duas versões em conflito, resolve mantendo ambas as funcionalidades |
| `/project:git/historico` | Histórico em árvore, por arquivo, por autor ou por data |
| `/project:git/desfazer` | Soft reset, checkout ou revert com confirmação antes de ações destrutivas |

### 🚀 deploy/ — Deploy e CI/CD

| Comando | O que faz |
|---|---|
| `/project:deploy/staging` | CI verde no develop → PR develop→staging → acompanha deploy |
| `/project:deploy/prod` | Confirmação explícita → PR staging→main → aprovação manual → produção |
| `/project:deploy/pr-revisar` | Lista PRs, mostra diff, analisa vs CLAUDE.md, aprova ou solicita mudanças |
| `/project:deploy/ci-status` | Lista runs, mostra logs de falha, sugere correção, re-executa pipeline |

### 🧠 mcp/ — Acesso à Org em Tempo Real

| Comando | O que faz |
|---|---|
| `/project:mcp/status` | Verifica conexão MCP, testa query, re-autentica se necessário |
| `/project:mcp/query` | Consulta objetos, campos, SOQL, cobertura de testes em tempo real |

### 🎨 design/ — Design e Planejamento Pré-Coding

| Comando | O que faz |
|---|---|
| `/project:design/lwc` | Mockup visual SLDS pré-coding: coleta requisitos → mapeia componentes → gera HTML com todos os estados + design rationale |

### 🔬 review/ e test/ — Qualidade Apex

| Comando | O que faz |
|---|---|
| `/project:review/apex` | Code review completo: bulkification, governor limits, segurança CRUD/FLS, padrão trigger handler, tratamento de erros, nomenclatura. Classifica achados em BLOCKER / WARNING / SUGGESTION |
| `/project:test/plan` | Analisa classe ou trigger e gera plano de cenários de teste (positivo, negativo, edge case, bulk 200 registros, segurança, callouts) antes de escrever código |
| `/project:test/generate` | Gera classe de teste completa com @testSetup, TestDataFactory, mocks para callouts, System.runAs para segurança e cobertura estimada ≥ 85% |

### 🔐 review/ — Segurança e Review

Junto com `review/apex` e `review/lwc`:

| Comando | O que faz |
|---|---|
| `/project:review/security` | Auditoria das 4 camadas do modelo de segurança Salesforce: CRUD/FLS (Profiles/Permission Sets), OWD + Sharing Rules, Apex security, dados pessoais/LGPD. Modos: completo, apex, profiles, sharing, lgpd |
| `/project:design/data-model` | Projeta objetos, campos, relacionamentos e RecordTypes antes de criar na org. Gera ERD textual, decisões de modelagem, alertas de limites e checklist pré-implementação |
| `/project:design/flow` | Planeja Flows antes de abrir o Flow Builder: escolhe tipo (Before/After Save, Scheduled, Screen), mapeia elementos, verifica bulkification e conflitos com triggers e flows existentes |
| `/project:design/permissions` | Arquiteta Profiles "thin" + Permission Sets granulares + Permission Set Groups por papel. Propõe OWD e gera matriz de acesso objeto × papel |

### 🔍 review/ — Qualidade LWC

| Comando | O que faz |
|---|---|
| `/project:review/lwc` | Code review de LWC: @wire vs imperativo, SLDS tokens, performance, acessibilidade ARIA, comunicação entre componentes, estados de loading/error |

### 📚 doc/ — Documentação

| Comando | O que faz |
|---|---|
| `/project:doc/tecnica` | Gera documentação técnica de classe ou componente a partir do código: propósito, dependências, fluxo de dados, limitações, histórico |
| `/project:doc/release-notes` | Gera release notes desde a última tag: dev log técnico interno + relatório executivo em linguagem de negócio para o cliente |

### 🧪 test/ — Testes e Dados

| Comando | O que faz |
|---|---|
| `/project:test/data-factory` | Cria ou atualiza `TestDataFactory.cls` com métodos para todos os objetos do projeto, baseados nos campos obrigatórios reais da org |

### 🔎 analyze/ — Análise de Impacto

| Comando | O que faz |
|---|---|
| `/project:analyze/impact` | Antes de modificar campo, classe ou componente: mapeia todas as dependências (Apex, Flows, LWC, Layouts, Relatórios) e estima esforço e risco da mudança |
| `/project:analyze/org-diagnostico` | Lê `docs/empresa-contexto.md` + `docs/org-completo.xml` e gera 3 documentos: sumário executivo, diagnóstico técnico e relatório para C-level. Pode ser re-executado sem novo retrieve |


[tabela atualizada nas seções acima]