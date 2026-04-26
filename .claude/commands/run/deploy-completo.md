---
description: Deploy completo: CI check → staging → revisão PR → produção
allowed-tools: Bash, Read
---
# Deploy Completo — Staging até Produção

Orquestra o fluxo completo de deploy: do develop até a produção,
passando por staging com validação em cada etapa.

Uso: /project:run/deploy-completo

---

## Sequência de execução

### Etapa 1 de 4 — Status do CI
Informa: "Etapa 1/4 — Verificando status do CI/CD..."
Execute: /project:deploy/ci-status
Se houver falhas, para e exibe o erro.
Aguarda confirmação antes de continuar.

### Etapa 2 de 4 — Deploy no Staging
Informa: "Etapa 2/4 — Fazendo deploy no sandbox de staging..."
Execute: /project:deploy/staging
Aguarda confirmação de que os testes manuais no sandbox foram feitos.

### Etapa 3 de 4 — Revisão do PR
Informa: "Etapa 3/4 — Verificando PRs pendentes de revisão..."
Execute: /project:deploy/pr-revisar
Aguarda merge do PR staging → main.

### Etapa 4 de 4 — Deploy em Produção
Informa: "Etapa 4/4 — Iniciando deploy em produção..."
Execute: /project:deploy/prod
Aguarda aprovação manual e confirmação de conclusão.

---

## Checklist final

```
================================================
🚀 Deploy completo finalizado!
================================================

Etapa 1/4 — CI verde             ✅
Etapa 2/4 — Staging deployado    ✅
Etapa 3/4 — PR revisado e merged ✅
Etapa 4/4 — Produção deployada   ✅
```
