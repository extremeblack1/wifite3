import "package:flutter/material.dart";

class AppColors {
  // Paleta de colores principal (Modo Oscuro)
  //Gris oscuro azul
  static const Color backgroundTop = Color.fromARGB(255, 66, 80, 83);
  //Gris Verdoso (Fondo de tarjetas)
  static const Color backgroundCenter = Color.fromARGB(255, 66, 89, 83);
  //Verde esmeralda (Base y botón acción)
  static const Color actionGreen = Color.fromARGB(255, 76, 175, 158);
  //Cien (Indicadores de carga y titulos)
  static const Color highlightCyan = Colors.cyan;
  //Gris Carbón (Fondo de menús y estados de escaneos)
  static final Color? scanBoxGrey = Colors.grey[900];

  // --- PALETA MODO CLARO (Material Blue) ---

  static final Color blue50 = Colors.blue.shade50;
  static final Color blue100 = Colors.blue.shade100;
  static final Color blue200 = Colors.blue.shade200;
  static const Color bluePrimary = Colors.blue;
  static final Color blue600 = Colors.blue.shade600;
  static final Color blue700 = Colors.blue.shade700;
  static final Color blue800 = Colors.blue.shade800;
  static final Color blue900 = Colors.blue.shade900;
}
