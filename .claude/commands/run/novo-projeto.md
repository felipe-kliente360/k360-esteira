# Novo Projeto — Criar Projeto Salesforce do Zero

Cria um novo projeto Salesforce completo com toda a estrutura padrão,
arquivos de configuração, CI/CD e comandos prontos para usar.

Uso: /project:run/novo-projeto NOME-DO-PROJETO

## Passos

1. Verifica o nome do projeto recebido em $ARGUMENTS.
   Se não foi informado, pergunta: "Qual o nome do novo projeto?"

2. Verifica se o script de setup existe:
```bash
ls ~/sf-templates/setup-salesforce-project.sh
```

3. Pergunta as configurações do projeto:
   - Email da org de dev
   - Email do sandbox de staging
   - Email da org de produção
   - Repositório GitHub: público ou privado?

4. Executa o script de setup:
```bash
cd ~/projetos
bash ~/sf-templates/setup-salesforce-project.sh $ARGUMENTS
cd $ARGUMENTS
```

5. Personaliza o CLAUDE.md e AGENTS.md com os dados informados.

6. Abre o projeto no Antigravity:
```bash
antigravity .
```

7. Executa a sequência de setup:
```
/project:setup/github
/project:setup/salesforce
/project:setup/secrets
/project:setup/mcp
/project:setup/retrieve-org
```

8. Exibe checklist final:
   - ✅ Estrutura de pastas
   - ✅ CLAUDE.md + AGENTS.md
   - ✅ .gitignore e .forceignore
   - ✅ Workflows CI/CD
   - ✅ Comandos Claude
   - ✅ Repositório GitHub
   - ✅ Orgs autenticadas
   - ✅ Secrets configurados
   - ✅ MCP ativo
   - ✅ Retrieve da org

9. Próximo passo: /project:day/inicio
