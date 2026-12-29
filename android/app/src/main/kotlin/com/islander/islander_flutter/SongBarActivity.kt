package com.islander.islander_flutter

import android.app.Activity
import android.net.Uri
import android.os.Bundle
import android.view.Gravity
import android.view.ViewGroup
import android.webkit.*
import android.widget.Button
import android.widget.FrameLayout
import android.widget.ProgressBar

// The activity owns orientation and Back. Never traverse WebView history on Back.
class SongBarActivity : Activity() {
    private val entry = "https://islander.top/#/bar"
    private var game: WebView? = null

    override fun onCreate(state: Bundle?) {
        super.onCreate(state)
        val web = try { WebView(this) } catch (_: RuntimeException) {
            finish()
            return
        }
        game = web
        setResult(RESULT_OK)
        val root = FrameLayout(this)
        root.fitsSystemWindows = true
        root.addView(web)
        val loading = ProgressBar(this)
        val retry = Button(this).apply {
            text = "海浪之歌加载失败，点击重试"
            setOnClickListener { web.loadUrl(entry) }
            visibility = Button.GONE
        }
        for (view in listOf(loading, retry)) {
            root.addView(view, FrameLayout.LayoutParams(-2, -2, Gravity.CENTER))
        }
        setContentView(root)
        web.settings.apply {
            javaScriptEnabled = true
            domStorageEnabled = true
            allowFileAccess = false
            allowContentAccess = false
            mixedContentMode = WebSettings.MIXED_CONTENT_NEVER_ALLOW
        }
        web.webChromeClient = WebChromeClient()
        web.webViewClient = object : WebViewClient() {
            private fun trusted(uri: Uri) = uri.scheme == "https" && uri.host == "islander.top" &&
                uri.port in listOf(-1, 443) && uri.userInfo == null

            override fun shouldOverrideUrlLoading(view: WebView, request: WebResourceRequest) =
                request.isForMainFrame && !trusted(request.url)

            override fun doUpdateVisitedHistory(view: WebView, url: String, reload: Boolean) {
                val uri = Uri.parse(url)
                if (trusted(uri) && uri.fragment?.startsWith("/plate/") == true) finish()
            }

            override fun onPageStarted(view: WebView, url: String, icon: android.graphics.Bitmap?) {
                retry.visibility = Button.GONE
                loading.visibility = ProgressBar.VISIBLE
            }

            override fun onPageFinished(view: WebView, url: String) {
                loading.visibility = ProgressBar.GONE
            }

            private fun failed() {
                loading.visibility = ProgressBar.GONE
                retry.visibility = Button.VISIBLE
            }

            override fun onReceivedError(view: WebView, request: WebResourceRequest, error: WebResourceError) {
                if (request.isForMainFrame) failed()
            }

            override fun onReceivedHttpError(view: WebView, request: WebResourceRequest, response: WebResourceResponse) {
                if (request.isForMainFrame) failed()
            }
        }
        web.loadUrl(entry)
    }

    override fun onPause() {
        game?.onPause()
        super.onPause()
    }

    override fun onResume() {
        super.onResume()
        game?.onResume()
    }

    override fun onDestroy() {
        game?.let {
            (it.parent as? ViewGroup)?.removeView(it)
            it.destroy()
        }
        game = null
        super.onDestroy()
    }
}
