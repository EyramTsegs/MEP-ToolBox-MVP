import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets/tool_card.dart';
import 'electrical_load_screen.dart';
import 'cable_sizing_screen.dart';
import 'lighting_design_screen.dart';
import 'plumbing_sizing_screen.dart';
import 'ac_calculator_screen.dart';
import 'boq_generator_screen.dart';
import 'projects_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tools = <_ToolItem>[
      _ToolItem('Electrical Load\nCalculator', Icons.electrical_services,
          (ctx) => const ElectricalLoadScreen()),
      _ToolItem('Cable Sizing\nTool', Icons.cable, (ctx) => const CableSizingScreen()),
      _ToolItem('Lighting Design\nTool', Icons.lightbulb_outline,
          (ctx) => const LightingDesignScreen()),
      _ToolItem('Plumbing Sizing\nTool', Icons.plumbing, (ctx) => const PlumbingSizingScreen()),
      _ToolItem('Air Conditioning\nCalculator', Icons.ac_unit, (ctx) => const AcCalculatorScreen()),
      _ToolItem('BOQ\nGenerator', Icons.receipt_long, (ctx) => const BoqGeneratorScreen()),
      _ToolItem('Saved\nProjects', Icons.folder_open, (ctx) => const ProjectsScreen()),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('MEP Toolbox'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.deepBlue, AppColors.primaryBlue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('MEP Toolbox',
                      style: TextStyle(
                          color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text('Fast Engineering Calculations',
                      style: TextStyle(color: Colors.white70, fontSize: 14)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text('Tools', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: tools.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 1.0,
              ),
              itemBuilder: (context, i) {
                final tool = tools[i];
                return ToolCard(
                  icon: tool.icon,
                  title: tool.title,
                  onTap: () => Navigator.push(
                      context, MaterialPageRoute(builder: tool.builder)),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ToolItem {
  final String title;
  final IconData icon;
  final WidgetBuilder builder;
  _ToolItem(this.title, this.icon, this.builder);
}
