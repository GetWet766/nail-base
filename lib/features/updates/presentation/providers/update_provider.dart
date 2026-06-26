import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import '../../../../core/database/database_provider.dart';
import '../../domain/update_model.dart';

class UpdateNotifier extends StateNotifier<AsyncValue<AppUpdateInfo?>> {
  final Ref ref;

  UpdateNotifier(this.ref) : super(const AsyncValue.data(null));

  Future<void> checkForUpdates({bool silent = false}) async {
    if (!silent) {
      state = const AsyncValue.loading();
    }

    try {
      final hive = ref.read(hiveServiceProvider);
      // Clean the repo input in case the user types the full URL instead of "owner/repo"
      String repoConfig = hive.getGithubRepoUrl().trim();
      if (repoConfig.startsWith('http://') || repoConfig.startsWith('https://')) {
        final uri = Uri.tryParse(repoConfig);
        if (uri != null && uri.pathSegments.length >= 2) {
          repoConfig = '${uri.pathSegments[0]}/${uri.pathSegments[1]}';
        }
      }

      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;

      final url = Uri.parse('https://api.github.com/repos/$repoConfig/releases/latest');
      final response = await http.get(url, headers: {
        'Accept': 'application/vnd.github.v3+json',
      });

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final latestVersion = data['tag_name'] as String;
        final releaseNotes = data['body'] as String? ?? '';
        final htmlUrl = data['html_url'] as String;

        // Find direct download url if there's any apk or dmg in assets
        String? downloadUrl;
        final assets = data['assets'] as List<dynamic>?;
        if (assets != null && assets.isNotEmpty) {
          // Look for .apk or .dmg or .zip files
          final downloadAsset = assets.firstWhere(
            (a) {
              final name = (a['name'] as String).toLowerCase();
              return name.endsWith('.apk') ||
                  name.endsWith('.dmg') ||
                  name.endsWith('.zip');
            },
            orElse: () => null,
          );
          if (downloadAsset != null) {
            downloadUrl = downloadAsset['browser_download_url'] as String;
          }
        }

        final hasUpdate = _isNewerVersion(currentVersion, latestVersion);

        state = AsyncValue.data(AppUpdateInfo(
          currentVersion: currentVersion,
          latestVersion: latestVersion,
          releaseNotes: releaseNotes,
          htmlUrl: htmlUrl,
          downloadUrl: downloadUrl,
          hasUpdate: hasUpdate,
        ));
      } else {
        throw Exception('API returned status code ${response.statusCode}');
      }
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  bool _isNewerVersion(String currentVersion, String latestVersion) {
    String cleanCurrent = currentVersion.startsWith('v') ? currentVersion.substring(1) : currentVersion;
    String cleanLatest = latestVersion.startsWith('v') ? latestVersion.substring(1) : latestVersion;

    cleanCurrent = cleanCurrent.split('+')[0];
    cleanLatest = cleanLatest.split('+')[0];

    List<int> currentParts = cleanCurrent.split('.').map((s) => int.tryParse(s) ?? 0).toList();
    List<int> latestParts = cleanLatest.split('.').map((s) => int.tryParse(s) ?? 0).toList();

    while (currentParts.length < 3) {
      currentParts.add(0);
    }
    while (latestParts.length < 3) {
      latestParts.add(0);
    }

    for (int i = 0; i < 3; i++) {
      if (latestParts[i] > currentParts[i]) return true;
      if (latestParts[i] < currentParts[i]) return false;
    }
    return false;
  }
}

final updateProvider = StateNotifierProvider<UpdateNotifier, AsyncValue<AppUpdateInfo?>>((ref) {
  return UpdateNotifier(ref);
});
