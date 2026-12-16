package ru.automatika.idol

import android.content.Intent
import android.graphics.Color
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.SystemBarStyle
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.activity.viewModels
import androidx.lifecycle.ViewModel

/**
 * Единственная активити. Вся сборка зависимостей — в [AppComposition],
 * здесь только окно, системные панели и входящие ссылки.
 */
class MainActivity : ComponentActivity() {
    private val composition get() = (application as IdolApplication).composition
    private val launchLink by viewModels<LaunchLinkState>()

    override fun onCreate(savedInstanceState: Bundle?) {
        // Светлые значки статус-бара на красной плашке и тёмной шапке, как в iOS-версии.
        enableEdgeToEdge(
            statusBarStyle = SystemBarStyle.dark(Color.TRANSPARENT),
            navigationBarStyle = SystemBarStyle.light(Color.TRANSPARENT, Color.TRANSPARENT),
        )
        super.onCreate(savedInstanceState)
        // Поворот экрана не должен повторно открывать ссылку запуска, а новый процесс — должен.
        if (!launchLink.isHandled) {
            launchLink.isHandled = true
            openLink(intent)
        }
        setContent { composition.Root() }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        openLink(intent)
    }

    /** `adb shell am start -a android.intent.action.VIEW -d idol://product/ID6421148703 ru.automatika.idol.demo` */
    private fun openLink(intent: Intent?) {
        intent?.dataString?.let(composition::open)
    }
}

/** Живёт, пока жив процесс и экран: переживает поворот, но не смерть процесса. */
class LaunchLinkState : ViewModel() {
    var isHandled = false
}
