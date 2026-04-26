---
description: Analisa as duas versões em conflito, resolve mantendo ambas funcionalidades
allowed-tools: Bash, Read, Edit
---
# Resolver Conflitos

Resolve conflitos de merge de forma inteligente mantendo as duas funcionalidades.

## Passos

1. Lista todos os arquivos com conflito:
```bash
git diff --name-only --diff-filter=U
```

2. Para cada arquivo com conflito:
   - Abre e analisa as duas versões (<<<< HEAD vs >>>> branch)
   - Entende o que cada desenvolvedor estava fazendo
   - Resolve mantendo as duas funcionalidades quando possível
   - Se houver dúvida sobre qual versão manter, pergunta antes de decidir

3. Após resolver todos os conflitos:
```bash
git add .
```

4. Mostra o resultado final de cada arquivo resolvido para revisão.

5. Pergunta: "Confirma a resolução dos conflitos?"

6. Após confirmação, finaliza o merge:
```bash
git commit -m "merge: resolve conflicts from develop"
```

7. Mostra resumo:
   - Arquivos resolvidos
   - Estratégia usada em cada um
   - Confirmação que o merge está completo
