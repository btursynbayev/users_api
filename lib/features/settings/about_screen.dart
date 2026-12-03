import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final mode = kReleaseMode
        ? 'release'
        : kProfileMode
        ? 'profile'
        : 'debug';
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: PackageInfo.fromPlatform(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final info = snapshot.data!;
          return ListView(
            children: [
              ListTile(
                title: const Text('Version'),
                subtitle: Text('${info.version} (${info.buildNumber})'),
              ),
              ListTile(title: const Text('Build mode'), subtitle: Text(mode)),
              ListTile(
                title: const Text('Environment'),
                subtitle: Text(Env.name),
              ),
              ListTile(title: const Text('API host'), subtitle: Text(Env.host)),
              ListTile(
                leading: const Icon(Icons.article_outlined),
                title: const Text('Open-source licenses'),
                onTap: () =>
                    showLicensePage(context: context, applicationName: 'Users'),
              ),
            ],
          );
        },
      ),
    );
  }
}
