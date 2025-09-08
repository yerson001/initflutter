import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/auth/register/bloc/RegisterBloc.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/auth/register/bloc/RegisterEvent.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/auth/register/bloc/RegisterState.dart';
import 'package:indriver_clone_flutter/src/presentation/utils/BlocFormItem.dart';
import 'package:indriver_clone_flutter/src/presentation/widgets/DefaultTextFieldOutlined.dart';
import 'package:indriver_clone_flutter/src/presentation/widgets/default_onboard_button.dart';

class RegisterContent extends StatelessWidget {
  RegisterState state;

  RegisterContent(this.state);

  @override
  Widget build(BuildContext context) {
    return Form(
      key: state.formKey,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Container(
            height: constraints.maxHeight,
            width: constraints.maxWidth,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.topCenter,
                radius: 0.6,
                colors: [Color(0xFF075E54), Color(0xFF13161D)],
                stops: [0.0, 1.0],
              ),
            ),
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      const SizedBox(height: 70),
                      _logoBanner(),
                      SizedBox(height: 70),
                      DefaultTextfieldOutlined(
                        text: 'Nombre',
                        icon: Icons.person_outline,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 1,
                        ),
                        onChanged: (text) {
                          context.read<RegisterBloc>().add(
                            NameChanged(name: BlocFormItem(value: text)),
                          );
                        },
                        validator: (value) {
                          return state.name.error;
                        },
                        hintText: 'Nombre',
                      ),
                      DefaultTextfieldOutlined(
                        text: 'Apellido',
                        icon: Icons.person_2_outlined,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 1,
                        ),
                        onChanged: (text) {
                          context.read<RegisterBloc>().add(
                            LastnameChanged(
                              lastname: BlocFormItem(value: text),
                            ),
                          );
                        },
                        validator: (value) {
                          return state.lastname.error;
                        },
                        hintText: 'Apellido',
                      ),
                      DefaultTextfieldOutlined(
                        text: 'Email',
                        icon: Icons.credit_card,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 1,
                        ),
                        onChanged: (text) {
                          context.read<RegisterBloc>().add(
                            DniChanged(dni: BlocFormItem(value: text)),
                          );
                        },
                        validator: (value) {
                          return state.dni.error;
                        },
                        hintText: 'Dni',
                        keyboardType: TextInputType.number,
                      ),
                      DefaultTextfieldOutlined(
                        text: 'Telefono',
                        icon: Icons.phone_outlined,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 1,
                        ),
                        onChanged: (text) {
                          context.read<RegisterBloc>().add(
                            PhoneChanged(phone: BlocFormItem(value: text)),
                          );
                        },
                        validator: (value) {
                          return state.phone.error;
                        },
                        hintText: 'Telefono',
                        keyboardType: TextInputType.number,
                      ),
                      DefaultTextfieldOutlined(
                        text: 'Password',
                        icon: Icons.lock_outlined,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 1,
                        ),
                        onChanged: (text) {
                          context.read<RegisterBloc>().add(
                            PasswordChanged(
                              password: BlocFormItem(value: text),
                            ),
                          );
                        },
                        validator: (value) {
                          return state.password.error;
                        },
                        hintText: 'Password',
                      ),
                      DefaultTextfieldOutlined(
                        text: 'Confirmar Password',
                        icon: Icons.lock_outlined,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 1,
                        ),
                        onChanged: (text) {
                          context.read<RegisterBloc>().add(
                            ConfirmPasswordChanged(
                              confirmPassword: BlocFormItem(value: text),
                            ),
                          );
                        },
                        validator: (value) {
                          return state.confirmPassword.error;
                        },
                        hintText: 'Confirmar Password',
                      ),
                      SizedBox(height: 25),
                      DefauldOnboardButton(
                        text: "Crear usuario",
                        color: Color(0xFF1E2329),
                        cBorder: 1,
                        onPressed: () {
                          if (state.formKey!.currentState!.validate()) {
                            context.read<RegisterBloc>().add(FormSubmit());
                            context.read<RegisterBloc>().add(FormReset());
                          }
                        },
                        textColor: Colors.white70,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 10,
                        ),
                      ),
                      SizedBox(height: 25),
                      _separatorOr(),
                      SizedBox(height: 10),
                      _textIAlreadyHaveAccount(context),
                      const SizedBox(height: 25),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _logoBanner() {
    return Container(
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Fila con icono + texto principal estilizado
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(Icons.gps_fixed, size: 60, color: Color(0xFF0ABA61)),
              const SizedBox(width: 8),
              // Texto "Patruya" con estilo mixto
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'P',
                      style: TextStyle(
                        fontSize: 50,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0ABA61), // Verde institucional
                      ),
                    ),
                    TextSpan(
                      text: 'ATRUYA',
                      style: TextStyle(
                        fontSize: 50,
                        color: Colors.white,
                        letterSpacing: 2,
                        fontWeight:
                            FontWeight.bold, // si quieres que se vea fuerte
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          Text(
            '      Seguridad y Confianza',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _textIAlreadyHaveAccount(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Ya tienes cuenta?',
          style: TextStyle(color: Colors.grey[600], fontSize: 12),
        ),
        SizedBox(width: 5),
        GestureDetector(
          onTap: () {
            Navigator.pop(context);
          },
          child: Text(
            'Inicia sesion',
            style: TextStyle(
              color: const Color.fromARGB(181, 76, 27, 102),
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _separatorOr() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 25,
          height: 1,
          color: Colors.white,
          margin: EdgeInsets.only(right: 5),
        ),
        Text('O', style: TextStyle(color: Colors.white, fontSize: 17)),
        Container(
          width: 25,
          height: 1,
          color: Colors.white,
          margin: EdgeInsets.only(left: 5),
        ),
      ],
    );
  }
}
