import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:csv/csv.dart';
import 'package:share_plus/share_plus.dart';
import '../models/models.dart';
import '../services/storage_service.dart';
import '../theme.dart';

class BoqItem {
  final String item;
  final String quantity;
  final String unit;
  final String notes;
  BoqItem(this.item, this.quantity, this.unit, this.notes);
}

class BoqGeneratorScreen extends StatefulWidget {
  const BoqGeneratorScreen({super.key});

  @override
  State<BoqGeneratorScreen> createState() => _BoqGeneratorScreenState();
}

class _BoqGeneratorScreenState extends State<BoqGeneratorScreen> {
  List<Project> _projects = [];
  Project? _selectedProject;
  List<BoqItem> _boqItems = [];

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    final projects = await StorageService.instance.getProjects();
    setState(() {
      _projects = projects;
      _selectedProject = projects.isNotEmpty ? projects.first : null;
    });
    if (_selectedProject != null) _generateBoq();
  }

  Future<void> _generateBoq() async {
    if (_selectedProject == null) return;
    final calcs = await StorageService.instance.getCalculationsForProject(_selectedProject!.id);
    final items = <BoqItem>[];

    for (final c in calcs) {
      final output = jsonDecode(c.outputJson) as Map<String, dynamic>;
      switch (c.type) {
        case 'electrical':
          items.add(BoqItem(
            'Circuit breaker — verify rating',
            '1',
            'No.',
            'Unverified protection rating; review design.',
          ));
          items.add(BoqItem(
            'Power cable — verify size and length',
            '1',
            'Run',
            output['phaseRecommendation']?.toString() ?? '',
          ));
          break;
        case 'cable':
          items.add(BoqItem(
            'Cable ${output['cableSize'] ?? '-'}',
            '1',
            'Run',
            output['voltageDropWarning']?.toString() ?? '',
          ));
          break;
        case 'lighting':
          items.add(BoqItem(
            'LED Light Fitting (${output['wattsPerFitting'] ?? 18} W)',
            '${output['fittingsRequired'] ?? '-'}',
            'No.',
            'Estimated total ${output['estimatedWattage'] ?? '-'} W',
          ));
          break;
        case 'plumbing':
          items.add(BoqItem(
            'Pipe — verify nominal diameter and length',
            '1',
            'Run',
            output['flowEstimate']?.toString() ?? '',
          ));
          break;
        case 'ac':
          items.add(BoqItem(
            'Air Conditioning Unit (${output['recommendedSizeBtu'] ?? '-'} BTU/h)',
            '${output['unitCount'] ?? 1}',
            'No.',
            'Cooling load ${(output['coolingLoadKw'] as num?)?.toStringAsFixed(2) ?? '-'} kW',
          ));
          break;
      }
    }

    if (mounted) setState(() => _boqItems = items);
  }

  Future<void> _exportPdf() async {
    if (_boqItems.isEmpty) return;
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        build: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Bill of Quantities',
                style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
            pw.Text('Project: ${_selectedProject?.name ?? '-'}'),
            pw.SizedBox(height: 16),
            pw.Table.fromTextArray(
              headers: ['Item', 'Quantity', 'Unit', 'Notes'],
              data: _boqItems
                  .map((e) => [e.item, e.quantity, e.unit, e.notes])
                  .toList(),
              cellStyle: const pw.TextStyle(fontSize: 9),
              headerStyle: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
              cellAlignment: pw.Alignment.centerLeft,
            ),
          ],
        ),
      ),
    );
    final bytes = await doc.save();
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/BOQ_${_selectedProject?.name ?? 'project'}.pdf');
    await file.writeAsBytes(bytes);
    await Printing.sharePdf(bytes: bytes, filename: file.path.split('/').last);
  }

  Future<void> _exportCsv() async {
    if (_boqItems.isEmpty) return;
    final rows = <List<String>>[
      ['Item', 'Quantity', 'Unit', 'Notes'],
      ..._boqItems.map((e) => [e.item, e.quantity, e.unit, e.notes]),
    ];
    final csv = const ListToCsvConverter().convert(rows);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/BOQ_${_selectedProject?.name ?? 'project'}.csv');
    await file.writeAsString(csv);
    await Share.shareXFiles([XFile(file.path)], text: 'BOQ Export (CSV — open in Excel)');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('BOQ Generator')),
      body: _projects.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No projects with saved calculations yet.\nSave a calculation from any tool first.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: DropdownButtonFormField<Project>(
                    value: _selectedProject,
                    decoration: const InputDecoration(labelText: 'Project'),
                    items: _projects
                        .map((p) => DropdownMenuItem(value: p, child: Text(p.name)))
                        .toList(),
                    onChanged: (p) {
                      setState(() => _selectedProject = p);
                      _generateBoq();
                    },
                  ),
                ),
                Expanded(
                  child: _boqItems.isEmpty
                      ? const Center(child: Text('No calculations saved to this project.'))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _boqItems.length,
                          itemBuilder: (context, i) {
                            final item = _boqItems[i];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.item,
                                        style: const TextStyle(fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 4),
                                    Text('Qty: ${item.quantity}  •  Unit: ${item.unit}',
                                        style: const TextStyle(color: AppColors.midGrey, fontSize: 13)),
                                    if (item.notes.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(item.notes,
                                          style: const TextStyle(color: Colors.black54, fontSize: 12)),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
                if (_boqItems.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _exportCsv,
                            icon: const Icon(Icons.table_chart_outlined),
                            label: const Text('Export Excel/CSV'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _exportPdf,
                            icon: const Icon(Icons.picture_as_pdf_outlined),
                            label: const Text('Export PDF'),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}
