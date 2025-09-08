import 'package:flutter/material.dart';

class SOSBottomPanel extends StatefulWidget {
  final String currentAddress;
  final void Function(String? selectedIncident) onSOSPressed;

  const SOSBottomPanel({
    Key? key,
    required this.currentAddress,
    required this.onSOSPressed,
  }) : super(key: key);

  @override
  State<SOSBottomPanel> createState() => _SOSBottomPanelState();
}

class _SOSBottomPanelState extends State<SOSBottomPanel> {
  String? selectedIncident;

  final List<Map<String, dynamic>> incidents = [
    {'icon': Icons.security, 'label': 'Robo'},
    {'icon': Icons.family_restroom, 'label': 'Violencia'},
    {'icon': Icons.car_crash, 'label': 'Accidente'},
    {'icon': Icons.fire_truck, 'label': 'Incendio'},
    {'icon': Icons.warning, 'label': 'Amenaza'},
    {'icon': Icons.emoji_people, 'label': 'Secuestro'},
    {'icon': Icons.report_problem, 'label': 'Otro'},
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 10,
              offset: Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

                // Dirección actual
                Row(
                  children: [
                    const Icon(Icons.my_location),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.currentAddress,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        "Ubicación actual",
                        style: TextStyle(fontSize: 12, color: Colors.white),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 5),
                const Divider(thickness: 1, color: Colors.grey),
                const SizedBox(height: 5),

                const Row(
                  children: [
                    Icon(
                      Icons.location_city,
                      color: Color.fromARGB(255, 28, 28, 29),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "Comisaría más cercana: Los Andes 218, Alto Selva Alegre ",
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),
                const Text(
                  "Tipos de incidente:",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),

                Center(
                  child: SizedBox(
                    height: 70,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      shrinkWrap: true,
                      children: incidents.map((incident) {
                        final label = incident['label'] as String;
                        final icon = incident['icon'] as IconData;
                        return _IncidentCard(
                          icon: icon,
                          label: label,
                          selected: selectedIncident == label,
                          onTap: () {
                            setState(() {
                              selectedIncident = label;
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ),
                ),

                const SizedBox(height: 10),
                const Center(
                  child: Text(
                    'Presiona el botón para enviar tu ubicación y notificar a la comisaría.',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => widget.onSOSPressed(selectedIncident),
                    icon: const Icon(Icons.sos, color: Colors.white),
                    label: const Text(
                      'Crear reporte de incidente',
                      style: TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IncidentCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;

  const _IncidentCard({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 70,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? Colors.red[100] : Colors.grey[200],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? Colors.red : Colors.grey[400]!,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: Colors.black87),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
