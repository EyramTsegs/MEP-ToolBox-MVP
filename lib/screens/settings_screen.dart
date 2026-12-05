import 'backup_screen.dart';
import 'equipment_library_screen.dart';
import 'company_screen.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _version = '';

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((info) {
      if (mounted) setState(() => _version = 'v${info.version} (${info.buildNumber})');
    }).catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.engineering, color: AppColors.primaryBlue, size: 32),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('MEP Toolbox',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      Text(_version.isEmpty ? 'MVP Build' : _version,
                          style: const TextStyle(color: AppColors.midGrey)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(child:ListTile(leading:const Icon(Icons.business),title:const Text('Company profile'),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const CompanyScreen())))),
          const SizedBox(height:10),
          Card(child:ListTile(leading:const Icon(Icons.inventory_2),title:const Text('Equipment reference library'),subtitle:const Text('Store sourced manufacturer specifications'),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const EquipmentLibraryScreen())))),
          const SizedBox(height:10),
          Card(child:ListTile(leading:const Icon(Icons.backup),title:const Text('Backup & restore'),subtitle:const Text('Export or import your local project data'),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const BackupScreen())))),
          const SizedBox(height:10),
          const Card(
            child: ListTile(
              leading: Icon(Icons.wifi_off_outlined, color: AppColors.midGrey),
              title: Text('Offline Mode'),
              subtitle: Text('All calculations and projects are stored locally on this device.'),
            ),
          ),
          const SizedBox(height: 10),
          const Card(
            child: ListTile(
              leading: Icon(Icons.lock_open_outlined, color: AppColors.midGrey),
              title: Text('No Account Required'),
              subtitle: Text('This MVP works without sign-in. Login/cloud sync can be added later.'),
            ),
          ),
          const SizedBox(height: 10),
          const Card(
            child: ListTile(
              leading: Icon(Icons.info_outline, color: AppColors.midGrey),
              title: Text('About'),
              subtitle: Text(
                  'Rule-based engineering estimator for field MEP work. Results are quick estimates — verify against full design calculations and local code before construction.'),
            ),
          ),
        ],
      ),
    );
  }
}
