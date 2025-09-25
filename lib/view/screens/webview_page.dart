import 'package:flutter/material.dart';
import 'package:invite_app/view/dialogs/message_dialog.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:get/get.dart' as getx;

class WebViewScreen extends StatefulWidget {
  final String url;

  const WebViewScreen(this.url);

  @override
  _WebViewScreenState createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  late final WebViewController _controller;
  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            // Update loading bar.
            print("WebView is loading (progress : $progress%)");
          },
          onPageStarted: (String url) {
            // if(url.contains('successPayment')){
            //   print('success $url');
            //   Navigator.of(context).pop(true);
            // }
            // else   if(url.contains('failPayment')){
            //   Navigator.of(context).pop(false);
            //
            //   print('fail $url');
            // }
            print('Page started loading: $url');
          },
          onPageFinished: (String url) {},
          onHttpError: (HttpResponseError error) {
            //TODO: Remove in Production
            getx.Get.dialog(
              MessageDialog(
                message: 'Payment HttpResponseError: $error',
              ),
            );
          },
          onWebResourceError: (WebResourceError error) {
            //TODO: Remove in Production
            getx.Get.dialog(
              MessageDialog(
                message: 'Payment WebResourceError: $error',
              ),
            );
          },
          onNavigationRequest: (NavigationRequest request) {
            print('onNavigationRequest ${request.url}');

            if (request.url.contains('successPayment')) {
              Navigator.of(context).pop(true);
            } else if (request.url.contains('failedPayment')) {
              Navigator.of(context).pop(false);
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return WebViewWidget(
      controller: _controller,
    );
  }
}
