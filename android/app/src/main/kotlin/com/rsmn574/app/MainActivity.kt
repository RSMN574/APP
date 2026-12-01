package com.rsmn574.app

import android.content.Intent
import android.os.Bundle
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val TAG = "TaiwanPassLifecycle"
        private const val RESTART_CHANNEL = "com.rsmn574.app/app_restart"
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        Log.i(TAG, "activity_onCreate restored=${savedInstanceState != null}")
    }

    override fun onStart() {
        super.onStart()
        Log.i(TAG, "activity_onStart")
    }

    override fun onResume() {
        super.onResume()
        Log.i(TAG, "activity_onResume")
    }

    override fun onPause() {
        Log.i(TAG, "activity_onPause")
        super.onPause()
    }

    override fun onStop() {
        Log.i(TAG, "activity_onStop")
        super.onStop()
    }

    override fun onDestroy() {
        Log.i(TAG, "activity_onDestroy")
        super.onDestroy()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        Log.i(TAG, "flutter_engine_attached hash=${flutterEngine.hashCode()}")
        // 熱更新（Shorebird）修補只在新程序載入：重新開啟主畫面後結束目前程序。
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, RESTART_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method != "restart") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val launch = packageManager.getLaunchIntentForPackage(packageName)
                if (launch == null) {
                    result.error("NO_LAUNCH_INTENT", "launch intent unavailable", null)
                    return@setMethodCallHandler
                }
                Log.i(TAG, "app_restart requested")
                result.success(null)
                launch.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK)
                startActivity(launch)
                finishAffinity()
                Runtime.getRuntime().exit(0)
            }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        Log.i(TAG, "flutter_engine_detached hash=${flutterEngine.hashCode()}")
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
