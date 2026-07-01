import 'package:flutter/material.dart';
import '../theme.dart';
import 'electrical_load_screen.dart';
import 'cable_sizing_screen.dart';
import 'lighting_design_screen.dart';
import 'plumbing_sizing_screen.dart';
import 'ac_calculator_screen.dart';
import 'boq_generator_screen.dart';

class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tools = <_ToolListItem>[
      _ToolListItem('Electrical Load Calculator', 'Load, current, breaker & cable sizing',
          Icons.electrical_services, (ctx) => const ElectricalLoadScreen()),
      _ToolListItem('Cable Sizing Tool', 'Cable size from load, distance & material',
          Icons.cable, (ctx) => const CableSizingScreen()),
      _ToolListItem('Lighting Design Tool', 'Fittings, wattage & spacing',
          Icons.lightbulb_outline, (ctx) => const LightingDesignScreen()),
      _ToolListItem('Plumbing Sizing Tool', 'Pipe diameter from fixture count',
          Icons.plumbing, (ctx) => const PlumbingSizingScreen()),
      _ToolListItem('Air Conditioning Calculator', 'Cooling load & AC unit size',
          Icons.ac_unit, (ctx) => const AcCalculatorScreen()),
      _ToolListItem('BOQ Generator', 'Generate a bill of quantities',
          Icons.receipt_long, (ctx) => const BoqGeneratorScreen()),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Tools')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: tools.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final t = tools[i];
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.primaryBlue.withOpacity(0.1),
                child: Icon(t.icon, color: AppColors.primaryBlue),
              ),
              title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(t.subtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: t.builder)),
            ),
          );
        },
      ),
    );
  }
}

class _ToolListItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final WidgetBuilder builder;
  _ToolListItem(this.title, this.subtitle, this.icon, this.builder);
}
