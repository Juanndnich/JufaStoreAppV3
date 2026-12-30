package com.jufastore.mobile

import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp

@Composable
fun PinPad(value: String, enabled: Boolean, onValue: (String) -> Unit) {
    Label("Masukkan PIN 6 digit")
    Row(
        Modifier.padding(vertical = 8.dp).semantics {
            contentDescription = "${value.length} dari 6 digit terisi"
        },
        horizontalArrangement = Arrangement.spacedBy(17.dp),
    ) {
        repeat(6) { index ->
            val color by
                animateColorAsState(
                    if (index < value.length) fg else Color.Transparent,
                    tween(100),
                    label = "Digit PIN",
                )
            Box(
                Modifier.size(11.dp).border(1.dp, muted, CircleShape).background(color, CircleShape)
            )
        }
    }
    Column(Modifier.widthIn(max = 335.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
        listOf("123", "456", "789", "C0⌫").forEach { keys ->
            Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                keys.forEach { ch ->
                    Box(Modifier.weight(1f), contentAlignment = Alignment.Center) {
                        Action(
                            if (ch == 'C') "AC" else ch.toString(),
                            primary = false,
                            enabled = enabled,
                        ) {
                            onValue(
                                when (ch) {
                                    'C' -> ""
                                    '⌫' -> value.dropLast(1)
                                    else -> (value + ch).take(6)
                                }
                            )
                        }
                    }
                }
            }
        }
    }
}
