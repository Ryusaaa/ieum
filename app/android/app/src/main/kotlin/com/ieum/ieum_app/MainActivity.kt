package com.ieum.ieum_app

import android.os.Build
import android.os.Bundle
import android.view.Display
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
  override fun onCreate(savedInstanceState: Bundle?) {
    super.onCreate(savedInstanceState)
    requestHighestRefreshRate()
  }

  private fun requestHighestRefreshRate() {
    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) {
      return
    }
    val activeDisplay: Display? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
      display
    } else {
      @Suppress("DEPRECATION")
      windowManager.defaultDisplay
    }
    val currentDisplay = activeDisplay ?: return
    val currentMode = currentDisplay.mode
    val bestMode = currentDisplay.supportedModes
      .filter {
        it.physicalWidth == currentMode.physicalWidth &&
          it.physicalHeight == currentMode.physicalHeight
      }
      .maxByOrNull { it.refreshRate }
      ?: return
    if (bestMode.modeId != currentMode.modeId) {
      val params = window.attributes
      params.preferredDisplayModeId = bestMode.modeId
      window.attributes = params
    }
  }
}
