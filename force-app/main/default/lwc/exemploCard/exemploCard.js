import { LightningElement, api, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import listarAccountsRecentes from '@salesforce/apex/ExemploCardController.listarAccountsRecentes';

/**
 * exemploCard — componente seed do template.
 *
 * Demonstra padroes obrigatorios:
 *   - @wire com cacheable=true (controller method)
 *   - Estados loading / error / empty / populated
 *   - SLDS card + utility classes (sem CSS hex hard-coded)
 *   - CustomEvent kebab-case com detail estruturado
 *   - refreshApex para invalidar cache apos acao
 *   - ARIA: button com aria-label, regiao com role/label
 *
 * Use como base ao criar novo LWC. Apague depois do primeiro
 * componente real do projeto se nao precisar mais de referencia.
 */
export default class ExemploCard extends LightningElement {
    @api titulo = 'Accounts recentes';
    @api limite = 5;

    wiredAccounts;
    accounts = [];
    erro;
    carregando = true;

    @wire(listarAccountsRecentes, { limite: '$limite' })
    receberAccounts(resultado) {
        this.wiredAccounts = resultado;
        const { data, error } = resultado;
        this.carregando = !data && !error;
        if (data) {
            this.accounts = data;
            this.erro = undefined;
        } else if (error) {
            this.erro = this.#extrairMensagem(error);
            this.accounts = [];
        }
    }

    get temDados() {
        return !this.carregando && !this.erro && this.accounts.length > 0;
    }

    get vazio() {
        return !this.carregando && !this.erro && this.accounts.length === 0;
    }

    async handleRefresh() {
        this.carregando = true;
        try {
            await refreshApex(this.wiredAccounts);
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Atualizado',
                    message: `${this.accounts.length} accounts carregadas.`,
                    variant: 'success'
                })
            );
        } catch (e) {
            this.erro = this.#extrairMensagem(e);
        } finally {
            this.carregando = false;
        }
    }

    handleSelect(event) {
        const accountId = event.currentTarget.dataset.id;
        this.dispatchEvent(
            new CustomEvent('account-selected', {
                detail: { accountId },
                bubbles: true,
                composed: true
            })
        );
    }

    #extrairMensagem(error) {
        if (Array.isArray(error?.body)) {
            return error.body.map((e) => e.message).join(', ');
        }
        return error?.body?.message ?? error?.message ?? 'Erro desconhecido.';
    }
}
