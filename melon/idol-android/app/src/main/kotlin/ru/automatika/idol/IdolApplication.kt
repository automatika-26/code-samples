package ru.automatika.idol

import android.app.Application

/** Приложение держит composition root: он переживает пересоздание активити. */
class IdolApplication : Application() {
    val composition by lazy { AppComposition() }
}
