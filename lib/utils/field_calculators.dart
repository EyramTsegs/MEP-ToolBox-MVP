import 'dart:math' as math;

/// Offline preliminary calculations in SI units; not equipment approvals.
class FieldCalculators {
  static void check(double n, {bool positive = false}) {
    if (!n.isFinite || n < 0 || (positive && n == 0)) {
      throw ArgumentError('Enter valid non-negative inputs; divisors must be positive.');
    }
  }
  static Map<String, double> result(Map<String, double> values) {
    if (values.values.any((v) => !v.isFinite)) throw ArgumentError('Result out of range.');
    return values;
  }
  static Map<String, double> ohmsLaw(double v, double r) {
    check(v); check(r, positive: true);
    return result({'current': v/r, 'power': v*v/r});
  }
  static Map<String, double> energy(double kw, double hours, double days, double rate) {
    check(kw); check(hours); check(days); check(rate);
    if (hours > 24) throw ArgumentError('Operating hours per day cannot exceed 24.');
    return result({'daily': kw*hours, 'energy': kw*hours*days, 'cost': kw*hours*days*rate});
  }
  static Map<String, double> ventilation(double area, double height, double ach) {
    check(area, positive:true); check(height, positive:true); check(ach, positive:true);
    final volume = area*height;
    return result({'volume':volume,'flow':volume*ach,'litres':volume*ach/3.6});
  }
  static Map<String, double> duct(double flow, double velocity) {
    check(flow, positive:true); check(velocity, positive:true);
    final area = flow/3600/velocity;
    return result({'area':area,'diameter':1000*math.sqrt(4*area/math.pi)});
  }
  static Map<String, double> storage(double people, double demand, double days, double reserve) {
    check(people, positive:true); check(demand, positive:true); check(days, positive:true); check(reserve);
    if (people != people.roundToDouble()) throw ArgumentError('Occupants must be a whole number.');
    final daily = people*demand;
    final litres = daily*days*(1+reserve/100);
    return result({'daily':daily,'litres':litres,'volume':litres/1000});
  }
  static Map<String, double> pump(double flow, double head, double efficiency) {
    check(flow, positive:true); check(head, positive:true); check(efficiency, positive:true);
    if (efficiency > 100) throw ArgumentError('Efficiency cannot exceed 100%.');
    final kw = 9.80665*flow*head/1000;
    return result({'hydraulic':kw,'input':kw/(efficiency/100)});
  }
  static Map<String, double> pipe(double flow, double bore) {
    check(flow, positive:true); check(bore, positive:true);
    final area = math.pi*math.pow(bore/1000,2).toDouble()/4;
    return result({'area':area,'velocity':flow/1000/area});
  }
  static Map<String, double> cooling(double btu) {
    check(btu, positive:true);
    return result({'kw':btu/3412.141633,'tons':btu/12000});
  }
}
