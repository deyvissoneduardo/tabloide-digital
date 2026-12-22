enum FormatoQrCode {
  png('image/png'),

  svg('image/svg+xml');

  const FormatoQrCode(this.tipoMime);

  final String tipoMime;
}
