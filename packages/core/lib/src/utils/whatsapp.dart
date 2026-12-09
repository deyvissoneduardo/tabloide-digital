final _naoDigito = RegExp(r'\D');

const _maximoDigitos = 11;

const _digitosAntesDoHifen = 5;

/// Converte o número salvo (`+5511987654321`) no texto do campo
/// (`(11) 98765-4321`), com a mesma saída do `CelularInputFormatter`.
String whatsappParaCampo(String? e164) {
  var digitos = (e164 ?? '').replaceAll(_naoDigito, '');
  if (digitos.length > _maximoDigitos && digitos.startsWith('55')) {
    digitos = digitos.substring(2);
  }
  if (digitos.isEmpty || digitos.length > _maximoDigitos) return '';
  final texto = StringBuffer('(');
  var inicio = 0;
  if (digitos.length >= 3) {
    texto.write('${digitos.substring(0, inicio = 2)}) ');
  }
  const limiteHifen = 2 + _digitosAntesDoHifen;
  if (digitos.length > limiteHifen) {
    texto.write('${digitos.substring(2, inicio = limiteHifen)}-');
  }
  texto.write(digitos.substring(inicio));
  return texto.toString();
}

/// Converte o texto do campo no número enviado à API (`+55` + dígitos),
/// ou `null` quando o campo está vazio.
String? whatsappDoCampo(String texto) {
  final digitos = texto.replaceAll(_naoDigito, '');
  return digitos.isEmpty ? null : '+55$digitos';
}

/// Link `wa.me` com a mensagem já preenchida, igual ao `linkWhatsapp` da
/// página pública.
String linkWhatsapp(String e164, String mensagem) =>
    'https://wa.me/${e164.replaceAll(_naoDigito, '')}'
    '?text=${Uri.encodeComponent(mensagem)}';
