import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:indriver_clone_flutter/src/domain/models/AuthResponse.dart';
import 'package:indriver_clone_flutter/src/domain/useCases/auth/AuthUseCases.dart';
import 'package:indriver_clone_flutter/src/domain/useCases/users/UsersUseCases.dart';
import 'package:indriver_clone_flutter/src/domain/utils/Resource.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/auth/login/bloc/LoginEvent.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/auth/login/bloc/LoginState.dart';
import 'package:indriver_clone_flutter/src/presentation/utils/BlocFormItem.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  AuthUseCases authUseCases;
  UsersUseCases usersUseCases;
  final formKey = GlobalKey<FormState>();

  LoginBloc(this.authUseCases, this.usersUseCases) : super(LoginState()) {
    on<LoginInitEvent>((event, emit) async {
      AuthResponse? authResponse = await authUseCases.getUserSession.run();
      print('Auth Response Session: ${authResponse?.toJson()}');
      emit(state.copyWith(formKey: formKey));
      if (authResponse != null) {
        emit(state.copyWith(response: Success(authResponse), formKey: formKey));
      }
    });

    on<SaveUserSession>((event, emit) async {
      await authUseCases.saveUserSession.run(event.authResponse);
    });

    on<DniChanged>((event, emit) {
      // event.dni  LO QUE EL USUARIO ESTA ESCRIBIENDO
      emit(
        state.copyWith(
          dni: BlocFormItem(
            value: event.dni.value,
            error: event.dni.value.isEmpty ? 'Ingresa el dni' : null,
          ),
          formKey: formKey,
        ),
      );
    });

    on<PasswordChanged>((event, emit) {
      emit(
        state.copyWith(
          password: BlocFormItem(
            value: event.password.value,
            error: event.password.value.isEmpty
                ? 'Ingresa el password'
                : event.password.value.length < 6
                ? 'Minimo 6 caracteres'
                : null,
          ),
          formKey: formKey,
        ),
      );
    });

    on<FormSubmit>((event, emit) async {
      print('dni: ${state.dni.value}');
      print('Password: ${state.password.value}');
      emit(state.copyWith(response: Loading(), formKey: formKey));
      Resource response = await authUseCases.login.run(
        state.dni.value,
        state.password.value,
      );
      emit(state.copyWith(response: response, formKey: formKey));
    });

    on<UpdateNotificationToken>((event, emit) async {
      try {
        String? token = await FirebaseMessaging.instance.getToken();
        if (token != null) {
          Resource response = await usersUseCases.updateNotificationToken.run(
            event.id,
            token,
          );
        }
      } catch (e) {
        print('ERROR ACTUALIZANDO TOKEN: $e');
      }
    });
  }
}
