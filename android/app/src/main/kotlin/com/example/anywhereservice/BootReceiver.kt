// package com.lilno.heartbeat

// import android.content.BroadcastReceiver
// import android.content.Context
// import android.content.Intent
// import android.util.Log
// import io.flutter.embedding.android.FlutterActivity
// import io.flutter.embedding.engine.FlutterEngine
// import io.flutter.plugin.common.MethodChannel

// class BootReceiver : BroadcastReceiver() {

//     private val CHANNEL = "com.lilno.heartbeat/start_service"

//     override fun onReceive(context: Context, intent: Intent) {
//         // Check if the broadcast is BOOT_COMPLETED
//         if (intent.action == Intent.ACTION_BOOT_COMPLETED) {
//             Log.d("BootReceiver", "Device boot completed.")
            
//             // Ensure Flutter engine is initialized
//             val flutterEngine = FlutterEngine(context).apply {
//                 // Initialize the Flutter engine
//                 this.navigationChannel // You can add channels or configure here if needed
//             }
            
//             // Start the Flutter activity (MainActivity) after boot
//             val startActivityIntent = Intent(context, FlutterActivity::class.java).apply {
//                 addFlags(Intent.FLAG_ACTIVITY_NEW_TASK) // Launch activity in new task
//             }
            
//             // Start the activity
//             context.startActivity(startActivityIntent)
//              context.startActivity(startActivityIntent)
//         }
//     }
// }

package com.lilno.heartbeat

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor

class BootReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED) {
            Log.d("BootReceiver", "Device boot completed.")

            // Start the foreground service
            val serviceIntent = Intent(context, DownloadParamService::class.java)
            context.startForegroundService(serviceIntent)

            // Initialize FlutterEngine (optional, only if needed for background work)
            val flutterEngine = FlutterEngine(context).apply {
                dartExecutor.executeDartEntrypoint(
                    DartExecutor.DartEntrypoint.createDefault()
                )
            }

            // Perform any other background initialization tasks here
        }
    }
}
