class SupabaseConfig {
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://vhemkvtpbkfftvglswvk.supabase.co',
  );

  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_8Zjvx_dXlskbs41gLccwcw_iTvXdKw5',
  );
}

class StorageConfig {
  static const String r2PublicBaseUrl = String.fromEnvironment(
    'R2_PUBLIC_BASE_URL',
    defaultValue: 'https://pub-bba1e62608d246fdb430ec4d59060ea1.r2.dev',
  );

  static String? resolveMediaUrl(String? pathOrUrl) {
    if (pathOrUrl == null || pathOrUrl.isEmpty) return null;
    if (pathOrUrl.startsWith('http://') || pathOrUrl.startsWith('https://')) {
      return pathOrUrl;
    }
    if (r2PublicBaseUrl.isEmpty) return pathOrUrl;
    final base = r2PublicBaseUrl.endsWith('/')
        ? r2PublicBaseUrl.substring(0, r2PublicBaseUrl.length - 1)
        : r2PublicBaseUrl;
    final path = pathOrUrl.startsWith('/') ? pathOrUrl.substring(1) : pathOrUrl;
    return '$base/$path';
  }
}
