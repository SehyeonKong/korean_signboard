package com.sehyeonkong.ganpan

import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // 콘텐츠 팩 데이터 절약(FR-CONTENT-05): 지금 연결이 Wi-Fi인지 모바일 데이터인지
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "ganpan/network").setMethodCallHandler { call, result ->
            if (call.method != "kind") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val cm = getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
            val caps = cm.getNetworkCapabilities(cm.activeNetwork)
            result.success(
                when {
                    caps == null -> "none"
                    caps.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) ||
                        caps.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET) -> "wifi"
                    caps.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) -> "cellular"
                    else -> "wifi"
                }
            )
        }
        // 정책 페이지·사진 원본 링크를 기기 브라우저로(https만)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "ganpan/system").setMethodCallHandler { call, result ->
            val url = call.argument<String>("url")
            if (call.method != "openUrl" || url == null || !url.startsWith("https://")) {
                result.success(false)
                return@setMethodCallHandler
            }
            try {
                startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url)))
                result.success(true)
            } catch (e: ActivityNotFoundException) {
                result.success(false)
            }
        }
    }
}
