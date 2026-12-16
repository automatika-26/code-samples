package ru.automatika.idol.designsystem.components

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Check
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Icon
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import ru.automatika.idol.designsystem.IdolColors
import ru.automatika.idol.designsystem.IdolLogo
import ru.automatika.idol.designsystem.IdolText
import ru.automatika.idol.designsystem.TextRole
import ru.automatika.idol.designsystem.idolFont

/** Состояние загрузки экрана: логотип и тонкий индикатор. */
@Composable
fun LoadingStateView(modifier: Modifier = Modifier) {
    Column(
        modifier = modifier.fillMaxSize().background(IdolColors.Paper),
        verticalArrangement = Arrangement.spacedBy(20.dp, Alignment.CenterVertically),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        IdolLogo(height = 22.dp, color = IdolColors.Ink)
        CircularProgressIndicator(color = IdolColors.Ink, strokeWidth = 1.5.dp, modifier = Modifier.size(22.dp))
    }
}

/** Ошибка с повтором. Текст ошибки приходит из фичи, кнопка — по контексту. */
@Composable
fun ErrorStateView(
    title: String,
    message: String,
    modifier: Modifier = Modifier,
    retryTitle: String = "Повторить",
    onRetry: (() -> Unit)? = null,
) {
    Column(
        modifier = modifier.fillMaxSize().background(IdolColors.Paper).padding(32.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp, Alignment.CenterVertically),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        IdolText(title, TextRole.Section, textAlign = TextAlign.Center)
        IdolText(message, TextRole.Body, color = IdolColors.Muted, textAlign = TextAlign.Center)
        if (onRetry != null) {
            Spacer(Modifier.height(8.dp))
            IdolButton(retryTitle, onRetry, kind = IdolButtonKind.Outline)
        }
    }
}

/** Плашка уведомления снизу экрана: «Добавлено в корзину». */
@Composable
fun Toast(text: String, modifier: Modifier = Modifier, icon: ImageVector = Icons.Filled.Check) {
    Row(
        modifier = modifier
            .background(IdolColors.Ink)
            .padding(horizontal = 18.dp, vertical = 14.dp)
            .semantics { liveRegion = LiveRegionMode.Polite },
        horizontalArrangement = Arrangement.spacedBy(10.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Icon(icon, contentDescription = null, tint = IdolColors.Paper, modifier = Modifier.size(16.dp))
        IdolText(text, idolFont(FontWeight.Medium, 13), color = IdolColors.Paper)
    }
}
