import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Small footer closing the profile page: app name + installed version.
class ProfileFooter extends StatelessWidget {
  const ProfileFooter({super.key, this.appName = 'Gaming City'});

  final String appName;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final color = cs.onSurfaceVariant.withOpacity(0.45);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Row(
        children: [
          Text(
            appName,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (context, snapshot) {
              final version = snapshot.data?.version;
              if (version == null) return const SizedBox.shrink();
              return Text(
                'version ${version}v',
                style: TextStyle(color: color, fontSize: 11),
              );
            },
          ),
        ],
      ),
    );
  }
}
