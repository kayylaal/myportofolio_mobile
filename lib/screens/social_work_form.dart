import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:myportofolio_mobile/models/social_work.dart';
import 'package:myportofolio_mobile/screens/social_work_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:provider/provider.dart';

class SocialWorkFormPage extends StatefulWidget {
  const SocialWorkFormPage({super.key});

  @override
  State<SocialWorkFormPage> createState() => _SocialWorkFormPageState();
}

class _SocialWorkFormPageState extends State<SocialWorkFormPage> {
  final _formKey = GlobalKey<FormState>();

  String _title = "";
  String _description = "";
  String _photo = "";
  String _year = "";
  bool _isSubmitting = false;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final allowed = await ensureLoggedIn(context);
    if (!mounted || !allowed) return;

    final token = context.read<AuthState>().token;
    if (token == null) return;

    setState(() => _isSubmitting = true);

    try {
      final yearText = _year.trim();
      final socialWork = SocialWork(
        title: _title.trim(),
        description: _description.trim(),
        photo: _photo.trim().isEmpty ? null : _photo.trim(),
        year: yearText.isEmpty ? null : int.parse(yearText),
      );

      await context.read<ApiClient>().createSocialWork(
        socialWork,
        token: token,
      );

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Social Work berhasil ditambahkan!'),
          content: const Text('Entri sudah tersimpan di backend.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('OK'),
            ),
          ],
        ),
      );

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(builder: (_) => const SocialWorkListScreen()),
      );
    } on ApiException catch (error) {
      if (!mounted) return;

      if (error.statusCode == 401) {
        await context.read<AuthState>().logout();
        if (!mounted) return;

        final loggedIn = await ensureLoggedIn(context);
        if (!mounted || !loggedIn) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Login ulang berhasil. Tekan Simpan lagi.'),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Gagal menyimpan Social Work (${error.statusCode}). '
              'Pastikan akunmu punya izin membuat entri.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Center(child: Text('Add Social Work Form')),
        backgroundColor: const Color(0xFF060201),
        foregroundColor: const Color(0xFFFFF8ED),
      ),
      drawer: const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // === Social Work Name ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  maxLength: 255,
                  decoration: InputDecoration(
                    hintText: "Nama Social Work",
                    labelText: "Nama Social Work",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (String? value) {
                    setState(() {
                      _title = value!;
                    });
                  },
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Nama social work tidak boleh kosong!";
                    }
                    if (value.length > 255) {
                      return "Nama Social Work maksimal 255 karakter.";
                    }
                    return null;
                  },
                ),
              ),
              // === Description ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  maxLines: 5,
                  decoration: InputDecoration(
                    hintText: "Deskripsi Social Work",
                    labelText: "Deskripsi Social Work",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (String? value) {
                    setState(() {
                      _description = value!;
                    });
                  },
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Deskripsi social work tidak boleh kosong!";
                    }
                    return null;
                  },
                ),
              ),
              // === Photo ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  keyboardType: TextInputType.url,
                  decoration: InputDecoration(
                    hintText: "URL foto (opsional)",
                    labelText: "Tautan Foto",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (String? value) {
                    setState(() {
                      _photo = value ?? "";
                    });
                  },
                  validator: (String? value) {
                    final photo = value?.trim() ?? "";
                    if (photo.isEmpty) return null;

                    final uri = Uri.tryParse(photo);
                    if (uri == null ||
                        !uri.hasScheme ||
                        (uri.scheme != "http" && uri.scheme != "https") ||
                        uri.host.isEmpty) {
                      return "Masukkan URL foto yang valid (http/https)!";
                    }
                    return null;
                  },
                ),
              ),
              // === Tahun ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: "Tahun Social Work (opsional)",
                    labelText: "Tahun",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (String? value) {
                    setState(() {
                      _year = value ?? "";
                    });
                  },
                  validator: (String? value) {
                    final yearText = value?.trim() ?? "";
                    if (yearText.isEmpty) return null;

                    final year = int.tryParse(yearText);
                    if (year == null ||
                        year < 1900 ||
                        year > DateTime.now().year) {
                      return "Masukkan tahun antara 1900 dan ${DateTime.now().year}!";
                    }
                    return null;
                  },
                ),
              ),
              // === Tombol Simpan ===
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ElevatedButton(
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.all(
                        const Color(0xFFE5CCD2),
                      ),
                    ),
                    onPressed: _isSubmitting ? null : _submit,
                    child: _isSubmitting
                        ? const CircularProgressIndicator()
                        : const Text(
                            'Simpan',
                            style: TextStyle(color: Color(0xFF060201)),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
