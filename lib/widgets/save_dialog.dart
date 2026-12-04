import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';
import '../utils/space_catalog.dart';
import '../services/storage_service.dart';

/// Shows a dialog letting the user save the current calculation
/// to an existing project, or create a new project on the fly.
Future<void> showSaveCalculationDialog(
  BuildContext context, {
  required String calcType,
  required Map<String, dynamic> inputData,
  required Map<String, dynamic> outputData,
}) async {
  final projects = await StorageService.instance.getProjects();
  if (!context.mounted) return;
  String? selectedProjectId = projects.isNotEmpty ? projects.first.id : null;
  final newProjectController = TextEditingController();
  final locationFields = [for(var i=0;i<4;i++) TextEditingController()];
  locationFields[3].text=(inputData['roomType']??inputData['Room']??'').toString();
  bool saving=false;
  String? error;
  String newProjectType = (inputData['buildingCategory']??inputData['Building category']??'Residential').toString().toLowerCase();
  if(!spaceCatalog.keys.any((c)=>c.toLowerCase()==newProjectType))newProjectType='residential';
  bool creatingNew = projects.isEmpty;

  try { await showDialog(
    barrierDismissible: false,
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: const Text('Save to Project'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (projects.isNotEmpty) ...[
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('Existing')),
                    ButtonSegment(value: true, label: Text('New')),
                  ],
                  selected: {creatingNew},
                  onSelectionChanged: saving ? null : (values) =>
                      setState(() => creatingNew = values.first),
                ),
              ],
              if (!creatingNew && projects.isNotEmpty)
                DropdownButtonFormField<String>(
                  initialValue: selectedProjectId,
                  decoration: const InputDecoration(labelText: 'Project'),
                  items: projects
                      .map((p) => DropdownMenuItem(value: p.id, child: Text(p.name)))
                      .toList(),
                  onChanged: (v) => setState(() => selectedProjectId = v),
                ),
              if (creatingNew) ...[
                TextField(
                  controller: newProjectController,
                  decoration: const InputDecoration(labelText: 'New Project Name'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: newProjectType,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: [for(final category in spaceCatalog.keys) DropdownMenuItem(value:category.toLowerCase(),child:Text(category))],
                  onChanged: (v) => setState(() => newProjectType = v!),
                ),
              ],
              for(var i=0;i<locationFields.length;i++) Padding(padding:const EdgeInsets.only(top:10),child:TextField(controller:locationFields[i],decoration:InputDecoration(labelText:['Calculation label (optional)','Building','Floor','Room'][i]))),
              if(error!=null)Text(error!),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: saving ? null : () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(minimumSize: const Size(100, 44)),
            onPressed: saving ? null : () async {
              if(creatingNew && newProjectController.text.trim().isEmpty){setState(()=>error='Enter a project name.');return;}
              setState((){saving=true;error=null;});
              try {
              String projectId;
              if (creatingNew) {
                if (newProjectController.text.trim().isEmpty) return;
                final project = Project(
                  id: const Uuid().v4(),
                  name: newProjectController.text.trim(),
                  type: newProjectType,
                  createdAt: DateTime.now(),
                );
                await StorageService.instance.saveProject(project);
                projectId = project.id;
              } else {
                if (selectedProjectId == null) return;
                projectId = selectedProjectId!;
              }

              final calc = CalculationRecord(
                id: const Uuid().v4(),
                projectId: projectId,
                type: calcType,
                inputJson: jsonEncode(inputData),
                outputJson: jsonEncode(outputData),
                label:locationFields[0].text.trim(), building:locationFields[1].text.trim(), floor:locationFields[2].text.trim(), room:locationFields[3].text.trim(),
                createdAt: DateTime.now(),
              );
              await StorageService.instance.saveCalculation(calc);

              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Calculation saved.')),
                );
              }
              }catch(e){if(ctx.mounted)setState((){saving=false;error='Unable to save calculation.';});}
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  ); } finally {newProjectController.dispose();for(final c in locationFields){c.dispose();}}
}
