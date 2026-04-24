# Salesforce Page Templates — Scaffolding HTML para Mockups

## 1. Record Page Layout (3 colunas)
Usado para: Account, Opportunity, Contact, Case, Custom Objects.

```html
<div class="slds-scope">
  <!-- Highlights Panel -->
  <div class="slds-page-header slds-page-header_record-home">
    <div class="slds-page-header__row">
      <div class="slds-page-header__col-title">
        <div class="slds-media">
          <div class="slds-media__figure">
            <span class="slds-icon_container slds-icon-standard-account">
              <svg class="slds-icon slds-page-header__icon" aria-hidden="true">
                <use xlink:href="/assets/icons/standard-sprite/svg/symbols.svg#account"></use>
              </svg>
            </span>
          </div>
          <div class="slds-media__body">
            <div class="slds-page-header__name">
              <div class="slds-page-header__name-title">
                <h1><span class="slds-page-header__title">ACCOUNT_NAME</span></h1>
              </div>
            </div>
            <p class="slds-page-header__name-meta">Account • INDUSTRY</p>
          </div>
        </div>
      </div>
      <div class="slds-page-header__col-actions">
        <div class="slds-page-header__controls">
          <button class="slds-button slds-button_neutral">Edit</button>
          <button class="slds-button slds-button_brand">New</button>
        </div>
      </div>
    </div>
    <!-- Highlights row -->
    <div class="slds-page-header__row slds-page-header__row_gutters">
      <div class="slds-page-header__col-details">
        <ul class="slds-page-header__detail-row">
          <li class="slds-page-header__detail-block">
            <div class="slds-text-title slds-truncate">Field Label</div>
            <div class="slds-text-body_regular slds-truncate">Field Value</div>
          </li>
          <!-- Repetir para cada campo de destaque -->
        </ul>
      </div>
    </div>
  </div>

  <!-- Body: 2/3 + 1/3 -->
  <div class="slds-grid slds-gutters slds-p-around_medium">
    <!-- Coluna principal (2/3) -->
    <div class="slds-col slds-size_2-of-3">
      <!-- COMPONENTE VAI AQUI -->
    </div>
    <!-- Sidebar (1/3) -->
    <div class="slds-col slds-size_1-of-3">
      <div class="slds-card">
        <div class="slds-card__header slds-grid">
          <h2 class="slds-card__header-title">Activity</h2>
        </div>
        <div class="slds-card__body slds-card__body_inner">
          <p class="slds-text-color_weak">No activity yet.</p>
        </div>
      </div>
    </div>
  </div>
</div>
```

---

## 2. List View
Usado para: Opportunities, Leads, Cases, Custom Objects.

```html
<div class="slds-scope">
  <!-- List View Header -->
  <div class="slds-page-header">
    <div class="slds-page-header__row">
      <div class="slds-page-header__col-title">
        <h1 class="slds-page-header__title">OBJECT_PLURAL_LABEL</h1>
        <p class="slds-page-header__name-meta">X items • Updated just now</p>
      </div>
      <div class="slds-page-header__col-actions">
        <button class="slds-button slds-button_brand">New</button>
      </div>
    </div>
    <!-- Filter bar -->
    <div class="slds-grid slds-p-top_x-small">
      <div class="slds-col slds-size_1-of-4">
        <div class="slds-form-element">
          <div class="slds-form-element__control">
            <input type="search" class="slds-input" placeholder="Search this list..." />
          </div>
        </div>
      </div>
    </div>
  </div>
  <!-- Datatable area -->
  <div class="slds-p-around_medium">
    <!-- COMPONENTE DE TABELA VAI AQUI -->
  </div>
</div>
```

---

## 3. App Page / Home Dashboard
Usado para: painéis customizados, dashboards de time.

```html
<div class="slds-scope">
  <div class="slds-page-header">
    <div class="slds-page-header__row">
      <div class="slds-page-header__col-title">
        <h1 class="slds-page-header__title">PAGE_TITLE</h1>
      </div>
    </div>
  </div>
  <!-- Dashboard grid -->
  <div class="slds-grid slds-wrap slds-gutters slds-p-around_medium">
    <!-- Card 1/2 -->
    <div class="slds-col slds-size_1-of-2 slds-p-bottom_medium">
      <!-- COMPONENTE A VAI AQUI -->
    </div>
    <!-- Card 1/2 -->
    <div class="slds-col slds-size_1-of-2 slds-p-bottom_medium">
      <!-- COMPONENTE B VAI AQUI -->
    </div>
    <!-- Card full width -->
    <div class="slds-col slds-size_1-of-1">
      <!-- COMPONENTE C VAI AQUI -->
    </div>
  </div>
</div>
```

---

## 4. Modal
Usado para: confirmações, forms secundários, quick create.

```html
<div class="slds-scope">
  <!-- Backdrop -->
  <div class="slds-backdrop slds-backdrop_open"></div>
  <!-- Modal container -->
  <div role="dialog" class="slds-modal slds-fade-in-open slds-modal_medium">
    <div class="slds-modal__container">
      <!-- Header -->
      <header class="slds-modal__header">
        <button class="slds-button slds-button_icon slds-modal__close slds-button_icon-inverse">
          <span class="slds-assistive-text">Close</span>
        </button>
        <h1 class="slds-modal__title slds-hyphenate">MODAL_TITLE</h1>
      </header>
      <!-- Body -->
      <div class="slds-modal__content slds-p-around_medium">
        <!-- COMPONENTE VAI AQUI -->
      </div>
      <!-- Footer -->
      <footer class="slds-modal__footer">
        <button class="slds-button slds-button_neutral">Cancel</button>
        <button class="slds-button slds-button_brand">Save</button>
      </footer>
    </div>
  </div>
</div>
```

---

## 5. Utility Bar Popover
Usado para: painéis auxiliares (macros, scripts de atendimento).

```html
<div class="slds-scope">
  <!-- Utility bar simulado -->
  <div style="position:fixed; bottom:0; left:0; right:0;
              background:var(--slds-g-color-surface-inverse-1);
              height:40px; display:flex; align-items:center; padding:0 16px;">
    <button class="slds-button slds-button_brand slds-utility-bar__action slds-is-active">
      UTILITY_LABEL
    </button>
  </div>
  <!-- Popover do utility -->
  <div class="slds-popover slds-popover_panel slds-nubbin_bottom-left"
       style="position:fixed; bottom:44px; left:16px; width:320px;">
    <div class="slds-popover__header">
      <h2 class="slds-text-heading_small">PANEL_TITLE</h2>
    </div>
    <div class="slds-popover__body">
      <!-- COMPONENTE VAI AQUI -->
    </div>
  </div>
</div>
```

---

## 6. Mobile Salesforce App (Card Stack Vertical)
Usado para: form factors mobile, Experience Cloud mobile.

```html
<div class="slds-scope" style="max-width:375px; margin:0 auto;">
  <!-- Mobile page header simplificado -->
  <div class="slds-page-header" style="padding:12px 16px;">
    <h1 class="slds-page-header__title slds-text-heading_small">PAGE_TITLE</h1>
  </div>
  <!-- Cards empilhados verticalmente -->
  <div class="slds-p-horizontal_small">
    <div class="slds-card slds-m-bottom_small">
      <!-- Card 1 -->
    </div>
    <div class="slds-card slds-m-bottom_small">
      <!-- Card 2 — COMPONENTE VAI AQUI -->
    </div>
    <div class="slds-card slds-m-bottom_small">
      <!-- Card 3 -->
    </div>
  </div>
</div>
```
