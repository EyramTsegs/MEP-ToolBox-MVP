import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';
import '../services/storage_service.dart';
import '../theme.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  List<Project> _projects = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final projects = await StorageService.instance.getProjects();
    if (mounted) setState(() => _projects = projects);
  }

  Future<void> _createProject() async {
    final nameCtrl = TextEditingController();
    String type = 'residential';
    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('New Project'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Project Name'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: type,
                decoration: const InputDecoration(labelText: 'Type'),
                items: const [
                  DropdownMenuItem(value: 'residential', child: Text('Residential')),
                  DropdownMenuItem(value: 'commercial', child: Text('Commercial')),
                ],
                onChanged: (v) => setState(() => type = v ?? 'residential'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(100, 44)),
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty) return;
                await StorageService.instance.saveProject(Project(
                  id: const Uuid().v4(),
                  name: nameCtrl.text.trim(),
                  type: type,
                  createdAt: DateTime.now(),
                ));
                if (ctx.mounted) Navigator.pop(ctx);
                _load();
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteProject(Project p) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Project?'),
        content: Text('This will remove "${p.name}" and all its saved calculations.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await StorageService.instance.deleteProject(p.id);
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Projects'),
        actions: [
          IconButton(onPressed: _createProject, icon: const Icon(Icons.add)),
        ],
      ),
      body: _projects.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.folder_open, size: 56, color: Colors.black26),
                  const SizedBox(height: 12),
                  const Text('No projects yet'),
                  const SizedBox(height: 16),
                  ElevatedButton(onPressed: _createProject, child: const Text('Create Project')),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _projects.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final p = _projects[i];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primaryBlue.withOpacity(0.1),
                      child: Icon(
                        p.type == 'commercial' ? Icons.apartment : Icons.home,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                    title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(
                        '${p.type[0].toUpperCase()}${p.type.substring(1)} • ${DateFormat.yMMMd().format(p.createdAt)}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                      onPressed: () => _deleteProject(p),
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ProjectDetailScreen(project: p)),
                    ).then((_) => _load()),
                  ),
                );
              },
            ),
    );
  }
}

class ProjectDetailScreen extends StatefulWidget {
  final Project project;
  const ProjectDetailScreen({super.key, required this.project});

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  List<CalculationRecord> _calcs = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final calcs = await StorageService.instance.getCalculationsForProject(widget.project.id);
    if (mounted) setState(() => _calcs = calcs);
  }

  IconData _iconFor(String type) {
    switch (type) {
      case 'electrical':
        return Icons.electrical_services;
      case 'cable':
        return Icons.cable;
      case 'lighting':
        return Icons.lightbulb_outline;
      case 'plumbing':
        return Icons.plumbing;
      case 'ac':
        return Icons.ac_unit;
      default:
        return Icons.calculate;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.project.name)),
      body: _calcs.isEmpty
          ? const Center(child: Text('No calculations saved to this project yet.'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _calcs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final c = _calcs[i];
                return Card(
                  child: ListTile(
                    leading: Icon(_iconFor(c.type), color: AppColors.primaryBlue),
                    title: Text(
                        '${c.type[0].toUpperCase()}${c.type.substring(1)} Calculation'),
                    subtitle: Text(DateFormat.yMMMd().add_jm().format(c.createdAt)),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CalculationDetailScreen(record: c))),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                      onPressed: () async {
                        await StorageService.instance.deleteCalculation(c.id);
                        _load();
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class CalculationDetailScreen extends StatelessWidget {
 final CalculationRecord record;
 const CalculationDetailScreen({super.key,required this.record});
 String pretty(String raw){
  try{return const JsonEncoder.withIndent('  ').convert(jsonDecode(raw));}
  catch(_){return raw;}
 }
 @override
 Widget build(BuildContext context){
  final input=pretty(record.inputJson),output=pretty(record.outputJson);
  return Scaffold(appBar:AppBar(title:Text(record.type),actions:[
    IconButton(tooltip:'Copy calculation',icon:const Icon(Icons.copy),onPressed:() async {
      await Clipboard.setData(ClipboardData(text:'${record.type}\nInputs\n$input\nResults\n$output'));
      if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Calculation copied.')));
    })]),body:ListView(padding:const EdgeInsets.all(16),children:[
    Text('Inputs',style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:8),SelectableText(input),
    const SizedBox(height:20),Text('Results',style:Theme.of(context).textTheme.titleLarge),
    const SizedBox(height:8),SelectableText(output),
    const SizedBox(height:16),const Text('Saved results reflect the original calculation and assumptions. Verify before use.')
  ]));
 }
}
