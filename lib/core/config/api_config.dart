/// Development ve production derlemelerinde API_BASE_URL ile değiştirilebilir.
const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://saasflow-api-jiz4.onrender.com/api/v1',
);

Uri apiRoot(String address) {
  final uri = Uri.tryParse(address);
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.host.isEmpty ||
      uri.authority.contains('@') ||
      uri.hasQuery ||
      uri.hasFragment ||
      !RegExp(r'^/api/v1/?$').hasMatch(uri.path)) {
    throw const FormatException(
      'API_BASE_URL geçerli bir HTTPS /api/v1 adresi olmalı.',
    );
  }
  return uri.replace(path: '/api/v1/');
}
