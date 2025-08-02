class IptvModels {
  String? platformName;
  String? platformLogo;
  List<Data>? data;

  IptvModels({this.platformName, this.platformLogo, this.data});

  IptvModels.fromJson(Map<String, dynamic> json) {
    platformName = json['platform-name'];
    platformLogo = json['platform-logo'];
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add( Data.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['platform-name'] = platformName;
    data['platform-logo'] = platformLogo;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Data {
  String? isim;
  String? katagori;
  String? link;
  String? resim;
  Program? program;

  Data({this.isim, this.katagori, this.link, this.resim, this.program});

  Data.fromJson(Map<String, dynamic> json) {
    isim = json['isim'];
    katagori = json['katagori'];
    link = json['link'];
    resim = json['resim'];
    program =
        json['program'] != null ? Program.fromJson(json['program']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['isim'] = isim;
    data['katagori'] = katagori;
    data['link'] = link;
    data['resim'] = resim;
    if (this.program != null) {
      data['program'] = program!.toJson();
    }
    return data;
  }
}

class Program {
  String? programAdi;
  String? baslangic;
  String? bitis;
  String? yuzde;

  Program({this.programAdi, this.baslangic, this.bitis, this.yuzde});

  Program.fromJson(Map<String, dynamic> json) {
    programAdi = json['program_adi'];
    baslangic = json['baslangic'];
    bitis = json['bitis'];
    yuzde = json['yuzde'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['program_adi'] = programAdi;
    data['baslangic'] = baslangic;
    data['bitis'] = bitis;
    data['yuzde'] = yuzde;
    return data;
  }
}