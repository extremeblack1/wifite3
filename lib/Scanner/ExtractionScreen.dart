import 'package:wifite/Scanner/wifi%20service.dart';
import 'package:wifite/Setting/paletas.dart';
import 'package:flutter/material.dart';

class DeauthScreen extends StatefulWidget {
  final Map<String, String> target;
  final String password;
  const DeauthScreen({super.key, required this.target, required this.password});
  @override
  State<DeauthScreen> createState() => _DeauthScreenState();
}

class _DeauthScreenState extends State<DeauthScreen> {
  final WifiScannerServices _backend = WifiScannerServices();
  List<int> signalHistory = [];

  @override
  void initState() {
    super.initState();
    _backend.bssidObjetivo = widget.target['bssid'];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.backgroundTop, Colors.black],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              _buildMetrics(),
              _buildHandshakeStatus(), // ✅ Aquí se activa el fondo verde
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  "LOG DE CONSOLA",
                  style: TextStyle(
                    color: Colors.white24,
                    fontSize: 8,
                    letterSpacing: 2,
                  ),
                ),
              ),
              Expanded(child: _buildTerminal()),
              _buildButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHandshakeStatus() {
    return StreamBuilder<bool>(
      stream: _backend.handshakeStream, // El cable que viene del servicio
      builder: (context, snapshot) {
        // Si snapshot.data es true, se pone verde. Si no, rojo.
        bool capturado = snapshot.data ?? false;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: capturado
                ? AppColors.actionGreen.withOpacity(0.2)
                : Colors.red.withOpacity(0.05),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: capturado
                  ? AppColors.actionGreen
                  : Colors.redAccent.withOpacity(0.3),
              width: 2,
            ),
            boxShadow: capturado
                ? [
                    BoxShadow(
                      color: AppColors.actionGreen.withOpacity(0.3),
                      blurRadius: 10,
                    ),
                  ]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                capturado ? Icons.verified_user : Icons.wifi_find,
                color: capturado ? AppColors.actionGreen : Colors.white24,
                size: 28,
              ),
              const SizedBox(width: 15),
              Text(
                capturado ? "¡HANDSHAKE CAPTURADO!" : "BUSCANDO HANDSHAKE...",
                style: TextStyle(
                  color: capturado ? AppColors.actionGreen : Colors.white24,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMetrics() {
    return StreamBuilder<Map<String, dynamic>>(
      stream: _backend.targetDetailStream,
      builder: (context, snapshot) {
        final data =
            snapshot.data ?? {"pwr": 0, "distancia": 0.0, "velocidad": "0"};
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.03),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _metric(
                "DISTANCIA",
                "${(data['distancia'] as double).toStringAsFixed(1)}m",
              ),
              _metric("SEÑAL", "-${data['pwr']}dBm"),
              _metric("SPEED", "${data['velocidad']}Mb"),
            ],
          ),
        );
      },
    );
  }

  Widget _metric(String l, String v) => Column(
    children: [
      Text(l, style: const TextStyle(color: Colors.white24, fontSize: 8)),
      Text(
        v,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    ],
  );

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "TARGET",
                style: TextStyle(color: AppColors.actionGreen, fontSize: 10),
              ),
              Text(
                widget.target['essid']!,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTerminal() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white10),
      ),
      child: StreamBuilder<String>(
        stream: _backend.logStream,
        builder: (context, snapshot) => ListView(
          reverse: true,
          children: [
            Text(
              snapshot.data ?? "Esperando...",
              style: const TextStyle(
                color: Color.fromARGB(255, 255, 255, 255),
                fontSize: 15,
                fontFamily: 'Monospace',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButtons() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              onPressed: () => _backend.lanzarDeauth(
                widget.target['bssid']!,
                widget.password,
              ),
              child: const Text(
                "DEAUTH",
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.actionGreen,
              ),
              onPressed: () => _backend.iniciarCracking(
                widget.target['bssid']!, // 1. MAC del objetivo
                '/usr/share/wordlists/rockyou.txt', // 2. RUTA DEL DICCIONARIO (Argumento faltante)
                widget.password, // 3. Contraseña sudo
              ),
              child: const Text(
                "CRACK",
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
