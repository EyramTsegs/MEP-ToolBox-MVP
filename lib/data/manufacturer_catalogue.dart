import 'dart:convert';
import '../models/equipment_record.dart';

/// Factual product specifications, not a local stock list or approval register.
/// Bundled references remain separate from editable local records.
final List<EquipmentRecord> manufacturerCatalogue=List.unmodifiable((jsonDecode(_catalogue) as List).map((v)=>EquipmentRecord.fromJson(Map<String,dynamic>.from(v as Map))));
const _catalogue=r'''[
  {
    "id": "builtin:cummins-c22d5",
    "kind": "Generator",
    "manufacturer": "Cummins",
    "model": "C22D5",
    "source": "https://www.cummins.com/en-na/generators/products/c22d5",
    "revision": "Online product specifications, accessed 2026-12-05",
    "conditions": "50 Hz diesel, published prime/standby nameplate ratings; voltage, alternator configuration, transient response and site ratings must be confirmed.",
    "data": {
      "frequencyHz": "50",
      "primeKw": "16",
      "primeKva": "20",
      "standbyKw": "18",
      "standbyKva": "22"
    }
  },
  {
    "id": "builtin:cummins-c33d5",
    "kind": "Generator",
    "manufacturer": "Cummins",
    "model": "C33D5",
    "source": "https://www.cummins.com/en-eu/generators/products/c33d5",
    "revision": "Online product specifications, accessed 2026-12-05",
    "conditions": "50 Hz diesel, published prime/standby nameplate ratings; voltage, alternator configuration, transient response and site ratings must be confirmed.",
    "data": {
      "frequencyHz": "50",
      "primeKw": "24",
      "primeKva": "30",
      "standbyKw": "26.4",
      "standbyKva": "33"
    }
  },
  {
    "id": "builtin:cummins-c110d5",
    "kind": "Generator",
    "manufacturer": "Cummins",
    "model": "C110D5",
    "source": "https://www.cummins.com/en-ame/generators/products/c110d5",
    "revision": "Online product specifications, accessed 2026-12-05",
    "conditions": "50 Hz diesel, published prime/standby nameplate ratings; voltage, alternator configuration, transient response and site ratings must be confirmed.",
    "data": {
      "frequencyHz": "50",
      "primeKw": "80",
      "primeKva": "100",
      "standbyKw": "88",
      "standbyKva": "110"
    }
  },
  {
    "id": "builtin:cummins-c220d5",
    "kind": "Generator",
    "manufacturer": "Cummins",
    "model": "C220D5",
    "source": "https://www.cummins.com/en-na/generators/products/c220d5",
    "revision": "Online product specifications, accessed 2026-12-05",
    "conditions": "50 Hz diesel, published prime/standby nameplate ratings; voltage, alternator configuration, transient response and site ratings must be confirmed.",
    "data": {
      "frequencyHz": "50",
      "primeKw": "160",
      "primeKva": "200",
      "standbyKw": "176",
      "standbyKva": "220"
    }
  },
  {
    "id": "builtin:cummins-c300d5i",
    "kind": "Generator",
    "manufacturer": "Cummins",
    "model": "C300D5I",
    "source": "https://www.cummins.com/en-ame/generators/products/c300d5i",
    "revision": "Online product specifications, accessed 2026-12-05",
    "conditions": "50 Hz diesel, published prime/standby nameplate ratings; voltage, alternator configuration, transient response and site ratings must be confirmed.",
    "data": {
      "frequencyHz": "50",
      "primeKw": "216",
      "primeKva": "270",
      "standbyKw": "240",
      "standbyKva": "300"
    }
  },
  {
    "id": "builtin:cummins-c330d5i",
    "kind": "Generator",
    "manufacturer": "Cummins",
    "model": "C330D5I",
    "source": "https://www.cummins.com/en-ame/generators/products/c330d5i",
    "revision": "Online product specifications, accessed 2026-12-05",
    "conditions": "50 Hz diesel, published prime/standby nameplate ratings; voltage, alternator configuration, transient response and site ratings must be confirmed.",
    "data": {
      "frequencyHz": "50",
      "primeKw": "240",
      "primeKva": "300",
      "standbyKw": "264",
      "standbyKva": "330"
    }
  },
  {
    "id": "builtin:cummins-c350d5i",
    "kind": "Generator",
    "manufacturer": "Cummins",
    "model": "C350D5I",
    "source": "https://www.cummins.com/en-ame/generators/products/c350d5i",
    "revision": "Online product specifications, accessed 2026-12-05",
    "conditions": "50 Hz diesel, published prime/standby nameplate ratings; voltage, alternator configuration, transient response and site ratings must be confirmed.",
    "data": {
      "frequencyHz": "50",
      "primeKw": "252",
      "primeKva": "315",
      "standbyKw": "280",
      "standbyKva": "350"
    }
  },
  {
    "id": "builtin:cummins-c450d5",
    "kind": "Generator",
    "manufacturer": "Cummins",
    "model": "C450D5",
    "source": "https://www.cummins.com/en-ame/generators/products/c450d5",
    "revision": "Online product specifications, accessed 2026-12-05",
    "conditions": "50 Hz diesel, published prime/standby nameplate ratings; voltage, alternator configuration, transient response and site ratings must be confirmed.",
    "data": {
      "frequencyHz": "50",
      "primeKw": "328",
      "primeKva": "410",
      "standbyKw": "360",
      "standbyKva": "450"
    }
  },
  {
    "id": "builtin:daikin-ftxf20f5v1brxf20f5v1b",
    "kind": "Air conditioner",
    "manufacturer": "Daikin",
    "model": "FTXF20F5V1B / RXF20F5V1B",
    "source": "https://www.daikin.eu/en_us/products/product.table.html/FTXF-F---RXF-F.html",
    "revision": "Online product specifications, accessed 2026-12-05",
    "conditions": "Paired indoor/outdoor system, nominal cooling at indoor 27°C DB/19°C WB, outdoor 35°C DB, 5 m equivalent piping, zero level difference. EER is nominal cooling efficiency; not maximum electrical demand.",
    "data": {
      "coolingKw": "2",
      "coolingEer": "3.38"
    }
  },
  {
    "id": "builtin:daikin-ftxf25f5v1brxf25f5v1b",
    "kind": "Air conditioner",
    "manufacturer": "Daikin",
    "model": "FTXF25F5V1B / RXF25F5V1B",
    "source": "https://www.daikin.eu/en_us/products/product.table.html/FTXF-F---RXF-F.html",
    "revision": "Online product specifications, accessed 2026-12-05",
    "conditions": "Paired indoor/outdoor system, nominal cooling at indoor 27°C DB/19°C WB, outdoor 35°C DB, 5 m equivalent piping, zero level difference. EER is nominal cooling efficiency; not maximum electrical demand.",
    "data": {
      "coolingKw": "2.5",
      "coolingEer": "3.24"
    }
  },
  {
    "id": "builtin:daikin-ftxf35f5v1brxf35f5v1b",
    "kind": "Air conditioner",
    "manufacturer": "Daikin",
    "model": "FTXF35F5V1B / RXF35F5V1B",
    "source": "https://www.daikin.eu/en_us/products/product.table.html/FTXF-F---RXF-F.html",
    "revision": "Online product specifications, accessed 2026-12-05",
    "conditions": "Paired indoor/outdoor system, nominal cooling at indoor 27°C DB/19°C WB, outdoor 35°C DB, 5 m equivalent piping, zero level difference. EER is nominal cooling efficiency; not maximum electrical demand.",
    "data": {
      "coolingKw": "3.3",
      "coolingEer": "3.3"
    }
  },
  {
    "id": "builtin:daikin-ftxf42f5v1brxf42f5v1b",
    "kind": "Air conditioner",
    "manufacturer": "Daikin",
    "model": "FTXF42F5V1B / RXF42F5V1B",
    "source": "https://www.daikin.eu/en_us/products/product.table.html/FTXF-F---RXF-F.html",
    "revision": "Online product specifications, accessed 2026-12-05",
    "conditions": "Paired indoor/outdoor system, nominal cooling at indoor 27°C DB/19°C WB, outdoor 35°C DB, 5 m equivalent piping, zero level difference. EER is nominal cooling efficiency; not maximum electrical demand.",
    "data": {
      "coolingKw": "4.2",
      "coolingEer": "3.3"
    }
  },
  {
    "id": "builtin:daikin-ftxf50f5v1brxf50f5v1b",
    "kind": "Air conditioner",
    "manufacturer": "Daikin",
    "model": "FTXF50F5V1B / RXF50F5V1B",
    "source": "https://www.daikin.eu/en_us/products/product.table.html/FTXF-F---RXF-F.html",
    "revision": "Online product specifications, accessed 2026-12-05",
    "conditions": "Paired indoor/outdoor system, nominal cooling at indoor 27°C DB/19°C WB, outdoor 35°C DB, 5 m equivalent piping, zero level difference. EER is nominal cooling efficiency; not maximum electrical demand.",
    "data": {
      "coolingKw": "5",
      "coolingEer": "3.3"
    }
  },
  {
    "id": "builtin:apc-srt2200xli",
    "kind": "UPS",
    "manufacturer": "APC",
    "model": "SRT2200XLI",
    "source": "https://www.se.com/za/en/product/SRT2200XLI/smartups-srt-2200va-230v/",
    "revision": "Online product specifications, accessed 2026-12-05",
    "conditions": "230 V tower online UPS; nameplate output only, battery runtime and compatible battery configuration not established.",
    "data": {
      "ratedKva": "2.2",
      "ratedKw": "1.98",
      "voltage": "230"
    }
  },
  {
    "id": "builtin:apc-srt3000xli",
    "kind": "UPS",
    "manufacturer": "APC",
    "model": "SRT3000XLI",
    "source": "https://www.se.com/za/en/product/SRT3000XLI/smartups-srt-3kva-230v/",
    "revision": "Online product specifications, accessed 2026-12-05",
    "conditions": "230 V tower online UPS; nameplate output only, battery runtime and compatible battery configuration not established.",
    "data": {
      "ratedKva": "3",
      "ratedKw": "2.7",
      "voltage": "230"
    }
  },
  {
    "id": "builtin:apc-srt5kxli",
    "kind": "UPS",
    "manufacturer": "APC",
    "model": "SRT5KXLI",
    "source": "https://www.se.com/za/en/product/SRT5KXLI/apc-smartups-srt-5000va-230v/",
    "revision": "Online product specifications, accessed 2026-12-05",
    "conditions": "230 V tower online UPS; nameplate output only, battery runtime and compatible battery configuration not established.",
    "data": {
      "ratedKva": "5",
      "ratedKw": "4.5",
      "voltage": "230"
    }
  },
  {
    "id": "builtin:schneiderelectric-a9f74216",
    "kind": "Circuit breaker",
    "manufacturer": "Schneider Electric",
    "model": "A9F74216",
    "source": "https://www.se.com/ae/en/product/A9F74216/miniature-circuit-breaker-mcb-acti9-ic60n-2p-16a-c-curve-6000a-iec-en-608981-10ka-iec-en-609472/",
    "revision": "Online product specifications, accessed 2026-12-05",
    "conditions": "Acti9 iC60N two poles, C curve. Icn under IEC/EN 60898-1; actual voltage, installation, derating and fault coordination must be checked.",
    "data": {
      "ratedA": "16",
      "poles": "2",
      "tripCurve": "C",
      "icnKa": "6",
      "icuKa": "10"
    }
  },
  {
    "id": "builtin:schneiderelectric-a9f74220",
    "kind": "Circuit breaker",
    "manufacturer": "Schneider Electric",
    "model": "A9F74220",
    "source": "https://www.se.com/ae/en/product/A9F74220/miniature-circuit-breaker-mcb-acti9-ic60n-2p-20a-c-curve-6000a-iec-en-608981-10ka-iec-en-609472/",
    "revision": "Online product specifications, accessed 2026-12-05",
    "conditions": "Acti9 iC60N two poles, C curve. Icn under IEC/EN 60898-1; actual voltage, installation, derating and fault coordination must be checked.",
    "data": {
      "ratedA": "20",
      "poles": "2",
      "tripCurve": "C",
      "icnKa": "6",
      "icuKa": "10"
    }
  },
  {
    "id": "builtin:schneiderelectric-a9f74232",
    "kind": "Circuit breaker",
    "manufacturer": "Schneider Electric",
    "model": "A9F74232",
    "source": "https://www.se.com/ae/en/product/A9F74232/miniature-circuit-breaker-mcb-acti9-ic60n-2p-32a-c-curve-6000a-iec-en-608981-10ka-iec-en-609472/",
    "revision": "Online product specifications, accessed 2026-12-05",
    "conditions": "Acti9 iC60N two poles, C curve. Icn under IEC/EN 60898-1; actual voltage, installation, derating and fault coordination must be checked.",
    "data": {
      "ratedA": "32",
      "poles": "2",
      "tripCurve": "C",
      "icnKa": "6",
      "icuKa": "10"
    }
  },
  {
    "id": "builtin:schneiderelectric-a9f74240",
    "kind": "Circuit breaker",
    "manufacturer": "Schneider Electric",
    "model": "A9F74240",
    "source": "https://www.se.com/ae/en/product/A9F74240/miniature-circuit-breaker-mcb-acti9-ic60n-2p-40a-c-curve-6000a-iec-en-608981-10ka-iec-en-609472/",
    "revision": "Online product specifications, accessed 2026-12-05",
    "conditions": "Acti9 iC60N two poles, C curve. Icn under IEC/EN 60898-1; actual voltage, installation, derating and fault coordination must be checked.",
    "data": {
      "ratedA": "40",
      "poles": "2",
      "tripCurve": "C",
      "icnKa": "6",
      "icuKa": "10"
    }
  },
  {
    "id": "builtin:schneiderelectric-a9f74263",
    "kind": "Circuit breaker",
    "manufacturer": "Schneider Electric",
    "model": "A9F74263",
    "source": "https://www.se.com/ae/en/product/A9F74263/miniature-circuit-breaker-mcb-acti9-ic60n-2p-63a-c-curve-6000a-iec-en-608981-10ka-iec-en-609472/",
    "revision": "Online product specifications, accessed 2026-12-05",
    "conditions": "Acti9 iC60N two poles, C curve. Icn under IEC/EN 60898-1; actual voltage, installation, derating and fault coordination must be checked.",
    "data": {
      "ratedA": "63",
      "poles": "2",
      "tripCurve": "C",
      "icnKa": "6",
      "icuKa": "10"
    }
  },
  {
    "id": "builtin:philips-911401631005",
    "kind": "Luminaire",
    "manufacturer": "Philips",
    "model": "911401631005",
    "source": "https://www.lighting.philips.com/content/signify-multibrand/aa/en/product/product-detail-page.911401631005_EU.html",
    "revision": "Online product specifications, accessed 2026-12-05",
    "conditions": "CoreLine downlight, 150 mm, 3000 K, IP20; verify photometry and installation.",
    "data": {
      "lumens": "1000",
      "watts": "9.5",
      "cctK": "3000",
      "ip": "IP20"
    }
  },
  {
    "id": "builtin:philips-911401632705",
    "kind": "Luminaire",
    "manufacturer": "Philips",
    "model": "911401632705",
    "source": "https://www.lighting.philips.com/content/signify-multibrand/aa/en/product/product-detail-page.911401632705_EU.html",
    "revision": "Online product specifications, accessed 2026-12-05",
    "conditions": "CoreLine downlight, 150 mm, 4000 K, IP20/54; verify photometry and installation.",
    "data": {
      "lumens": "1000",
      "watts": "9.5",
      "cctK": "4000",
      "ip": "IP20/54"
    }
  },
  {
    "id": "builtin:philips-rc125bled34s840psuw60l60noc",
    "kind": "Luminaire",
    "manufacturer": "Philips",
    "model": "RC125B LED34S/840 PSU W60L60 NOC",
    "source": "https://www.assets.lighting.philips.com/is/content/PhilipsLighting/fp910503910106-pss-en_ae",
    "revision": "Datasheet 2023-08-03, p.1",
    "conditions": "600 × 600 mm panel, 220–240 V, 50/60 Hz, 4000 K, UGR 22; non-office-compliant version, check glare.",
    "data": {
      "lumens": "3400",
      "watts": "41",
      "cctK": "4000"
    }
  },
  {
    "id": "builtin:pedrollo-cpm100",
    "kind": "Water pump",
    "manufacturer": "Pedrollo",
    "model": "CPm 100",
    "source": "https://www.pedrollo.com/wp-content/uploads/2024/04/CP-0.25-2.2-kW_EN_50Hz.pdf",
    "revision": "CP 0.25–2.2 kW, p.2, 2024 file",
    "conditions": "Single-phase, 50 Hz, HS=0 m; end points from tabulated flow/head data, not an operating envelope or complete performance curve. Missing efficiency and NPSHr series; reference only.",
    "data": {
      "motor": "0.25",
      "shutoffHeadM": "16",
      "lastTabulatedFlowM3h": "3.6",
      "lastTabulatedHeadM": "7"
    }
  },
  {
    "id": "builtin:pedrollo-cpm130",
    "kind": "Water pump",
    "manufacturer": "Pedrollo",
    "model": "CPm 130",
    "source": "https://www.pedrollo.com/wp-content/uploads/2024/04/CP-0.25-2.2-kW_EN_50Hz.pdf",
    "revision": "CP 0.25–2.2 kW, p.2, 2024 file",
    "conditions": "Single-phase, 50 Hz, HS=0 m; end points from tabulated flow/head data, not an operating envelope or complete performance curve. Missing efficiency and NPSHr series; reference only.",
    "data": {
      "motor": "0.37",
      "shutoffHeadM": "23",
      "lastTabulatedFlowM3h": "4.8",
      "lastTabulatedHeadM": "14"
    }
  },
  {
    "id": "builtin:pedrollo-cpm132",
    "kind": "Water pump",
    "manufacturer": "Pedrollo",
    "model": "CPm 132",
    "source": "https://www.pedrollo.com/wp-content/uploads/2024/04/CP-0.25-2.2-kW_EN_50Hz.pdf",
    "revision": "CP 0.25–2.2 kW, p.2, 2024 file",
    "conditions": "Single-phase, 50 Hz, HS=0 m; end points from tabulated flow/head data, not an operating envelope or complete performance curve. Missing efficiency and NPSHr series; reference only.",
    "data": {
      "motor": "0.55",
      "shutoffHeadM": "23",
      "lastTabulatedFlowM3h": "7.2",
      "lastTabulatedHeadM": "12"
    }
  },
  {
    "id": "builtin:pedrollo-cpm150",
    "kind": "Water pump",
    "manufacturer": "Pedrollo",
    "model": "CPm 150",
    "source": "https://www.pedrollo.com/wp-content/uploads/2024/04/CP-0.25-2.2-kW_EN_50Hz.pdf",
    "revision": "CP 0.25–2.2 kW, p.2, 2024 file",
    "conditions": "Single-phase, 50 Hz, HS=0 m; end points from tabulated flow/head data, not an operating envelope or complete performance curve. Missing efficiency and NPSHr series; reference only.",
    "data": {
      "motor": "0.75",
      "shutoffHeadM": "29.5",
      "lastTabulatedFlowM3h": "7.2",
      "lastTabulatedHeadM": "15"
    }
  },
  {
    "id": "builtin:pedrollo-cpm158",
    "kind": "Water pump",
    "manufacturer": "Pedrollo",
    "model": "CPm 158",
    "source": "https://www.pedrollo.com/wp-content/uploads/2024/04/CP-0.25-2.2-kW_EN_50Hz.pdf",
    "revision": "CP 0.25–2.2 kW, p.2, 2024 file",
    "conditions": "Single-phase, 50 Hz, HS=0 m; end points from tabulated flow/head data, not an operating envelope or complete performance curve. Missing efficiency and NPSHr series; reference only.",
    "data": {
      "motor": "0.75",
      "shutoffHeadM": "36",
      "lastTabulatedFlowM3h": "5.4",
      "lastTabulatedHeadM": "25"
    }
  },
  {
    "id": "builtin:pedrollo-cpm170",
    "kind": "Water pump",
    "manufacturer": "Pedrollo",
    "model": "CPm 170",
    "source": "https://www.pedrollo.com/wp-content/uploads/2024/04/CP-0.25-2.2-kW_EN_50Hz.pdf",
    "revision": "CP 0.25–2.2 kW, p.2, 2024 file",
    "conditions": "Single-phase, 50 Hz, HS=0 m; end points from tabulated flow/head data, not an operating envelope or complete performance curve. Missing efficiency and NPSHr series; reference only.",
    "data": {
      "motor": "1.1",
      "shutoffHeadM": "41",
      "lastTabulatedFlowM3h": "7.2",
      "lastTabulatedHeadM": "22"
    }
  },
  {
    "id": "builtin:pedrollo-cpm170m",
    "kind": "Water pump",
    "manufacturer": "Pedrollo",
    "model": "CPm 170M",
    "source": "https://www.pedrollo.com/wp-content/uploads/2024/04/CP-0.25-2.2-kW_EN_50Hz.pdf",
    "revision": "CP 0.25–2.2 kW, p.2, 2024 file",
    "conditions": "Single-phase, 50 Hz, HS=0 m; end points from tabulated flow/head data, not an operating envelope or complete performance curve. Missing efficiency and NPSHr series; reference only.",
    "data": {
      "motor": "1.1",
      "shutoffHeadM": "36",
      "lastTabulatedFlowM3h": "9.6",
      "lastTabulatedHeadM": "19"
    }
  },
  {
    "id": "builtin:pedrollo-cpm190",
    "kind": "Water pump",
    "manufacturer": "Pedrollo",
    "model": "CPm 190",
    "source": "https://www.pedrollo.com/wp-content/uploads/2024/04/CP-0.25-2.2-kW_EN_50Hz.pdf",
    "revision": "CP 0.25–2.2 kW, p.2, 2024 file",
    "conditions": "Single-phase, 50 Hz, HS=0 m; end points from tabulated flow/head data, not an operating envelope or complete performance curve. Missing efficiency and NPSHr series; reference only.",
    "data": {
      "motor": "1.5",
      "shutoffHeadM": "48",
      "lastTabulatedFlowM3h": "8.4",
      "lastTabulatedHeadM": "26"
    }
  },
  {
    "id": "builtin:pedrollo-cpm200",
    "kind": "Water pump",
    "manufacturer": "Pedrollo",
    "model": "CPm 200",
    "source": "https://www.pedrollo.com/wp-content/uploads/2024/04/CP-0.25-2.2-kW_EN_50Hz.pdf",
    "revision": "CP 0.25–2.2 kW, p.2, 2024 file",
    "conditions": "Single-phase, 50 Hz, HS=0 m; end points from tabulated flow/head data, not an operating envelope or complete performance curve. Missing efficiency and NPSHr series; reference only.",
    "data": {
      "motor": "2.2",
      "shutoffHeadM": "56",
      "lastTabulatedFlowM3h": "9",
      "lastTabulatedHeadM": "36"
    }
  },
  {
    "id": "builtin:systemair-k100msileo1001",
    "kind": "Fan",
    "manufacturer": "Systemair",
    "model": "K 100 M Sileo (1001)",
    "source": "https://shop.systemair.com/upload/assets/15___K_SILEO_FANS_AMCA_CATALOGUE_24_MARCH_2016_20190426_004141783.PDF",
    "revision": "K Sileo AMCA catalogue, p.3",
    "conditions": "230 V single-phase, 50 Hz. Maximum airflow is not guaranteed at nonzero static pressure; reference only without complete fan curve.",
    "data": {
      "maxAirflowM3h": "180",
      "inputW": "30.7",
      "frequencyHz": "50",
      "voltage": "230"
    }
  },
  {
    "id": "builtin:systemair-k100xlsileo25360",
    "kind": "Fan",
    "manufacturer": "Systemair",
    "model": "K 100 XL Sileo (25360)",
    "source": "https://shop.systemair.com/upload/assets/15___K_SILEO_FANS_AMCA_CATALOGUE_24_MARCH_2016_20190426_004141783.PDF",
    "revision": "K Sileo AMCA catalogue, p.3",
    "conditions": "230 V single-phase, 50 Hz. Maximum airflow is not guaranteed at nonzero static pressure; reference only without complete fan curve.",
    "data": {
      "maxAirflowM3h": "285",
      "inputW": "52.1",
      "frequencyHz": "50",
      "voltage": "230"
    }
  },
  {
    "id": "builtin:systemair-k125msileo1002",
    "kind": "Fan",
    "manufacturer": "Systemair",
    "model": "K 125 M Sileo (1002)",
    "source": "https://shop.systemair.com/upload/assets/15___K_SILEO_FANS_AMCA_CATALOGUE_24_MARCH_2016_20190426_004141783.PDF",
    "revision": "K Sileo AMCA catalogue, p.3",
    "conditions": "230 V single-phase, 50 Hz. Maximum airflow is not guaranteed at nonzero static pressure; reference only without complete fan curve.",
    "data": {
      "maxAirflowM3h": "187",
      "inputW": "28.2",
      "frequencyHz": "50",
      "voltage": "230"
    }
  },
  {
    "id": "builtin:systemair-k125xlsileo25361",
    "kind": "Fan",
    "manufacturer": "Systemair",
    "model": "K 125 XL Sileo (25361)",
    "source": "https://shop.systemair.com/upload/assets/15___K_SILEO_FANS_AMCA_CATALOGUE_24_MARCH_2016_20190426_004141783.PDF",
    "revision": "K Sileo AMCA catalogue, p.3",
    "conditions": "230 V single-phase, 50 Hz. Maximum airflow is not guaranteed at nonzero static pressure; reference only without complete fan curve.",
    "data": {
      "maxAirflowM3h": "359",
      "inputW": "52.7",
      "frequencyHz": "50",
      "voltage": "230"
    }
  },
  {
    "id": "builtin:systemair-k150msileo25362",
    "kind": "Fan",
    "manufacturer": "Systemair",
    "model": "K 150 M Sileo (25362)",
    "source": "https://shop.systemair.com/upload/assets/15___K_SILEO_FANS_AMCA_CATALOGUE_24_MARCH_2016_20190426_004141783.PDF",
    "revision": "K Sileo AMCA catalogue, p.3",
    "conditions": "230 V single-phase, 50 Hz. Maximum airflow is not guaranteed at nonzero static pressure; reference only without complete fan curve.",
    "data": {
      "maxAirflowM3h": "464",
      "inputW": "53.3",
      "frequencyHz": "50",
      "voltage": "230"
    }
  },
  {
    "id": "builtin:systemair-k150xlsileo25363",
    "kind": "Fan",
    "manufacturer": "Systemair",
    "model": "K 150 XL Sileo (25363)",
    "source": "https://shop.systemair.com/upload/assets/15___K_SILEO_FANS_AMCA_CATALOGUE_24_MARCH_2016_20190426_004141783.PDF",
    "revision": "K Sileo AMCA catalogue, p.3",
    "conditions": "230 V single-phase, 50 Hz. Maximum airflow is not guaranteed at nonzero static pressure; reference only without complete fan curve.",
    "data": {
      "maxAirflowM3h": "724",
      "inputW": "100",
      "frequencyHz": "50",
      "voltage": "230"
    }
  },
  {
    "id": "builtin:systemair-k160msileo25364",
    "kind": "Fan",
    "manufacturer": "Systemair",
    "model": "K 160 M Sileo (25364)",
    "source": "https://shop.systemair.com/upload/assets/15___K_SILEO_FANS_AMCA_CATALOGUE_24_MARCH_2016_20190426_004141783.PDF",
    "revision": "K Sileo AMCA catalogue, p.3",
    "conditions": "230 V single-phase, 50 Hz. Maximum airflow is not guaranteed at nonzero static pressure; reference only without complete fan curve.",
    "data": {
      "maxAirflowM3h": "450",
      "inputW": "53",
      "frequencyHz": "50",
      "voltage": "230"
    }
  },
  {
    "id": "builtin:nexans-fg16om163g25167123013",
    "kind": "Cable",
    "manufacturer": "Nexans",
    "model": "FG16(O)M16 3G2.5 / 167123013",
    "source": "https://latrivenetacavi.nexans.com/en/products/industrial-and-logistics/industrial-Cca-class/FG16%28O%29M1638494/product~167123013~.html",
    "revision": "Online product specifications, accessed 2026-12-05",
    "conditions": "Copper class 5, G16 rubber/LS0H, 0.6/1 kV. Manufacturer ratings use stated loaded-conductor conditions; underground ratings at 0.8 m depth and 1 K·m/W soil. Not interchangeable with generic IEC conditions.",
    "data": {
      "areaMm2": "2.5",
      "cores": "3",
      "resistance20OhmKm": "7.98",
      "air30A": "32",
      "pipeAir30A": "26",
      "pipeBuried20A": "27",
      "buried20A": "30"
    }
  },
  {
    "id": "builtin:nexans-atn05vvu3g25091124044",
    "kind": "Cable",
    "manufacturer": "Nexans",
    "model": "AT-N05VV-U 3G2.5 / 091124044",
    "source": "https://latrivenetacavi.nexans.com/en/products/industrial-and-logistics/industrial-nocpr/AT-N05VV-U38667.html",
    "revision": "Online product specifications, accessed 2026-12-05",
    "conditions": "3 cores, nominal cross-section 2.5 mm², DC resistance at 20°C. Reference only; ampacity not established.",
    "data": {
      "areaMm2": "2.5",
      "cores": "3",
      "resistance20OhmKm": "7.41"
    }
  },
  {
    "id": "builtin:aquatherm-greensdr61011032010",
    "kind": "Pipe",
    "manufacturer": "Aquatherm",
    "model": "green SDR6 1011032010",
    "source": "https://www.aquatherm.de/fileadmin/user_upload/Global/Downloads/catalogues/aquatherm_Product_Catalogue_2025_01.pdf",
    "revision": "Product catalogue 2025/01, p.44",
    "conditions": "SDR6 / S2.5, actual published nominal dimensions; verify pressure-temperature-life rating separately.",
    "data": {
      "odMm": "32",
      "wallMm": "5.4",
      "boreMm": "21.2"
    }
  },
  {
    "id": "builtin:fgwilson-p336",
    "kind": "Generator",
    "manufacturer": "FG Wilson",
    "model": "P33-6",
    "source": "https://www.fgwilson.com/en_GB/products/new/fg-wilson/diesel-generators/small-range-220-kva/1000005320.html",
    "revision": "Online product specifications, accessed 2026-12-05",
    "conditions": "50 Hz diesel; published prime/standby ratings; confirm exact voltage, alternator, site and transient data.",
    "data": {
      "frequencyHz": "50",
      "primeKw": "24",
      "primeKva": "30",
      "standbyKw": "26.4",
      "standbyKva": "33"
    }
  },
  {
    "id": "builtin:fgwilson-p504",
    "kind": "Generator",
    "manufacturer": "FG Wilson",
    "model": "P50-4",
    "source": "https://www.fgwilson.com/en_GB/products/new/fg-wilson/diesel-generators/small-range-220-kva/1000005240.html",
    "revision": "Online product specifications, accessed 2026-12-05",
    "conditions": "50 Hz diesel; published prime/standby ratings; confirm exact voltage, alternator, site and transient data.",
    "data": {
      "frequencyHz": "50",
      "primeKw": "36",
      "primeKva": "45",
      "standbyKw": "40",
      "standbyKva": "50"
    }
  },
  {
    "id": "builtin:fgwilson-p883",
    "kind": "Generator",
    "manufacturer": "FG Wilson",
    "model": "P88-3",
    "source": "https://www.fgwilson.com/en_GB/products/new/fg-wilson/diesel-generators/small-range-220-kva/1000004203.html",
    "revision": "Online product specifications, accessed 2026-12-05",
    "conditions": "50 Hz diesel; published prime/standby ratings; confirm exact voltage, alternator, site and transient data.",
    "data": {
      "frequencyHz": "50",
      "primeKw": "64",
      "primeKva": "80",
      "standbyKw": "70.4",
      "standbyKva": "88"
    }
  },
  {
    "id": "builtin:fgwilson-p1106",
    "kind": "Generator",
    "manufacturer": "FG Wilson",
    "model": "P110-6",
    "source": "https://www.fgwilson.com/en_GB/products/new/fg-wilson/diesel-generators/small-range-220-kva/1000005331.index.html",
    "revision": "Online product specifications, accessed 2026-12-05",
    "conditions": "50 Hz diesel; published prime/standby ratings; confirm exact voltage, alternator, site and transient data.",
    "data": {
      "frequencyHz": "50",
      "primeKw": "80",
      "primeKva": "100",
      "standbyKw": "88",
      "standbyKva": "110"
    }
  },
  {
    "id": "builtin:fgwilson-p5003",
    "kind": "Generator",
    "manufacturer": "FG Wilson",
    "model": "P500-3",
    "source": "https://www.fgwilson.com/en_GB/products/new/fg-wilson/diesel-generators/medium-range-225-938-kva/1000012492.html",
    "revision": "Online product specifications, accessed 2026-12-05",
    "conditions": "50 Hz diesel; published prime/standby ratings; confirm exact voltage, alternator, site and transient data.",
    "data": {
      "frequencyHz": "50",
      "primeKw": "364",
      "primeKva": "455",
      "standbyKw": "400",
      "standbyKva": "500"
    }
  },
  {
    "id": "builtin:fgwilson-p11001",
    "kind": "Generator",
    "manufacturer": "FG Wilson",
    "model": "P1100-1",
    "source": "https://www.fgwilson.com/en_GB/products/new/fg-wilson/diesel-generators/large-range-800-kva/127281.html",
    "revision": "Online product specifications, accessed 2026-12-05",
    "conditions": "50 Hz diesel; published prime/standby ratings; confirm exact voltage, alternator, site and transient data.",
    "data": {
      "frequencyHz": "50",
      "primeKw": "800",
      "primeKva": "1000",
      "standbyKw": "880",
      "standbyKva": "1100"
    }
  },
  {
    "id": "builtin:schneider-trihal36-160",
    "kind": "Transformer",
    "manufacturer": "Schneider Electric",
    "model": "Trihal 36 kV class — 160 kVA configuration",
    "source": "https://download.se.com/doc/NRJED315663EN/Trihal%20Catalog_NRJED315663EN_030418.pdf#page=33",
    "revision": "Trihal catalogue NRJED315663EN, 2018, p.33",
    "conditions": "Cast-resin transformer catalogue configuration, primary order voltage 28.5–34.5 kV, secondary 400 V at no load, impedance 6%. Not a confirmed stock SKU; confirm exact ratio, loss class, frequency, vector group and current offer.",
    "data": {
      "ratedKva": "160",
      "primaryMinKv": "28.5",
      "primaryMaxKv": "34.5",
      "secondaryV": "400",
      "impedancePercent": "6",
      "noLoadLossW": "850",
      "loadLoss75CW": "2180"
    }
  },
  {
    "id": "builtin:schneider-trihal36-250",
    "kind": "Transformer",
    "manufacturer": "Schneider Electric",
    "model": "Trihal 36 kV class — 250 kVA configuration",
    "source": "https://download.se.com/doc/NRJED315663EN/Trihal%20Catalog_NRJED315663EN_030418.pdf#page=33",
    "revision": "Trihal catalogue NRJED315663EN, 2018, p.33",
    "conditions": "Cast-resin transformer catalogue configuration, primary order voltage 28.5–34.5 kV, secondary 400 V at no load, impedance 6%. Not a confirmed stock SKU; confirm exact ratio, loss class, frequency, vector group and current offer.",
    "data": {
      "ratedKva": "250",
      "primaryMinKv": "28.5",
      "primaryMaxKv": "34.5",
      "secondaryV": "400",
      "impedancePercent": "6",
      "noLoadLossW": "1000",
      "loadLoss75CW": "3050"
    }
  },
  {
    "id": "builtin:schneider-trihal36-400",
    "kind": "Transformer",
    "manufacturer": "Schneider Electric",
    "model": "Trihal 36 kV class — 400 kVA configuration",
    "source": "https://download.se.com/doc/NRJED315663EN/Trihal%20Catalog_NRJED315663EN_030418.pdf#page=33",
    "revision": "Trihal catalogue NRJED315663EN, 2018, p.33",
    "conditions": "Cast-resin transformer catalogue configuration, primary order voltage 28.5–34.5 kV, secondary 400 V at no load, impedance 6%. Not a confirmed stock SKU; confirm exact ratio, loss class, frequency, vector group and current offer.",
    "data": {
      "ratedKva": "400",
      "primaryMinKv": "28.5",
      "primaryMaxKv": "34.5",
      "secondaryV": "400",
      "impedancePercent": "6",
      "noLoadLossW": "1200",
      "loadLoss75CW": "4350"
    }
  },
  {
    "id": "builtin:schneider-trihal36-630",
    "kind": "Transformer",
    "manufacturer": "Schneider Electric",
    "model": "Trihal 36 kV class — 630 kVA configuration",
    "source": "https://download.se.com/doc/NRJED315663EN/Trihal%20Catalog_NRJED315663EN_030418.pdf#page=33",
    "revision": "Trihal catalogue NRJED315663EN, 2018, p.33",
    "conditions": "Cast-resin transformer catalogue configuration, primary order voltage 28.5–34.5 kV, secondary 400 V at no load, impedance 6%. Not a confirmed stock SKU; confirm exact ratio, loss class, frequency, vector group and current offer.",
    "data": {
      "ratedKva": "630",
      "primaryMinKv": "28.5",
      "primaryMaxKv": "34.5",
      "secondaryV": "400",
      "impedancePercent": "6",
      "noLoadLossW": "1400",
      "loadLoss75CW": "6090"
    }
  },
  {
    "id": "builtin:schneider-trihal36-1000",
    "kind": "Transformer",
    "manufacturer": "Schneider Electric",
    "model": "Trihal 36 kV class — 1000 kVA configuration",
    "source": "https://download.se.com/doc/NRJED315663EN/Trihal%20Catalog_NRJED315663EN_030418.pdf#page=33",
    "revision": "Trihal catalogue NRJED315663EN, 2018, p.33",
    "conditions": "Cast-resin transformer catalogue configuration, primary order voltage 28.5–34.5 kV, secondary 400 V at no load, impedance 6%. Not a confirmed stock SKU; confirm exact ratio, loss class, frequency, vector group and current offer.",
    "data": {
      "ratedKva": "1000",
      "primaryMinKv": "28.5",
      "primaryMaxKv": "34.5",
      "secondaryV": "400",
      "impedancePercent": "6",
      "noLoadLossW": "1900",
      "loadLoss75CW": "8700"
    }
  },
  {
    "id": "builtin:schneider-trihal36-1600",
    "kind": "Transformer",
    "manufacturer": "Schneider Electric",
    "model": "Trihal 36 kV class — 1600 kVA configuration",
    "source": "https://download.se.com/doc/NRJED315663EN/Trihal%20Catalog_NRJED315663EN_030418.pdf#page=33",
    "revision": "Trihal catalogue NRJED315663EN, 2018, p.33",
    "conditions": "Cast-resin transformer catalogue configuration, primary order voltage 28.5–34.5 kV, secondary 400 V at no load, impedance 6%. Not a confirmed stock SKU; confirm exact ratio, loss class, frequency, vector group and current offer.",
    "data": {
      "ratedKva": "1600",
      "primaryMinKv": "28.5",
      "primaryMaxKv": "34.5",
      "secondaryV": "400",
      "impedancePercent": "6",
      "noLoadLossW": "2550",
      "loadLoss75CW": "12180"
    }
  },
  {
    "id": "builtin:patterson-vertical-inline-50hz-150",
    "kind": "Fire pump",
    "manufacturer": "Patterson",
    "model": "Vertical in-line 50 Hz — 150 US gpm range",
    "source": "https://pattersonpumps.com/wp-content/uploads/2024/10/Brochure-Fire.pdf#page=8",
    "revision": "Fire pump brochure, p.8 (2024 file)",
    "conditions": "Family rating range, not a selected pump model or curve. Brochure lists 50 Hz electric offerings at nominal 1500/3000 rpm; actual impeller, listing, driver and full performance curve must be confirmed. Reference only.",
    "data": {
      "ratedFlowUsGpm": "150",
      "minPublishedHeadFt": "92",
      "maxPublishedHeadFt": "347",
      "frequencyHz": "50"
    }
  },
  {
    "id": "builtin:patterson-vertical-inline-50hz-250",
    "kind": "Fire pump",
    "manufacturer": "Patterson",
    "model": "Vertical in-line 50 Hz — 250 US gpm range",
    "source": "https://pattersonpumps.com/wp-content/uploads/2024/10/Brochure-Fire.pdf#page=8",
    "revision": "Fire pump brochure, p.8 (2024 file)",
    "conditions": "Family rating range, not a selected pump model or curve. Brochure lists 50 Hz electric offerings at nominal 1500/3000 rpm; actual impeller, listing, driver and full performance curve must be confirmed. Reference only.",
    "data": {
      "ratedFlowUsGpm": "250",
      "minPublishedHeadFt": "92",
      "maxPublishedHeadFt": "337",
      "frequencyHz": "50"
    }
  },
  {
    "id": "builtin:patterson-vertical-inline-50hz-500",
    "kind": "Fire pump",
    "manufacturer": "Patterson",
    "model": "Vertical in-line 50 Hz — 500 US gpm range",
    "source": "https://pattersonpumps.com/wp-content/uploads/2024/10/Brochure-Fire.pdf#page=8",
    "revision": "Fire pump brochure, p.8 (2024 file)",
    "conditions": "Family rating range, not a selected pump model or curve. Brochure lists 50 Hz electric offerings at nominal 1500/3000 rpm; actual impeller, listing, driver and full performance curve must be confirmed. Reference only.",
    "data": {
      "ratedFlowUsGpm": "500",
      "minPublishedHeadFt": "155",
      "maxPublishedHeadFt": "349",
      "frequencyHz": "50"
    }
  },
  {
    "id": "builtin:patterson-vertical-inline-50hz-1000",
    "kind": "Fire pump",
    "manufacturer": "Patterson",
    "model": "Vertical in-line 50 Hz — 1000 US gpm range",
    "source": "https://pattersonpumps.com/wp-content/uploads/2024/10/Brochure-Fire.pdf#page=8",
    "revision": "Fire pump brochure, p.8 (2024 file)",
    "conditions": "Family rating range, not a selected pump model or curve. Brochure lists 50 Hz electric offerings at nominal 1500/3000 rpm; actual impeller, listing, driver and full performance curve must be confirmed. Reference only.",
    "data": {
      "ratedFlowUsGpm": "1000",
      "minPublishedHeadFt": "102",
      "maxPublishedHeadFt": "219",
      "frequencyHz": "50"
    }
  }
]''';
