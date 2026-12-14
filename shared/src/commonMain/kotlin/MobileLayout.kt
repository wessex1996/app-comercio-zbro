package com.zbro.comercio

object MobileLayout {
    val css = """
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


