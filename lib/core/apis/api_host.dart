import 'dart:convert';

class ApiHost {
  ApiHost({
    this.port = '8200',
    this.domain = '171.244.203.203',
    this.useHttps = false,
    //this.domain = 'localhost:5246',
    //this.domain = '192.168.10.118/QuanLyKhoApi',
  });

  String? port;
  String? domain;
  bool useHttps;
  String get login => 'login';
  String get import => 'import';
  String get list => 'list';
  String get report => 'report';
  String get product => 'sanphams';
  String get stores => 'cuahangs';
  String get store => 'cuahang';
  String get user => 'nhanviens';
  String get stock => 'kho';
  String get inventory => 'kiemke';
  String get uploadSampling => 'uploadsampling';
  String get getSamplingItems => 'listsampling';
  String get deleteSamplingItem => 'deletesampling';
  String get reportStock => 'reportstock';

  String get fullHost => '${useHttps ? 'https' : 'http'}://$domain:$port/api';

  Map<String, dynamic> toMap() {
    final result = <String, dynamic>{};

    if (port != null) {
      result.addAll({'apiPort': port});
    }
    if (domain != null) {
      result.addAll({'apiBaseUrl': domain});
    }
    result.addAll({'useHttps': useHttps});

    return result;
  }

  factory ApiHost.fromMap(Map<String, dynamic> map) {
    return ApiHost(
      port: map['apiPort'],
      domain: map['apiBaseUrl'],
      useHttps: map['useHttps'],
    );
  }

  String toJson() => json.encode(toMap());

  factory ApiHost.fromJson(String source) =>
      ApiHost.fromMap(json.decode(source));

  @override
  String toString() =>
      'ApiHost(port: $port, domain: $domain, useHttps: $useHttps)';
}
