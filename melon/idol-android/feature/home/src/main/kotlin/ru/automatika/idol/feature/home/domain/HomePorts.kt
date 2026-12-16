package ru.automatika.idol.feature.home.domain

import androidx.annotation.MainThread

/*
 * Порты главной. Ими владеет фича, а реализации живут снаружи:
 * загрузку и навигацию подключает composition root через адаптеры.
 */

fun interface HomeFeedLoading {
    suspend fun loadFeed(): HomeFeed
}

fun interface HomeRouting {
    @MainThread
    fun open(link: HomeLink)
}
