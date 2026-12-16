package ru.automatika.idol.designsystem

/** Форматирует цену в рублях так, как на idol.ru: «16 990 ₽». */
object PriceFormat {
    private const val NBSP = ' '

    fun rubles(amount: Int): String {
        val digits = kotlin.math.abs(amount).toString()
        val grouped = digits.reversed().chunked(3).joinToString(NBSP.toString()).reversed()
        val sign = if (amount < 0) "−" else ""
        return "$sign$grouped$NBSP₽"
    }

    fun discount(percent: Int): String = "−$percent%"
}
