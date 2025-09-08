import 'package:flutter/material.dart';
import 'dart:async';

class ListaIncidentesHeader extends StatefulWidget {
  const ListaIncidentesHeader({Key? key}) : super(key: key);

  @override
  State<ListaIncidentesHeader> createState() => _ListaIncidentesHeaderState();
}

class _ListaIncidentesHeaderState extends State<ListaIncidentesHeader> {
  late Stream<DateTime> _timeStream;

  @override
  void initState() {
    super.initState();
    _timeStream = Stream.periodic(
      const Duration(seconds: 1),
      (_) => DateTime.now(),
    );
  }

  String getDiaSemana(DateTime date) {
    const dias = [
      "Domingo",
      "Lunes",
      "Martes",
      "Miércoles",
      "Jueves",
      "Viernes",
      "Sábado",
    ];
    return dias[date.weekday % 7];
  }

  String formatFechaCompleta(DateTime date) {
    final diaSemana = getDiaSemana(date);
    return "$diaSemana, ${date.day}-${date.month}-${date.year}";
  }

  String formatHora(DateTime date) {
    final hora = date.hour.toString().padLeft(2, '0');
    final minuto = date.minute.toString().padLeft(2, '0');
    return "$hora:$minuto";
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Lista de incidentes',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF128C7E),
            ),
          ),
          const SizedBox(height: 6),
          StreamBuilder<DateTime>(
            stream: _timeStream,
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const Text("Cargando...");
              final now = snapshot.data!;
              return Row(
                children: [
                  const Icon(
                    Icons.calendar_today,
                    size: 18,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    formatFechaCompleta(now),
                    style: const TextStyle(fontSize: 16, color: Colors.black54),
                  ),
                  const SizedBox(width: 16),
                  const Icon(Icons.access_time, size: 18, color: Colors.grey),
                  const SizedBox(width: 6),
                  Text(
                    formatHora(now),
                    style: const TextStyle(fontSize: 16, color: Colors.black54),
                  ),
                  const SizedBox(width: 16),
                  const Icon(
                    Icons.check_circle,
                    size: 18,
                    color: Color.fromARGB(255, 14, 187, 52),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'Estado',
                    style: TextStyle(fontSize: 16, color: Colors.black54),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
