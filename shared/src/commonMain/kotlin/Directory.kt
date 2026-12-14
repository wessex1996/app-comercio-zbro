package com.zbro.comercio

data class Store(val slug: String, val name: String, val category: String)

object Directory {
    // Extract only the public card fields. Never execute HTML or follow arbitrary hrefs.
    private val card = Regex("""<a\s+[^>]*?\bhref\s*=\s*["']([^"']+)["'][^>]*>([\s\S]*?)</a>""", RegexOption.IGNORE_CASE)
    private val title = Regex("""<h2\b[^>]*>([^<]+)</h2>""", RegexOption.IGNORE_CASE)
    private val category = Regex("""<p\s+class=["']hint["']>([^<]+)</p>""", RegexOption.IGNORE_CASE)

    fun parse(html: String): List<Store> = card.findAll(html).mapNotNull { match ->
        val (href, body) = match.destructured
        val url = if (href.startsWith("/comercio-zbro/")) "https://zbrothersdev.com$href" else href
        if (!url.startsWith("https://") || !url.endsWith("/login")) return@mapNotNull null
        val slug = Navigation.commerceId(url) ?: return@mapNotNull null
        val name = title.find(body)?.groupValues?.get(1)?.trim()?.takeIf { it.isNotBlank() } ?: return@mapNotNull null
        Store(slug, name, category.find(body)?.groupValues?.get(1)?.trim().orEmpty())
    }.distinctBy { it.slug }.toList()
}
