import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../model/model_pegawai.dart';

class PageFormPegawai extends StatefulWidget {
  final Pegawai? pegawai;

  const PageFormPegawai({super.key, this.pegawai});

  @override
  State<PageFormPegawai> createState() => _PageFormPegawaiState();
}

class _PageFormPegawaiState extends State<PageFormPegawai> {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final position = TextEditingController();
  final phone = TextEditingController();
  final email = TextEditingController();
  final address = TextEditingController();
  bool loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.pegawai != null) {
      name.text = widget.pegawai!.name;
      position.text = widget.pegawai!.position;
      phone.text = widget.pegawai!.phone;
      email.text = widget.pegawai!.email;
      address.text = widget.pegawai!.address;
    }
  }

  Future<void> simpanData() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => loading = true);
    final isEdit = widget.pegawai != null;
    final url = isEdit
        ? 'http://192.168.110.5:8085/api/updateEmployees.php'
        : 'http://192.168.110.5:8085/api/addEmployees.php';

    final body = jsonEncode({
      if (isEdit) 'id': widget.pegawai!.id.toString(),
      'name': name.text,
      'position': position.text,
      'phone': phone.text,
      'email': email.text,
      'address': address.text,
    });

    try {
      final res = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      final data = jsonDecode(res.body);
      setState(() => loading = false);

      if (data['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message'] ?? "Berhasil disimpan")),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message'] ?? "Gagal menyimpan data")),
        );
      }
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Terjadi kesalahan: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.pegawai != null;
    return Scaffold(
      backgroundColor: Colors.grey.shade200, 
      appBar: AppBar(
        title: Text(
          isEdit ? "Edit Pegawai" : "Tambah Pegawai",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.grey.shade800, 
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: ListView(
            children: [
              buildTextField("Nama", name),
              buildTextField("Posisi", position),
              buildTextField("No Telepon", phone,
                  keyboard: TextInputType.phone),
              buildTextField("Email", email,
                  keyboard: TextInputType.emailAddress),
              buildTextField("Alamat", address, maxLines: 3),
              const SizedBox(height: 25),
              ElevatedButton.icon(
                onPressed: loading ? null : simpanData,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      Colors.grey.shade800, 
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.save, color: Colors.white),
                label: Text(
                  isEdit ? "Update Data" : "Simpan Data",
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildTextField(String label, TextEditingController controller,
      {TextInputType keyboard = TextInputType.text, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboard,
        validator: (val) {
          if (val == null || val.trim().isEmpty) {
            return "$label tidak boleh kosong";
          }
          return null;
        },
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.grey.shade100, 
          labelStyle: const TextStyle(color: Colors.black87),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey.shade400),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey.shade600, width: 2),
          ),
        ),
      ),
    );
  }
}
