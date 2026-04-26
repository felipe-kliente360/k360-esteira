/**
 * ExemploK360_AccountTrigger — trigger seed do template.
 *
 * Padrao obrigatorio CLAUDE.md:
 *   - Trigger thin: 1 linha, zero logica
 *   - Delega TUDO para Handler (que delega para Service)
 *   - Um trigger por objeto
 *
 * Apague junto com as outras classes ExemploK360_* quando o time tiver
 * componentes reais.
 */
trigger ExemploK360_AccountTrigger on Account (
    before insert, before update, before delete,
    after insert, after update, after delete, after undelete
) {
    new ExemploK360_AccountTriggerHandler().run();
}
