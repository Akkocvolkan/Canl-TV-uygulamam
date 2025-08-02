import 'package:flutter/material.dart';
import 'package:flutter_second_project/IPTV4/models/ıptv_models.dart';
import 'package:flutter_second_project/IPTV4/screens/Video_payer_screens.dart';
import 'package:flutter_second_project/IPTV4/services/IPTV4_services.dart';

class KullaniciPanelv extends StatefulWidget {
  @override
  State<KullaniciPanelv> createState() => _KullaniciPanelvState();
}

class _KullaniciPanelvState extends State<KullaniciPanelv> with TickerProviderStateMixin {
  final Iptv4Services services = Iptv4Services();
  late TabController _tabController;
  List<String> kategoriler = [];
  bool yukleniyor = true;

  Set<String> favoriKanalIsimleri = {}; // Favoriler burada tutulur
  Map<String, Future<List<Data>>> kategoriFutureCache = {}; // Future önbelleği

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  void _loadCategories() async {
    kategoriler = await services.getCategories();
    _tabController = TabController(length: kategoriler.length, vsync: this);

    for (var kategori in kategoriler) {
      kategoriFutureCache[kategori] = services.getChannelsByCategory(kategori);
    }

    setState(() {
      yukleniyor = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (yukleniyor) {
      return Scaffold(
        appBar: AppBar(
          title: Text('deneme'),
          centerTitle: true,
          backgroundColor: Color(0xFF1A192D),
        ),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'deneme',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Colors.orange,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: kategoriler.map((kategori) => Tab(text: kategori)).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: kategoriler.map((kategori) {
          return FutureBuilder<List<Data>>(
            future: kategoriFutureCache[kategori],
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Bir Hata Oluştu: ${snapshot.error}'));
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Center(child: Text('Henüz herhangi bir veri yok'));
              }

              final kanalListesi = snapshot.data!;

              return ListView.builder(
                itemCount: kanalListesi.length,
                itemBuilder: (context, index) {
                  final kanal = kanalListesi[index];
                  final isim = kanal.isim ?? 'İsim Bulunamadı';
                  final isFavori = favoriKanalIsimleri.contains(isim);

                  

                  return InkWell(
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_)=>
                      VideoPlayerScreen(
                        kanalAdi:isim,videoUrl:kanal.link! 
                      )
                      ));
                    },
                    child: Card(
                      color: Color(0xFF2D2C3C),
                      margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: Text(
                                isim,
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                            Expanded(
                              flex: 4,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isim,
                                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                                  ),
                                  SizedBox(height: 5),
                                  Text(
                                    kanal.program?.programAdi ?? 'Program Adı Bulunamadı',
                                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.blueGrey),
                                  ),
                                  SizedBox(height: 5),
                                  Row(
                                    children: [
                                      Text(
                                        kanal.program?.baslangic ?? 'Başlangıç Zamanı Bulunamadı',
                                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.green),
                                      ),
                                      Text('-',style: TextStyle(fontSize: 15),),
                                      Text(kanal.program?.bitis ??'Bitiş Zamanı Bulunamadı',style: TextStyle(fontSize: 15,fontWeight: FontWeight.bold,color: Colors.green),)
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                setState(() {
                                  if (isFavori) {
                                    favoriKanalIsimleri.remove(isim);
                                  } else {
                                    favoriKanalIsimleri.add(isim);
                                  }
                                });
                              },
                              icon: Icon(
                                isFavori ? Icons.favorite : Icons.favorite_border,
                                color: isFavori ? Colors.red : Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          );
        }).toList(),
      ),
    );
  }
}

