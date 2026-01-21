import 'package:wifite/Scanner/Attack/DeauthScreen.dart';
import 'package:wifite/Scanner/wifi%20service.dart';
import 'package:wifite/Setting/paletas.dart';
import 'package:flutter/material.dart';

class Scan extends StatefulWidget {
  const Scan({super.key});

  @override
  State<Scan> createState() => _ScanState();
}

class _ScanState extends State<Scan> {
  final WifiScannerServices _backend = WifiScannerServices();
  final TextEditingController _passController = TextEditingController();
  String? _bssidSeleccionado;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvoked: (didPop) {
        if (didPop) _backend.limpiarYRegresarAlHome(_passController.text);
      },
      child: Scaffold(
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
                _buildHeader(context),
                _buildSudoInput(),
                Expanded(child: _buildNetworkList()),
                _buildBotonAtaque(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(15),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () async {
              await _backend.limpiarYRegresarAlHome(_passController.text);
              if (mounted) Navigator.pop(context);
            },
          ),
          const Expanded(
            child: Text(
              "RADAR DE PROXIMIDAD",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.bug_report, color: Colors.white24, size: 20),
            onPressed: () {
              if (_bssidSeleccionado != null &&
                  _bssidSeleccionado!.isNotEmpty) {
                _backend.diagnosticoRedEspecifica(_bssidSeleccionado!);
              } else {
                _backend.diagnosticoCompleto();
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSudoInput() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: TextField(
        controller: _passController,
        obscureText: true,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: InputDecoration(
          labelText: "CONTRASEÑA ROOT",
          labelStyle: const TextStyle(color: Colors.white24, fontSize: 10),
          suffixIcon: IconButton(
            icon: const Icon(
              Icons.play_circle_fill,
              color: AppColors.actionGreen,
              size: 30,
            ),
            onPressed: () {
              if (_passController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Ingresa la contraseña root"),
                    backgroundColor: Colors.orange,
                  ),
                );
                return;
              }
              _backend.iniciarProcesosCompleto(_passController.text);
            },
          ),
          enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.white10),
          ),
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: AppColors.actionGreen),
          ),
        ),
      ),
    );
  }

  Widget _buildNetworkList() {
    return StreamBuilder<List<Map<String, String>>>(
      stream: _backend.scanStream,
      builder: (context, snapshot) {
        final redes = snapshot.data ?? [];
        if (redes.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: Colors.white24),
                SizedBox(height: 10),
                Text(
                  "BUSCANDO OBJETIVOS...",
                  style: TextStyle(color: Colors.white24),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: redes.length,
          padding: const EdgeInsets.only(bottom: 10),
          itemBuilder: (context, index) {
            final red = redes[index];
            bool isSelected = _bssidSeleccionado == red['bssid'];
            int pwr = int.tryParse(red['pwr']!.replaceAll('-', '')) ?? 100;

            return GestureDetector(
              onTap: () => setState(() => _bssidSeleccionado = red['bssid']),
              onLongPress: () {
                _backend.diagnosticoRedEspecifica(red['bssid']!);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.actionGreen.withOpacity(0.05)
                      : Colors.white.withOpacity(0.02),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? AppColors.actionGreen : Colors.white10,
                  ),
                ),
                child: ListTile(
                  leading: Icon(Icons.wifi, color: _colorPorCercania(pwr)),
                  title: Text(
                    red['essid']!,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                  subtitle: Text(
                    "${_formatearBSSID(red['bssid']!)} | 👥 Clientes: ${red['clientes']}",
                    style: const TextStyle(color: Colors.white24, fontSize: 10),
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "-$pwr dBm",
                        style: TextStyle(
                          color: _colorPorCercania(pwr),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        _etiquetaCercania(pwr),
                        style: const TextStyle(
                          color: Colors.white10,
                          fontSize: 7,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildBotonAtaque() {
    bool activo = _bssidSeleccionado != null;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.black,
        border: Border(top: BorderSide(color: Colors.white10)),
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: activo ? AppColors.actionGreen : Colors.white10,
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: activo
            ? () {
                final red = _backend.redesActuales.firstWhere(
                  (r) => r['bssid'] == _bssidSeleccionado,
                  orElse: () => {
                    'bssid': _bssidSeleccionado!,
                    'essid': 'Desconocido',
                    'ch': '1',
                    'pwr': '0',
                    'clientes': '0',
                  },
                );

                // Asegurar formato correcto del BSSID
                red['bssid'] = _formatearBSSID(red['bssid']!);

                // SOLO DEBUG EN CONSOLA (no usa _emitirLog)
                print("[DEBUG] Navegando a DeauthScreen:");
                print("[DEBUG] BSSID: ${red['bssid']}");
                print("[DEBUG] ESSID: ${red['essid']}");

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DeauthScreen(
                      target: red,
                      password: _passController.text,
                    ),
                  ),
                );
              }
            : null,
        child: Text(
          "IR AL ATAQUE",
          style: TextStyle(
            color: activo ? Colors.black : Colors.white24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // ============ MÉTODOS AUXILIARES ============

  String _formatearBSSID(String bssid) {
    bssid = bssid.trim().toUpperCase();

    if (bssid.contains(':') || bssid.contains('-')) {
      bssid = bssid.replaceAll('-', ':').replaceAll(' ', '');
      return bssid;
    }

    if (bssid.length == 12) {
      StringBuffer formatted = StringBuffer();
      for (int i = 0; i < 12; i += 2) {
        if (i > 0) formatted.write(':');
        formatted.write(bssid.substring(i, i + 2));
      }
      return formatted.toString();
    }

    return bssid;
  }

  Color _colorPorCercania(int pwr) {
    if (pwr < 50) return Colors.greenAccent;
    if (pwr < 75) return Colors.yellowAccent;
    return Colors.redAccent;
  }

  String _etiquetaCercania(int pwr) {
    if (pwr < 50) return "MUY CERCA";
    if (pwr < 75) return "MEDIA";
    return "LEJOS";
  }
}
