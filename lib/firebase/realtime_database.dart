import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

class TryDatabase {
  FirebaseDatabase database = FirebaseDatabase.instance;
  FirebaseApp secondaryApp = Firebase.app('SecondaryApp');
  final fire = Firebase.initializeApp(name: 'SecondaryApp');
  DatabaseReference ref = FirebaseDatabase.instance.ref("users/123");

  Future addToDatabase() async {
    final FirebaseDatabase _database =
        FirebaseDatabase.instanceFor(app: secondaryApp);

    return await ref.set({
      "name": "John",
      "age": 18,
      "address": {"line1": "100 Mountain View"}
    });
  }
//   {

//   // This is a poorly nested data architecture, because iterating the children
//   // of the "chats" node to get a list of conversation titles requires
//   // potentially downloading hundreds of megabytes of messages
//   "chats": {
//   "one": {
//   "title": "Historical Tech Pioneers",
//   "messages": {
//   "m1": { "sender": "ghopper", "message": "Relay malfunction found. Cause: moth." },
//   "m2": { ... },
//   // a very long list of messages
//   }
//   },
//   "two": { ... }
//   }
// }
}
