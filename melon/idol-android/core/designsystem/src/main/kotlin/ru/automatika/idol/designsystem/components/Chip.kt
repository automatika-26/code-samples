package ru.automatika.idol.designsystem.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.RectangleShape
import androidx.compose.ui.unit.dp
import ru.automatika.idol.designsystem.IdolColors
import ru.automatika.idol.designsystem.IdolText
import ru.automatika.idol.designsystem.TextRole

enum class TagChipKind { Outline, Sale }

/** Маленькая плашка-отметка: «НОВИНКА», «−35%». */
@Composable
fun TagChip(text: String, modifier: Modifier = Modifier, kind: TagChipKind = TagChipKind.Outline) {
    val base = when (kind) {
        TagChipKind.Sale -> modifier.background(IdolColors.Sale)
        TagChipKind.Outline -> modifier.border(1.dp, IdolColors.Ink, RectangleShape)
    }
    IdolText(
        text = text,
        role = TextRole.Tag,
        color = if (kind == TagChipKind.Sale) IdolColors.Paper else IdolColors.Ink,
        modifier = base.padding(horizontal = 8.dp, vertical = 5.dp),
    )
}

/** Тонкий разделитель цвета `Line`. */
@Composable
fun Hairline(modifier: Modifier = Modifier) {
    Box(modifier.fillMaxWidth().height(1.dp).background(IdolColors.Line))
}
