import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../model/model_pegawai.dart';
import 'page_detail_pegawai.dart';
import 'page_form_pegawai.dart';

class PageListPegawai extends StatefulWidget {
  const PageListPegawai({super.key});

  @override
  State<PageListPegawai> createState() => _PageListPegawaiState();
}

class _PageListPegawaiState extends State<PageListPegawai> {
  List<Pegawai> pegawaiList = [];
  bool loading = true;

  final String baseUrl = 'http://192.168.110.5:8085/api/getEmployees.php';

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    setState(() => loading = true);
    try {
      final res = await http.get(Uri.parse(baseUrl));

      if (res.statusCode == 200) {
        final List<dynamic> jsonData = jsonDecode(res.body);
        final List<Pegawai> loadedData =
            jsonData.map((item) => Pegawai.fromJson(item)).toList();

        setState(() {
          pegawaiList = loadedData;
          loading = false;
        });
      } else {
        setState(() => loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Gagal memuat data dari server")),
        );
      }
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Terjadi kesalahan: $e")),
      );
    }
  }

  void navigateToForm({Pegawai? pegawai}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PageFormPegawai(pegawai: pegawai)),
    );
    if (result == true) fetchData();
  }

  void navigateToDetail(Pegawai pegawai) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PageDetailPegawai(pegawai: pegawai)),
    );
    if (result == true) fetchData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      appBar: AppBar(
        title: const Text(
          "Data Pegawai",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white, 
          ),
        ),
        backgroundColor: Colors.grey.shade800,
        iconTheme: const IconThemeData(color: Colors.white), 
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: fetchData,
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : pegawaiList.isEmpty
              ? const Center(
                  child: Text(
                    "Belum ada data pegawai",
                    style: TextStyle(
                        fontSize: 16,
                        color: Colors.black54,
                        fontWeight: FontWeight.w500),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: fetchData,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: pegawaiList.length,
                    itemBuilder: (context, index) {
                      final p = pegawaiList[index];
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeInOut,
                        child: Card(
                          color: Colors.grey.shade100,
                          elevation: 3,
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              radius: 25,
                              backgroundColor: Colors.grey.shade700,
                              child: Text(
                                p.name.isNotEmpty
                                    ? p.name[0].toUpperCase()
                                    : '?',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            title: Text(
                              p.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 17,
                                color: Colors.black87,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                "Jabatan: ${p.position}\n📞 ${p.phone}",
                                style: const TextStyle(
                                  color: Colors.black54,
                                  height: 1.3,
                                ),
                              ),
                            ),
                            trailing: PopupMenuButton<String>(
                              icon: const Icon(Icons.more_vert),
                              onSelected: (value) {
                                if (value == 'edit') {
                                  navigateToForm(pegawai: p);
                                } else if (value == 'detail') {
                                  navigateToDetail(p);
                                }
                              },
                              itemBuilder: (context) => const [
                                PopupMenuItem(
                                    value: 'edit', child: Text('Edit')),
                                PopupMenuItem(
                                    value: 'detail', child: Text('Detail')),
                              ],
                            ),
                            onTap: () => navigateToDetail(p),
                          ),
                        ),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.grey.shade800,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          "Tambah Pegawai",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white, 
          ),
        ),
        onPressed: () => navigateToForm(),
      ),
    );
  }
}
