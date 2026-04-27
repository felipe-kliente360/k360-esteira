---
description: Gera Auth URLs e salva SF_AUTH_URL_* no GitHub
allowed-tools: Bash
---
# Setup Secrets — Configurar CI/CD no GitHub

Gera os Auth URLs das orgs e salva como secrets no GitHub para o CI/CD funcionar.

## Passos

1. Informa o que vai fazer:
   "Vou gerar os Auth URLs de cada org e salvar no GitHub.
    Esses tokens permitem que o CI/CD faça deploy automaticamente."

2. Gera e salva o secret da org de dev:
```bash
sf org display --target-org k360-dev --verbose
```
Extrai o campo "Sfdx Auth Url" e salva:
```bash
gh secret set SF_AUTH_URL_DEV
```

3. Gera e salva o secret do staging:
```bash
sf org display --target-org k360-homol --verbose
```
Extrai e salva:
```bash
gh secret set SF_AUTH_URL_STAGING
```

4. Gera e salva o secret de produção:
```bash
sf org display --target-org k360-prod --verbose
```
Extrai e salva:
```bash
gh secret set SF_AUTH_URL_PROD
```

5. Verifica se os secrets foram salvos:
```bash
gh secret list
```

6. Verifica se os arquivos de workflow estão na pasta correta:
```bash
ls .github/workflows/
```
Deve mostrar: validate-pr.yml, deploy-staging.yml, deploy-prod.yml
Se não estiver, avisa que precisa criar a pasta e mover os arquivos.

7. Faz commit e push dos workflows:
```bash
git add .github/
git commit -m "chore: add CI/CD workflows"
git push origin main
```

8. Exibe resumo final:
   - Secrets configurados
   - Workflows no GitHub
   - Próximo passo: /project:setup/retrieve-org
