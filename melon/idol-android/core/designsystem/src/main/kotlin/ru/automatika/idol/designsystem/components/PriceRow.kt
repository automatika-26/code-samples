package ru.automatika.idol.designsystem.components

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import ru.automatika.idol.designsystem.IdolColors
import ru.automatika.idol.designsystem.IdolText
import ru.automatika.idol.designsystem.PriceFormat
import ru.automatika.idol.designsystem.TextRole

/** Цена со старой ценой: «16 990 ₽  ~~25 990 ₽~~». Цена со скидкой — красная. */
@Composable
fun PriceRow(
    current: Int,
    old: Int?,
    modifier: Modifier = Modifier,
    currentRole: TextRole = TextRole.Price,
    tint: Color = IdolColors.Ink,
) {
    Row(modifier, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
        IdolText(
            text = PriceFormat.rubles(current),
            role = currentRole,
            color = if (old == null) tint else IdolColors.Sale,
            maxLines = 1,
            modifier = Modifier.alignByBaseline(),
        )
        if (old != null) {
            IdolText(
                text = PriceFormat.rubles(old),
                role = TextRole.OldPrice,
                maxLines = 1,
                modifier = Modifier
                    .alignByBaseline()
                    .semantics { contentDescription = "Старая цена ${PriceFormat.rubles(old)}" },
            )
        }
    }
}
