---
description: Manifest --from-org, retrieve completo, diagnóstico de qualidade
allowed-tools: Bash, Read, Write
---
# Retrieve da Org — Trazer Código Completo para o Projeto

Faz o retrieve completo da org de produção gerando primeiro um
manifest real baseado no que existe na org, garantindo que nada
seja deixado para trás.

---

## Passos

### Fase 1 — Preparação

1. Verifica se a org de produção está autenticada:
```bash
sf org display --target-org k360-prod
```
Se não estiver, autentica:
```bash
sf org login web --alias k360-prod
```

2. Pergunta o tipo de retrieve:
   - **Completo** → traz tudo que existe na org via manifest gerado automaticamente
   - **Selecionado** → escolhe quais tipos de metadado trazer
   - **Incremental** → traz apenas o que mudou desde o último retrieve

---

### Fase 2A — Retrieve Completo (recomendado para primeira vez)

3. Gera o `package.xml` inspecionando a org real — captura TUDO:
```bash
sf project generate manifest \
  --from-org k360-prod \
  --output-dir manifest \
  --name package
```
Isso cria o `manifest/package.xml` com todos os componentes
que realmente existem na org — não usa suposições.

4. Mostra um preview do que será trazido:
```bash
cat manifest/package.xml
```
Lista os tipos encontrados e pergunta: "Quer excluir algum tipo
antes de fazer o retrieve?" (ex: Profiles, Managed Package components)

5. Se houver tipos a excluir (ex: componentes de managed packages
que não devem ser versionados), remove do package.xml antes de continuar.

> ⚠️ **Tipos com wildcard limitado** — `*` em `package.xml` **não cobre** alguns
> tipos. Eles precisam de membros explícitos ou serão silenciosamente ignorados:
>
> | Tipo | Por quê | Como tratar |
> |------|---------|-------------|
> | `StandardValueSet` | Lista finita predefinida pela plataforma | Listar membros: `AccountType`, `CaseStatus`, `LeadSource`, etc. |
> | `GlobalValueSetTranslation` | Filhos de Global Value Set | Listar cada tradução explicitamente |
> | `Translations` | Filhos de Custom Object | Listar cada idioma explicitamente |
> | `CustomObjectTranslation` | Filhos de Custom Object | `<members>Conta__c-pt_BR</members>` |
> | `EmailServicesAddress` | Filhos de Email Services Function | Listar nome completo |
> | `ManagedTopics` | Filhos de Site/Network | Membros explícitos |
> | `Settings` | `*Settings` org-level | Listar cada um (`AccountSettings`, `CaseSettings`, etc.) |
>
> Se o time usa picklists customizadas em campos standard (ex: tradução
> custom de `Industry`), **adicione `StandardValueSet` com members antes
> do retrieve** — caso contrário o deploy de volta perderá essas traduções.
>
> Lista completa de tipos sensíveis e padrões recomendados:
> [`.claude/references/manifest-wildcard-caveats.md`](../../references/manifest-wildcard-caveats.md)

6. Executa o retrieve completo baseado no manifest gerado:
```bash
sf project retrieve start \
  --manifest manifest/package.xml \
  --target-org k360-prod
```
(sem `--output-dir`: o sf usa o package directory padrão de `sfdx-project.json` — passar `force-app` explicitamente conflita com a declaração de packageDirectories.)

---

### Fase 2B — Retrieve Selecionado

3. Pergunta quais tipos trazer e executa:
```bash
sf project retrieve start \
  --metadata ApexClass,ApexTrigger,LightningComponentBundle,CustomObject,Flow,PermissionSet,CustomLabel,StaticResource \
  --target-org k360-prod \
  --output-dir force-app
```

---

### Fase 2C — Retrieve Incremental (após o primeiro retrieve)

3. Traz apenas o que mudou na org:
```bash
sf project retrieve start \
  --source-dir force-app \
  --target-org k360-prod
```

---

### Fase 3 — Análise do que foi trazido

7. Mostra resumo quantitativo do retrieve:
```bash
# Apex Classes
find force-app -name "*.cls" | grep -v Test | wc -l

# Apex Triggers
find force-app -name "*.trigger" | wc -l

# LWC
find force-app -name "*.html" -path "*/lwc/*" | wc -l

# Flows
find force-app -name "*.flow-meta.xml" | wc -l

# Objetos Custom
find force-app -name "*.object-meta.xml" | grep "__c" | wc -l
```

8. Faz diagnóstico de qualidade do código recebido:

**Problemas críticos:**
- Triggers com mais de 1 linha de lógica (sem handler)
- SOQL dentro de loops (`for` com `SELECT` interno)
- Classes sem classe de teste correspondente
- Cobertura de testes abaixo de 75%

**Melhorias recomendadas:**
- Workflow Rules e Process Builders que podem virar Flows
- Classes Apex com mais de 200 linhas
- LWC sem documentação JSDoc
- Hard-coded IDs no código

9. Exibe relatório de diagnóstico com os arquivos problemáticos encontrados
   e pergunta se quer criar um plano de refatoração.

---

### Fase 4 — Versionamento

10. Commita o retrieve no Git:
```bash
git add .
git commit -m "chore: initial retrieve from production org

- Apex Classes: X
- Apex Triggers: X
- LWC Components: X
- Flows: X
- Custom Objects: X"
git push origin main
```

11. Atualiza a seção "Objetos Principais da Org" no CLAUDE.md
    com os objetos custom encontrados no retrieve.

---

### Fase 5 — Sincronização do Sandbox

12. Pergunta: "Quer sincronizar o sandbox de staging com
    o que está em produção agora?"

13. Se sim, faz deploy no staging:
```bash
sf project deploy validate \
  --manifest manifest/package.xml \
  --target-org k360-homol \
  --test-level RunLocalTests
```
Se a validação passar:
```bash
sf project deploy start \
  --manifest manifest/package.xml \
  --target-org k360-homol \
  --test-level RunLocalTests
```

---

### Fase 6 — Resumo final

14. Exibe checklist completo:
   - ✅ manifest/package.xml gerado da org real
   - ✅ Retrieve completo em force-app/
   - ✅ Diagnóstico de qualidade feito
   - ✅ CLAUDE.md atualizado com objetos da org
   - ✅ Código versionado no GitHub
   - ✅ Sandbox sincronizado com produção
   - Próximo passo: /project:setup/mcp
