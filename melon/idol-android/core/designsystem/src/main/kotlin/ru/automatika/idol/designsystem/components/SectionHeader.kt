package ru.automatika.idol.designsystem.components

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowForward
import androidx.compose.material3.Icon
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import ru.automatika.idol.designsystem.IdolColors
import ru.automatika.idol.designsystem.IdolText
import ru.automatika.idol.designsystem.Spacing
import ru.automatika.idol.designsystem.TextRole

/** Заголовок секции: «НОВИНКИ / 8 моделей зимней коллекции … ВСЕ →». */
@Composable
fun SectionHeader(
    title: String,
    modifier: Modifier = Modifier,
    subtitle: String? = null,
    trailing: String? = null,
    actionTitle: String? = null,
    tint: Color = IdolColors.Ink,
    horizontalPadding: Boolean = true,
    onAction: (() -> Unit)? = null,
) {
    Row(
        modifier = modifier.padding(horizontal = if (horizontalPadding) Spacing.Screen else 0.dp),
        verticalAlignment = if (subtitle == null) Alignment.CenterVertically else Alignment.Bottom,
        horizontalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(6.dp)) {
            IdolText(title, TextRole.Section, color = tint, modifier = Modifier.semantics { heading() })
            if (subtitle != null) {
                IdolText(subtitle, TextRole.Caption, color = IdolColors.Muted)
            }
        }
        if (trailing != null) {
            IdolText(trailing, TextRole.Caption, color = IdolColors.Muted)
        }
        if (actionTitle != null && onAction != null) {
            Row(
                modifier = Modifier.clickable(role = Role.Button, onClick = onAction),
                horizontalArrangement = Arrangement.spacedBy(6.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                IdolText(actionTitle, TextRole.Button, color = tint)
                Icon(Icons.AutoMirrored.Filled.ArrowForward, null, tint = tint, modifier = Modifier.size(14.dp))
            }
        }
    }
}

