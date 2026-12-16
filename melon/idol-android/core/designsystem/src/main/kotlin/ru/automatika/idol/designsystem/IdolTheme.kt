package ru.automatika.idol.designsystem

import androidx.compose.material3.LocalContentColor
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider

/**
 * Тема приложения. Material 3 нужен только системным компонентам
 * (шторка, индикатор загрузки), поэтому его цвета сведены к палитре IDOL.
 */
@Composable
fun IdolTheme(content: @Composable () -> Unit) {
    MaterialTheme(
        colorScheme = lightColorScheme(
            primary = IdolColors.Ink,
            onPrimary = IdolColors.Paper,
            secondary = IdolColors.Ink,
            background = IdolColors.Paper,
            onBackground = IdolColors.Ink,
            surface = IdolColors.Paper,
            onSurface = IdolColors.Ink,
            surfaceContainerLow = IdolColors.Paper,
            error = IdolColors.Sale,
        ),
    ) {
        CompositionLocalProvider(LocalContentColor provides IdolColors.Ink, content = content)
    }
}
