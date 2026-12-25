package io.github.ghiottolinux_netizen.fakebrokenscreen

import android.annotation.SuppressLint
import android.app.WallpaperManager
import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapShader
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.PorterDuff
import android.graphics.Rect
import android.graphics.Shader
import android.os.Build
import android.os.SystemClock
import android.provider.Settings.Secure
import android.view.KeyEvent
import android.view.MotionEvent
import android.view.View
import android.view.WindowInsets
import android.view.WindowInsetsController
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt
import kotlin.random.Random

/**
 * The fault itself. Android does not let an app take a picture of the screen by itself, so this
 * is a sheet of broken pixels with holes in it: the real screen, still alive, shows through.
 *
 * Safety rule: large areas change about twice a second at most, to stay well away from the
 * three flashes a second that can trigger photosensitive seizures.
 */
@SuppressLint("ViewConstructor")
class GlitchView(context: Context, private val repaired: () -> Unit) : View(context) {
    private class Patch(val born: Double, var runs: List<Run>)
    private class Run(val area: Rect, val kind: Int, val pattern: Int, val seed: Int)
    private class Band(val y: Int, val h: Int, val seed: Int, val noisy: Boolean)
    private class Line(val born: Double, val x: Int, val w: Int, val ink: Int)

    private val random = Random(SystemClock.elapsedRealtimeNanos())
    private val start = SystemClock.uptimeMillis()
    private val paint = Paint()
    private val inks = intArrayOf(0xFFFF00D6.toInt(), 0xFF00FF62.toInt(), 0xFF00E8FF.toInt(), Color.WHITE, 0xFF463CFF.toInt(), Color.BLACK, 0xFFFFE600.toInt())
    private val debris = wallpaperInks()

    private var sheet: Bitmap? = null
    private lateinit var canvas: Canvas
    private lateinit var noise: Bitmap
    private lateinit var patterns: List<Paint>
    private var patches = listOf<Patch>()
    private var bands = mutableListOf<Band>()
    private var lines = listOf<Line>()
    private var tint = 0 to 0
    private var dots = listOf<Rect>()
    private var slanted = Rect()
    private var snow = Rect()
    private var cell = 32
    private var scale = 1f
    private var shake = 0
    private var black = false
    private var failed = false
    private var now = 0.0
    private var nextStep = 0.0
    private var nextBlackout = FIRST_BLACKOUT
    private var blackoutEnd = 0.0

    private var corner = 0
    private var lastTap = 0L

    // Android explains full screen the first time an app uses it. Before Android 10 that message and
    // this window would keep pushing each other away, and the taps on the corners would get lost.
    private val barsCanHide = Build.VERSION.SDK_INT >= 29 ||
        Secure.getString(context.contentResolver, "immersive_mode_confirmations") == "confirmed"

    init {
        isFocusable = true
        isFocusableInTouchMode = true
        hideBars()
    }

    override fun onAttachedToWindow() {
        super.onAttachedToWindow()
        requestFocus()
        hideBars()
    }

    /** No clock, no buttons. Swiping from the top still brings them back for a moment. */
    private fun hideBars() {
        if (!barsCanHide) return
        if (Build.VERSION.SDK_INT >= 30) windowInsetsController?.run {
            systemBarsBehavior = WindowInsetsController.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
            hide(WindowInsets.Type.systemBars())
        } else {
            @Suppress("DEPRECATION")
            systemUiVisibility = SYSTEM_UI_FLAG_IMMERSIVE_STICKY or SYSTEM_UI_FLAG_FULLSCREEN or SYSTEM_UI_FLAG_HIDE_NAVIGATION or
                SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN or SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION or SYSTEM_UI_FLAG_LAYOUT_STABLE
        }
    }

    // ---- the four corners, clockwise from the top left, at most three seconds apart

