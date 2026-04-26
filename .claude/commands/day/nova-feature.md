---
description: Cria branch feature/NOME sincronizada com develop
argument-hint: <nome-da-feature>
allowed-tools: Bash
---
# Nova Feature

Cria uma nova feature branch pronta para desenvolvimento.
Uso: /project:day/nova-feature NOME-DA-FEATURE

## Passos

1. Garante que o develop está atualizado:
```bash
git checkout develop
git pull origin develop
```

2. Cria a nova branch com o nome recebido em $ARGUMENTS:
```bash
git checkout -b feature/$ARGUMENTS
```

3. Confirma a criação mostrando:
   - Nome da branch criada
   - Branch de origem (develop)
   - Último commit do develop

4. Mostra os objetos e componentes principais do projeto
   baseado no CLAUDE.md para contextualizar o desenvolvimento.

5. Pergunta: "O que vamos desenvolver nessa feature?"
   e aguarda a descrição para já começar a implementar.
