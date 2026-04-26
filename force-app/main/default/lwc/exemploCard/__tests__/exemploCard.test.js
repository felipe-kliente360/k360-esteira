import { createElement } from '@lwc/engine-dom';
import ExemploCard from 'c/exemploCard';

jest.mock(
    '@salesforce/apex/ExemploCardController.listarAccountsRecentes',
    () => ({ default: jest.fn() }),
    { virtual: true }
);

describe('c-exemplo-card', () => {
    afterEach(() => {
        while (document.body.firstChild) {
            document.body.removeChild(document.body.firstChild);
        }
        jest.clearAllMocks();
    });

    it('renderiza titulo padrao', () => {
        const el = createElement('c-exemplo-card', { is: ExemploCard });
        document.body.appendChild(el);
        const titulo = el.shadowRoot.querySelector('.slds-card__header-title span');
        expect(titulo.textContent).toBe('Accounts recentes');
    });

    it('aceita titulo via @api', () => {
        const el = createElement('c-exemplo-card', { is: ExemploCard });
        el.titulo = 'Contratos abertos';
        document.body.appendChild(el);
        const titulo = el.shadowRoot.querySelector('.slds-card__header-title span');
        expect(titulo.textContent).toBe('Contratos abertos');
    });

    it('mostra spinner em estado loading inicial', () => {
        const el = createElement('c-exemplo-card', { is: ExemploCard });
        document.body.appendChild(el);
        const spinner = el.shadowRoot.querySelector('lightning-spinner');
        expect(spinner).not.toBeNull();
    });
});
