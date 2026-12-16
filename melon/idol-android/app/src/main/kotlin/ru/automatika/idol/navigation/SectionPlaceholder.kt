package ru.automatika.idol.navigation

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.clickable
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.KeyboardArrowLeft
import androidx.compose.material3.Icon
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import ru.automatika.idol.designsystem.IdolColors
import ru.automatika.idol.designsystem.IdolLogo
import ru.automatika.idol.designsystem.IdolText
import ru.automatika.idol.designsystem.TextRole

/** Экран для разделов, которых ещё нет в демо. */
@Composable
fun SectionPlaceholder(title: String, onBack: (() -> Unit)? = null) {
    Column(Modifier.fillMaxSize().background(IdolColors.Paper)) {
        Row(
            modifier = Modifier
                .background(IdolColors.Ink)
                .statusBarsPadding()
                .fillMaxWidth()
                .height(52.dp)
                .padding(horizontal = 8.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Box(Modifier.size(44.dp)) {
                if (onBack != null) {
                    Icon(
                        Icons.AutoMirrored.Filled.KeyboardArrowLeft,
                        contentDescription = "Назад",
                        tint = IdolColors.Paper,
                        modifier = Modifier
                            .align(Alignment.Center)
                            .clickable(role = Role.Button, onClick = onBack)
                            .size(28.dp),
                    )
                }
            }
            IdolText(title, TextRole.CardName, color = IdolColors.Paper, textAlign = TextAlign.Center, modifier = Modifier.weight(1f))
            Box(Modifier.size(44.dp))
        }
        Column(
            modifier = Modifier.fillMaxSize(),
            verticalArrangement = Arrangement.spacedBy(14.dp, Alignment.CenterVertically),
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            IdolLogo(height = 20.dp, color = IdolColors.Ink)
            IdolText(title, TextRole.Section, color = IdolColors.Ink)
            IdolText("Раздел появится в следующей версии демо", TextRole.Caption, color = IdolColors.Muted)
        }
    }
}
