import 'dart:convert';

import 'package:flutter_second_project/IPTV4/models/%C4%B1ptv_models.dart';
import 'package:http/http.dart'as http;
 
class Iptv4Services {
  Future<List<IptvModels>>getIptvList()async{
    final response=await http.get(Uri.parse('https://fugh.site/kablo-web/liste.php'));
    if(response.statusCode==200){
      final jsonResponse=jsonDecode(response.body);
      List<dynamic> iptvList=jsonResponse['data'];
      return iptvList.map((data)=>IptvModels.fromJson(data)).toList();
    }else{
      throw Exception(('IPTV verileri alınamadı! Hata: ${response.statusCode}'));
    }
  }

  Future<List<String>>getCategories()async{
    final response=await http.get(Uri.parse('https://fugh.site/kablo-web/liste.php'));
    if(response.statusCode==200){
      final jsonResponse=jsonDecode(response.body);
      final List<dynamic>dataList=jsonResponse['data'];
      final allCategories=dataList.map((item)=>item['kategori']as String).toList();
      final unique=allCategories.toSet().toList();
      return unique;
    }else{
      throw Exception('Kategoriler Alınamdı hata ${response.statusCode}');
    }
  }

  Future<List<Data>>getChannelsByCategory(String category)async{
    final response=await http.get(Uri.parse('https://fugh.site/kablo-web/liste.php'));
    if(response.statusCode==200){
      final jsonResponse=jsonDecode(response.body);
      List<dynamic>channellsJson=jsonResponse['data'];
      return channellsJson.where((channel)=>channel['kategori']==category).
      map((channel)=>Data.fromJson(channel)).toList();
    }else{
      throw Exception('Kategoriye göre filtreleme işlemi başarısız oldu Hata: ${response.statusCode}');
    }

  }

  
}