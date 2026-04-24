# SLDS Tokens Quick Reference

## Importar SLDS 2 (Salesforce Cosmos) — CDN oficial
```html
<link rel="stylesheet"
  href="https://cdnjs.cloudflare.com/ajax/libs/design-system/2.23.1/styles/salesforce-lightning-design-system.min.css" />
```
Para SLDS 1 (Lightning Blue legacy):
```html
<link rel="stylesheet"
  href="https://cdnjs.cloudflare.com/ajax/libs/design-system/2.21.2/styles/salesforce-lightning-design-system.min.css" />
```

---

## Color Tokens — SLDS 2 (--slds-g-*)

### Surface (backgrounds)
| Token | Uso |
|---|---|
| `--slds-g-color-surface-1` | Background padrão de página |
| `--slds-g-color-surface-2` | Background de card/modal |
| `--slds-g-color-surface-3` | Background de hover/selecionado |
| `--slds-g-color-surface-inverse-1` | Background escuro (headers) |
| `--slds-g-color-surface-container-1` | Background de input, combobox |

### Accent (brand)
| Token | Uso |
|---|---|
| `--slds-g-color-accent-1` | Brand azul primário (botão brand) |
| `--slds-g-color-accent-2` | Brand hover state |
| `--slds-g-color-accent-container-1` | Background de badge brand |

### Text
| Token | Uso |
|---|---|
| `--slds-g-color-on-surface-1` | Texto primário |
| `--slds-g-color-on-surface-2` | Texto secundário/placeholder |
| `--slds-g-color-on-surface-3` | Texto desabilitado |
| `--slds-g-color-on-surface-inverse-1` | Texto sobre background escuro |
| `--slds-g-color-on-accent-1` | Texto sobre botão brand |

### Status
| Token | Uso |
|---|---|
| `--slds-g-color-error-1` | Erro — texto e ícone |
| `--slds-g-color-error-container-1` | Erro — background |
| `--slds-g-color-success-1` | Sucesso — texto e ícone |
| `--slds-g-color-success-container-1` | Sucesso — background |
| `--slds-g-color-warning-1` | Aviso — texto e ícone |
| `--slds-g-color-warning-container-1` | Aviso — background |
| `--slds-g-color-info-1` | Info — texto e ícone |
| `--slds-g-color-info-container-1` | Info — background |

### Border
| Token | Uso |
|---|---|
| `--slds-g-color-border-1` | Borda padrão |
| `--slds-g-color-border-2` | Borda de foco |
| `--slds-g-color-border-error-1` | Borda de erro |

---

## Spacing — SLDS 2
Usar utility classes slds-p-* e slds-m-* sempre que possível.
Tokens para casos específicos de CSS custom:

| Token | Valor equiv. | Utility class |
|---|---|---|
| `--slds-g-spacing-1` | 4px | `slds-p-around_xx-small` |
| `--slds-g-spacing-2` | 8px | `slds-p-around_x-small` |
| `--slds-g-spacing-3` | 12px | `slds-p-around_small` |
| `--slds-g-spacing-4` | 16px | `slds-p-around_medium` |
| `--slds-g-spacing-5` | 20px | — |
| `--slds-g-spacing-6` | 24px | `slds-p-around_large` |
| `--slds-g-spacing-8` | 32px | `slds-p-around_x-large` |
| `--slds-g-spacing-10` | 40px | — |
| `--slds-g-spacing-12` | 48px | `slds-p-around_xx-large` |

---

## Typography

### Scale
| Token | Tamanho equiv. | Uso |
|---|---|---|
| `--slds-g-font-scale-neg-4` | 10px | Microcopy, labels de campo |
| `--slds-g-font-scale-neg-2` | 11px | Captions, helper text |
| `--slds-g-font-scale-1` | 13px | Body padrão |
| `--slds-g-font-scale-3` | 16px | Subtítulos, card headers |
| `--slds-g-font-scale-5` | 20px | Títulos de seção |
| `--slds-g-font-scale-7` | 26px | Page headers |

### Weight
| Token | Valor | Uso |
|---|---|---|
| `--slds-g-font-weight-regular` | 400 | Body text |
| `--slds-g-font-weight-bold` | 700 | Labels, títulos, valores em destaque |

---

## Radius
| Token | Valor equiv. | Uso |
|---|---|---|
| `--slds-g-radius-border-1` | 4px | Inputs, cards, badges |
| `--slds-g-radius-border-2` | 8px | Modais, dropdowns |
| `--slds-g-radius-border-3` | 16px | Pills |
| `--slds-g-radius-border-circle` | 50% | Avatars, ícones circulares |

---

## Shadow
| Token | Uso |
|---|---|
| `--slds-g-shadow-1` | Cards em estado default |
| `--slds-g-shadow-2` | Cards em hover |
| `--slds-g-shadow-3` | Modais, dropdowns abertos |
| `--slds-g-shadow-4` | Popovers, tooltips |

---

## Equivalência SLDS 1 → SLDS 2 (contexto de migração)
| SLDS 1 (--lwc-*) | SLDS 2 (--slds-g-*) |
|---|---|
| `--lwc-colorBackground` | `--slds-g-color-surface-1` |
| `--lwc-colorBackgroundAlt` | `--slds-g-color-surface-2` |
| `--lwc-colorBrand` | `--slds-g-color-accent-1` |
| `--lwc-colorTextDefault` | `--slds-g-color-on-surface-1` |
| `--lwc-colorTextLabel` | `--slds-g-color-on-surface-2` |
| `--lwc-colorTextError` | `--slds-g-color-error-1` |
| `--lwc-colorBorder` | `--slds-g-color-border-1` |
| `--lwc-spacingSmall` | `--slds-g-spacing-2` |
| `--lwc-spacingMedium` | `--slds-g-spacing-4` |
| `--lwc-spacingLarge` | `--slds-g-spacing-6` |
| `--lwc-borderRadiusMedium` | `--slds-g-radius-border-1` |
| `--lwc-shadowDrop` | `--slds-g-shadow-1` |
