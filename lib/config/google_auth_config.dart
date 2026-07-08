/// Web OAuth client ID from Google Cloud Console — used as the
/// `serverClientId` so the ID token Google issues is audienced for the
/// Web client, which is what Supabase's Google provider validates against.
/// (The separate Android OAuth client isn't referenced in code — Google Play
/// Services matches it automatically via package name + SHA-1 fingerprint.)
class GoogleAuthConfig {
  GoogleAuthConfig._();

  static const webClientId =
      '689603532809-71pao6h8ji2n4ss17qid7q6ok9pgbshm.apps.googleusercontent.com';
}
