# docs/releases/

Notas de release tecnicas e executivas geradas pelo comando
`/project:doc/release-notes`.

## Estrutura

```
docs/releases/
├── README.md                           ← este arquivo
├── v1.0.0/
│   ├── tecnico.md                      ← changelog dev (commits, PRs, breaking)
│   ├── executivo.md                    ← resumo de negocio (features, KPIs)
│   └── deploy-runbook.md               ← passo-a-passo do deploy
├── v1.1.0/
│   └── ...
```

## Como gerar

Apos merge para `main` (que dispara o workflow `release.yml` e cria a tag):

```
/project:doc/release-notes
```

O command:
1. Detecta a tag mais recente
2. Lista commits desde a tag anterior categorizados (feat, fix, refactor, chore)
3. Gera 3 documentos: tecnico, executivo, runbook
4. Salva em `docs/releases/<versao>/`

## Padrao de versionamento

Semver baseado em Conventional Commits:

| Commit prefix | Bump |
|---------------|------|
| `feat!:` ou `BREAKING CHANGE` | major |
| `feat:` | minor |
| `fix:`, `perf:`, `refactor:` | patch |
| `chore:`, `docs:`, `test:`, `ci:` | sem release |

## Distribuicao

- **Tecnico**: enviado para `#dev-team` no Slack apos cada release
- **Executivo**: revisado pelo PO antes de ir para `#stakeholders`
- **Runbook**: usado pelo time de DevOps no deploy

## Historico

Versoes anteriores ficam versionadas neste diretorio. Para auditoria de
o-que-mudou-quando, consulte `git log -- docs/releases/`.
