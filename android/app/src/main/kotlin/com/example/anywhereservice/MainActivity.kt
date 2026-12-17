package com.lilno.heartbeat

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {


}


// package com.lilno.heartbeat

// import android.content.Intent
// import io.flutter.embedding.android.FlutterActivity
// import io.flutter.embedding.engine.FlutterEngine
// import io.flutter.plugin.common.MethodChannel

// class MainActivity : FlutterActivity() {

//     companion object {
//         private const val CHANNEL = "foreground"
//     }

//     override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
//         super.configureFlutterEngine(flutterEngine)
//         MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
//             when (call.method) {
//                 "launchApp" -> {
//                     launchApp()
//                     result.success(null)
//                 }
//                 else -> {
//                     result.notImplemented()
//                 }
//             }
//         }
//     }

//     private fun launchApp() {
//         val intent = packageManager.getLaunchIntentForPackage(packageName)
//         intent?.let {
//             it.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
//             startActivity(it)
//         }
//     }
// }
