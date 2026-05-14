// lib/config.dart — 全局配置
class AppConfig {
  // 服务器地址
  static const String baseUrl  = 'http://101.35.43.44:5678';
  static const String socketUrl = 'http://101.35.43.44:5678';

  // 腾讯地图 API Key（前往 https://lbs.qq.com 申请）
  static const String tencentMapKey = 'LHOBZ-VLNLB-Y5ZUF-NBTUK-DYVCF-QFFDM';

  // 位置上报间隔（秒）
  static const int locationUpdateInterval = 10;
}
