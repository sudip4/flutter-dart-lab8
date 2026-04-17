import 'package:flutter/material.dart';
import '../models/meeting_schedule.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';
import '../services/language_service.dart';
import '../main.dart';
import 'add_schedule_screen.dart';
import 'global_time_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  final String languageCode;

  const HomeScreen({super.key, required this.languageCode});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final StorageService _storageService = StorageService();
  List<MeetingSchedule> schedules = [];

  static const Color primaryColor = Color(0xFF3949AB);
  static const Color accentColor = Color(0xFFFF9800);
  static const Color backgroundColor = Color(0xFFF4F6FB);
  static const Color cardColor = Colors.white;
  static const Color silentColor = Color(0xFF5C6BC0);
  static const Color vibrationColor = Color(0xFFFFB74D);

  @override
  void initState() {
    super.initState();
    _loadSchedules();
  }

  Future<void> _loadSchedules() async {
    final loadedSchedules = await _storageService.loadSchedules();
    if (!mounted) return;
    setState(() {
      schedules = loadedSchedules;
    });
  }

  void _goToAddSchedule() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddScheduleScreen()),
    );
    _loadSchedules();
  }

  void _goToEditSchedule(MeetingSchedule schedule) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddScheduleScreen(existingSchedule: schedule),
      ),
    );
    _loadSchedules();
  }

  void _goToSettings() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SettingsScreen(languageCode: widget.languageCode),
      ),
    );
    _loadSchedules();
  }

  void _deleteSchedule(int index) async {
    final item = schedules[index];
    final notificationId =
        int.tryParse(item.id.substring(item.id.length - 6)) ?? item.id.hashCode;

    await NotificationService.cancelNotification(notificationId);

    schedules.removeAt(index);
    await _storageService.saveSchedules(schedules);
    _loadSchedules();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.languageCode == 'en'
              ? 'Schedule deleted'
              : 'শিডিউল মুছে ফেলা হয়েছে',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _toggleSchedule(int index, bool value) async {
    final item = schedules[index];
    schedules[index] = item.copyWith(enabled: value);
    await _storageService.saveSchedules(schedules);

    final notificationId =
        int.tryParse(item.id.substring(item.id.length - 6)) ?? item.id.hashCode;

    if (!value) {
      await NotificationService.cancelNotification(notificationId);
    }

    _loadSchedules();
  }

  Future<void> _changeLanguage(String code) async {
    await LanguageService.saveLanguage(code);
    if (!mounted) return;
    MyApp.setLocale(context, code);
  }

  String _formatMode(String mode, bool isEnglish) {
    if (isEnglish) {
      return mode == 'vibration' ? 'Vibration' : 'Silent';
    } else {
      return mode == 'vibration' ? 'ভাইব্রেশন' : 'সাইলেন্ট';
    }
  }

  String _formatWeekdays(List<int> days, bool isEnglish) {
    if (days.isEmpty) {
      return isEnglish ? 'No days selected' : 'কোনো দিন নির্বাচন করা হয়নি';
    }

    final en = {
      1: 'Mon',
      2: 'Tue',
      3: 'Wed',
      4: 'Thu',
      5: 'Fri',
      6: 'Sat',
      7: 'Sun',
    };

    final bn = {
      1: 'সোম',
      2: 'মঙ্গল',
      3: 'বুধ',
      4: 'বৃহস্পতি',
      5: 'শুক্র',
      6: 'শনি',
      7: 'রবি',
    };

    return days
        .map((d) => isEnglish ? en[d] ?? '' : bn[d] ?? '')
        .where((text) => text.isNotEmpty)
        .join(', ');
  }

  int get _activeCount => schedules.where((e) => e.enabled).length;

  int get _silentCount => schedules.where((e) => e.mode == 'silent').length;

  int get _vibrationCount =>
      schedules.where((e) => e.mode == 'vibration').length;

  String _nextMeetingText(bool isEnglish) {
    if (schedules.isEmpty) {
      return isEnglish ? 'No schedule' : 'কোনো শিডিউল নেই';
    }

    final activeSchedules = schedules.where((e) => e.enabled).toList();
    if (activeSchedules.isEmpty) {
      return isEnglish ? 'No active' : 'কোনো সক্রিয় নেই';
    }

    return activeSchedules.first.startTime;
  }

  @override
  Widget build(BuildContext context) {
    final isEnglish = widget.languageCode == 'en';

    final titleText =
        isEnglish ? 'Meeting Silent Scheduler' : 'মিটিং সাইলেন্ট শিডিউলার';

    final subtitleText = isEnglish
        ? 'Manage your meeting reminders beautifully'
        : 'সুন্দরভাবে আপনার মিটিং রিমাইন্ডার পরিচালনা করুন';

    final emptyText =
        isEnglish ? 'No schedules added yet' : 'এখনও কোনো শিডিউল যোগ করা হয়নি';

    final emptySubText = isEnglish
        ? 'Tap the button below to create your first meeting schedule.'
        : 'আপনার প্রথম মিটিং শিডিউল তৈরি করতে নিচের বাটনে চাপ দিন।';

    final notificationText =
        isEnglish ? 'Notification triggered!' : 'নোটিফিকেশন চালু হয়েছে!';

    final englishText = isEnglish ? 'English' : 'ইংরেজি';
    final banglaText = isEnglish ? 'Bangla' : 'বাংলা';

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Column(
        children: [
          _buildHeader(
            titleText: titleText,
            subtitleText: subtitleText,
            englishText: englishText,
            banglaText: banglaText,
          ),
          Expanded(
            child: schedules.isEmpty
                ? _buildEmptyState(
                    emptyText: emptyText,
                    emptySubText: emptySubText,
                    isEnglish: isEnglish,
                  )
                : RefreshIndicator(
                    onRefresh: _loadSchedules,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
                      children: [
                        _buildSummarySection(isEnglish),
                        const SizedBox(height: 20),
                        Text(
                          isEnglish ? 'Your Schedules' : 'আপনার শিডিউলসমূহ',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...List.generate(
                          schedules.length,
                          (index) => _buildScheduleCard(
                            schedules[index],
                            index,
                            isEnglish,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.extended(
            heroTag: 'notifyBtn',
            backgroundColor: accentColor,
            elevation: 4,
            onPressed: () {
              NotificationService.showNotification(
                'Test Meeting',
                'Your meeting is starting soon!',
              );

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(notificationText),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            icon: const Icon(Icons.notifications_active, color: Colors.white),
            label: Text(
              isEnglish ? 'Test Alert' : 'টেস্ট এলার্ট',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 12),
          FloatingActionButton.extended(
            heroTag: 'addBtn',
            backgroundColor: primaryColor,
            elevation: 4,
            onPressed: _goToAddSchedule,
            icon: const Icon(Icons.add, color: Colors.white),
            label: Text(
              isEnglish ? 'Add Schedule' : 'শিডিউল যোগ করুন',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader({
    required String titleText,
    required String subtitleText,
    required String englishText,
    required String banglaText,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF3949AB),
            Color(0xFF5C6BC0),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titleText,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 24,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitleText,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              _buildHeaderAction(
                icon: Icons.public,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const GlobalTimeScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(width: 10),
              _buildHeaderAction(
                icon: Icons.settings,
                onTap: _goToSettings,
              ),
              const SizedBox(width: 10),
              PopupMenuButton<String>(
                onSelected: _changeLanguage,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                icon: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.language, color: Colors.white),
                ),
                itemBuilder: (context) => [
                  PopupMenuItem(value: 'en', child: Text(englishText)),
                  PopupMenuItem(value: 'bn', child: Text(banglaText)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderAction({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white24,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }

  Widget _buildSummarySection(bool isEnglish) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                title: isEnglish ? 'Active' : 'সক্রিয়',
                value: '$_activeCount',
                icon: Icons.check_circle_outline,
                color: primaryColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSummaryCard(
                title: isEnglish ? 'Next Meeting' : 'পরবর্তী মিটিং',
                value: _nextMeetingText(isEnglish),
                icon: Icons.schedule,
                color: accentColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                title: isEnglish ? 'Silent' : 'সাইলেন্ট',
                value: '$_silentCount',
                icon: Icons.notifications_off,
                color: silentColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSummaryCard(
                title: isEnglish ? 'Vibration' : 'ভাইব্রেশন',
                value: '$_vibrationCount',
                icon: Icons.vibration,
                color: vibrationColor,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: color.withOpacity(0.14),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black87,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleCard(
    MeetingSchedule item,
    int index,
    bool isEnglish,
  ) {
    final bool isVibration = item.mode == 'vibration';
    final Color modeColor = isVibration ? vibrationColor : silentColor;
    final IconData modeIcon =
        isVibration ? Icons.vibration : Icons.notifications_off;

    return GestureDetector(
      onTap: () => _goToEditSchedule(item),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: item.enabled ? cardColor : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: item.enabled
                ? modeColor.withOpacity(0.18)
                : Colors.grey.shade300,
            width: 1.1,
          ),
          boxShadow: [
            BoxShadow(
              blurRadius: 16,
              color: Colors.black.withOpacity(0.05),
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: modeColor.withOpacity(0.14),
              child: Icon(
                modeIcon,
                color: modeColor,
                size: 28,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title.isEmpty
                        ? (isEnglish ? 'Untitled Meeting' : 'শিরোনামহীন মিটিং')
                        : item.title,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                      color: item.enabled ? Colors.black87 : Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${item.startTime} - ${item.endTime}',
                    style: TextStyle(
                      fontSize: 14,
                      color: item.enabled ? Colors.black87 : Colors.black45,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildChip(
                        label: _formatMode(item.mode, isEnglish),
                        color: modeColor,
                        background: modeColor.withOpacity(0.12),
                      ),
                      _buildChip(
                        label: _formatWeekdays(item.weekdays, isEnglish),
                        color: Colors.blueGrey.shade700,
                        background: Colors.blueGrey.shade50,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Text(
                        item.enabled
                            ? (isEnglish ? 'Active' : 'সক্রিয়')
                            : (isEnglish ? 'Inactive' : 'নিষ্ক্রিয়'),
                        style: TextStyle(
                          fontSize: 14,
                          color: item.enabled ? primaryColor : Colors.black45,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Switch(
                        value: item.enabled,
                        activeThumbColor: Colors.white,
                        activeTrackColor: primaryColor,
                        inactiveThumbColor: Colors.white,
                        inactiveTrackColor: Colors.grey.shade300,
                        onChanged: (value) => _toggleSchedule(index, value),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _deleteSchedule(index),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.delete_outline,
                      color: Colors.redAccent,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _goToEditSchedule(item),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.edit_outlined,
                      color: primaryColor,
                      size: 22,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChip({
    required String label,
    required Color color,
    required Color background,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12.8,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildEmptyState({
    required String emptyText,
    required String emptySubText,
    required bool isEnglish,
  }) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
      children: [
        _buildSummarySection(isEnglish),
        const SizedBox(height: 30),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(26),
            boxShadow: [
              BoxShadow(
                blurRadius: 16,
                color: Colors.black.withOpacity(0.05),
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            children: [
              CircleAvatar(
                radius: 38,
                backgroundColor: primaryColor.withOpacity(0.10),
                child: const Icon(
                  Icons.event_note_rounded,
                  size: 38,
                  color: primaryColor,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                emptyText,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                emptySubText,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 22),
              ElevatedButton.icon(
                onPressed: _goToAddSchedule,
                icon: const Icon(Icons.add),
                label: Text(
                  isEnglish ? 'Add Schedule' : 'শিডিউল যোগ করুন',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}