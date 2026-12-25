package np.com.abhisheksharma.qr_stamp

import android.graphics.Rect
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "qr_stamp/edge_gestures")
            .setMethodCallHandler { call, result ->
                if (call.method == "reserve") {
                    reserve(call.arguments<List<Int>>().orEmpty())
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }

    /**
     * Keeps swipes that start in this area (left, top, right, bottom) from going back, so that
     * sliders can be dragged from the edge of the screen. An empty list gives the area up.
     */
    private fun reserve(area: List<Int>) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return
        window.decorView.systemGestureExclusionRects =
            if (area.size == 4) listOf(Rect(area[0], area[1], area[2], area[3])) else emptyList()
    }
}
