import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:jobstags/models/user_model.dart';
import 'package:jobstags/shared/network/remote/cach_helper.dart';

String? uId;
String? userId;
UsersModel? currentUser;
String trying = CachHelper.getData(key: 'uId').toString();

void gettingInfo(id) async {
  await FirebaseFirestore.instance
      .collection('users')
      .doc(id)
      .get()
      .then((value) {
    currentUser = UsersModel.fromJson(value.data());
    print(currentUser);
    uId = currentUser?.uId;
    print(value.data());

    currentUser = UsersModel.fromJson(value.data());
    print(currentUser);
    print(id);
  }).catchError((error) {
    print(error.toString());
  });
}
