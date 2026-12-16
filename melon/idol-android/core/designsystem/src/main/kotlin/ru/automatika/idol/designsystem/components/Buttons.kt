package ru.automatika.idol.designsystem.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.RowScope
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.Icon
import androidx.compose.material3.LocalContentColor
import androidx.compose.material3.LocalTextStyle
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.RectangleShape
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import ru.automatika.idol.designsystem.IdolColors
import ru.automatika.idol.designsystem.IdolText
import ru.automatika.idol.designsystem.TextRole

/** Вид кнопки макета: прямоугольная, без скруглений, прописной текст с разрядкой. */
enum class IdolButtonKind {
    /** Чёрная, основное действие. */
    Filled,

    /** Белая на тёмном фоне. */
    Inverted,

    /** Контур на светлом фоне. */
    Outline,

    /** Контур на фото. */
    OutlineLight,
}

@Composable
fun IdolButton(
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    kind: IdolButtonKind = IdolButtonKind.Filled,
    height: Dp = 48.dp,
    fullWidth: Boolean = false,
    enabled: Boolean = true,
    content: @Composable RowScope.() -> Unit,
) {
    val interaction = remember { MutableInteractionSource() }
    val isPressed by interaction.collectIsPressedAsState()
    val foreground = when {
        !enabled -> IdolColors.Muted
        kind == IdolButtonKind.Filled || kind == IdolButtonKind.OutlineLight -> IdolColors.Paper
        else -> IdolColors.Ink
    }
    val background = when (kind) {
        IdolButtonKind.Filled -> if (enabled) IdolColors.Ink else IdolColors.Mist
        IdolButtonKind.Inverted -> IdolColors.Paper
        IdolButtonKind.Outline, IdolButtonKind.OutlineLight -> Color.Transparent
    }
    val border = when (kind) {
        IdolButtonKind.Outline -> IdolColors.Ink
        IdolButtonKind.OutlineLight -> IdolColors.Paper
        else -> null
    }

    Row(
        modifier = modifier
            .then(if (fullWidth) Modifier.fillMaxWidth() else Modifier)
            .heightIn(min = height)
            .background(background)
            .then(if (border != null) Modifier.border(1.dp, border, RectangleShape) else Modifier)
            .clickable(
                interactionSource = interaction,
                indication = null,
                enabled = enabled,
                role = Role.Button,
                onClick = onClick,
            )
            .alpha(if (isPressed) 0.75f else 1f)
            .padding(horizontal = 20.dp),
        horizontalArrangement = Arrangement.spacedBy(10.dp, Alignment.CenterHorizontally),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        CompositionLocalProvider(
            LocalContentColor provides foreground,
            LocalTextStyle provides TextRole.Button.style,
        ) {
            content()
        }
    }
}

/** Кнопка с текстом: `IdolButton("Смотреть", onClick)`. */
@Composable
fun IdolButton(
    text: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    kind: IdolButtonKind = IdolButtonKind.Filled,
    height: Dp = 48.dp,
    fullWidth: Boolean = false,
    enabled: Boolean = true,
    trailingIcon: ImageVector? = null,
) {
    IdolButton(onClick, modifier, kind, height, fullWidth, enabled) {
        IdolText(text, TextRole.Button)
        if (trailingIcon != null) {
            Icon(trailingIcon, contentDescription = null, modifier = Modifier.size(14.dp))
        }
    }
}

/** Круглая кнопка-иконка на светлой полупрозрачной подложке — навигация поверх фото. */
@Composable
fun GlassIconButton(
    icon: ImageVector,
    label: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    tint: Color = IdolColors.Ink,
) {
    Box(
        modifier = modifier
            .size(40.dp)
            .clip(CircleShape)
            .background(IdolColors.Paper.copy(alpha = 0.82f))
            .clickable(role = Role.Button, onClickLabel = label, onClick = onClick),
        contentAlignment = Alignment.Center,
    ) {
        Icon(icon, contentDescription = label, tint = tint, modifier = Modifier.size(19.dp))
    }
}
