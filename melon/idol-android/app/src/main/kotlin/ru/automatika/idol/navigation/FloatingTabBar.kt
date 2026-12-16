package ru.automatika.idol.navigation

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.scaleIn
import androidx.compose.animation.scaleOut
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.defaultMinSize
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.selection.selectable
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.Icon
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import ru.automatika.idol.designsystem.IdolColors
import ru.automatika.idol.designsystem.IdolText
import ru.automatika.idol.designsystem.idolFont

val TabBarHeight = 64.dp

/**
 * Плавающая капсула вкладок из макета. Стекла, как в iOS 26, в Android нет:
 * вместо него — почти непрозрачная светлая подложка с мягкой тенью.
 */
@Composable
fun FloatingTabBar(selected: AppTab, cartCount: Int, onSelect: (AppTab) -> Unit, modifier: Modifier = Modifier) {
    Row(
        modifier = modifier
            .padding(horizontal = 16.dp)
            .fillMaxWidth()
            .height(TabBarHeight)
            .shadow(16.dp, CircleShape, ambientColor = IdolColors.Ink.copy(alpha = 0.10f), spotColor = IdolColors.Ink.copy(alpha = 0.10f))
            .background(IdolColors.Paper.copy(alpha = 0.96f), CircleShape)
            .border(0.5.dp, IdolColors.Line, CircleShape)
            .padding(horizontal = 8.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        AppTab.entries.forEach { tab ->
            TabItem(tab, isSelected = tab == selected, badge = if (tab == AppTab.Cart) cartCount else 0, onClick = { onSelect(tab) })
        }
    }
}

@Composable
private fun androidx.compose.foundation.layout.RowScope.TabItem(tab: AppTab, isSelected: Boolean, badge: Int, onClick: () -> Unit) {
    val tint = if (isSelected) IdolColors.Ink else IdolColors.Muted
    Column(
        modifier = Modifier
            .weight(1f)
            .fillMaxHeight()
            .selectable(selected = isSelected, role = Role.Tab, onClick = onClick)
            .semantics { if (badge > 0) stateDescription = "$badge в корзине" },
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(4.dp, Alignment.CenterVertically),
    ) {
        Box {
            Icon(if (isSelected) tab.selectedIcon else tab.icon, contentDescription = null, tint = tint, modifier = Modifier.size(22.dp))
            CartBadgeDot(badge, Modifier.align(Alignment.TopEnd).offset(x = 9.dp, y = (-6).dp))
        }
        IdolText(tab.title, idolFont(if (isSelected) FontWeight.SemiBold else FontWeight.Normal, 10), color = tint, maxLines = 1)
    }
}

@Composable
private fun CartBadgeDot(count: Int, modifier: Modifier) {
    AnimatedVisibility(visible = count > 0, enter = scaleIn(), exit = scaleOut(), modifier = modifier) {
        Box(
            Modifier.defaultMinSize(16.dp, 16.dp).background(IdolColors.Ink, CircleShape).padding(horizontal = 4.dp),
            contentAlignment = Alignment.Center,
        ) {
            IdolText("$count", idolFont(FontWeight.SemiBold, 9), color = IdolColors.Paper)
        }
    }
}
