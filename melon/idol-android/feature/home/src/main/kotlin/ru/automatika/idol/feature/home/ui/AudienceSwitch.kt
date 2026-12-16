package ru.automatika.idol.feature.home.ui

import androidx.compose.animation.core.animateDpAsState
import androidx.compose.animation.core.spring
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.selection.selectable
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.dp
import ru.automatika.idol.designsystem.IdolColors
import ru.automatika.idol.designsystem.IdolText
import ru.automatika.idol.designsystem.Spacing
import ru.automatika.idol.designsystem.TextRole
import ru.automatika.idol.designsystem.components.Hairline
import ru.automatika.idol.feature.home.domain.Audience

/** Переключатель «ЖЕНЩИНАМ / МУЖЧИНАМ / ПОДАРКИ» под баннером; подчёркивание переезжает к выбранному. */
@Composable
internal fun AudienceSwitch(audiences: List<Audience>, selectedId: String?, onSelect: (String) -> Unit) {
    if (audiences.isEmpty()) return
    Box {
        BoxWithConstraints(Modifier.fillMaxWidth().padding(horizontal = Spacing.Screen)) {
            val tabWidth = maxWidth / audiences.size
            val selectedIndex = audiences.indexOfFirst { it.id == selectedId }.coerceAtLeast(0)
            val underlineOffset by animateDpAsState(tabWidth * selectedIndex, spring(stiffness = 600f), label = "underline")

            Row(Modifier.fillMaxWidth()) {
                audiences.forEach { audience ->
                    val isSelected = audience.id == selectedId
                    Box(
                        modifier = Modifier
                            .weight(1f)
                            .height(50.dp)
                            .selectable(selected = isSelected, role = Role.Tab, onClick = { onSelect(audience.id) }),
                        contentAlignment = Alignment.Center,
                    ) {
                        IdolText(audience.title, TextRole.Button, color = if (isSelected) IdolColors.Ink else IdolColors.Muted)
                    }
                }
            }
            Box(
                Modifier
                    .align(Alignment.BottomStart)
                    .offset { IntOffset(underlineOffset.roundToPx(), 0) }
                    .width(tabWidth)
                    .height(2.dp)
                    .background(IdolColors.Ink),
            )
        }
        Hairline(Modifier.align(Alignment.BottomCenter))
    }
}
