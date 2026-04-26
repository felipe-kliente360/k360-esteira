# Release v0.1.0 — Deploy Runbook (SEED)

> ⚠️ **Exemplo do template** — sobrescreva no primeiro release real.

Procedimento operacional do deploy desta release. Seguir em ordem.

---

## Pré-deploy

### Aprovações necessárias

- [ ] PR aprovado por Tech Lead
- [ ] CI verde (validate-pr.yml passou em staging-target)
- [ ] Coverage gate >=85% confirmado
- [ ] Security review concluído (review-security skill executada)

### Dependências externas

- Named Credential `Exemplo_API_NC` criada manualmente em todas as orgs alvo
  (Setup → Security → Named Credentials → New)
- Permission Set `PS_ExemploIntegracao` atribuído ao usuário de integração
  (criar se não existir)

### Janela de deploy sugerida

- Staging: qualquer horário comercial
- Produção: fora de horário (impacto baixo, mas é primeira release)

## Deploy

### Staging

```bash
# Via comando do template (recomendado)
> /project:deploy/staging

# Equivalente manual
gh pr create --base staging --head develop --title "Release v0.1.0 — staging"
# aguardar CI verde, mergear, monitorar deploy-staging.yml
```

### Produção

```bash
# Via comando do template (recomendado)
> /project:deploy/prod

# Equivalente manual
gh pr create --base main --head staging --title "Release v0.1.0 — prod"
# aguardar review obrigatório, mergear
# Aprovar manual no GitHub Environment "production"
```

## Validação pós-deploy

### Smoke tests (executar em ordem)

1. **Apex classes ativas:**
   ```bash
   sf data query --target-org dev-org \
     --query "SELECT Name, Status FROM ApexClass WHERE Name LIKE 'Exemplo%'"
   ```

2. **LWC disponível:** abrir App Builder → Lightning Page → procurar "Exemplo Card"

3. **Custom Object criado:**
   ```bash
   sf data query --target-org dev-org \
     --query "SELECT COUNT() FROM ExemploIntegracaoLog__c"
   ```

4. **Permission Set atribuído:** Setup → Permission Sets → PS_ExemploIntegracao → Manage Assignments

### Métricas a monitorar (24h pós-deploy)

- Volume de erros nos logs Apex (Setup → Apex Jobs → Failed)
- Logs em `ExemploIntegracaoLog__c` com `Sucesso__c = false`
- Tempo médio de resposta da API externa (via report custom)

## Rollback

### Critérios para rollback

- Erro fatal em > 5% das execuções de Apex
- Indisponibilidade do componente LWC para mais de 1 perfil
- Erro de segurança detectado (acesso não autorizado a dados)

### Procedimento

```bash
> /project:deploy/rollback v0.1.0
```

Equivalente manual: `git revert` do merge commit + redeploy via PR de hotfix.

### Janela máxima

Rollback dentro de 4h do deploy. Após isso, dados de log começam a ser
gerados pela aplicação e rollback puro pode causar inconsistência —
nesse caso, escalar para Tech Lead para forward-fix.

## Comunicação

| Quem | Quando | Canal | O que comunicar |
|------|--------|-------|-----------------|
| Time interno | T-1h | Slack #deploys | "Deploy v0.1.0 em produção em 1h" |
| Stakeholders | T+0 (sucesso) | Email | Link para `executivo.md` |
| Stakeholders | T+0 (rollback) | Email + Slack urgente | Causa raiz + ETA novo deploy |

## Pós-deploy

- [ ] Atualizar status no Jira/issue tracker
- [ ] Marcar tag `v0.1.0` como released no GitHub
- [ ] Arquivar branch `release/v0.1.0` se existir
- [ ] Capturar lessons learned para retrospectiva
