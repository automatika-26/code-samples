package ru.automatika.idol

import android.util.Log

/** Лог приложения. Интерфейс, чтобы декораторы проверялись в тестах без Android. */
interface AppLog {
    fun debug(message: String)
    fun error(message: String)
}

class AndroidLog(private val tag: String) : AppLog {
    override fun debug(message: String) {
        Log.d(tag, message)
    }

    override fun error(message: String) {
        Log.e(tag, message)
    }
}