    @SuppressLint("ClickableViewAccessibility")
    override fun onTouchEvent(event: MotionEvent): Boolean {
        if (event.actionMasked != MotionEvent.ACTION_DOWN) return true
        val left = event.x < width * 0.3f
        val right = event.x > width * 0.7f
        val top = event.y < height * 0.3f
        val bottom = event.y > height * 0.7f
        val here = when {
            top && left -> 0
            top && right -> 1
            bottom && right -> 2
            bottom && left -> 3
            else -> -1
        }
        if (event.eventTime - lastTap > 3000) corner = 0
        lastTap = event.eventTime
        corner = if (here == corner) corner + 1 else if (here == 0) 1 else 0
        if (corner == 4) post(repaired)
        return true
    }

    /** The buttons do nothing, but holding volume down for five seconds is the emergency exit. */
    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        if (event.keyCode == KeyEvent.KEYCODE_VOLUME_DOWN && event.eventTime - event.downTime > 5000) post(repaired)
        return true
    }

    // ---- timeline: 0-2 s normal, then lines and patches, black at 6 s, then full failure

    private fun advance(t: Double) {
        now = t
        if (black) {
            if (t < blackoutEnd) return
            black = false
            failed = true
            shuffle()
            nextStep = t + 0.6
        } else if (t >= nextBlackout) {
            black = true
            blackoutEnd = t + 0.8 + random.nextDouble()
            nextBlackout = blackoutEnd + 13 + random.nextDouble() * 14
            return
        } else if (t >= nextStep) {
            worsen()
            nextStep = t + 0.45 + random.nextDouble() * 0.45
        } else return
        compose()
    }

    /** Small change: one or two areas, the rest stays still. */
    private fun worsen() {
        // The Home button and other apps can bring the bars back for good.
        if (Build.VERSION.SDK_INT < 30 || rootWindowInsets?.isVisible(WindowInsets.Type.statusBars()) == true) hideBars()
        shake = if (random.nextDouble() < 0.3) sign() * S(int(2, 10)) else 0
        patches.random(random).runs = patch()
        if (failed && random.nextDouble() < 0.6) patches.random(random).runs = patch()
        bands[int(0, bands.size)] = band()
    }

    /** Big change: only after the screen has been black. */
    private fun shuffle() {
        for (p in patches) p.runs = patch()
        bands = MutableList(6) { band() }
        tint = width * int(26, 44) / 100 to width * int(52, 66) / 100
        dots = listOf(area(30, 60, 18, 34), area(30, 50, 14, 26))
        val y = height * int(35, 66) / 100
        slanted = Rect(0, y, width, y + height * int(8, 14) / 100)
        val top = height * int(8, 34) / 100
        snow = Rect(0, top, width, top + S(int(26, 52)))
    }

    // ---- damaged areas

    /** A group of rows of small squares, as if they came from another part of the memory. */
    private fun patch(): List<Run> {
        val columns = width / cell + 1
        val length = int(4, max(6, min(15, columns)))
        val x = int(-2, columns - 3)
        val y = int(0, height / cell - 2)
        val main = int(0, 5)
        val pattern = int(0, 4)
        return List(int(3, 11)) { it }.filter { random.nextDouble() >= 0.12 }.mapNotNull { row ->
            val x0 = max(0, (x + int(-2, 3)) * cell)
            val area = Rect(x0, (y + row) * cell, min(width, x0 + max(2, length + int(-3, 4)) * cell), min(height, (y + row + 1) * cell))
            if (area.isEmpty) null else Run(area, if (random.nextDouble() < 0.2) int(0, 5) else main, pattern, random.nextInt())
        }
    }

    private fun band() = Band(int(0, height), S(int(5, 46)), random.nextInt(), random.nextDouble() < 0.3)

    private fun area(w0: Int, w1: Int, h0: Int, h1: Int): Rect {
        val w = width * int(w0, w1) / 100 / cell * cell
        val h = height * int(h0, h1) / 100 / cell * cell
        val x = int(0, max(1, (width - w) / cell)) * cell
        val y = int(0, max(1, (height - h) / cell)) * cell
        return Rect(x, y, x + w, y + h)
    }

    /** Fixed vertical lines, plus a dense area that looks like a barcode. */
    private fun createLines(): List<Line> {
        val list = MutableList(9) { Line(1.8 + 0.4 * it, int(0, width), S(int(1, 4)), inks.random(random)) }
        var x = width * int(12, 70) / 100
        val end = x + width * int(10, 18) / 100
        while (x < end) {
            val w = S(int(1, 7))
            list += Line(5.0, x, w, inks.random(random))
            x += w + S(int(0, 8))
        }
        return list
    }

    // ---- composition: redone only when something changes

    private fun compose() {
        canvas.drawColor(0, PorterDuff.Mode.CLEAR)
        if (failed) {
            fill(Rect(0, 0, tint.first, height), 0x42D600BE)
            fill(Rect(tint.second, 0, width, height), 0x3300DC78)
            streaks()
        }
        for (p in patches) if (now >= p.born) for (r in p.runs) when (r.kind) {
            0, 1 -> scraps(r.area, r.seed)
            2 -> { fill(r.area, Color.BLACK); canvas.drawRect(r.area, patterns[r.pattern]) }
            3 -> { fill(r.area, 0x99000000.toInt()); canvas.drawRect(r.area, patterns[r.pattern]) }
            else -> canvas.drawRect(r.area, patterns[r.pattern])
        }
        if (failed || shake != 0) for (b in if (failed) bands else bands.take(1)) {
            val area = Rect(0, b.y, width, min(height, b.y + b.h))
            if (b.noisy) canvas.drawBitmap(noise, Rect(0, 0, width, area.height()), area, null) else scraps(area, b.seed)
        }
        if (failed) dots.forEachIndexed { i, d -> canvas.drawRect(d, patterns[i]) }
        for (l in lines) if (now >= l.born) fill(Rect(l.x, 0, l.x + l.w, height), l.ink)
    }

    private fun fill(area: Rect, ink: Int) {
        paint.color = ink
        canvas.drawRect(area, paint)
    }

    /** Scraps of the screen in the wrong place: pieces of different width, in the colours of the wallpaper. */
    private fun scraps(area: Rect, seed: Int) {
        val r = Random(seed)
        var x = area.left
        while (x < area.right) {
            val end = min(area.right, x + S(r.nextInt(6, 90)))
            fill(Rect(x, area.top, end, area.bottom), debris[r.nextInt(debris.size)])
            x = end
        }
    }

    /** Leaning stripes, as when the lines of a picture have the wrong length. */
    private fun streaks() {
        val r = Random(slanted.top)
        val step = S(3)
        val stripes = List(14) { Triple(r.nextInt(width), S(r.nextInt(8, 70)), debris[r.nextInt(debris.size)] and 0x00FFFFFF or (0xB0 shl 24)) }
        var y = slanted.top
        var lean = 0
        while (y < min(height, slanted.bottom)) {
            for ((x, w, ink) in stripes) {
                val left = (x + lean) % width
                fill(Rect(left, y, left + w, y + step), ink)
            }
            y += step
            lean += step * 2
        }
    }

    // ---- every frame

    override fun onSizeChanged(w: Int, h: Int, oldW: Int, oldH: Int) {
        if (w == 0 || h == 0) return
        scale = max(0.6f, max(w, h) / 1500f)
        cell = max(12, (30 * scale).roundToInt())
        sheet = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888).also { canvas = Canvas(it) }
        noise = createNoise()
        patterns = List(4) { Paint().apply { shader = BitmapShader(createTile(it), Shader.TileMode.REPEAT, Shader.TileMode.REPEAT) } }
        lines = createLines()
        patches = List(9) { Patch(if (it < 5) 3 + 0.6 * it else FIRST_BLACKOUT, patch()) }
        bands = MutableList(6) { band() }
        shuffle()
        compose()
    }

    override fun onDraw(target: Canvas) {
        val picture = sheet ?: return
        advance((SystemClock.uptimeMillis() - start) / 1000.0)
        if (black) target.drawColor(Color.BLACK)
        else {
            target.drawBitmap(picture, shake.toFloat(), 0f, null)
            // fine-grained static: always moving, but only in a thin strip
            if (failed) {
                val x = int(0, noise.width - width + 1)
                val y = int(0, noise.height - snow.height() + 1)
                target.drawBitmap(noise, Rect(x, y, x + width, y + snow.height()), snow, null)
            }
        }
        postInvalidateDelayed(80)
    }

    // ---- raw material

    private fun createNoise(): Bitmap {
        val grain = max(1, scale.roundToInt())
        val w = width / grain + 160
        val h = S(180) / grain
        val pixels = IntArray(w * h) {
            val v = random.nextInt(20, 235)
            if (random.nextInt(9) == 0) Color.rgb(v, random.nextInt(256), random.nextInt(256)) else Color.rgb(v, v, v)
        }
        val small = Bitmap.createBitmap(pixels, w, h, Bitmap.Config.ARGB_8888)
        return if (grain == 1) small else Bitmap.createScaledBitmap(small, w * grain, h * grain, false)
    }

    /** Small coloured dashes at regular intervals: the classic sign of failing video memory. */
    private fun createTile(kind: Int): Bitmap {
        val tile = Bitmap.createBitmap(cell * 2, cell, Bitmap.Config.ARGB_8888)
        val c = Canvas(tile)
        val u = cell / 8f
        val thin = max(2f, u / 2 + 1)
        fun box(ink: Int, x: Int, y: Int, w: Float, h: Float) {
            paint.color = ink
            c.drawRect((x * u).roundToInt().toFloat(), (y * u).roundToInt().toFloat(), x * u + w, y * u + h, paint)
        }
        when (kind) {
            0 -> intArrayOf(0, 8, 4, 12).forEachIndexed { n, x -> box(if (n % 2 == 0) Color.MAGENTA else Color.GREEN, x, n * 2, u * 2, thin) }
            1 -> for (x in 0 until 16 step 4) { box(Color.CYAN, x, 0, thin, u * 2); box(Color.BLACK, x + 2, 4, thin, u * 3) }
            2 -> {
                for (x in 0 until 16 step 2) box(0xAA000000.toInt(), x, 0, u, cell.toFloat())
                box(Color.YELLOW, 3, 1, u, u * 2)
                box(0xFFFF1493.toInt(), 11, 5, u, u * 2)
            }
            else -> {
                for (y in 0 until 8 step 2) for (x in y / 2 % 2 * 2 until 16 step 4) box(0x963C00C8.toInt(), x, y, u * 2, u * 2)
                box(Color.WHITE, 6, 3, u * 3, thin)
            }
        }
        return tile
    }

    private fun wallpaperInks(): IntArray {
        val list = mutableListOf(0xFFF2F2F5.toInt(), 0xFF22242C.toInt(), 0xFF9AA3B2.toInt())
        if (Build.VERSION.SDK_INT >= 27) runCatching {
            WallpaperManager.getInstance(context).getWallpaperColors(WallpaperManager.FLAG_SYSTEM)?.run {
                listOfNotNull(primaryColor, secondaryColor, tertiaryColor).forEach { list += it.toArgb(); list += it.toArgb() }
            }
        }
        if (list.size == 3) list += listOf(0xFF3B6FD1.toInt(), 0xFF8D6FD6.toInt(), 0xFF46BE96.toInt(), 0xFFF0823C.toInt())
        return list.toIntArray()
    }

    private fun int(from: Int, until: Int) = if (until <= from) from else random.nextInt(from, until)
    private fun sign() = if (random.nextBoolean()) 1 else -1
    @Suppress("FunctionName")
    private fun S(v: Int) = max(1, (v * scale).roundToInt())

    private companion object {
        const val FIRST_BLACKOUT = 6.2
    }
}
