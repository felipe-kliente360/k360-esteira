---
description: Autentica k360-dev, k360-homol e k360-prod via browser
allowed-tools: Bash
---
# Setup Salesforce — Autenticação das Orgs

Autentica todas as orgs Salesforce e configura o projeto SFDX.

## Passos

1. Pergunta quantas orgs serão configuradas e seus tipos:
   - Produção
   - Sandbox de staging
   - Sandbox de dev (opcional)

2. Autentica a org de produção:
```bash
sf org login web --alias k360-prod
```
Informa que vai abrir o browser para login com as credenciais de produção.

3. Autentica o sandbox de staging:
```bash
sf org login web \
  --alias k360-homol \
  --instance-url https://test.salesforce.com
```

4. Se tiver org de dev, autentica também:
```bash
sf org login web \
  --alias k360-dev \
  --instance-url https://test.salesforce.com
```

5. Verifica todas as orgs autenticadas:
```bash
sf org list
```

6. Define a org padrão do projeto como dev (ou prod se não tiver dev):
```bash
sf config set target-org k360-dev
```

7. Exibe resumo de todas as orgs configuradas com:
   - Alias
   - Username
   - Instance URL
   - Status de conexão

8. Próximo passo: /project:setup/secrets
