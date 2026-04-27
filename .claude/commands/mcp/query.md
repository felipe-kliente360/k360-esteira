---
description: Consulta objetos, campos, SOQL, cobertura de testes em tempo real
argument-hint: [soql-ou-pergunta]
allowed-tools: Bash, Read
---
# MCP Query — Consultar a Org em Tempo Real

Executa consultas diretas na org via MCP para obter informações
precisas antes de desenvolver.

## Uso
/project:mcp/query

---

## Opções de consulta disponíveis

Pergunta o que quer consultar e executa via MCP:

### Ver todos os objetos custom da org:
```
Liste todos os objetos custom disponíveis na k360-dev
com suas descrições e relacionamentos principais
```

### Ver campos de um objeto específico:
```
Mostre todos os campos do objeto $ARGUMENTS
incluindo tipo, obrigatoriedade e valores de picklist
```

### Executar SOQL query:
```
Execute a query SOQL informada e mostre os resultados
formatados em tabela
```

### Verificar configurações de um LWC:
```
Analise o componente $ARGUMENTS e mostre
como ele está configurado na org
```

### Verificar cobertura de testes:
```
Mostre a cobertura de testes atual de todas
as Apex Classes na k360-dev
```

### Verificar limites da org:
```
Mostre os limites de uso atual da org:
SOQL queries, DML, API calls
```

### Buscar registros para testar:
```
Busque 5 registros do objeto $ARGUMENTS
com os campos principais para usar como exemplo de teste
```

## Após a consulta

Com os dados reais da org em mãos, o Claude Code pode:
- Escrever código usando API names exatos
- Criar queries SOQL precisas
- Gerar testes com dados realistas
- Evitar erros de campo inexistente no deploy
