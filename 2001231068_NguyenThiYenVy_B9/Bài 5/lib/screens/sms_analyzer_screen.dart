import 'package:flutter/material.dart';
import 'package:another_telephony/telephony.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/sms_service.dart';
import '../utils/sms_utils.dart';

class SmsAnalyzerScreen extends StatefulWidget {
  const SmsAnalyzerScreen({super.key});

  @override
  State<SmsAnalyzerScreen> createState() => _SmsAnalyzerScreenState();
}

class _SmsAnalyzerScreenState extends State<SmsAnalyzerScreen> {
  final SmsService _smsService = SmsService();
  List<SmsMessage> _messages = [];
  List<SmsMessage> _filteredMessages = [];
  bool _isLoading = true;
  String _selectedFilter = 'ALL';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _requestPermission();
  }

  Future<void> _requestPermission() async {
    final status = await Permission.sms.request();
    if (status.isGranted) {
      _loadSms();
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Cần cấp quyền đọc SMS')));
    }
  }

  Future<void> _loadSms() async {
    final messages = await _smsService.loadSms();
    setState(() {
      _messages = messages;
      _filteredMessages = messages;
      _isLoading = false;
    });
  }

  void _search(String keyword) {
    setState(() {
      _filteredMessages = _messages.where((msg) {
        final address = (msg.address ?? '').toLowerCase();
        return address.contains(keyword.toLowerCase());
      }).toList();
    });
  }

  void _filterByType(String type) {
    setState(() {
      _selectedFilter = type;

      if (type == 'ALL') {
        _filteredMessages = _messages;
      } else if (type == 'QC') {
        _filteredMessages = _messages.where((msg) {
          return SmsUtils.isAdvertisement(msg.body ?? '');
        }).toList();
      } else if (type == 'OTP') {
        _filteredMessages = _messages.where((msg) {
          return SmsUtils.isOtp(msg.body ?? '');
        }).toList();
      }
    });
  }

  // =========================
  // COUNT TODAY
  // =========================
  int countTodayMessages() {
    DateTime now = DateTime.now();

    return _messages.where((msg) {
      if (msg.date == null) {
        return false;
      }

      DateTime date = DateTime.fromMillisecondsSinceEpoch(msg.date!);

      return date.day == now.day &&
          date.month == now.month &&
          date.year == now.year;
    }).length;
  }

  // =========================
  // COUNT THIS MONTH
  // =========================
  int countThisMonthMessages() {
    DateTime now = DateTime.now();

    return _messages.where((msg) {
      if (msg.date == null) {
        return false;
      }

      DateTime date = DateTime.fromMillisecondsSinceEpoch(msg.date!);

      return date.month == now.month && date.year == now.year;
    }).length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,

      appBar: AppBar(title: const Text('SMS Analyzer'), centerTitle: true),

      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // =========================
                // STATISTICS
                // =========================
                Padding(
                  padding: const EdgeInsets.all(12),

                  child: Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'Tổng SMS',
                          '${_messages.length}',
                          Colors.blue,
                        ),
                      ),

                      Expanded(
                        child: _buildStatCard(
                          'Hôm nay',
                          '${countTodayMessages()}',
                          Colors.green,
                        ),
                      ),

                      Expanded(
                        child: _buildStatCard(
                          'Tháng',
                          '${countThisMonthMessages()}',
                          Colors.orange,
                        ),
                      ),
                    ],
                  ),
                ),

                // =========================
                // SEARCH
                // =========================
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),

                  child: TextField(
                    controller: _searchController,

                    decoration: InputDecoration(
                      hintText: 'Tìm theo số điện thoại',

                      prefixIcon: const Icon(Icons.search),

                      filled: true,
                      fillColor: Colors.white,

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),

                    onChanged: _search,
                  ),
                ),

                const SizedBox(height: 10),

                // =========================
                // FILTER BUTTONS
                // =========================
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,

                  child: Row(
                    children: [
                      const SizedBox(width: 10),

                      ChoiceChip(
                        label: const Text('ALL'),

                        selected: _selectedFilter == 'ALL',

                        onSelected: (_) => _filterByType('ALL'),
                      ),

                      const SizedBox(width: 10),

                      ChoiceChip(
                        label: const Text('QC'),

                        selected: _selectedFilter == 'QC',

                        onSelected: (_) => _filterByType('QC'),
                      ),

                      const SizedBox(width: 10),

                      ChoiceChip(
                        label: const Text('OTP'),

                        selected: _selectedFilter == 'OTP',

                        onSelected: (_) => _filterByType('OTP'),
                      ),

                      const SizedBox(width: 10),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // =========================
                // LIST SMS
                // =========================
                Expanded(
                  child: _filteredMessages.isEmpty
                      ? const Center(
                          child: Text(
                            'Không có SMS',
                            style: TextStyle(fontSize: 18),
                          ),
                        )
                      : ListView.builder(
                          itemCount: _filteredMessages.length,

                          itemBuilder: (context, index) {
                            SmsMessage msg = _filteredMessages[index];

                            String body = msg.body ?? '';

                            bool isQC = SmsUtils.isAdvertisement(body);

                            bool isOTP = SmsUtils.isOtp(body);

                            return Card(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),

                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),

                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: isOTP
                                      ? Colors.green
                                      : isQC
                                      ? Colors.orange
                                      : Colors.blue,

                                  child: Icon(
                                    isOTP
                                        ? Icons.lock
                                        : isQC
                                        ? Icons.campaign
                                        : Icons.sms,

                                    color: Colors.white,
                                  ),
                                ),

                                title: Text(msg.address ?? 'Unknown'),

                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,

                                  children: [
                                    const SizedBox(height: 5),

                                    Text(body),

                                    const SizedBox(height: 5),

                                    Text(
                                      msg.date != null
                                          ? DateTime.fromMillisecondsSinceEpoch(
                                              msg.date!,
                                            ).toString()
                                          : '',

                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),

                                onTap: () {
                                  if (isOTP) {
                                    String otp = SmsUtils.extractOtp(body);

                                    showDialog(
                                      context: context,

                                      builder: (_) => AlertDialog(
                                        title: const Text('OTP CODE'),

                                        content: Text(
                                          otp,

                                          style: const TextStyle(
                                            fontSize: 30,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),

                                        actions: [
                                          TextButton(
                                            onPressed: () {
                                              Navigator.pop(context);
                                            },

                                            child: const Text('OK'),
                                          ),
                                        ],
                                      ),
                                    );
                                  }
                                },
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 4),

      child: Padding(
        padding: const EdgeInsets.all(14),

        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(fontWeight: FontWeight.bold, color: color),
            ),

            const SizedBox(height: 8),

            Text(
              value,

              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
