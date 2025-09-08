import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/driver/carInfo/bloc/DriverCarInfoBloc.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/driver/carInfo/bloc/DriverCarInfoEvent.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/driver/carInfo/bloc/DriverCarInfoState.dart';
import 'package:indriver_clone_flutter/src/presentation/utils/BlocFormItem.dart';
import 'package:indriver_clone_flutter/src/presentation/utils/minimal_text_field.dart';
import 'package:indriver_clone_flutter/src/presentation/widgets/default_icon_back.dart';

class DriverCarInfoContent extends StatefulWidget {
  final DriverCarInfoState state;

  const DriverCarInfoContent(this.state, {super.key});

  @override
  State<DriverCarInfoContent> createState() => _DriverCarInfoContentState();
}

class _DriverCarInfoContentState extends State<DriverCarInfoContent> {
  late TextEditingController brandController;
  late TextEditingController plateController;
  late TextEditingController colorController;

  @override
  void initState() {
    super.initState();
    brandController = TextEditingController(text: widget.state.brand.value);
    plateController = TextEditingController(text: widget.state.plate.value);
    colorController = TextEditingController(text: widget.state.color.value);
  }

  @override
  void didUpdateWidget(covariant DriverCarInfoContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Actualizar controladores si el estado cambia (para sincronizar)
    if (oldWidget.state.brand.value != widget.state.brand.value) {
      brandController.text = widget.state.brand.value;
    }
    if (oldWidget.state.plate.value != widget.state.plate.value) {
      plateController.text = widget.state.plate.value;
    }
    if (oldWidget.state.color.value != widget.state.color.value) {
      colorController.text = widget.state.color.value;
    }
  }

  @override
  void dispose() {
    brandController.dispose();
    plateController.dispose();
    colorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final greenDark = const Color(0xFF128C7E);
    final greenLight = const Color(0xFF25D366);

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF128C7E), Color(0xFF25D366)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 24),
                    // Avatar con borde y sombra
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                        border: Border.all(color: Colors.white, width: 4),
                      ),
                      child: CircleAvatar(
                        radius: 44,
                        backgroundColor: Colors.white,
                        child: Icon(
                          Icons.directions_car,
                          color: greenDark,
                          size: 48,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Información del Vehículo',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Card(
                        elevation: 8,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 28,
                          ),

                          child: Form(
                            key: widget.state.formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                MinimalTextField(
                                  label: 'Marca del vehículo',
                                  icon: Icons.directions_car,
                                  controller: brandController,
                                  onChanged: (text) =>
                                      context.read<DriverCarInfoBloc>().add(
                                        BrandChanged(
                                          brand: BlocFormItem(value: text),
                                        ),
                                      ),
                                  validator: (_) => widget.state.brand.error,
                                ),
                                const SizedBox(height: 20),
                                MinimalTextField(
                                  label: 'Placa del vehículo',
                                  icon: Icons.confirmation_number,
                                  controller: plateController,
                                  onChanged: (text) =>
                                      context.read<DriverCarInfoBloc>().add(
                                        PlateChanged(
                                          plate: BlocFormItem(value: text),
                                        ),
                                      ),
                                  validator: (_) => widget.state.plate.error,
                                ),
                                const SizedBox(height: 20),
                                MinimalTextField(
                                  label: 'Color del vehículo',
                                  icon: Icons.color_lens,
                                  controller: colorController,
                                  onChanged: (text) =>
                                      context.read<DriverCarInfoBloc>().add(
                                        ColorChanged(
                                          color: BlocFormItem(value: text),
                                        ),
                                      ),
                                  validator: (_) => widget.state.color.error,
                                ),
                                const SizedBox(height: 32),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    if (widget.state.formKey?.currentState
                                            ?.validate() ??
                                        false) {
                                      context.read<DriverCarInfoBloc>().add(
                                        FormSubmit(),
                                      );
                                    }
                                  },
                                  icon: const Icon(Icons.save_alt),
                                  label: const Text('Guardar información'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: greenDark,
                                    foregroundColor: Colors.white,
                                    minimumSize: const Size.fromHeight(52),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    textStyle: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    elevation: 4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
            // ... botón de regreso si quieres ...
          ],
        ),
      ),
    );
  }
}
