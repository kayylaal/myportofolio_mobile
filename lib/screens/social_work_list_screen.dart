import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/social_work.dart';
import 'package:myportofolio_mobile/screens/social_work_detail_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class SocialWorkListScreen extends StatefulWidget {
  const SocialWorkListScreen({super.key});

  @override
  State<SocialWorkListScreen> createState() => _SocialWorkListScreenState();
}

class _SocialWorkListScreenState extends State<SocialWorkListScreen> {
  late Future<List<SocialWork>> _socialWorksFuture;

  @override
  void initState() {
    super.initState();
    _socialWorksFuture = context.read<ApiClient>().getSocialWorks();
  }

  Future<void> _reload() async {
    final future = context.read<ApiClient>().getSocialWorks();
    setState(() => _socialWorksFuture = future);
    await future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Social Works')),
      drawer: const LeftDrawer(),
      body: FutureBuilder<List<SocialWork>>(
        future: _socialWorksFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Gagal memuat Social Work: ${snapshot.error}'),
                  ElevatedButton(
                    onPressed: _reload,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final items = snapshot.data ?? const <SocialWork>[];
          if (items.isEmpty) {
            return RefreshIndicator(
              onRefresh: _reload,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 240),
                  Center(child: Text('No social works found.')),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return Card(
                  child: ListTile(
                    title: Text(item.title),
                    subtitle: Text(
                      '${item.year ?? "Tahun tidak tersedia"}\n'
                      '${item.description}',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    isThreeLine: true,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            SocialWorkDetailScreen(socialWork: item),
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
