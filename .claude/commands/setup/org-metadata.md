---
description: Retrieve completo + relatórios + Repomix em docs/org-completo.xml
allowed-tools: Bash, Read, Write
---
# Setup — Coleta de Metadados da Org

Conecta na org Salesforce, coleta todos os dados relevantes e empacota
em um único arquivo docs/org-completo.xml usando Repomix.
Usado como input para analyze/org-diagnostico.

Pode ser re-executado a qualquer momento para atualizar o snapshot da org
sem precisar refazer o contexto da empresa.

Uso: /project:setup/org-metadata
Uso com org específica: /project:setup/org-metadata k360-prod

---

## Pré-requisitos

```bash
# Verificar repomix
repomix --version 2>/dev/null || npm install -g repomix

# Verificar autenticação
sf org list
```

Se $ARGUMENTS informado, usa aquela org.
Se não, verifica o alias padrão do CLAUDE.md ou pergunta qual org usar.

---

## Fase 1 — Criar estrutura de trabalho

```bash
DIAG_DATE=$(date +%Y%m%d_%H%M)
ORG_ALIAS=${1:-"k360-prod"}
WORK_DIR="docs/metadata-snapshot"

mkdir -p "$WORK_DIR"/{reports,raw}
echo "Coletando metadados de $ORG_ALIAS em $WORK_DIR"
```

---

## Fase 2 — Coletar informações da org

```bash
# Info geral e limites
sf org display --target-org $ORG_ALIAS --verbose \
  > "$WORK_DIR/reports/org-info.txt"

sf limits list --target-org $ORG_ALIAS \
  > "$WORK_DIR/reports/org-limits.txt"

# Usuários ativos com último login
sf data query \
  --query "SELECT Id,Name,Username,Profile.Name,UserRole.Name,IsActive,LastLoginDate
           FROM User
           WHERE IsActive=true
           ORDER BY LastLoginDate DESC NULLS LAST" \
  --target-org $ORG_ALIAS --result-format csv \
  > "$WORK_DIR/reports/users.csv"

# Cobertura de testes Apex
sf data query \
  --query "SELECT ApexClassOrTrigger.Name,NumLinesCovered,NumLinesUncovered
           FROM ApexCodeCoverageAggregate
           ORDER BY NumLinesUncovered DESC LIMIT 50" \
  --target-org $ORG_ALIAS --result-format csv \
  > "$WORK_DIR/reports/apex-coverage.csv" 2>/dev/null || true

# Audit trail (últimas 200 mudanças de setup)
sf data query \
  --query "SELECT CreatedDate,CreatedBy.Name,Action,Section,Display
           FROM SetupAuditTrail
           ORDER BY CreatedDate DESC LIMIT 200" \
  --target-org $ORG_ALIAS --result-format csv \
  > "$WORK_DIR/reports/audit-trail.csv" 2>/dev/null || true
```

---

## Fase 3 — Gerar manifest completo e retrieve

```bash
# Gera package.xml com todos os tipos de metadado da org real
sf project generate manifest \
  --from-org $ORG_ALIAS \
  --output-dir "$WORK_DIR" \
  --name package-completo

echo "Manifest gerado. Iniciando retrieve (pode levar alguns minutos)..."

# Retrieve completo
sf project retrieve start \
  --manifest "$WORK_DIR/package-completo.xml" \
  --target-org $ORG_ALIAS \
  --output-dir "$WORK_DIR/raw" \
  --wait 120
```

---

## Fase 4 — Empacotar com Repomix

Criar `$WORK_DIR/repomix.config.json`:

```json
{
  "output": {
    "filePath": "../../docs/org-completo.xml",
    "style": "xml",
    "showLineNumbers": false,
    "removeComments": false
  },
  "include": [
    "raw/**",
    "reports/**"
  ],
  "ignore": {
    "useGitignore": false,
    "customPatterns": [
      "**/.sfdx/**",
      "**/node_modules/**",
      "**/*.zip"
    ]
  }
}
```

```bash
cd "$WORK_DIR"
repomix --config repomix.config.json
cd -

echo "Empacotamento concluído."
wc -c docs/org-completo.xml | awk '{print "Tamanho do pacote: " $1/1024/1024 " MB"}'
```

---

## Confirmar

```
✅ Metadados coletados e empacotados

Org:      [ORG_ALIAS]
Data:     [timestamp]
Arquivo:  docs/org-completo.xml ([tamanho])

Relatórios gerados em docs/metadata-snapshot/reports/:
  - org-info.txt        (informações gerais da org)
  - org-limits.txt      (limites e consumo atual)
  - users.csv           (usuários ativos e último login)
  - apex-coverage.csv   (cobertura de testes Apex)
  - audit-trail.csv     (últimas 200 mudanças de setup)

Próximo passo sugerido: /project:analyze/org-diagnostico
```
