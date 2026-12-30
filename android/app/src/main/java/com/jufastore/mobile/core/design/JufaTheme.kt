package com.jufastore.mobile

import android.app.DatePickerDialog
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.*
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.selection.selectable
import androidx.compose.foundation.selection.selectableGroup
import androidx.compose.foundation.shape.*
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.List
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.*
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.*
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.*
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.*
import androidx.compose.ui.text.input.*
import androidx.compose.ui.unit.*
import java.time.*
import java.util.*
import org.json.JSONObject

val tabs = listOf("Beranda", "Stok", "Hitung", "Riwayat", "Laporan")
val fg
    @Composable get() = MaterialTheme.colorScheme.onSurface
val bg
    @Composable get() = MaterialTheme.colorScheme.background
val card
    @Composable get() = MaterialTheme.colorScheme.surfaceVariant
val muted
    @Composable get() = MaterialTheme.colorScheme.onSurfaceVariant
val warn
    @Composable get() = if (bg.luminance() < 0.5f) Color(0xFFFFCC80) else Color(0xFF804000)
val danger
    @Composable get() = MaterialTheme.colorScheme.error

@Composable
fun JufaTheme(profile: JSONObject, content: @Composable () -> Unit) {
    val dark =
        when (profile.optString("theme")) {
            "Terang" -> false
            "Sistem" -> isSystemInDarkTheme()
            else -> true
        }
    val colors =
        if (dark)
            darkColorScheme(
                primary = Color.White,
                onPrimary = Color.Black,
                background = Color(0xFF090A0C),
                surface = Color(0xFF101114),
                onSurface = Color(0xFFF6F6F8),
                surfaceVariant = Color(0xFF191A1E),
                onSurfaceVariant = Color(0xFFB9BAC4),
                error = Color(0xFFFF9898),
            )
        else
            lightColorScheme(
                primary = Color(0xFF111216),
                background = Color(0xFFF1F2F5),
                surfaceVariant = Color.White,
                onSurfaceVariant = Color(0xFF555661),
            )
    val family =
        when (profile.optString("font")) {
            "Poppins" ->
                FontFamily(Font(R.font.poppins), Font(R.font.poppins_semibold, FontWeight.SemiBold))
            "Roboto" -> FontFamily.SansSerif
            else -> FontFamily(Font(R.font.inter))
        }
    MaterialTheme(
        colorScheme = colors,
        typography = Typography(bodyLarge = TextStyle(fontFamily = family, fontSize = 14.sp)),
        content = content,
    )
}

@Composable
fun Label(s: String, color: Color = muted, size: Int = 13, bold: Boolean = false) {
    Text(
        s,
        color = color,
        fontSize = size.sp,
        fontWeight = if (bold) FontWeight.SemiBold else FontWeight.Normal,
        lineHeight = (size + 5).sp,
    )
}

@Composable fun Title(s: String, size: Int = 19, color: Color = fg) = Label(s, color, size, true)

@Composable
fun Panel(onClick: (() -> Unit)? = null, content: @Composable ColumnScope.() -> Unit) {
    val shape = RoundedCornerShape(18.dp)
    Column(
        Modifier.fillMaxWidth()
            .clip(shape)
            .background(card)
            .border(1.dp, fg.copy(alpha = .075f), shape)
            .then(if (onClick != null) Modifier.clickable(onClick = onClick) else Modifier)
            .padding(17.dp),
        verticalArrangement = Arrangement.spacedBy(11.dp),
        content = content,
    )
}

@Composable
fun Action(s: String, primary: Boolean = true, enabled: Boolean = true, click: () -> Unit) {
    val interactions = remember { MutableInteractionSource() }
    val pressed by interactions.collectIsPressedAsState()
    val scale = animateFloatAsState(if (pressed) .97f else 1f, tween(110), label = "Tekan")
    val silver = primary && bg.luminance() < .5f
    val c = if (!primary) card else if (silver) Color.White else Color(0xFF111216)
    val shade = if (silver) Color(0xFFD0D2D9) else c
    Box(
        Modifier.fillMaxWidth()
            .heightIn(min = 50.dp)
            .graphicsLayer {
                scaleX = scale.value
                scaleY = scale.value
            }
            .clip(RoundedCornerShape(25.dp))
            .background(Brush.linearGradient(listOf(c, shade)))
            .clickable(
                interactionSource = interactions,
                indication = null,
                role = Role.Button,
                enabled = enabled,
                onClick = click,
            )
            .padding(horizontal = 14.dp, vertical = 14.dp),
        contentAlignment = Alignment.Center,
    ) {
        Label(
            s,
            (if (!primary) fg else if (silver) Color.Black else Color.White).copy(
                alpha = if (enabled) 1f else .5f
            ),
            14,
            true,
        )
    }
}

@Composable
fun PairLine(name: String, value: String, color: Color = fg) {
    Row(
        Modifier.fillMaxWidth(),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(8.dp),
    ) {
        Box(Modifier.weight(1f)) { Label(name) }
        Box(Modifier.weight(1.25f), contentAlignment = Alignment.CenterEnd) {
            Label(value, color, 14, true)
        }
    }
}

