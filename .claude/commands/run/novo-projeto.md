---
description: Novo projeto: clona template → configura → setup completo
argument-hint: <nome-do-projeto>
allowed-tools: Bash, Read, Edit, Write
---
# Novo Projeto — Criar Projeto Salesforce do Zero

Cria um novo projeto Salesforce a partir do template oficial,
com toda a estrutura, CI/CD e comandos prontos para usar.

Uso: /project:run/novo-projeto NOME-DO-PROJETO

## Passos

1. Verifica o nome do projeto recebido em $ARGUMENTS.
   Se não foi informado, pergunta: "Qual o nome do novo projeto?"

2. Pergunta as configurações do projeto:
   - Email da org de dev
   - Email do sandbox de staging
   - Email da org de produção
   - Repositório GitHub: público ou privado?

3. Cria o repositório a partir do template:
```bash
gh repo create Kliente-360/$ARGUMENTS \
  --template Kliente-360/sf-project-template \
  --private \
  --clone

cd $ARGUMENTS
```

4. Atualiza `sfdx-project.json` — troca `NOME-DO-PROJETO` pelo nome real.

5. Personaliza o `CLAUDE.md` e `AGENTS.md` com os dados informados
   (emails das orgs, objetos principais).

6. Abre o projeto no Antigravity:
```bash
antigravity .
```

7. Executa a sequência de setup:
```
/project:setup/salesforce
/project:setup/secrets
/project:setup/mcp
/project:setup/retrieve-org
```

8. Cria as branches develop e staging:
```bash
git checkout -b develop
git push origin develop

git checkout -b staging
git push origin staging

git checkout main
```

9. Exibe checklist final:
   - ✅ Estrutura de pastas (do template)
   - ✅ CLAUDE.md + AGENTS.md (personalizados)
   - ✅ .gitignore e .forceignore
   - ✅ Workflows CI/CD
   - ✅ Comandos Claude (44 skills)
   - ✅ Repositório GitHub
   - ✅ Branches develop/staging
   - ✅ Orgs autenticadas
   - ✅ Secrets configurados
   - ✅ MCP ativo
   - ✅ Retrieve da org

10. Próximo passo: /project:day/inicio
