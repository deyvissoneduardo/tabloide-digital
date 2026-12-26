import 'package:tabloide_core/tabloide_core.dart';

sealed class QrCodesEstado {
  const QrCodesEstado();
}

final class QrCodesCarregando extends QrCodesEstado {
  const QrCodesCarregando();
}

final class QrCodesCarregados extends QrCodesEstado {
  const QrCodesCarregados({
    required this.filial,
    required this.itens,
    required this.total,
  });

  final QrCodeFilialResponse filial;

  final List<LinkFilialItemResponse> itens;

  final int total;

  bool get temMais => itens.length < total;

  QrCodesCarregados comFilial(QrCodeFilialResponse filial) =>
      QrCodesCarregados(filial: filial, itens: itens, total: total);

  QrCodesCarregados comItem(LinkFilialItemResponse novo) => QrCodesCarregados(
    filial: filial,
    itens: [for (final item in itens) item.codigo == novo.codigo ? novo : item],
    total: total,
  );
}

final class QrCodesComFalha extends QrCodesEstado {
  const QrCodesComFalha(this.falha);

  final Falha falha;
}
