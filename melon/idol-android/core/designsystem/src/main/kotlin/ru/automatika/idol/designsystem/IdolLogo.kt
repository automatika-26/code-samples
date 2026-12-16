package ru.automatika.idol.designsystem

import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.height
import androidx.compose.material3.Icon
import androidx.compose.material3.LocalContentColor
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.unit.Dp

/**
 * Логотип IDOL. Векторный контур с idol.ru (viewBox 111 × 34):
 * масштабируется без потерь и красится как текст.
 */
@Composable
fun IdolLogo(height: Dp, modifier: Modifier = Modifier, color: Color = LocalContentColor.current) {
    Icon(
        painter = painterResource(R.drawable.idol_logo),
        contentDescription = "IDOL",
        tint = color,
        modifier = modifier.height(height).aspectRatio(111f / 34f),
    )
}
