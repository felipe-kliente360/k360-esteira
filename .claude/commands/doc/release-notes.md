---
description: Release notes desde a última tag: dev log técnico + relatório executivo
allowed-tools: Bash, Read, Write
---
# Doc Release Notes — Notas de Release para o Cliente

Gera release notes estruturadas desde a última tag de versão,
em dois formatos: técnico (para o dev log interno) e de negócio
(linguagem acessível para o cliente final).

Uso: /project:doc/release-notes
Uso para versão específica: /project:doc/release-notes v1.2.0

---

## FASE 1 — Identificar o período

### 1.1 Se $ARGUMENTS informado (ex: v1.2.0):
```bash
git log v1.2.0..HEAD --oneline
```

### 1.2 Se sem argumento:
```bash
# Pega a última tag de versão
git describe --tags --abbrev=0

# Lista commits desde ela
git log $(git describe --tags --abbrev=0)..HEAD --oneline

# Se não houver tag, usa commits dos últimos 30 dias
git log --since="30 days ago" --oneline
```

Exibe a lista e pergunta: "Esses commits cobrem o período correto?"

---

## FASE 2 — Coletar dados dos commits e PRs

```bash
# Commits detalhados com autor
git log $(git describe --tags --abbrev=0)..HEAD \
  --pretty=format:"%h | %an | %ad | %s" --date=short

# PRs mergeados no período
gh pr list --state merged --limit 50

# Arquivos modificados por categoria
git diff $(git describe --tags --abbrev=0)..HEAD --name-only | sort
```

Categorizar automaticamente os commits:
- `feat:` → Novas funcionalidades
- `fix:` → Correções de bugs
- `refactor:` → Melhorias internas
- `docs:` → Documentação
- `chore:` → Manutenção técnica
- Outros → Classificar pelo conteúdo

---

## FASE 3 — Gerar dois documentos

### Documento 1 — DEV LOG (interno, técnico)

```markdown
# Release Notes — v[VERSAO]
**Data:** [data]
**Branch:** main | **Deploy:** produção
**Commits incluídos:** [quantidade] | **PRs mergeados:** [quantidade]

---

## Novas Funcionalidades

### feat: add contratoCard LWC component
- **Componentes:** `contratoCard` LWC + `ContratoController` Apex
- **Objetos afetados:** `Contrato__c` (read)
- **Testes:** `ContratoControllerTest` — cobertura 92%
- **PR:** #42 — Revisado por: [nome]

---

## Correções de Bug

### fix: SOQL governor limit em ContratoTrigger bulk insert
- **Arquivo:** `ContratoTriggerHandler.cls` linha 78
- **Causa raiz:** Query dentro de loop em método `calcularTotais()`
- **Solução:** Mover query para fora do loop com Map<Id, ...>
- **Testado com:** 200 registros em bulk

---

## Melhorias Técnicas

### refactor: extrair lógica de negócio do controller para service
- Criado `ContratoService.cls`
- `ContratoController.cls` agora apenas delega para Service
- Sem mudança de comportamento para o usuário

---

## Componentes Modificados

| Componente | Tipo | Mudança |
|---|---|---|
| `ContratoController.cls` | Apex | Refatorado + novas features |
| `ContratoTriggerHandler.cls` | Apex | Bug fix |
| `contratoCard` LWC | LWC | Novo componente |
| `Account` object | Config | Novo campo `TotalContratos__c` |

---

## Impacto em Integrações

[Se houver mudanças em Apex REST, Platform Events ou Connected Apps]

---

## Débito Técnico Endereçado

[Itens do backlog técnico resolvidos neste release]
```

### Documento 2 — RELATÓRIO EXECUTIVO (cliente)

```markdown
# O que há de Novo — [NOME DO PROJETO] v[VERSAO]
**Data de entrega:** [data]
**Ambiente:** Produção

---

## Resumo Executivo

[2-3 frases descrevendo em linguagem de negócio o que foi entregue
e o impacto esperado para o cliente]

---

## Novidades desta versão

### Novo painel de contratos na página do cliente
**O que muda:** A partir desta versão, ao acessar a página de um cliente
no Salesforce, você encontrará um novo painel mostrando todos os contratos
ativos relacionados, com status colorido (verde = ativo, vermelho = expirado)
e acesso rápido aos detalhes.

**Quem se beneficia:** Equipe comercial e de suporte.
**Como usar:** Na página de qualquer conta, role até encontrar o painel
"Contratos" na coluna da direita.

---

## Correções

### Estabilidade em importações em massa
**O que foi corrigido:** Ao importar mais de 100 contratos de uma só vez,
o sistema apresentava erro. Isso foi corrigido e agora suporta importações
de até 10.000 registros.

---

## Próximos passos

[Se houver funcionalidades planejadas para o próximo release — opcional]

---

## Suporte

Em caso de dúvidas ou problemas, entre em contato:
[dados de contato da Kliente 360]
```

---

## FASE 4 — Salvar e criar tag

```bash
mkdir -p docs/releases

# Versão a ser taggeada
NEW_VERSION="v[x.y.z]"

# Salva documentos
# docs/releases/[NEW_VERSION]-dev-log.md
# docs/releases/[NEW_VERSION]-release-notes.md

# Commit
git add docs/releases/
git commit -m "docs: add release notes for $NEW_VERSION"

# Cria tag de versão
git tag -a $NEW_VERSION -m "[NEW_VERSION]: [resumo em uma linha]"
git push origin $NEW_VERSION
```

Pergunta: "Quer criar a tag $NEW_VERSION agora?"
Após confirmação, cria e faz push da tag.

---

## FASE 5 — Resumo

```
✅ Release Notes geradas — v[VERSAO]

docs/releases/v[VERSAO]-dev-log.md       ← interno/técnico
docs/releases/v[VERSAO]-release-notes.md ← para o cliente

Tag criada: v[VERSAO]
Próximo: compartilhar o relatório executivo com o cliente
```
