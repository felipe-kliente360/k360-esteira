---
description: CI verde no develop → PR develop→staging → acompanha deploy
allowed-tools: Bash, Read
---
# Deploy para Staging

Fluxo completo para mandar o código do develop para o sandbox.

## Passos

1. Verifica o status atual do develop:
```bash
gh run list --branch develop --limit 5
```

2. Confirma que o último CI no develop está verde.
   Se estiver vermelho, avisa e pergunta se quer investigar.

3. Mostra o que será deployado (diferença entre staging e develop):
```bash
git log staging..develop --oneline
```

4. Pergunta: "Confirma o deploy dessas mudanças no sandbox?"

5. Após confirmação, abre o PR develop → staging:
```bash
gh pr create \
  --base staging \
  --head develop \
  --title "deploy: develop → staging [DATA]" \
  --body "Deploy das features integradas no develop para homologação no sandbox."
```

6. Acompanha o deploy em tempo real:
```bash
gh run list --branch staging --limit 3
```

7. Quando o deploy concluir, avisa:
   - ✅ "Deploy no sandbox concluído!"
   - Lembra de testar manualmente as funcionalidades no sandbox
   - Pergunta: "Após os testes, quer abrir o PR para produção?"
