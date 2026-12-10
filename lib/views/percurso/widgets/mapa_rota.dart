import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/geo.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/models.dart';
import '../../shared/status_visual.dart';
import '../../shared/widgets/marca_status.dart';

/// Mapa OSM com cada trecho colorido por status. Além da cor, o traço muda
/// (contínuo, tracejado, pontilhado) e cada trecho tem o símbolo do status.
class MapaRota extends StatelessWidget {
  const MapaRota({super.key, required this.rota});

  final Rota rota;

  static StrokePattern _traco(Status s) => switch (s) {
        Status.acessivel || Status.barreira => const StrokePattern.solid(),
        Status.desatualizado => StrokePattern.dashed(segments: const [14, 8]),
        Status.semInformacao => const StrokePattern.dotted(spacingFactor: 2),
      };

  static LatLng _ponto(Coordenada c) => LatLng(c.lat, c.lng);

  /// Ponto (origem preta, destino azul) com o nome embaixo.
  static List<Marker> _lugar(LatLng ponto, String nome, Color cor) => [
        Marker(
          point: ponto,
          width: 16,
          height: 16,
          child: Container(
            decoration: BoxDecoration(
              color: cor,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
          ),
        ),
        Marker(
          point: ponto,
          width: 160,
          height: 36,
          alignment: Alignment.bottomCenter,
          child: Align(
            alignment: Alignment.topCenter,
            child: Container(
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
                boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 2)],
              ),
              child: Text(
                nome,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w700, color: Colors.black87),
              ),
            ),
          ),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final trechos = [for (final t in rota.trechos) if (t.coordenadas.isNotEmpty) t];
    final todos = [for (final t in trechos) ...t.coordenadas.map(_ponto)];
    final mapa = Formatters.of(context).l10n.percursoMapaSemantica(rota.nome);
    if (todos.isEmpty) return Semantics(label: mapa, child: const ColoredBox(color: Colors.white));

    return Semantics(
      label: mapa,
      excludeSemantics: true,
      child: FlutterMap(
        options: MapOptions(
          initialCameraFit: CameraFit.bounds(
            bounds: LatLngBounds.fromPoints(todos),
            padding: const EdgeInsets.all(40),
            maxZoom: 18,
          ),
          interactionOptions: const InteractionOptions(
            flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
          ),
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'br.com.smartway.smartway',
          ),
          PolylineLayer(
            polylines: [
              for (final t in trechos)
                Polyline(
                  points: t.coordenadas.map(_ponto).toList(),
                  color: t.status.cor,
                  strokeWidth: t.status == Status.barreira ? 8 : 6,
                  borderColor: Colors.white,
                  borderStrokeWidth: 2,
                  pattern: _traco(t.status),
                ),
            ],
          ),
          MarkerLayer(
            markers: [
              ..._lugar(_ponto(trechos.first.coordenadas.first), rota.origem, Colors.black),
              ..._lugar(_ponto(trechos.last.coordenadas.last), rota.destino, AppTheme.azul),
              for (final t in trechos)
                Marker(
                  point: _ponto(pontoMedio(t.coordenadas)),
                  width: 28,
                  height: 28,
                  child: MarcaStatus(t.status, tamanho: 28),
                ),
            ],
          ),
          const RichAttributionWidget(
            attributions: [TextSourceAttribution('OpenStreetMap contributors')],
          ),
        ],
      ),
    );
  }
}
