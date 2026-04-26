---
description: Lista runs, mostra logs de falha, sugere correção, re-executa pipeline
allowed-tools: Bash, Read
---
# GitHub CI — Acompanhar e Depurar Pipelines

Monitora o status do CI/CD e ajuda a resolver falhas.

## Passos

1. Lista os últimos workflows executados:
```bash
gh run list --limit 10
```

2. Pergunta: "Quer ver detalhes de algum run específico ou está tudo verde?"

3. Para ver detalhes de um run:
```bash
gh run view RUN_ID
```

4. Para ver os logs completos de uma falha:
```bash
gh run view RUN_ID --log-failed
```

5. Se houver falha, analisa o log e identifica:
   - Qual step falhou
   - Qual é o erro exato
   - Como resolver

6. Se a falha for no código Salesforce:
   - Mostra o arquivo com problema
   - Sugere a correção
   - Pergunta se quer aplicar a correção agora

7. Se a falha for na autenticação da org:
```bash
# Regenera o auth URL
sf org display --target-org ALIAS --verbose
gh secret set SF_AUTH_URL_ALIAS
```

8. Para re-executar um workflow após correção:
```bash
gh run rerun RUN_ID
```

9. Para aprovar um deploy em produção aguardando:
```bash
gh run list --status waiting
gh run approve RUN_ID
```

10. Mostra resumo do status geral:
    - ✅ Pipelines passando
    - ❌ Pipelines com falha
    - ⏳ Pipelines aguardando aprovação
