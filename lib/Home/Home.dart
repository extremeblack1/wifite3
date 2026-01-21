import 'package:flutter/material.dart';
import 'package:wifite/Scanner/Scanner%20wifi.dart'; // Importamos la Pantalla (Scan)
import 'package:wifite/Scanner/wifi%20service.dart'; // Importamos la Lógica (ScannerStatus)
import 'package:wifite/Setting/paletas.dart'; // Importamos tus colores

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  // Instancia del servicio para escuchar el estado
  final WifiScannerServices _service = WifiScannerServices();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      // ✅ DECORACIÓN RECUPERADA: Fondo con degradado
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.backgroundTop, // Color superior (gris/azulado oscuro)
              Colors.black, // Color inferior (negro puro)
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icono decorativo
              Icon(
                Icons.wifi_tethering,
                size: 80,
                color: Colors.cyanAccent.withOpacity(0.8),
              ),
              const SizedBox(height: 20),

              // Título con estilo
              const Text(
                "WIFITE TOOL",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 4,
                  shadows: [Shadow(color: Colors.cyanAccent, blurRadius: 10)],
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "Auditoría de Redes & Pentesting",
                style: TextStyle(
                  color: Colors.white38,
                  fontSize: 12,
                  letterSpacing: 1.5,
                ),
              ),

              const SizedBox(height: 60),

              // Botón estilizado
              _buildBotonScanner(context),

              const SizedBox(height: 30),

              // ✅ CORRECCIÓN DEL ERROR: Usamos ScannerStatus
              StreamBuilder<ScannerStatus>(
                stream: _service.stateStream,
                // ✅ CORRECCIÓN: Usamos ScannerStatus.idle (no Scan.idle)
                initialData: ScannerStatus.idle,
                builder: (context, snapshot) {
                  final estado = snapshot.data ?? ScannerStatus.idle;
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Text(
                      "ESTADO DEL SISTEMA: ${estado.name.toUpperCase()}",
                      style: TextStyle(
                        color: _getColorPorEstado(estado),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Monospace',
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBotonScanner(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 40),
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.cyanAccent.withOpacity(0.1),
            blurRadius: 20,
            spreadRadius: 1,
          ),
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.cyanAccent.withOpacity(0.1),
          foregroundColor: Colors.cyanAccent,
          side: const BorderSide(color: Colors.cyanAccent),
          padding: const EdgeInsets.symmetric(vertical: 18),
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        onPressed: () {
          Navigator.push(
            context,
            // Navegamos a la pantalla 'Scan'
            MaterialPageRoute(builder: (context) => const Scan()),
          );
        },
        child: const Text(
          "INICIAR ESCÁNER",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Color _getColorPorEstado(ScannerStatus estado) {
    switch (estado) {
      case ScannerStatus.scanning:
        return Colors.greenAccent;
      case ScannerStatus.cracking:
        return Colors.redAccent;
      case ScannerStatus.error:
        return Colors.orange;
      default:
        return Colors.white24;
    }
  }
}
