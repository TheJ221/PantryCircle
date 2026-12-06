import 'dart:math';

// THE 6-CHARACTER CODE BUDDIES TYPE TO JOIN A HOUSEHOLD, FOR EXAMPLE "PC3B27"
class InviteCode {
  static const int length = 6;

  // LETTERS AND NUMBERS THAT ARE HARD TO MIX UP (NO 0/O AND NO 1/I)
  static const String characters = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  // MAKE A NEW RANDOM CODE
  static String generate() {
    final random = Random.secure();
    final code = StringBuffer();
    for (var position = 0; position < length; position++) {
      final index = random.nextInt(characters.length);
      code.write(characters[index]);
    }
    return code.toString();
  }

  // TIDY WHAT SOMEONE TYPED OR PASTED: CAPITALS, NO SPACES, AT MOST 6
  static String clean(String typedText) {
    final lettersAndNumbers = typedText.toUpperCase().replaceAll(
      RegExp('[^A-Z0-9]'),
      '',
    );
    if (lettersAndNumbers.length > length) {
      return lettersAndNumbers.substring(0, length);
    }
    return lettersAndNumbers;
  }
}
