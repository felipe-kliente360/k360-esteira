---
description: Autentica dev-org, staging-org e prod-org via browser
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
sf org login web --alias prod-org
```
Informa que vai abrir o browser para login com as credenciais de produção.

3. Autentica o sandbox de staging:
```bash
sf org login web \
  --alias staging-org \
  --instance-url https://test.salesforce.com
```

4. Se tiver org de dev, autentica também:
```bash
sf org login web \
  --alias dev-org \
  --instance-url https://test.salesforce.com
```

5. Verifica todas as orgs autenticadas:
```bash
sf org list
```

6. Define a org padrão do projeto como dev (ou prod se não tiver dev):
```bash
sf config set target-org dev-org
```

7. Exibe resumo de todas as orgs configuradas com:
   - Alias
   - Username
   - Instance URL
   - Status de conexão

8. Próximo passo: /project:setup/secrets
