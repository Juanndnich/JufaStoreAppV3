package com.jufastore.mobile

import android.animation.ValueAnimator
import androidx.compose.animation.core.*
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.*
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.unit.dp
import kotlin.math.PI
import kotlin.math.sin

@Composable
fun SavedMark() {
    val amount = animatedFraction(1f)
    val ink = bg
    val paper = fg
    Canvas(Modifier.size(64.dp)) {
        val t = amount.value
        val w = size.width
        val bend = Offset(.44f * w, .64f * w)
        drawCircle(paper, radius = w * (.42f + .08f * t))
        val line = 3.dp.toPx()
        drawLine(
            ink,
            Offset(.29f * w, .49f * w),
            androidx.compose.ui.geometry.lerp(
                Offset(.29f * w, .49f * w),
                bend,
                (t * 3).coerceAtMost(1f),
            ),
            strokeWidth = line,
            cap = StrokeCap.Round,
        )
        if (t > 1f / 3f)
            drawLine(
                ink,
                bend,
                androidx.compose.ui.geometry.lerp(
                    bend,
                    Offset(.72f * w, .35f * w),
                    (t * 1.5f - .5f).coerceIn(0f, 1f),
                ),
                strokeWidth = line,
                cap = StrokeCap.Round,
            )
    }
}

// Read animated values inside the graphics layer or draw pass, outside the screen's composition.
@Composable
fun Modifier.pageEntrance(): Modifier {
    if (!ValueAnimator.areAnimatorsEnabled()) return this
    val motion = remember { Animatable(0f) }
    LaunchedEffect(Unit) { motion.animateTo(1f, tween(225, easing = LinearOutSlowInEasing)) }
    return graphicsLayer {
        alpha = .38f + .62f * motion.value
        translationY = 8.dp.toPx() * (1f - motion.value)
    }
}

@Composable
fun animatedFraction(fraction: Float, delayMs: Int = 0): State<Float> {
    val target = fraction.coerceIn(0f, 1f)
    val enabled = ValueAnimator.areAnimatorsEnabled()
    val progress = remember { Animatable(if (enabled) 0f else target) }
    LaunchedEffect(target, enabled) {
        if (!enabled) progress.snapTo(target)
        else progress.animateTo(target, tween(400, delayMs, LinearOutSlowInEasing))
    }
    return progress.asState()
}

@Composable
fun LaunchScreen(vm: Store) {
    val motionEnabled = ValueAnimator.areAnimatorsEnabled()
    val intro = remember { Animatable(if (motionEnabled) 0f else 1f) }
    val exit = remember { Animatable(1f) }
    val loading = animateFloatAsState(
        if (vm.ready) 1f else .76f, tween(150), label = "Memulai"
    )
    LaunchedEffect(Unit) {
        if (motionEnabled) intro.animateTo(1f, tween(850, easing = LinearEasing))
        snapshotFlow { vm.ready }
            .collect { ready ->
                if (ready && vm.page == "Splash") {
                    if (motionEnabled) exit.animateTo(0f, tween(155))
                    vm.finishLaunch()
                }
            }
    }
    Box(Modifier.fillMaxSize().background(Color(0xFF090A0C))) {
        Box(
            Modifier.fillMaxSize()
                .graphicsLayer { alpha = exit.value }
                .background(
                    Brush.linearGradient(
                        listOf(Color(0xFF090A0C), Color(0xFF191B20), Color(0xFF08090B))
                    )
                )
        ) {
            val wave = remember { Path() }
            Canvas(Modifier.fillMaxSize()) {
                val p = intro.value
                val w = size.width
                val h = size.height
                val center = Offset(w * .5f, h * .37f)
                val pulse = sin(PI * p).toFloat()
                drawCircle(
                    Brush.radialGradient(
                        listOf(Color.White.copy(.16f + .07f * pulse), Color.Transparent),
                        center,
                        164.dp.toPx(),
                    ),
                    164.dp.toPx(),
                    center,
                )
                repeat(3) { i ->
                    val t = ((p - i * .085f) * 1.5f).coerceIn(0f, 1f)
                    drawCircle(
                        Color.White.copy(alpha = (.13f - .026f * i) * t),
                        (91 + 25 * i).dp.toPx() *
                            (.78f + .22f * LinearOutSlowInEasing.transform(t)),
                        center,
                        style = Stroke(.8.dp.toPx()),
                    )
                }
                repeat(18) { i ->
                    val k = i / 17f
                    wave.reset()
                    wave.moveTo(0f, h * (.755f + .048f * k))
                    wave.cubicTo(
                        w * (.28f + .06f * p),
                        h * (.70f + .16f * k),
                        w * (.65f + .08f * p),
                        h * (.91f - .24f * k),
                        w,
                        h * (.735f + .064f * k),
                    )
                    drawPath(wave, Color.White.copy(.16f * p), style = Stroke(.55.dp.toPx()))
                }
            }
            BoxWithConstraints(Modifier.fillMaxSize()) {
                val iconSize = minOf(128.dp, maxHeight * .17f)
                Image(
                    painterResource(R.drawable.jufa),
                    "Jufa Store",
                    Modifier.align(Alignment.TopCenter)
                        .offset(y = maxHeight * .37f - iconSize / 2)
                        .size(iconSize)
                        .graphicsLayer {
                            val t =
                                LinearOutSlowInEasing.transform(
                                    (intro.value * 1.65f).coerceIn(0f, 1f)
                                )
                            alpha = t
                            scaleX = .86f + .14f * t
                            scaleY = scaleX
                        },
                )
                Column(
                    Modifier.align(Alignment.TopCenter).offset(y = maxHeight * .54f).graphicsLayer {
                        val t = LinearOutSlowInEasing.transform(
                            ((intro.value - .23f) * 2.2f).coerceIn(0f, 1f)
                        )
                        alpha = t
                        translationY = (1 - t) * 10.dp.toPx()
                    },
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.spacedBy(9.dp),
                ) {
                    Title("Jufa Store", 32, Color.White)
                    Label("Stok dan penjualan Robux", Color(0xFFB9BBC5))
                }
                Box(
                    Modifier.align(Alignment.BottomCenter)
                        .padding(bottom = maxHeight * .09f)
                        .size(96.dp, 4.dp)
                        .background(Color(0xFF383B43), CircleShape)
                ) {
                    Box(
                        Modifier.fillMaxSize()
                            .graphicsLayer {
                                transformOrigin = TransformOrigin(0f, .5f)
                                scaleX = intro.value * loading.value
                            }
                            .background(Color.White, CircleShape)
                    )
                }
            }
        }
    }
}
