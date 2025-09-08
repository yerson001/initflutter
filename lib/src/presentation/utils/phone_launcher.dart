import 'package:fluttertoast/fluttertoast.dart';
import 'package:url_launcher/url_launcher.dart';

/// Launches the phone dialer with the given [phoneNumber].
///
/// Shows a [Fluttertoast] message if the number is unavailable or if the
/// call cannot be initiated.
Future<void> callPhoneNumber(String? phoneNumber) async {
  if (phoneNumber == null || phoneNumber.isEmpty) {
    print("Número de teléfono no disponible");
    Fluttertoast.showToast(msg: 'Número de teléfono no disponible.');
    return;
  }

  final String formattedPhoneNumber = phoneNumber.replaceAll(RegExp(r'\D'), '');
  final Uri url = Uri(scheme: 'tel', path: formattedPhoneNumber);

  print("Intentando llamar al número: $url");

  try {
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      Fluttertoast.showToast(
        msg: 'No se pudo iniciar la aplicación de teléfono.',
      );
    }
  } catch (e) {
    Fluttertoast.showToast(msg: 'Error al intentar realizar la llamada.');
  }
}
