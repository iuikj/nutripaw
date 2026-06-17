package com.nutripaw.app;

import android.os.Bundle;
import android.view.View;
import android.webkit.WebView;

import com.getcapacitor.BridgeActivity;

public class MainActivity extends BridgeActivity {

    @Override
    public void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        WebView webView = this.bridge.getWebView();
        if (webView != null) {
            // 隐藏原生竖向/横向滚动条（CSS 管不到这一层）
            webView.setVerticalScrollBarEnabled(false);
            webView.setHorizontalScrollBarEnabled(false);
            // 关闭顶/底过度滚动的蓝色发光圈，去掉"网页感"
            webView.setOverScrollMode(View.OVER_SCROLL_NEVER);
        }
    }
}
