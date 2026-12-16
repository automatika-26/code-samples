package ru.automatika.idol.designsystem

import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextDecoration
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.TextUnit
import androidx.compose.ui.unit.sp

/** Montserrat — фирменный шрифт idol.ru (лицензия SIL OFL, файл в `licenses/`). */
val Montserrat = FontFamily(
    Font(R.font.montserrat_light, FontWeight.Light),
    Font(R.font.montserrat_regular, FontWeight.Normal),
    Font(R.font.montserrat_medium, FontWeight.Medium),
    Font(R.font.montserrat_semibold, FontWeight.SemiBold),
    Font(R.font.montserrat_bold, FontWeight.Bold),
)

/** Montserrat нужного начертания и кегля: `idolFont(FontWeight.Medium, 13)`. */
fun idolFont(
    weight: FontWeight,
    size: Number,
    tracking: Float = 0f,
    lineHeight: TextUnit = TextUnit.Unspecified,
): TextStyle = TextStyle(
    fontFamily = Montserrat,
    fontWeight = weight,
    fontSize = size.toFloat().sp,
    letterSpacing = tracking.sp,
    lineHeight = lineHeight,
)

/** Текстовые стили макета. Каждый стиль — шрифт, трекинг и регистр. */
enum class TextRole(val style: TextStyle, val uppercase: Boolean = false) {
    /** Заголовок баннера, 34 Light, прописные. */
    Display(idolFont(FontWeight.Light, 34, 0.5f, lineHeight = 36.sp), uppercase = true),

    /** Заголовок экрана товара. */
    Title(idolFont(FontWeight.Medium, 17, 0.6f, lineHeight = 23.sp), uppercase = true),

    /** «НОВИНКИ», «ДОСТАВКА». */
    Section(idolFont(FontWeight.Medium, 17, 2.2f), uppercase = true),

    /** Надзаголовок: мелкие прописные с разрядкой. */
    Overline(idolFont(FontWeight.Medium, 11, 2.4f), uppercase = true),

    /** Название товара в карточке. */
    CardName(idolFont(FontWeight.Medium, 11, 0.4f, lineHeight = 16.sp), uppercase = true),
    Price(idolFont(FontWeight.SemiBold, 14)),
    PriceLarge(idolFont(FontWeight.SemiBold, 22)),
    OldPrice(idolFont(FontWeight.Normal, 11).copy(textDecoration = TextDecoration.LineThrough, color = IdolColors.Muted)),
    Body(idolFont(FontWeight.Normal, 15, lineHeight = 23.sp)),
    Caption(idolFont(FontWeight.Normal, 12, lineHeight = 17.sp)),
    Button(idolFont(FontWeight.SemiBold, 12, 2f), uppercase = true),
    Tag(idolFont(FontWeight.SemiBold, 10, 0.8f), uppercase = true),
}

/**
 * Текст в стиле макета. Цвет по умолчанию берётся из окружения (`LocalContentColor`),
 * поэтому кнопки и тёмные блоки перекрашивают текст без параметров.
 */
@Composable
fun IdolText(
    text: String,
    role: TextRole,
    modifier: Modifier = Modifier,
    color: Color = Color.Unspecified,
    textAlign: TextAlign? = null,
    maxLines: Int = Int.MAX_VALUE,
    minLines: Int = 1,
) {
    Text(
        text = if (role.uppercase) text.uppercase() else text,
        style = role.style,
        modifier = modifier,
        color = color,
        textAlign = textAlign,
        maxLines = maxLines,
        minLines = minLines,
        overflow = if (maxLines == Int.MAX_VALUE) TextOverflow.Clip else TextOverflow.Ellipsis,
    )
}

/** Текст произвольного начертания: для мест, где макет отходит от ролей. */
@Composable
fun IdolText(
    text: String,
    style: TextStyle,
    modifier: Modifier = Modifier,
    color: Color = Color.Unspecified,
    uppercase: Boolean = false,
    textAlign: TextAlign? = null,
    maxLines: Int = Int.MAX_VALUE,
) {
    Text(
        text = if (uppercase) text.uppercase() else text,
        style = style,
        modifier = modifier,
        color = color,
        textAlign = textAlign,
        maxLines = maxLines,
        overflow = if (maxLines == Int.MAX_VALUE) TextOverflow.Clip else TextOverflow.Ellipsis,
    )
}
