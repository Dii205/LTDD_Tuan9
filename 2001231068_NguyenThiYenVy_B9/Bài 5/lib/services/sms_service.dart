import 'package:another_telephony/telephony.dart';

class SmsService {
  final Telephony telephony = Telephony.instance;

  Future<List<SmsMessage>> loadSms() async {
    return await telephony.getInboxSms(
      columns: [SmsColumn.ADDRESS, SmsColumn.BODY, SmsColumn.DATE],
      sortOrder: [OrderBy(SmsColumn.DATE, sort: Sort.DESC)],
    );
  }
}
