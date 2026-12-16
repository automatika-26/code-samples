package ru.automatika.idol.designsystem

import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp

/** Цвета бренда IDOL, снятые с idol.ru и макета. Те же значения, что в iOS. */
object IdolColors {
    val Ink = Color(0xFF0A0A0A)
    val Paper = Color.White
    val Mist = Color(0xFFF0F0F0)
    val Muted = Color(0xFF8A8A8A)
    val Line = Color(0xFFE4E4E4)
    val Sale = Color(0xFFC8102E)

    /** Фон фотостудии на главном баннере: фото продолжается в сплошную плашку. */
    val Band = Color(0xFFA50D25)
}

/** Отступы сетки макета. */
object Spacing {
    val Screen = 20.dp
    val Section = 40.dp
    val Card = 12.dp
}
