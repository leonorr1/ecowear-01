import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../main_layout.dart';

class AnuncioPublicadoScreen extends StatelessWidget {
  const AnuncioPublicadoScreen({super.key});

  void _voltarParaInicio(BuildContext context) {
    // Limpa o histórico de navegação e volta à Home (MainLayout no índice 0)
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const MainLayout()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 55),

                // Título principal
                const Text(
                  'Anúncio publicado!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),

                const Spacer(),

                // Ilustração da caixa aberta com confettis
                Center(
                  child: Image.asset(
                    'assets/anuncio_publicado.png',
                    width: 280,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 36),

                // Subtítulo motivacional
                const Text(
                  'A tua peça de roupa está pronta para receber uma\nnova vida!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: AppColors.textDark,
                    height: 1.4,
                    fontWeight: FontWeight.w400,
                  ),
                ),

                const Spacer(flex: 2),

                // Botão Avançar para o início
                SizedBox(
                  height: 54,
                  child: ElevatedButton(
                    onPressed: () => _voltarParaInicio(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryPurple,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Avançar para o início',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
