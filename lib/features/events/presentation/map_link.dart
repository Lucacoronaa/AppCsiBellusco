Uri mapsUri(String address) {
  return Uri.https('www.google.com', '/maps/search/', {
    'api': '1',
    'query': address.trim(),
  });
}
