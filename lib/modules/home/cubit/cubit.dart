import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/modules/home/cubit/states.dart';

class HomeCubit extends Cubit<HomeStates> {
  HomeCubit() : super(HomeScreenInitialState());

  static HomeCubit get(context) => BlocProvider.of(context);

  void getData() {
    emit(GetDataState());
  }
}
