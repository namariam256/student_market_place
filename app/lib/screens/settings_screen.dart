import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/catalog_provider.dart';
import '../providers/session_provider.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/campus_scaffold.dart';
import '../widgets/card_box.dart';
import '../widgets/screen_head.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _url;
  String _status = '';
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _url = TextEditingController(text: context.read<ApiClient>().baseUrl);
  }

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  Future<void> _saveAndTest() async {
    final session = context.read<SessionProvider>();
    final auth = context.read<AuthService>();
    final catalog = context.read<CatalogProvider>();
    setState(() {
      _busy = true;
      _status = 'Testing connection...';
    });
    await session.setBaseUrl(_url.text);
    try {
      await auth.health();
      if (!mounted) return;
      setState(() => _status = 'Connected successfully to ${session.api.baseUrl}');
      if (session.isLoggedIn) catalog.load(silent: true);
    } on ApiException catch (e) {
      if (mounted) setState(() => _status = 'Connection failed: ${e.message}');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _infoRow(String label, String value, {bool first = false}) => Padding(
        padding: EdgeInsets.only(top: first ? 0 : 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: AppText.body(size: 11, color: AppColors.muted)),
            Text(value, style: AppText.body(size: 11, weight: FontWeight.w700)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return CampusScaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(17, 17, 17, 24),
        children: [
          ScreenHead(
            title: 'Settings & connection',
            onBack: () => Navigator.of(context).pop(),
          ),
          CardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Backend connection', style: AppText.head()),
                const SizedBox(height: 12),
                Text(
                  "Connect the app to your FastAPI server. Android emulator default: 10.0.2.2:8000. On a physical phone, use your computer's LAN IP, for example http://192.168.1.10:8000.",
                  style: AppText.body(size: 10, color: AppColors.muted, height: 1.6),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 6),
                  child: Text('API base URL',
                      style: AppText.body(size: 11, weight: FontWeight.w800)),
                ),
                TextField(
                  controller: _url,
                  keyboardType: TextInputType.url,
                  autocorrect: false,
                  style: AppText.body(size: 13),
                  decoration: fieldDecoration(hint: 'http://10.0.2.2:8000'),
                ),
                const SizedBox(height: 12),
                AppButton(label: 'Save & test connection', onPressed: _saveAndTest, loading: _busy),
                const SizedBox(height: 10),
                Text(_status.isEmpty ? 'Current address: ${context.read<ApiClient>().baseUrl}' : _status,
                    style: AppText.body(size: 10, color: AppColors.muted, height: 1.5)),
              ],
            ),
          ),
          CardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('App information', style: AppText.head()),
                const SizedBox(height: 12),
                _infoRow('Frontend', 'Flutter mobile app', first: true),
                _infoRow('Backend', 'FastAPI + MySQL'),
                _infoRow('API version', '1.0.0'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
