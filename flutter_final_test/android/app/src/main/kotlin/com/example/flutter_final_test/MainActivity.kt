package com.example.flutter_final_test

import io.flutter.embedding.android.FlutterActivity
import android.os.Bundle
import android.webkit.WebView
import android.webkit.WebViewClient
import io.flutter.embedding.android.FlutterActivity

class MainActivity: FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val myWebView = WebView(this)
        myWebView.webViewClient = WebViewClient()
        myWebView.loadUrl("https://www.example.com")
        setContentView(myWebView)
    }
}
