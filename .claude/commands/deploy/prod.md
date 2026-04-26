---
description: Confirmação explícita → PR staging→main → aprovação manual → produção
allowed-tools: Bash, Read
---
# Deploy para Produção

Fluxo completo e seguro para mandar o código do staging para produção.

## Passos

1. Verifica o status do staging:
```bash
gh run list --branch staging --limit 5
```

2. Confirma que o último CI no staging está verde.

3. Mostra o que será deployado em produção:
```bash
git log main..staging --oneline
```

4. Exibe aviso importante:
   "⚠️  ATENÇÃO: Você está prestes a fazer deploy em PRODUÇÃO.
    Confirma que os testes no sandbox foram realizados?"

5. Aguarda confirmação explícita antes de continuar.

6. Abre o PR staging → main:
```bash
gh pr create \
  --base main \
  --head staging \
  --title "deploy: staging → main [DATA]" \
  --body "Deploy para produção após homologação no sandbox."
```

7. Informa que o deploy em produção exige aprovação manual:
   "O GitHub Actions vai pausar e aguardar sua aprovação.
    Para aprovar quando estiver pronto:"
```bash
gh run list --status waiting
gh run approve RUN_ID
```

8. Após aprovação e deploy concluído:
   - ✅ "Deploy em produção concluído com sucesso!"
   - Mostra os commits que foram para produção
   - Sugere criar uma tag de versão:
```bash
git tag -a v1.x.x -m "descrição da versão"
git push origin v1.x.x
```