@Composable
fun Field(
    label: String,
    value: String,
    numeric: Boolean = false,
    secret: Boolean = false,
    decimal: Boolean = false,
    change: (String) -> Unit,
) {
    val key =
        when {
            decimal -> KeyboardType.Decimal
            numeric -> KeyboardType.NumberPassword
            secret -> KeyboardType.Password
            else -> KeyboardType.Text
        }
    Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
        Label(label)
        TextField(
            value,
            { v ->
                if (
                    (!numeric && !decimal && v.length <= 120) ||
                        (numeric &&
                            v.all { it in '0'..'9' } &&
                            v.length <= if (secret) 6 else 12) ||
                        (decimal && Regex("[0-9]{0,10}([,.][0-9]{0,3})?").matches(v))
                )
                    change(v)
            },
            singleLine = true,
            modifier = Modifier.fillMaxWidth(),
            shape = RoundedCornerShape(13.dp),
            visualTransformation =
                if (secret) PasswordVisualTransformation() else VisualTransformation.None,
            keyboardOptions = KeyboardOptions(keyboardType = key),
            colors =
                TextFieldDefaults.colors(
                    focusedContainerColor = card,
                    unfocusedContainerColor = card,
                    unfocusedIndicatorColor = Color.Transparent,
                    focusedIndicatorColor = Color.Transparent,
                ),
        )
    }
}

@Composable
fun Segments(items: List<String>, current: String, pick: (String) -> Unit) {
    Row(Modifier.fillMaxWidth().background(card, RoundedCornerShape(14.dp)).padding(4.dp)) {
        items.forEach { s ->
            Box(
                Modifier.weight(1f)
                    .clip(RoundedCornerShape(10.dp))
                    .background(if (s == current) fg else Color.Transparent)
                    .clickable { pick(s) }
                    .heightIn(min = 44.dp)
                    .padding(3.dp),
                contentAlignment = Alignment.Center,
            ) {
                Label(s, if (s == current) bg else muted, 12, s == current)
            }
        }
    }
}

@Composable
fun DateField(
    title: String,
    value: String,
    allowFuture: Boolean = false,
    change: (String) -> Unit,
) {
    val ctx = LocalContext.current
    Panel({
        val d = LocalDate.parse(value)
        DatePickerDialog(
                ctx,
                { _, year, m, day -> change(LocalDate.of(year, m + 1, day).toString()) },
                d.year,
                d.monthValue - 1,
                d.dayOfMonth,
            )
            .apply { if (!allowFuture) datePicker.maxDate = System.currentTimeMillis() }
            .show()
    }) {
        PairLine(title, value)
    }
}

@Composable
fun Hero(title: String, value: String, caption: String, onClick: (() -> Unit)? = null) {
    val colors = listOf(Color(0xFF292B31), Color(0xFF111216), Color(0xFF33353C))
    Box(
        Modifier.fillMaxWidth()
            .clip(RoundedCornerShape(18.dp))
            .background(Brush.linearGradient(colors))
            .then(if (onClick != null) Modifier.clickable(onClick = onClick) else Modifier)
    ) {
        Canvas(Modifier.matchParentSize()) {
            val w = size.width
            val h = size.height
            repeat(22) { i ->
                val k = i / 22f
                val path =
                    Path().apply {
                        moveTo(w * .61f, h * (.74f + k * .16f))
                        cubicTo(
                            w * .77f,
                            h * .68f,
                            w * .82f,
                            h * (-.38f + 1.1f * k),
                            w * .965f,
                            h * (.60f - .3f * k),
                        )
                    }
                drawPath(path, Color.White.copy(alpha = .2f), style = Stroke(width = .8.dp.toPx()))
            }
        }
        Column(Modifier.padding(20.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            Label(title, Color(0xFFE1E2E6))
            Title(value, if (value.length > 12) 24 else 32, Color.White)
            Label(caption, Color(0xFFD3D4DC), 12)
        }
    }
}

@Composable
fun Nav(vm: Store) {
    val icons =
        listOf(
            Icons.Default.Home,
            Icons.Default.ShoppingCart,
            Icons.Default.Add,
            Icons.AutoMirrored.Filled.List,
            Icons.Default.DateRange,
        )
    Row(Modifier.fillMaxWidth().background(card).selectableGroup().padding(vertical = 6.dp)) {
        tabs.forEachIndexed { i, name ->
            val active = vm.page == name
            val source = remember { MutableInteractionSource() }
            val down by source.collectIsPressedAsState()
            val press = animateFloatAsState(
                if (down) .9f else 1f, tween(if (down) 85 else 160), label = "Tekan tab"
            )
            val selected = animateFloatAsState(
                if (active) 1f else 0f, tween(210), label = "Tab aktif"
            )
            Column(
                Modifier.weight(1f)
                    .selectable(
                        selected = active,
                        enabled = !vm.busy,
                        role = Role.Tab,
                        interactionSource = source,
                        indication = null,
                    ) { if (!active) vm.go(name) }
                    .padding(vertical = 5.dp),
                horizontalAlignment = Alignment.CenterHorizontally,
            ) {
                Icon(
                    icons[i], null,
                    Modifier.size(30.dp).padding(4.dp).graphicsLayer {
                        scaleX = press.value * (1f + .06f * selected.value)
                        scaleY = scaleX
                        translationY = -2.dp.toPx() * selected.value
                    },
                    tint = if (active) fg else muted,
                )
                Label(name, if (active) fg else muted, 11, active)
                Spacer(Modifier.padding(top = 4.dp).size(20.dp, 2.dp)
                    .graphicsLayer { alpha = selected.value; scaleX = selected.value }
                    .background(fg, CircleShape))
            }
        }
    }
}
