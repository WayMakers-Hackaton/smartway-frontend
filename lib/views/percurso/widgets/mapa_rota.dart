import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/utils/formatters.dart';
import '../../../models/models.dart';
import '../../shared/status_visual.dart';
import '../../shared/widgets/numero_trecho.dart';

/// Mapa OSM com cada trecho colorido por status. Além da cor, o traço muda
/// (contínuo, tracejado, pontilhado) e cada trecho tem o número da lista.
class MapaRota extends StatelessWidget {
  const MapaRota({super.key, required this.rota});

  final Rota rota;

  static StrokePattern _traco(Status s) => switch (s) {
        Status.acessivel || Status.barreira => const StrokePattern.solid(),
        Status.desatualizado => StrokePattern.dashed(segments: const [14, 8]),
        Status.semInformacao => const StrokePattern.dotted(spacingFactor: 2),
      };

  static LatLng _ponto(Coordenada c) => LatLng(c.lat, c.lng);

  static LatLng _meio(Trecho t) {
    final a = t.coordenadas.first;
    final b = t.coordenadas.last;
    return LatLng((a.lat + b.lat) / 2, (a.lng + b.lng) / 2);
  }

  @override
  Widget build(BuildContext context) {
    final todos = [for (final t in rota.trechos) ...t.coordenadas.map(_ponto)];
    return Semantics(
      label: Formatters.of(context).l10n.percursoMapaSemantica(rota.nome),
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
              for (final t in rota.trechos)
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
              for (var i = 0; i < rota.trechos.length; i++)
                Marker(
                  point: _meio(rota.trechos[i]),
                  width: 30,
                  height: 30,
                  child: NumeroTrecho(i + 1, rota.trechos[i].status),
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
