package com.zbro.comercio

object MobileLayout {
    val css = """
@media(max-width: 1024px) {
 .ui-app .sales-table, .ui-app .sales-table tbody { display:block!important; width:100%!important; min-width:0!important; }
 .ui-app .sales-table thead { position:absolute; clip-path:inset(50%); width:1px; height:1px; overflow:hidden; }
 .ui-app .sales-table tr[data-sales-row] { display:grid!important; grid-template-columns:minmax(0,1fr) auto; gap:4px 8px; padding:14px; border-bottom:1px solid var(--ui-line,#dfe5ee); }
 .ui-app .sales-table tr[data-sales-row] > td { grid-column:1; display:block!important; min-width:0!important; white-space:normal!important; overflow-wrap:anywhere; padding:0!important; border:0!important; }
 .ui-app .sales-table tr[data-sales-row] > td:first-child, .ui-app .sales-table td:nth-last-child(2) { font-weight:700; }
 .ui-app .sales-table tr[data-sales-row] > td:last-child { grid-column:2; grid-row:1 / span 2; align-self:start; overflow:visible; }
 .ui-app .sales-actions > summary.btn-icon { display:flex!important; align-items:center; justify-content:center; gap:5px; color:#1048ae; background:#eaf2ff; border-radius:10px; width:auto!important; min-height:44px; padding:0 10px; font-size:22px; }
 .ui-app .sales-actions > summary.btn-icon::before { content:"Acciones"; font-size:13px; font-weight:600; }
 .ui-app .sales-actions[open] > .sales-menu { z-index:120; }
}
a[href*="/gestion/"],a[href*="/admin/"],a[href*="/recuperar.xhtml"],a[href*="/comercio/acceso.xhtml"] { display:none!important }
.ui-app [role=dialog].fixed.inset-0[aria-modal=true] {
    box-sizing:border-box;
    max-height:100%;
    overflow-y:auto;
    align-items:safe center;
}
.ui-app [role=dialog].fixed.inset-0 > .order-drawer {
    height:100%;
    max-height:100%;
    min-height:0;
    align-self:stretch;
    overflow-y:auto;
    overscroll-behavior:contain;
}
.ui-app [role=dialog].fixed.inset-0 > section { max-height:100%; overflow-y:auto; }
.ui-app .order-drawer > header { flex-shrink:0; flex-wrap:wrap; }
.ui-app .order-drawer > header > div { overflow-wrap:anywhere; }
.ui-app #sidebar { height:100%; max-height:100%; overflow-y:auto; }
.ui-app #sidebar > * { flex-shrink:0; }
.ui-app .pos-cart-body, .ui-app .order-drawer > .overflow-y-auto { min-height:0; touch-action:pan-x pan-y pinch-zoom; }
@media(max-width:767px) {
    .ui-app.order-detail-open:not(.sidebar-drawer-open) #pos > .grid > section {
        pointer-events:none;
        visibility:hidden;
    }
    .ui-app.order-detail-open:not(.sidebar-drawer-open) #posCart {
        position:fixed;
        inset:0;
        height:100%;
        max-height:100%;
        margin:0;
        border-radius:0;
    }
    .ui-app.sidebar-drawer-open .pos-cart, .ui-app.sidebar-drawer-open .pos-mobile-summary { display:none; }
}
@media(max-height:480px) {
    
    .ui-app .order-drawer > .overflow-y-auto { flex:1 0 auto; overflow:visible; }

    .ui-app .order-drawer > header, .ui-app .order-drawer > :last-child { padding:.5rem; }
}
@media(max-height:319px) {
    .ui-app .pos-cart { overflow-y:auto; }
    .ui-app .pos-cart-body { flex:1 0 auto; overflow:visible; }
    .ui-app .pos-cart-header { max-height:none; overflow:visible; }
}
"""
}


