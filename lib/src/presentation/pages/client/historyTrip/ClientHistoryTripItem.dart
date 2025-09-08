import 'package:flutter/material.dart';
import 'package:indriver_clone_flutter/src/domain/models/ClientRequestResponse.dart';
import 'package:indriver_clone_flutter/src/presentation/widgets/DefaultImageUrl.dart';
import 'package:intl/intl.dart';

class ClientHistoryTripItem extends StatelessWidget {
  final ClientRequestResponse clientRequest;

  const ClientHistoryTripItem(this.clientRequest, {super.key});

  @override
  Widget build(BuildContext context) {
    Color primaryColor = const Color(0xFF00B74A); // Verde principal
    Color secondaryColor = const Color(0xFF222831); // Gris oscuro para textos
    Color backgroundColor = const Color(0xFFF5F5F5);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 4,
        color: backgroundColor,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              _listTileDriver(primaryColor, secondaryColor),
              const Divider(),
              _infoRow(
                Icons.location_on,
                "Lugar de incidente",
                clientRequest.pickupDescription,
                primaryColor,
              ),
              _infoRow(
                Icons.flag,
                "Respuesta rápida",
                clientRequest.destinationDescription,
                Colors.redAccent,
              ),
              _infoRow(
                Icons.message,
                "Respuesta comentario",
                "${clientRequest.fareAssigned}",
                Colors.orangeAccent,
              ),
              _dateRow(primaryColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(
    IconData icon,
    String title,
    String subtitle,
    Color iconColor,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(subtitle, style: const TextStyle(color: Colors.black54)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _listTileDriver(Color primaryColor, Color secondaryColor) {
    return Row(
      children: [
        DefaultImageUrl(url: clientRequest.driver?.image, width: 55),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "OFICIAL DE POLICÍA",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                "${clientRequest.driver?.name} ${clientRequest.driver?.lastname}",
                style: TextStyle(color: secondaryColor, fontSize: 14),
              ),
            ],
          ),
        ),
        Icon(Icons.verified, color: primaryColor, size: 22),
      ],
    );
  }

  Widget _dateRow(Color primaryColor) {
    // Formato para la fecha y hora
    final DateFormat dateFormat = DateFormat('yyyy-MM-dd HH:mm');

    // Convertir las fechas a un formato legible solo si no son null
    String startDate = "Fecha no disponible";
    String endDate = "Fecha no disponible";

    // Verificar si las fechas no son null y convertirlas a un formato legible
    if (clientRequest?.createdAt != null) {
      // Convertir la fecha UTC a hora local (Perú)
      startDate = dateFormat.format(clientRequest!.createdAt!.toLocal());
    }

    if (clientRequest?.updatedAt != null) {
      // Convertir la fecha UTC a hora local (Perú)
      endDate = dateFormat.format(clientRequest!.updatedAt!.toLocal());
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Icon(Icons.watch_later, color: primaryColor, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Inicio: $startDate", // Fecha de inicio convertida
                  style: const TextStyle(color: Colors.black54),
                ),
                Text(
                  "Fin: $endDate", // Fecha de fin convertida
                  style: const TextStyle(color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
