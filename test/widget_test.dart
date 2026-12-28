import 'package:flutter_test/flutter_test.dart';
import 'package:week13/user_model.dart';

void main() {
  test('converts a Firebase user to and from JSON', () {
    final user = UserModel.fromJson({
      'id': '1',
      'title': 'Kuda',
      'description': 'Data contoh',
    });

    expect(user.id, '1');
    expect(user.title, 'Kuda');
    expect(user.description, 'Data contoh');
    expect(user.toJson()['title'], 'Kuda');
  });
}
