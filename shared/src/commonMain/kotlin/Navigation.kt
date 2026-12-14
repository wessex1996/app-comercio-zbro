package com.zbro.comercio

object Navigation {
    val home = "https://zbrothersdev.com/comercio-zbro/comercio/acceso.xhtml"
    val marker = "ZbroCommerce/1"
    private val origin = Regex("https://zbrothersdev[.]com(?::443)?/comercio-zbro/([^?#]*)(?:[?#].*)?")
    private val page = Regex("comercio/[a-zA-Z0-9_-]+[.]xhtml")
    private val login = Regex("[a-z0-9]+(?:-[a-z0-9]+)*/login")
    private val asset = Regex("(?:jakarta[.]faces[.]resource|javax[.]faces[.]resource|resources|branding)/[A-Za-z0-9_./-]+")
    private val root = home.substringBefore("comercio/acceso.xhtml")

    private val files = setOf("fiscal-ride","fiscal-xml","received-xml","monthly-invoice-file","documento/preview")
    fun document(url: String): Boolean = url.none { it <= ' ' || it == '\\' } &&
        origin.matchEntire(url)?.groupValues?.get(1) in files

    fun safePath(url: String): String {
        val path = origin.matchEntire(url)?.groupValues?.get(1) ?: return "[externo]"
        return when {
            login.matches(path) -> "/{comercio}/login"
            path in files -> "/$path"
            path.startsWith("jakarta.faces.resource/") || path.startsWith("javax.faces.resource/") -> "/faces.resource"
            path in setOf("commerce-session","support-ticket","support-unread","support-attachment","lavanderia/qr","icono-comercio") -> "/$path"
            page.matches(path) && path.substringAfter("/").substringBefore(".") in setOf(
                "login","dashboard","restaurante","pos","lavanderia","cocina","ventas","caja","clientes","productos",
                "documentos","impresoras","configuracion","factura","perfil","soporte","sri","firmador","acceso") -> "/$path"
            else -> "[otra ruta]"
        }
    }

    fun commerceId(input: String): String? {
        val text = input.trim()
        val slug = if (text.startsWith(root) && text.endsWith("/login"))
            text.removePrefix(root).removeSuffix("/login") else text.lowercase()
        return slug.takeIf { it.length in 1..128 && login.matches("$it/login") && allows("$root$it/login", true) }
    }

    fun storage(url: String): Boolean =
        url.none { it <= ' ' || it == '\\' } &&
        Regex("https://(?:www[.])?storagezbro[.]cc(?::443)?(?:[/?#].*)?").matches(url)

    fun menu(url: String, slug: String): Boolean {
        if (commerceId(slug) != slug || url.any { it <= ' ' || it == '\\' }) return false
        return origin.matchEntire(url)?.groupValues?.get(1) in setOf("$slug/menu", "$slug/menu/")
    }

    fun permitsCommerce(url: String, main: Boolean, slug: String): Boolean {
        if (!main && (storage(url) || menu(url, slug))) return true
        if (!allows(url, main)) return false
        val path = origin.matchEntire(url)!!.groupValues[1]
        if (login.matches(path)) return path == "$slug/login"
        return path != "comercio/acceso.xhtml" || url == "$home?negocio=$slug"
    }

    fun allows(url: String, main: Boolean): Boolean {
        if (url.any { it <= ' ' || it == '\\' }) return false
        val path = origin.matchEntire(url)?.groupValues?.get(1) ?: return false
        if (path.split('/').any { it in listOf("", ".", "..") }) return false
        if (page.matches(path)) return true
        if (login.matches(path)) return path.substringBefore('/') !in setOf("gestion","admin","faces","api")
        return !main && (asset.matches(path) || path in setOf("commerce-session","icono-comercio","support-unread","support-ticket","support-attachment","lavanderia/qr","documento/stamp","documento/preview"))
    }
}


