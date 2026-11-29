import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/config.dart';
import 'package:myportofolio_mobile/models/social_work.dart';

class SocialWorkDetailScreen extends StatelessWidget {
  const SocialWorkDetailScreen({required this.socialWork, super.key});

  final SocialWork socialWork;

  @override
  Widget build(BuildContext context) {
    final photo = socialWork.photo?.trim();
    final photoUrl = photo == null || photo.isEmpty
        ? null
        : (Uri.tryParse(photo)?.hasScheme ?? false)
        ? photo
        : Uri.parse(apiBaseUrl).resolve(photo).toString();

    return Scaffold(
      appBar: AppBar(title: Text(socialWork.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (photoUrl != null)
            Image.network(
              photoUrl,
              height: 220,
              fit: BoxFit.cover,
              webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
            ),
          Text('ID: ${socialWork.id ?? "-"}'),
          Text(socialWork.title, style: Theme.of(context).textTheme.titleLarge),
          Text(socialWork.description),
          Text('Tahun: ${socialWork.year ?? "-"}'),
          Text('Star count: ${socialWork.starCount}'),
          Text('Starred: ${socialWork.isStarred ? "Ya" : "Tidak"}'),
          Text('Starred by: ${socialWork.starredByNames}'),
          if (photo != null && photo.isNotEmpty) Text('Photo URL: $photo'),
        ],
      ),
    );
  }
}
