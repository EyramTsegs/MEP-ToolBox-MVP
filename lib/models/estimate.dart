/// Offline costing. Currency is GHS; all rates are user supplied.
double _number(Object? v) => (v as num).toDouble();
void _nonNegative(double n) {
  if (!n.isFinite || n < 0 || n > 1e12) throw ArgumentError('Invalid quantity, rate or allowance.');
}
double money(double n) {
  if (!n.isFinite || n.abs() > 1e14) throw ArgumentError('Amount out of range.');
  return (n * 100).round() / 100;
}
class EstimateLine {
  final String description, unit, notes;
  final double quantity, materialRate, labourRate;
  EstimateLine(this.description, this.unit, this.quantity, this.materialRate,
      this.labourRate, [this.notes = '']) {
    if (description.trim().isEmpty || unit.trim().isEmpty) throw ArgumentError('Enter description and unit.');
    for (final n in [quantity, materialRate, labourRate]) { _nonNegative(n); }
    money(quantity * materialRate); money(quantity * labourRate);
  }
  double get material => money(quantity * materialRate);
  double get labour => money(quantity * labourRate);
  double get total => money(material + labour);
  Map<String, dynamic> toJson() => {'description':description,'unit':unit,'quantity':quantity,
    'materialRate':materialRate,'labourRate':labourRate,'notes':notes};
  factory EstimateLine.fromJson(Map<String,dynamic> m) => EstimateLine(m['description'] as String,
    m['unit'] as String,_number(m['quantity']),_number(m['materialRate']),_number(m['labourRate']),m['notes'] as String? ?? '');
}
class Estimate {
  final List<EstimateLine> lines;
  final Set<String> importedCalculationIds;
  final double wastePercent, overheadPercent, profitPercent, taxPercent, transport;
  final String company, preparedBy;
  Estimate({List<EstimateLine> lines = const [], this.wastePercent = 0, this.overheadPercent = 0,
    this.profitPercent = 0, this.taxPercent = 0, this.transport = 0,
    this.company = '', this.preparedBy = '', Iterable<String> importedCalculationIds = const []}) : lines = List.unmodifiable(lines), importedCalculationIds=Set.unmodifiable(importedCalculationIds) {
    for (final n in [wastePercent,overheadPercent,profitPercent,taxPercent,transport]) { _nonNegative(n); }
    for (final n in [wastePercent,overheadPercent,profitPercent,taxPercent]) {
      if (n > 1000) throw ArgumentError('Percentage cannot exceed 1000.');
    }
    grandTotal;
  }
  double get materials => money(lines.fold<double>(0,(s,l)=>s+l.material));
  double get labour => money(lines.fold<double>(0,(s,l)=>s+l.labour));
  double get waste => money(materials*wastePercent/100);
  double get direct => money(materials+labour+waste+money(transport));
  double get overhead => money(direct*overheadPercent/100);
  double get profit => money((direct+overhead)*profitPercent/100);
  double get beforeTax => money(direct+overhead+profit);
  double get tax => money(beforeTax*taxPercent/100);
  double get grandTotal => money(beforeTax+tax);
  Estimate remapImportedCalculations(Map<String,String> ids)=>Estimate(lines:lines,wastePercent:wastePercent,overheadPercent:overheadPercent,profitPercent:profitPercent,taxPercent:taxPercent,transport:transport,company:company,preparedBy:preparedBy,importedCalculationIds:importedCalculationIds.map((id)=>ids[id]??id));
  Map<String,dynamic> toJson()=>{'importedCalculationIds':importedCalculationIds.toList(),'lines':lines.map((l)=>l.toJson()).toList(),
    'wastePercent':wastePercent,'overheadPercent':overheadPercent,'profitPercent':profitPercent,
    'taxPercent':taxPercent,'transport':transport,'company':company,'preparedBy':preparedBy};
  factory Estimate.fromJson(Map<String,dynamic> m)=>Estimate(
    lines:(m['lines'] as List).map((v)=>EstimateLine.fromJson(Map<String,dynamic>.from(v as Map))).toList(),
    wastePercent:_number(m['wastePercent']),overheadPercent:_number(m['overheadPercent']),
    profitPercent:_number(m['profitPercent']),taxPercent:_number(m['taxPercent']),
    transport:_number(m['transport']),company:m['company'] as String? ?? '',preparedBy:m['preparedBy'] as String? ?? '',importedCalculationIds:(m['importedCalculationIds'] as List? ?? const []).cast<String>());
}
