package com.snapquote.snapquote

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.print.PrintAttributes
import android.print.PrintManager
import android.speech.RecognizerIntent
import android.webkit.WebResourceRequest
import android.webkit.WebView
import android.webkit.WebViewClient
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.Locale

class MainActivity : FlutterActivity() {
    private val channelName = "com.snapquote/native"
    private val speechRequestCode = 4021
    private var pendingSpeechResult: MethodChannel.Result? = null
    private var printWebView: WebView? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "saveState" -> {
                        val json = call.argument<String>("json") ?: "{}"
                        try {
                            val file = File(filesDir, "snapquote_state.json")
                            file.writeText(json, Charsets.UTF_8)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("SAVE_ERROR", e.message, null)
                        }
                    }

                    "loadState" -> {
                        try {
                            val file = File(filesDir, "snapquote_state.json")
                            if (file.exists()) {
                                result.success(file.readText(Charsets.UTF_8))
                            } else {
                                result.success(null)
                            }
                        } catch (e: Exception) {
                            result.error("LOAD_ERROR", e.message, null)
                        }
                    }

                    "shareText" -> {
                        val text = call.argument<String>("text") ?: ""
                        val subject = call.argument<String>("subject") ?: "SnapQuote Document"
                        try {
                            val intent = Intent(Intent.ACTION_SEND).apply {
                                type = "text/plain"
                                putExtra(Intent.EXTRA_SUBJECT, subject)
                                putExtra(Intent.EXTRA_TEXT, text)
                            }
                            startActivity(Intent.createChooser(intent, "Share via"))
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("SHARE_ERROR", e.message, null)
                        }
                    }

                    "openUrl" -> {
                        val url = call.argument<String>("url") ?: ""
                        try {
                            val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url))
                            startActivity(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("URL_ERROR", e.message, null)
                        }
                    }

                    "printHtml" -> {
                        val html = call.argument<String>("html") ?: ""
                        val jobName = call.argument<String>("jobName") ?: "SnapQuote-Document"
                        runOnUiThread {
                            try {
                                val webView = WebView(this)
                                webView.webViewClient = object : WebViewClient() {
                                    override fun shouldOverrideUrlLoading(
                                        view: WebView,
                                        request: WebResourceRequest
                                    ): Boolean = false

                                    override fun onPageFinished(view: WebView, url: String) {
                                        val printManager =
                                            getSystemService(Context.PRINT_SERVICE) as PrintManager
                                        val printAdapter =
                                            view.createPrintDocumentAdapter(jobName)
                                        printManager.print(
                                            jobName,
                                            printAdapter,
                                            PrintAttributes.Builder().build()
                                        )
                                        printWebView = null
                                    }
                                }
                                webView.loadDataWithBaseURL(
                                    null,
                                    html,
                                    "text/HTML",
                                    "UTF-8",
                                    null
                                )
                                printWebView = webView
                                result.success(true)
                            } catch (e: Exception) {
                                result.error("PRINT_ERROR", e.message, null)
                            }
                        }
                    }

                    "startVoice" -> {
                        if (pendingSpeechResult != null) {
                            result.error("BUSY", "Speech recognition already active", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
                                putExtra(
                                    RecognizerIntent.EXTRA_LANGUAGE_MODEL,
                                    RecognizerIntent.LANGUAGE_MODEL_FREE_FORM
                                )
                                putExtra(RecognizerIntent.EXTRA_LANGUAGE, Locale.getDefault())
                                putExtra(
                                    RecognizerIntent.EXTRA_PROMPT,
                                    "Speak quote, e.g. 'Quote AC clean 180 for Rahul'"
                                )
                            }
                            pendingSpeechResult = result
                            @Suppress("DEPRECATION")
                            startActivityForResult(intent, speechRequestCode)
                        } catch (e: Exception) {
                            pendingSpeechResult = null
                            result.error("SPEECH_UNAVAILABLE", e.message, null)
                        }
                    }

                    else -> result.notImplemented()
                }
            }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == speechRequestCode) {
            val callback = pendingSpeechResult
            pendingSpeechResult = null
            if (callback == null) return
            if (resultCode == Activity.RESULT_OK && data != null) {
                val matches = data.getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS)
                callback.success(matches?.firstOrNull() ?: "")
            } else {
                callback.success("")
            }
        }
    }
}
