---
description: Cria repositório privado, branches develop/staging, proteções de branch
allowed-tools: Bash
---
# Setup do GitHub — Autenticação e Repositório

Autentica no GitHub, cria o repositório e configura tudo via CLI.

## Passos

1. Autentica no GitHub CLI:
```bash
gh auth login
```
Escolhe: GitHub.com → HTTPS → Login with a web browser
Informa que vai abrir o browser uma única vez para autenticar.

2. Verifica a autenticação:
```bash
gh auth status
```

3. Pergunta: "Qual o nome do repositório?" e "Público ou privado?"

4. Cria o repositório e já conecta ao projeto local:
```bash
gh repo create NOME-DO-REPO --private --source=. --push
```

5. Cria as branches necessárias:
```bash
git checkout -b develop
git push origin develop

git checkout -b staging
git push origin staging

git checkout main
```

6. Configura proteção da branch main:
```bash
gh api repos/:owner/:repo/branches/main/protection \
  --method PUT \
  --input - <<EOF
{
  "required_status_checks": {
    "strict": true,
    "contexts": ["Validate Deploy + Run Tests"]
  },
  "enforce_admins": false,
  "required_pull_request_reviews": {
    "required_approving_review_count": 1
  },
  "restrictions": null
}
EOF
```

7. Configura proteção da branch staging:
```bash
gh api repos/:owner/:repo/branches/staging/protection \
  --method PUT \
  --input - <<EOF
{
  "required_status_checks": {
    "strict": true,
    "contexts": ["Validate Deploy + Run Tests"]
  },
  "enforce_admins": false,
  "required_pull_request_reviews": null,
  "restrictions": null
}
EOF
```

8. Cria o ambiente de produção com aprovação obrigatória:
```bash
gh api repos/:owner/:repo/environments/production \
  --method PUT \
  --field wait_timer=0
```

9. Exibe resumo:
   - URL do repositório criado
   - Branches configuradas
   - Proteções ativas
   - Próximo passo: /project:setup/salesforce
