import 'dart:math' as math;
/// Rule-based MEP calculation engine.
/// All formulas here follow simplified field-engineering rules of thumb
/// as specified in the app requirements. These are quick-estimate tools,
/// not a replacement for full design calculations / local code compliance.


class ElectricalLoadResult {
  final double totalLoadKw;
  final double totalLoadKva;
  final double currentAmps;
  final double breakerSizeAmps;
  final String cableSize;
  final String phaseRecommendation;

  ElectricalLoadResult({
    required this.totalLoadKw,
    required this.totalLoadKva,
    required this.currentAmps,
    required this.breakerSizeAmps,
    required this.cableSize,
    required this.phaseRecommendation,
  });
}

class Calculators {
  static void validate(double value, String label, {bool positive = false}) {
    if (!value.isFinite || value < 0 || (positive && value == 0)) {
      throw ArgumentError('Invalid $label');
    }
  }

  /// ---------------- Electrical Load Calculator ----------------
  static ElectricalLoadResult electricalLoad({
    required double lightingW,
    required int socketCount,
    double socketWattEach = 200, // assumed diversified load per socket outlet
    required double acLoadKw,
    required double waterHeaterKw,
    required double otherLoadKw,
    required int voltage, // 230 or 400
    double powerFactor = 0.9,
  }) {
    for (final value in [lightingW, socketCount.toDouble(), socketWattEach, acLoadKw, waterHeaterKw, otherLoadKw]) {
      validate(value, 'load');
    }
    validate(powerFactor, 'power factor', positive: true);
    if (powerFactor > 1 || ![230, 400].contains(voltage)) throw ArgumentError('Invalid supply or power factor');
    final socketLoadW = socketCount * socketWattEach;
    final totalW = lightingW + socketLoadW + (acLoadKw * 1000) +
        (waterHeaterKw * 1000) + (otherLoadKw * 1000);
    final totalKw = totalW / 1000;
    validate(totalKw, 'total load', positive: true);
    final totalKva = totalKw / powerFactor;

    double current;
    String phase;
    if (voltage == 400) {
      // three-phase current: I = P / (sqrt(3) * V * pf)
      current = (totalKw * 1000) / (math.sqrt(3) * 400 * powerFactor);
      phase = 'Three-Phase (400V) recommended';
    } else {
      current = (totalKw * 1000) / (230 * powerFactor);
      phase = totalKw > 10
          ? 'Load exceeds typical single-phase capacity — consider Three-Phase'
          : 'Single-Phase (230V) is sufficient';
    }

    final breakerSize = current; // legacy field stores design current, not a breaker rating
    const cableSize = 'Requires verified ampacity';

    return ElectricalLoadResult(
      totalLoadKw: totalKw,
      totalLoadKva: totalKva,
      currentAmps: current,
      breakerSizeAmps: breakerSize,
      cableSize: cableSize,
      phaseRecommendation: '$phase. Preliminary design current only; verify breaker, cable, fault protection and demand separately.',
    );
  }

  /// Lookup table used both by Electrical Load Calculator and Cable Sizing Tool
  static String cableSizeFromAmps(double amps) {
    if (amps <= 16) return '2.5 mm²';
    if (amps <= 25) return '4 mm²';
    if (amps <= 32) return '6 mm²';
    if (amps <= 40) return '10 mm²';
    if (amps <= 63) return '16 mm²';
    return '25 mm² or higher — verify with derating tables';
  }

  /// One step up the standard cable size ladder (for long-distance runs)
  static const List<String> _cableLadder = [
    '2.5 mm²', '4 mm²', '6 mm²', '10 mm²', '16 mm²', '25 mm²', '35 mm²'
  ];

  static String upgradeCableSize(String current) {
    final idx = _cableLadder.indexOf(current);
    if (idx == -1 || idx == _cableLadder.length - 1) return current;
    return _cableLadder[idx + 1];
  }

  /// Resistive voltage-drop screening for an entered trial conductor.
  static Map<String, String> cableSizing({
    required double amps, required double distanceMeters,
    required String installationType, required String material,
    double areaMm2 = 2.5, int voltage = 230, double maxDropPercent = 3,
  }) {
    validate(amps, 'current', positive: true);
    validate(distanceMeters, 'one-way length', positive: true);
    validate(areaMm2, 'conductor area', positive: true);
    validate(maxDropPercent, 'drop limit', positive: true);
    if (maxDropPercent > 100 || ![230, 400].contains(voltage)) throw ArgumentError('Invalid supply or drop limit');
    final metal = material.toLowerCase();
    if (!['copper', 'aluminium'].contains(metal)) throw ArgumentError('Invalid conductor material');
    final rho = metal == 'copper' ? 0.01724 : 0.0282;
    final drop = (voltage == 400 ? math.sqrt(3) : 2) * amps * rho * distanceMeters / areaMm2;
    final percent = 100 * drop / voltage;
    return {
      'cableSize': '$areaMm2 mm² (trial only)',
      'voltageDrop': '${drop.toStringAsFixed(2)} V',
      'voltageDropPercent': '${percent.toStringAsFixed(2)}%',
      'voltageDropWarning': percent > maxDropPercent ? 'Exceeds entered drop limit.' : 'Within entered limit at assumed conditions.',
      'note': 'Resistive estimate at 20°C, unity PF; reactance omitted. Installation: $installationType. Verify ampacity, derating and fault protection separately.',
    };
  }

