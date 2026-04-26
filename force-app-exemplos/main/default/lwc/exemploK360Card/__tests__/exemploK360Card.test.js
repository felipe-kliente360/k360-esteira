import { createElement } from '@lwc/engine-dom';
import ExemploK360Card from 'c/exemploK360Card';

const mockAccounts = [
  { Id: '001000000000001', Name: 'Empresa Alpha', Industry: 'Technology' },
  { Id: '001000000000002', Name: 'Empresa Beta', Industry: 'Finance' }
];

const mockAccountsAdapter = jest.fn();

jest.mock(
  '@salesforce/apex/ExemploK360_CardController.listarAccountsRecentes',
  () => {
    const { createApexTestWireAdapter } = require('@salesforce/sfdx-lwc-jest');
    const adapter = createApexTestWireAdapter(mockAccountsAdapter);
    return { default: adapter };
  },
  { virtual: true }
);

const listarAccountsRecentes = require('@salesforce/apex/ExemploK360_CardController.listarAccountsRecentes').default;

function flushPromises() {
  return new Promise((resolve) => setTimeout(resolve, 0));
}

describe('c-exemplo-k360-card', () => {
  afterEach(() => {
    while (document.body.firstChild) {
      document.body.removeChild(document.body.firstChild);
    }
    jest.clearAllMocks();
  });

  it('renderiza titulo padrao', () => {
    const el = createElement('c-exemplo-k360-card', { is: ExemploK360Card });
    document.body.appendChild(el);
    const titulo = el.shadowRoot.querySelector('.slds-card__header-title span');
    expect(titulo.textContent).toBe('Accounts recentes');
  });

  it('aceita titulo via @api', () => {
    const el = createElement('c-exemplo-k360-card', { is: ExemploK360Card });
    el.titulo = 'Contratos abertos';
    document.body.appendChild(el);
    const titulo = el.shadowRoot.querySelector('.slds-card__header-title span');
    expect(titulo.textContent).toBe('Contratos abertos');
  });

  it('mostra spinner em estado loading inicial', () => {
    const el = createElement('c-exemplo-k360-card', { is: ExemploK360Card });
    document.body.appendChild(el);
    const spinner = el.shadowRoot.querySelector('lightning-spinner');
    expect(spinner).not.toBeNull();
  });

  it('renderiza lista quando @wire emite dados', async () => {
    const el = createElement('c-exemplo-k360-card', { is: ExemploK360Card });
    document.body.appendChild(el);

    listarAccountsRecentes.emit(mockAccounts);
    await flushPromises();

    const itens = el.shadowRoot.querySelectorAll('li.slds-item');
    expect(itens.length).toBe(2);
    expect(itens[0].textContent).toContain('Empresa Alpha');
  });

  it('exibe mensagem de erro quando @wire emite erro', async () => {
    const el = createElement('c-exemplo-k360-card', { is: ExemploK360Card });
    document.body.appendChild(el);

    listarAccountsRecentes.error({ body: { message: 'Falha simulada' } });
    await flushPromises();

    const alerta = el.shadowRoot.querySelector('.slds-alert_error');
    expect(alerta).not.toBeNull();
    expect(alerta.textContent).toContain('Falha simulada');
  });

  it('exibe estado vazio quando @wire emite array vazio', async () => {
    const el = createElement('c-exemplo-k360-card', { is: ExemploK360Card });
    document.body.appendChild(el);

    listarAccountsRecentes.emit([]);
    await flushPromises();

    const ilustracao = el.shadowRoot.querySelector('.slds-illustration');
    expect(ilustracao).not.toBeNull();
    expect(ilustracao.textContent).toContain('Nenhuma account encontrada');
  });

  it('dispara CustomEvent account-selected ao clicar em item', async () => {
    const el = createElement('c-exemplo-k360-card', { is: ExemploK360Card });
    const handler = jest.fn();
    el.addEventListener('account-selected', handler);
    document.body.appendChild(el);

    listarAccountsRecentes.emit(mockAccounts);
    await flushPromises();

    const botao = el.shadowRoot.querySelector('button[data-id]');
    botao.click();

    expect(handler).toHaveBeenCalled();
    expect(handler.mock.calls[0][0].detail.accountId).toBe('001000000000001');
  });
});
