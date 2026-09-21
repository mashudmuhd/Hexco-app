import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:hexco_app/service_locator.dart';
import 'package:hexco_app/src/auth/domain/usecases/delete_account_usecase.dart';

part 'delete_account_state.dart';

class DeleteAccountCubit extends Cubit<DeleteAccountState> {
  final DeleteAccountUseCase deleteAccountUseCase;

  DeleteAccountCubit()
      : deleteAccountUseCase = sl<DeleteAccountUseCase>(),
        super(DeleteAccountInitial());

  Future<void> deleteAccount() async {
    emit(DeleteAccountLoading());
    final result = await deleteAccountUseCase.call();
    result.fold(
      (failure) => emit(DeleteAccountFailure(failure.message)),
      (_) => emit(DeleteAccountSuccess()),
    );
  }

  void reset() {
    emit(DeleteAccountInitial());
  }
}