  /// ---------------- Lighting Design Tool ----------------
  static Map<String, dynamic> lightingDesign({
    required String roomType,
    required double areaSqm,
    required double luxLevel,
    double lumensPerFitting = 3000,
    double wattsPerFitting = 18,
    double utilisationFactor = 0.7,
    double maintenanceFactor = 0.8,
  }) {
    for (final n in [areaSqm, luxLevel, lumensPerFitting, wattsPerFitting, utilisationFactor, maintenanceFactor]) {
      validate(n, 'lighting input', positive: true);
    }
    if (utilisationFactor > 1 || maintenanceFactor > 1) throw ArgumentError('Factors must be at most 1');
    final fittingsExact = (luxLevel * areaSqm) / (lumensPerFitting * utilisationFactor * maintenanceFactor);
    final fittingsRequired = fittingsExact.ceil();
    // Assume ~18W LED fitting producing ~3000 lumens as a default reference
    final estimatedWattage = fittingsRequired * wattsPerFitting;

    // simple spacing recommendation: sqrt(area / fittings) gives approx grid spacing
    final spacing = fittingsRequired > 0
        ? (areaSqm / fittingsRequired).abs()
        : areaSqm;
    final spacingMeters = spacing > 0 ? math.sqrt(spacing) : 0.0;

    return {
      'fittingsRequired': fittingsRequired,
      'estimatedWattage': estimatedWattage,
      'wattsPerFitting': wattsPerFitting,
      'spacingMeters': spacingMeters,
    };
  }

  /// ---------------- Plumbing Sizing Tool ----------------
  static Map<String, String> plumbingSizing({
    required String fixtureType,
    required int quantity,
  }) {
    validate(quantity.toDouble(), 'fixture count', positive: true);
    const flows = {'sink': 0.15, 'wc': 0.10, 'shower': 0.15, 'basin': 0.10};
    final flow = flows[fixtureType];
    if (flow == null) throw ArgumentError('Unknown fixture');
    final total = flow * quantity;
    const velocity = 1.5;
    final diameter = 1000 * math.sqrt(4 * total / 1000 / (math.pi * velocity));
    return {
      'pipeDiameter': '${diameter.toStringAsFixed(1)} mm theoretical bore',
      'flowEstimate': '${total.toStringAsFixed(2)} L/s at simultaneous use. Assumed $flow L/s per fixture and 1.5 m/s. Verify actual fixture flow, pressure loss and nominal pipe size.',
    };
  }

  /// ---------------- Air Conditioning Calculator ----------------
  static Map<String, dynamic> acLoad({
    required String roomType,
    required double areaSqm,
    required double ceilingHeight,
    required int occupants,
    required bool sunExposure,
    required String equipmentLoad, // low / medium / high
  }) {
    validate(areaSqm, 'area', positive: true);
    validate(ceilingHeight, 'ceiling height', positive: true);
    validate(occupants.toDouble(), 'occupants');
    double baseBtu = areaSqm * 750;

    // ceiling height adjustment: standard assumed 2.7m, scale linearly
    baseBtu *= (ceilingHeight / 2.7);

    if (sunExposure) baseBtu *= 1.125; // +12.5% mid of 10-15%

    if (occupants > 0) {
      baseBtu *= (1 + (occupants * 0.02)); // ~2% per occupant, capped implicitly
    }

    double equipmentFactor;
    switch (equipmentLoad.toLowerCase()) {
      case 'high':
        equipmentFactor = 1.20;
        break;
      case 'medium':
        equipmentFactor = 1.15;
        break;
      default:
        equipmentFactor = 1.10;
    }
    baseBtu *= equipmentFactor;

    final coolingKw = baseBtu / 3412.14;

    final standardSizes = [9000, 12000, 18000, 24000, 36000];
    final unitCount = (baseBtu / standardSizes.last).ceil();
    int recommended = standardSizes.last;
    for (final size in standardSizes) {
      if (baseBtu <= size * unitCount) {
        recommended = size;
        break;
      }
    }

    return {
      'coolingLoadBtu': baseBtu,
      'coolingLoadKw': coolingKw,
      'recommendedSizeBtu': recommended,
      'unitCount': unitCount,
      'totalCapacityBtu': recommended * unitCount,
    };
  }
}
