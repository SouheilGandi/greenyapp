//this file is only compiled on web
import 'package:dio/browser.dart';
import 'package:dio/dio.dart';

void attachBrowserAdapterIfWeb(Dio dio) {
  final adapter = BrowserHttpClientAdapter()..withCredentials = true;
  dio.httpClientAdapter = adapter;
}
