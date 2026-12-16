package ru.automatika.idol.adapters

import java.net.URLDecoder

/**
 * Разбор ссылок из выдачи каталога и извне: `idol://product/{id}`, `idol://collection/{id}?title=…`.
 * В выдаче заголовок может прийти без кодирования («Верхняя одежда»), поэтому разбор ручной:
 * `java.net.URI` отвергает такие адреса.
 */
sealed interface DeepLink {
    data class Product(val id: String) : DeepLink
    data class Collection(val id: String, val title: String) : DeepLink

    companion object {
        private val pattern = Regex("^idol://([a-z]+)/([^/?#]+)/?(?:\\?([^#]*))?(?:#.*)?$")

        fun parse(string: String): DeepLink? {
            val match = pattern.matchEntire(string.trim()) ?: return null
            val (host, rawId, query) = match.destructured
            val id = decode(rawId)
            return when (host) {
                "product" -> Product(id)
                "collection" -> Collection(id, title = queryParameter(query, "title") ?: id)
                else -> null
            }
        }

        private fun queryParameter(query: String, name: String): String? =
            query.split('&')
                .map { it.split('=', limit = 2) }
                .firstOrNull { it.first() == name && it.size == 2 }
                ?.let { decode(it[1]) }

        private fun decode(value: String): String = URLDecoder.decode(value.replace("+", "%2B"), "UTF-8")
    }
}
