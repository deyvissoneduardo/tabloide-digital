import 'package:flutter/material.dart';

enum DestinoArquivo { salvar, compartilhar }

/// Conteúdo do bottom sheet aberto depois de baixar um arquivo.
class EscolhaDestinoArquivo extends StatelessWidget {
  const EscolhaDestinoArquivo({super.key});

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          leading: const Icon(Icons.save_alt_outlined),
          title: const Text('Salvar no aparelho'),
          onTap: () => Navigator.of(context).pop(DestinoArquivo.salvar),
        ),
        ListTile(
          leading: const Icon(Icons.share_outlined),
          title: const Text('Compartilhar arquivo'),
          onTap: () => Navigator.of(context).pop(DestinoArquivo.compartilhar),
        ),
      ],
    ),
  );
}
