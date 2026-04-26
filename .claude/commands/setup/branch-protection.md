---
description: Aplica regras de proteção via gh api - require PR, status checks, reviews
allowed-tools: Bash
---
# Setup Branch Protection — Regras de Proteção das Branches

Aplica regras de proteção em `main`, `staging` e `develop` via `gh api`.
Idempotente — pode rodar de novo se quiser ajustar.

Uso: `/project:setup/branch-protection`

## Quando usar

- Após `/project:setup/github` cria as branches
- Quando precisa enforce que ninguém commita direto em main/staging
- Após adicionar novos workflows que devem ser status checks obrigatórios

## Passos

1. **Detecta o repo**:
   ```bash
   REPO=$(gh repo view --json nameWithOwner -q .nameWithOwner)
   echo "Repo: $REPO"
   ```

2. **Confirma com o usuário**:
   "Vou aplicar proteção em main, staging e develop. Cada branch
   exigirá: PR (não permite push direto), CI verde, ≥1 review aprovado.
   main e staging também exigirão CODEOWNERS review. Confirma? (s/N)"

3. **Aplica em `main`** (mais restritivo):
   ```bash
   gh api -X PUT "repos/$REPO/branches/main/protection" \
     --input - <<'EOF'
   {
     "required_status_checks": {
       "strict": true,
       "contexts": [
         "Lint + Format Check",
         "Validate Deploy + Run Tests"
       ]
     },
     "enforce_admins": false,
     "required_pull_request_reviews": {
       "required_approving_review_count": 1,
       "dismiss_stale_reviews": true,
       "require_code_owner_reviews": true,
       "require_last_push_approval": true
     },
     "restrictions": null,
     "allow_force_pushes": false,
     "allow_deletions": false,
     "required_linear_history": false,
     "required_conversation_resolution": true
   }
   EOF
   ```

4. **Aplica em `staging`** (similar, sem CODEOWNERS obrigatório):
   ```bash
   gh api -X PUT "repos/$REPO/branches/staging/protection" \
     --input - <<'EOF'
   {
     "required_status_checks": {
       "strict": true,
       "contexts": [
         "Lint + Format Check",
         "Validate Deploy + Run Tests"
       ]
     },
     "enforce_admins": false,
     "required_pull_request_reviews": {
       "required_approving_review_count": 1,
       "dismiss_stale_reviews": true,
       "require_code_owner_reviews": false
     },
     "restrictions": null,
     "allow_force_pushes": false,
     "allow_deletions": false
   }
   EOF
   ```

5. **Aplica em `develop`** (mais leve, só CI obrigatório):
   ```bash
   gh api -X PUT "repos/$REPO/branches/develop/protection" \
     --input - <<'EOF'
   {
     "required_status_checks": {
       "strict": false,
       "contexts": [
         "Lint + Format Check"
       ]
     },
     "enforce_admins": false,
     "required_pull_request_reviews": {
       "required_approving_review_count": 1,
       "dismiss_stale_reviews": false
     },
     "restrictions": null,
     "allow_force_pushes": false,
     "allow_deletions": false
   }
   EOF
   ```

6. **Configura GitHub Environments** para staging e production
   (controla aprovação manual no `deploy-prod.yml`):
   ```bash
   gh api -X PUT "repos/$REPO/environments/staging" \
     -f wait_timer=0
   gh api -X PUT "repos/$REPO/environments/production" \
     -f wait_timer=0 \
     --input - <<'EOF'
   {
     "wait_timer": 0,
     "deployment_branch_policy": {
       "protected_branches": true,
       "custom_branch_policies": false
     }
   }
   EOF
   ```

   > Reviewers do environment `production` precisam ser adicionados
   > manualmente em **Settings → Environments → production →
   > Required reviewers**. A API `gh api` para isso requer admin token.

7. **Verifica**:
   ```bash
   gh api "repos/$REPO/branches/main/protection" | jq '.required_status_checks, .required_pull_request_reviews'
   ```

## Saída esperada

- `main`: PR + 2 checks + 1 review CODEOWNERS + conversa resolvida
- `staging`: PR + 2 checks + 1 review
- `develop`: PR + 1 check + 1 review
- Environments `staging` e `production` criados
