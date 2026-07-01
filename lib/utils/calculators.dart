/// Rule-based MEP calculation engine.
/// All formulas here follow simplified field-engineering rules of thumb
/// as specified in the app requirements. These are quick-estimate tools,
/// not a replacement for full design calculations / local code compliance.
library calculators;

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
  /// ---------------- Electrical Load Calculator ----------------
  static ElectricalLoadResult electricalLoad({
    required double lightingW,
    required int socketCount,
    double socketWattEach = 200, // assumed diversified load per socket outlet
    required double acLoadKw,
    required double waterHeaterKw,
    required double otherLoadKw,
    required int voltage, // 230 or 400
  }) {
    final socketLoadW = socketCount * socketWattEach;
    final totalW = lightingW + socketLoadW + (acLoadKw * 1000) +
        (waterHeaterKw * 1000) + (otherLoadKw * 1000);
    final totalKw = totalW / 1000;
    final totalKva = totalKw / 0.9; // assumed 0.9 power factor

    double current;
    String phase;
    if (voltage == 400) {
      // three-phase current: I = P / (sqrt(3) * V * pf)
      current = (totalKw * 1000) / (1.732 * 400 * 0.9);
      phase = 'Three-Phase (400V) recommended';
    } else {
      current = (totalKw * 1000) / (230 * 0.9);
      phase = totalKw > 10
          ? 'Load exceeds typical single-phase capacity — consider Three-Phase'
          : 'Single-Phase (230V) is sufficient';
    }

    final breakerSize = current * 1.25;
    final cableSize = cableSizeFromAmps(breakerSize);

    return ElectricalLoadResult(
      totalLoadKw: totalKw,
      totalLoadKva: totalKva,
      currentAmps: current,
      breakerSizeAmps: breakerSize,
      cableSize: cableSize,
      phaseRecommendation: phase,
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

  /// ---------------- Cable Sizing Tool ----------------
  static Map<String, String> cableSizing({
    required double amps,
    required double distanceMeters,
    required String installationType, // conduit / tray / buried
    required String material, // copper / aluminium
  }) {
    String size = cableSizeFromAmps(amps);
    bool upgraded = false;

    if (distanceMeters > 30) {
      size = upgradeCableSize(size);
      upgraded = true;
    }

    // Aluminium conducts less efficiently — bump one size as a simple rule
    if (material.toLowerCase() == 'aluminium') {
      size = upgradeCableSize(size);
    }

    final voltageDropWarning = distanceMeters > 50
        ? 'Run exceeds 50m — voltage drop risk is high. Verify with full VD calculation.'
        : distanceMeters > 30
            ? 'Run exceeds 30m — cable size upgraded as a precaution.'
            : 'Voltage drop risk is low for this distance.';

    return {
      'cableSize': size,
      'voltageDropWarning': voltageDropWarning,
      'note': upgraded
          ? 'Size upgraded due to distance > 30m.'
          : 'Standard sizing applied for installation type: $installationType.',
    };
  }

  /// ---------------- Lighting Design Tool ----------------
  static Map<String, dynamic> lightingDesign({
    required String roomType,
    required double areaSqm,
    required double luxLevel,
    double lumensPerFitting = 3000,
  }) {
    final fittingsExact = (luxLevel * areaSqm) / lumensPerFitting;
    final fittingsRequired = fittingsExact.ceil();
    // Assume ~18W LED fitting producing ~3000 lumens as a default reference
    final estimatedWattage = fittingsRequired * 18;

    // simple spacing recommendation: sqrt(area / fittings) gives approx grid spacing
    final spacing = fittingsRequired > 0
        ? (areaSqm / fittingsRequired).abs()
        : areaSqm;
    final spacingMeters = spacing > 0 ? _sqrt(spacing) : 0.0;

    return {
      'fittingsRequired': fittingsRequired,
      'estimatedWattage': estimatedWattage,
      'spacingMeters': spacingMeters,
    };
  }

  static double _sqrt(double value) {
    if (value <= 0) return 0;
    double x = value;
    double y = 1;
    const e = 0.0001;
    while (x - y > e) {
      x = (x + y) / 2;
      y = value / x;
    }
    return x;
  }

  /// ---------------- Plumbing Sizing Tool ----------------
  static Map<String, String> plumbingSizing({
    required String fixtureType,
    required int quantity,
  }) {
    String diameter;
    if (quantity <= 3) {
      diameter = '20 mm';
    } else if (quantity <= 8) {
      diameter = '25 mm';
    } else {
      diameter = '32 mm';
    }

    final flowEstimate =
        'Estimated flow demand: ~${(quantity * 0.15).toStringAsFixed(2)} L/s (rule-of-thumb, verify with fixture unit tables).';

    return {
      'pipeDiameter': diameter,
      'flowEstimate': flowEstimate,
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
    int recommended = standardSizes.last;
    for (final size in standardSizes) {
      if (baseBtu <= size) {
        recommended = size;
        break;
      }
    }

    return {
      'coolingLoadBtu': baseBtu,
      'coolingLoadKw': coolingKw,
      'recommendedSizeBtu': recommended,
    };
  }
}
