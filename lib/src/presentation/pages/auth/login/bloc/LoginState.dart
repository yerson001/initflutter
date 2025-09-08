import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:indriver_clone_flutter/src/domain/utils/Resource.dart';
import 'package:indriver_clone_flutter/src/presentation/utils/BlocFormItem.dart';

class LoginState extends Equatable {
  final BlocFormItem dni;
  final BlocFormItem password;
  final Resource? response;
  final GlobalKey<FormState>? formKey;

  const LoginState({
    this.dni = const BlocFormItem(error: 'Ingresa el dni'),
    this.password = const BlocFormItem(error: 'Ingresa el password'),
    this.formKey,
    this.response,
  });

  LoginState copyWith({
    BlocFormItem? dni,
    BlocFormItem? password,
    Resource? response,
    GlobalKey<FormState>? formKey,
  }) {
    return LoginState(
      dni: dni ?? this.dni,
      password: password ?? this.password,
      response: response,
      formKey: formKey,
    );
  }

  @override
  List<Object?> get props => [dni, password, response];
}
