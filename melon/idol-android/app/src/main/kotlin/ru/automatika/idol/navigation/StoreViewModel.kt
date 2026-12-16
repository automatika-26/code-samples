package ru.automatika.idol.navigation

import androidx.compose.runtime.Composable
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import androidx.lifecycle.viewmodel.compose.viewModel
import kotlinx.coroutines.CoroutineScope
import ru.automatika.idol.arch.Store

/**
 * Держит хранилище экрана, пока экран в стеке, и переживает поворот.
 * Эффекты живут в `viewModelScope`: закрыли экран — загрузки отменились.
 */
class StoreViewModel<State, Event>(factory: (CoroutineScope) -> Store<State, Event>) : ViewModel() {
    val store: Store<State, Event> = factory(viewModelScope)
}

@Composable
fun <State, Event> rememberStore(factory: (CoroutineScope) -> Store<State, Event>): Store<State, Event> =
    viewModel<StoreViewModel<State, Event>> { StoreViewModel(factory) }.store
