/// Supabase project connection details.
///
/// The publishable (anon) key is safe to ship in the client — access is
/// governed by the database's Row Level Security policies, not by keeping
/// this key secret. Never put the `secret`/`service_role` key here.
class SupabaseConfig {
  SupabaseConfig._();

  static const url = 'https://ozrieedbdszwmmifyysy.supabase.co';
  static const publishableKey = 'sb_publishable_DqhVAUZot5i-XrJX3_A2UQ_ZkGs6F_E';
}
