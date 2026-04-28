import 'package:flutter/material.dart';

/// Pure drawer widget for compact layout.
///
/// Contains an account section (sign-in button or user email + sign-out)
/// and a Download Settings tile. Takes callbacks and emits events — no auth
/// or routing imports.
class AppDrawer extends StatelessWidget {
  final bool isAuthenticated;
  final String? userEmail;
  final VoidCallback onLoginTapped;
  final VoidCallback onLogoutTapped;
  final VoidCallback onDownloadSettingsTapped;

  const AppDrawer({
    super.key,
    required this.isAuthenticated,
    this.userEmail,
    required this.onLoginTapped,
    required this.onLogoutTapped,
    required this.onDownloadSettingsTapped,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DrawerHeader(
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Icon(
                isAuthenticated ? Icons.account_circle : Icons.account_circle_outlined,
                size: 48,
                color: theme.colorScheme.onPrimaryContainer,
              ),
              const SizedBox(height: 8),
              if (isAuthenticated && userEmail != null)
                Text(
                  userEmail!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                )
              else
                Text(
                  'Not signed in',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer
                        .withValues(alpha: 0.7),
                  ),
                ),
            ],
          ),
        ),
        if (isAuthenticated)
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: onLogoutTapped,
          )
        else
          ListTile(
            leading: const Icon(Icons.login),
            title: const Text('Sign in'),
            onTap: onLoginTapped,
          ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.download_outlined),
          title: const Text('Download Settings'),
          onTap: onDownloadSettingsTapped,
        ),
      ],
    );
  }
}
