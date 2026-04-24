# SLDS Components Catalog — Mapeamento Caso de Uso → Componente

## Actions and Menus
| Caso de uso | Base Component | Blueprint SLDS | Variantes | Mobile | Quando usar | Quando NÃO usar |
|---|---|---|---|---|---|---|
| Ação primária em card/page | `lightning-button` | Button | brand, neutral, destructive, success | ✅ | CTA principal de um form ou card | Menus com múltiplas opções |
| Múltiplas ações em linha | `lightning-button-group` | Button Group | — | ⚠️ colapsa em mobile | Ações relacionadas numa toolbar | Mais de 4 ações — usar dropdown |
| Ações contextuais de registro | `lightning-button-menu` | Action Menu | bare, border, border-filled | ✅ | Row actions em tabela, kebab menu | Ações primárias visíveis sempre |
| Ação rápida em record page | `lightning-action` | Quick Action | — | ✅ | Create, edit, log a call | Ações de navegação |

## Containers
| Caso de uso | Base Component | Blueprint SLDS | Variantes | Mobile | Quando usar | Quando NÃO usar |
|---|---|---|---|---|---|---|
| Agrupar conteúdo relacionado | `lightning-card` | Card | narrow | ✅ | Seções de record page, relacionamentos | Conteúdo que ocupa página inteira |
| Conteúdo expansível | `lightning-accordion` | Accordion | — | ✅ | FAQs, seções opcionais | Conteúdo que deve estar sempre visível |
| Abas de conteúdo | `lightning-tabset` | Tabs | scoped, vertical | ⚠️ | Separar conteúdo relacionado por contexto | Mais de 7 abas |
| Diálogo de confirmação/ação | `lightning-modal` | Modal | small, medium, large | ⚠️ | Confirmações, forms secundários | Forms longos — usar full page |
| Drawer lateral | `lightning-panel` | Panel | docked | ❌ | Filtros, detalhes contextuais | Mobile |

## Forms e Input
| Caso de uso | Base Component | Blueprint SLDS | Variantes | Mobile | Quando usar | Quando NÃO usar |
|---|---|---|---|---|---|---|
| Form de criação/edição | `lightning-record-edit-form` | Form Layout | — | ✅ | CRUD em objetos Salesforce | Dados não-Salesforce |
| Campo texto simples | `lightning-input` | Input | — | ✅ | Nome, email, número | Seleção de opções |
| Seleção de opções | `lightning-combobox` | Select | — | ✅ | Picklists, status | Mais de 15 opções — usar lookup |
| Busca de registro | `lightning-lookup` | Lookup | — | ✅ | Relacionamentos com objetos Salesforce | Listas estáticas pequenas |
| Data/hora | `lightning-input type="date"` | Datepicker | — | ✅ | Campos de data | Ranges de data — usar custom |
| Múltipla seleção | `lightning-dual-listbox` | Dual Listbox | — | ⚠️ | Permissões, tags | Mobile — usar checkbox group |
| Toggle on/off | `lightning-input type="checkbox"` | Checkbox Toggle | toggle | ✅ | Configurações binárias | Múltiplas opções — usar group |
| Wizard multi-step | `lightning-progress-indicator` | Progress Indicator | base, path | ✅ | Onboarding, qualificação de lead | Steps mais que 7 |

## Navigation
| Caso de uso | Base Component | Blueprint SLDS | Variantes | Mobile | Quando usar | Quando NÃO usar |
|---|---|---|---|---|---|---|
| Breadcrumb de contexto | `lightning-breadcrumbs` | Breadcrumbs | — | ⚠️ | Hierarquias de navegação | Página raiz/flat |
| Menu de navegação lateral | `lightning-vertical-navigation` | Vertical Navigation | shade | ❌ | App pages com categorias | Mobile |
| Paginação de lista | `lightning-datatable + paginator` | Paging | — | ❌ | Listas longas desktop | Mobile — usar infinite scroll |

## Notifications
| Caso de uso | Base Component | Blueprint SLDS | Variantes | Mobile | Quando usar | Quando NÃO usar |
|---|---|---|---|---|---|---|
| Feedback de ação | `lightning-toast` | Toast | success, warning, error, info | ✅ | Confirmação de save, erros de submit | Erros inline de campo |
| Alerta persistente | `lightning-alert` | Alert | — | ✅ | Avisos de sistema, banners | Feedback temporário |
| Erro inline de campo | `lightning-input` (helpMessage) | Inline Error | — | ✅ | Validação de formulário | Erros de sistema |
| Badge de status | `lightning-badge` | Badge | inverse | ✅ | Status de registro, categorias | Ações — usar button |
| Indicador de atenção | `lightning-pill` | Pill | — | ✅ | Tags selecionadas, filtros ativos | Status fixos — usar badge |

## Output
| Caso de uso | Base Component | Blueprint SLDS | Variantes | Mobile | Quando usar | Quando NÃO usar |
|---|---|---|---|---|---|---|
| Exibir campo de registro | `lightning-output-field` | — | — | ✅ | Dados de objeto Salesforce | Dados calculados/não-Salesforce |
| Avatar de usuário/conta | `lightning-avatar` | Avatar | circle, square | ✅ | Fotos de user, ícones de objeto | Imagens de conteúdo |
| Ícone SLDS | `lightning-icon` | Icon | utility, standard, action, doctype | ✅ | Sempre preferir ícones SLDS | Ícones externos/SVG custom |
| Formatação de moeda | `lightning-formatted-number` | — | currency | ✅ | Valores monetários | Números sem contexto financeiro |
| Formatação de data | `lightning-formatted-date-time` | — | — | ✅ | Campos de data/hora | Strings de data hardcoded |
| Link para registro | `lightning-formatted-url` | — | — | ✅ | Links navegáveis | Texto puro sem ação |
| Rich text | `lightning-formatted-rich-text` | — | — | ⚠️ | Campos de description/notes | Código ou dados estruturados |

## Progress
| Caso de uso | Base Component | Blueprint SLDS | Variantes | Mobile | Quando usar | Quando NÃO usar |
|---|---|---|---|---|---|---|
| Status de etapas de venda | `lightning-progress-indicator` | Path | path | ✅ | Sales path, service process | Processos não-lineares |
| Loading genérico | `lightning-spinner` | Spinner | brand, inverse | ✅ | Carregamento de dados async | Loading de página inteira — usar skeleton |
| Skeleton loading | HTML com slds-is-animating | Skeleton | — | ✅ | Carregamento de cards/listas | Ações que duram <300ms |
| Barra de progresso | `lightning-progress-bar` | Progress Bar | circular | ✅ | Upload, processos com % | Processos sem percentual definido |

## Tables and Trees
| Caso de uso | Base Component | Blueprint SLDS | Variantes | Mobile | Quando usar | Quando NÃO usar |
|---|---|---|---|---|---|---|
| Lista de registros com ações | `lightning-datatable` | Data Table | — | ❌ | Desktop list views, related lists | Mobile — usar tile list |
| Hierarquia de dados | `lightning-tree-grid` | Tree Grid | — | ❌ | Hierarquias de conta, BOMs | Listas planas |
| Lista mobile de registros | `lightning-tile` (list) | Tile List | — | ✅ | Mobile record lists | Desktop com muitas colunas |
| Highlights de registro | `lightning-record-form` | Highlights Panel | compact | ✅ | Topo de record page | Cards genéricos |
