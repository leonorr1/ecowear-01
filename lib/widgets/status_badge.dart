import 'package:flutter/material.dart';

enum EstadoBadgeType { ativo, inativo, concluido, pendente, aceite, rejeitado }

class StatusBadge extends StatelessWidget {
  final EstadoBadgeType tipo;

  const StatusBadge({super.key, required this.tipo});

  @override
  Widget build(BuildContext context) {
    final String texto;
    final Color corFundo;
    final Color corTexto;

    switch (tipo) {
      case EstadoBadgeType.ativo:
        texto = 'Ativo';
        corFundo = const Color(0xFFE3F3E6);
        corTexto = const Color(0xFF2E7D32);
      case EstadoBadgeType.concluido:
        texto = 'Concluído';
        corFundo = const Color(0xFFEDE4F5);
        corTexto = const Color(0xFF6A2C91);
      case EstadoBadgeType.inativo:
        texto = 'Inativo';
        corFundo = const Color(0xFFFDE8E6);
        corTexto = const Color(0xFFC63628);
      case EstadoBadgeType.pendente:
        texto = 'Pendente';
        corFundo = const Color(0xFFA8B342);
        corTexto = Colors.white;
      case EstadoBadgeType.aceite:
        texto = 'Aceite';
        corFundo = const Color(0xFF4D8E5D);
        corTexto = Colors.white;
      case EstadoBadgeType.rejeitado:
        texto = 'Rejeitado';
        corFundo = const Color(0xFFC63628);
        corTexto = Colors.white;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: corFundo,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        texto,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: corTexto,
        ),
      ),
    );
  }
}
