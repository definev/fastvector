package dev.fastvector.fastsvg_onscreen_bench

import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        // Ensure Android FUSE creates external files dir owned by this app's UID.
        getExternalFilesDir(null)?.mkdirs()
    }
}
