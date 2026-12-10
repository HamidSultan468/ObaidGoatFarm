import 'package:flutter/material.dart';

import '../../../../core/backup/backup_destinations.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/chawli_theme.dart';

/// The name of a destination type in the app's language. Types the app does not know yet show the server's English name.
String backupProviderName(AppLocalizations l, String id, [BackupProviderInfo? info]) => switch (id) {
  'GOOGLE_DRIVE' => l.bdPGoogleDrive,
  'DROPBOX' => l.bdPDropbox,
  'ONEDRIVE' => l.bdPOneDrive,
  'S3' => l.bdPS3,
  'WEBDAV' => l.bdPWebdav,
  'FTP' => l.bdPFtp,
  'SFTP' => l.bdPSftp,
  'SMB' => l.bdPSmb,
  'LOCAL_FOLDER' => l.bdPFolder,
  _ => info?.label ?? id,
};

IconData backupProviderIcon(String id) => switch (id) {
  'GOOGLE_DRIVE' || 'DROPBOX' || 'ONEDRIVE' => Icons.cloud_rounded,
  'S3' => Icons.dns_rounded,
  'WEBDAV' || 'SMB' => Icons.lan_rounded,
  'FTP' || 'SFTP' => Icons.swap_vert_circle_rounded,
  'LOCAL_FOLDER' => Icons.usb_rounded,
  _ => Icons.storage_rounded,
};

/// A setting's label; unknown keys fall back to the server's English label.
String backupFieldLabel(AppLocalizations l, BackupProviderField f) => switch (f.key) {
  'endpoint' => l.bdFEndpoint,
  'region' => l.bdFRegion,
  'bucket' => l.bdFBucket,
  'accessKeyId' => l.bdFAccessKey,
  'secretAccessKey' => l.bdFSecretKey,
  'prefix' => l.bdFPrefix,
  'forcePathStyle' => l.bdFPathStyle,
  'url' => l.bdFUrl,
  'username' => l.bdFUsername,
  'password' => l.bdFPassword,
  'remotePath' || 'remoteDir' || 'folder' => l.bdFFolder,
  'host' => l.bdFHost,
  'port' => l.bdFPort,
  'secure' => l.bdFSecure,
  'allowSelfSigned' => l.bdFSelfSigned,
  'path' => l.bdFPath,
  'share' => l.bdFShare,
  _ => f.label,
};

String destinationStatusLabel(AppLocalizations l, BackupDestination d) {
  if (!d.isActive) return l.bdPaused;
  return switch (d.status) {
    'CONNECTED' => l.bdStatusConnected,
    'PENDING_AUTH' => l.bdStatusNeedsSignIn,
    'ERROR' => l.bdStatusProblem,
    _ => l.bdStatusNotTested,
  };
}

/// Status colours are used for status only, never as an accent.
Color destinationStatusColor(BackupDestination d) {
  if (!d.isActive) return ChawliColors.muted;
  return switch (d.status) {
    'CONNECTED' => ChawliColors.ok,
    'ERROR' => ChawliColors.fail,
    'PENDING_AUTH' => ChawliColors.warn,
    _ => ChawliColors.muted,
  };
}
