import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:indriver_clone_flutter/blocSocketIO/BlocSocketIO.dart';
import 'package:indriver_clone_flutter/blocSocketIO/BlocSocketIOEvent.dart';
import 'package:indriver_clone_flutter/main.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/client/mapSeeker/ClientMapSeekerPage.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/driver/carInfo/DriverCarInfoPage.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/driver/clientRequests/DriverClientRequestsPage.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/driver/historyTrip/DriverHistoryTripPage.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/driver/home/bloc/DriverHomeBloc.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/driver/home/bloc/DriverHomeState.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/driver/home/bloc/DriverHomeEvent.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/driver/mapLocation/DriverMapLocationPage.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/profile/info/ProfileInfoPage.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/roles/RolesPage.dart';

class DriverHomePage extends StatefulWidget {
  const DriverHomePage({super.key});

  @override
  State<DriverHomePage> createState() => _DriverHomePageState();
}

class _DriverHomePageState extends State<DriverHomePage> {
  List<Widget> pageList = <Widget>[
    DriverMapLocationPage(),
    DriverClientRequestsPage(),
    DriverCarInfoPage(),
    DriverHistoryTripPage(),
    ProfileInfoPage(),
    RolesPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Menu de opciones')),
      body: BlocBuilder<DriverHomeBloc, DriverHomeState>(
        builder: (context, state) {
          return pageList[state.pageIndex];
        },
      ),
      drawer: BlocBuilder<DriverHomeBloc, DriverHomeState>(
        builder: (context, state) {
          return Drawer(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                DrawerHeader(
                  decoration: BoxDecoration(
                    color: Color(
                      0xFF075E54,
                    ), // Verde oscuro estilo Policía del Perú
                    image: DecorationImage(
                      image: AssetImage('assets/img/pnp.png'),
                      fit: BoxFit.contain,
                      alignment: Alignment.center,
                      opacity: 0.3, // Imagen con transparencia opcional
                    ),
                  ),
                  child: Container(
                    child: const Align(
                      alignment: Alignment.bottomLeft,
                      child: Text(
                        'Menú del Policía',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'GENERAL',
                    style: TextStyle(
                      color: Colors.grey[700],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(Icons.location_on, color: Colors.black),
                        title: Text(
                          'Mapa de localización',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        trailing: Icon(Icons.arrow_forward_ios, size: 16),
                        selected: state.pageIndex == 0,
                        onTap: () {
                          context.read<DriverHomeBloc>().add(
                            ChangeDrawerPage(pageIndex: 0),
                          );
                          Navigator.pop(context);
                        },
                      ),

                      ListTile(
                        leading: Icon(Icons.list_alt, color: Colors.black),
                        title: Text(
                          'Solicitudes de incidentes',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        trailing: Icon(Icons.arrow_forward_ios, size: 16),
                        selected: state.pageIndex == 1,
                        onTap: () {
                          context.read<DriverHomeBloc>().add(
                            ChangeDrawerPage(pageIndex: 1),
                          );
                          Navigator.pop(context);
                        },
                      ),
                      ListTile(
                        leading: Icon(
                          Icons.directions_car,
                          color: Colors.black,
                        ),
                        title: Text(
                          'Mi Vehículo',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),

                        trailing: Icon(Icons.arrow_forward_ios, size: 16),
                        selected: state.pageIndex == 2,
                        onTap: () {
                          context.read<DriverHomeBloc>().add(
                            ChangeDrawerPage(pageIndex: 2),
                          );
                          Navigator.pop(context);
                        },
                      ),
                      ListTile(
                        leading: Icon(Icons.history, color: Colors.black),
                        title: Text(
                          'Historial de incidentes',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        trailing: Icon(Icons.arrow_forward_ios, size: 16),
                        selected: state.pageIndex == 3,
                        onTap: () {
                          context.read<DriverHomeBloc>().add(
                            ChangeDrawerPage(pageIndex: 3),
                          );
                          Navigator.pop(context);
                        },
                      ),
                      ListTile(
                        leading: Icon(Icons.person, color: Colors.black),
                        title: Text(
                          'Perfil del usuario',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        trailing: Icon(Icons.arrow_forward_ios, size: 16),
                        selected: state.pageIndex == 4,
                        onTap: () {
                          context.read<DriverHomeBloc>().add(
                            ChangeDrawerPage(pageIndex: 4),
                          );
                          Navigator.pop(context);
                        },
                      ),
                    ],
                  ),
                ),

                // === PREFERENCIAS ===
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  child: Text(
                    'PREFERENCIAS',
                    style: TextStyle(
                      color: Colors.grey[700],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(Icons.security, color: Colors.black),
                        title: Text(
                          'Roles de usuario',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        trailing: Icon(Icons.arrow_forward_ios, size: 16),
                        selected: state.pageIndex == 5,
                        onTap: () {
                          context.read<DriverHomeBloc>().add(
                            ChangeDrawerPage(pageIndex: 5),
                          );
                          Navigator.pop(context);
                        },
                      ),
                      Divider(),
                      ListTile(
                        leading: Icon(Icons.logout, color: Colors.red),
                        title: Text(
                          'Cerrar sesión',
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        trailing: Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          context.read<DriverHomeBloc>().add(Logout());
                          context.read<BlocSocketIO>().add(
                            DisconnectSocketIO(),
                          );
                          Navigator.pushNamedAndRemoveUntil(
                            context,
                            'login', // o la ruta que corresponda
                            (route) => false,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
