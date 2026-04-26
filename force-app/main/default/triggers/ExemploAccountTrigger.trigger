/**
 * ExemploAccountTrigger — trigger seed do template.
 *
 * Padrao obrigatorio CLAUDE.md:
 *   - Trigger thin: 1 linha, zero logica
 *   - Delega TUDO para Handler (que delega para Service)
 *   - Um trigger por objeto
 *
 * Apague junto com as outras classes Exemplo* quando o time tiver
 * componentes reais.
 */
trigger ExemploAccountTrigger on Account (
    before insert, before update, before delete,
    after insert, after update, after delete, after undelete
) {
    new ExemploAccountTriggerHandler().run();
}
