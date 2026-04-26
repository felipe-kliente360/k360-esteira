---
description: Rotina do dia: início → desenvolvimento → sync → fim
allowed-tools: Bash, Read
---
# Dia Completo — Rotina Diária Completa

Orquestra a rotina completa do dia: início, desenvolvimento e fim.
Ideal para quem quer seguir o fluxo sem precisar lembrar cada comando.

Uso: /project:run/dia-completo

---

## Sequência de execução

### Parte 1 — Início do dia
Informa: "🌅 Iniciando rotina de início do dia..."
Execute: /project:day/inicio
Aguarda o usuário indicar em qual feature vai trabalhar.

### Parte 2 — Durante o dia (loop)
Pergunta a cada hora ou quando solicitado:
"Quer sincronizar com as atualizações do time?"
Se sim: Execute /project:day/sync

### Parte 3 — Fim do dia
Quando o usuário disser "terminar", "fim do dia" ou "encerrar":
Informa: "🌆 Iniciando rotina de fim do dia..."
Execute: /project:day/fim

### Parte 4 — PR (opcional)
Após o fim do dia, pergunta:
"A feature está completa? Quer abrir o PR agora?"
Se sim: Execute /project:git/abrir-pr
