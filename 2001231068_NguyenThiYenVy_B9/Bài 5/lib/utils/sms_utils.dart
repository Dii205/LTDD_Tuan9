class SmsUtils {
  static bool isAdvertisement(String body) {
    return body.startsWith('[QC]');
  }

  static bool isOtp(String body) {
    return body.contains('[OTP]');
  }

  static String extractOtp(String body) {
    RegExp regExp = RegExp(r'\d{6}');
    Match? match = regExp.firstMatch(body);

    if (match != null) {
      return match.group(0)!;
    }

    return 'Không tìm thấy OTP';
  }
}
