import 'package:flutter/material.dart';

import '../models/safora_models.dart';

/// Offline starter dataset bundled with Safora so the app works immediately
/// with zero internet connection and no login required.
class SeedData {
  const SeedData._();

  static List<ChecklistItem> initialChecklist() {
    return const <ChecklistItem>[
      ChecklistItem(
        id: 'chk-1',
        title: 'Save emergency numbers offline',
        description: 'Store local rescue, fire, medical, and family contacts on your phone and on paper.',
        hazard: HazardType.general,
        phase: DisasterPhase.before,
        completed: true,
      ),
      ChecklistItem(
        id: 'chk-2',
        title: 'Pick a family meeting point',
        description: 'Choose one nearby spot and one outside your neighborhood in case roads close.',
        hazard: HazardType.general,
        phase: DisasterPhase.before,
      ),
      ChecklistItem(
        id: 'chk-3',
        title: 'Identify utility shut-off valves',
        description: 'Know how to safely turn off electricity, gas, and main water lines.',
        hazard: HazardType.general,
        phase: DisasterPhase.before,
      ),
      ChecklistItem(
        id: 'chk-4',
        title: 'Anchor tall furniture & shelves',
        description: 'Secure bookcases, water heaters, and heavy frames to wall studs.',
        hazard: HazardType.earthquake,
        phase: DisasterPhase.before,
      ),
      ChecklistItem(
        id: 'chk-5',
        title: 'Practice Drop, Cover, and Hold On',
        description: 'Stay low under sturdy furniture and protect your head until shaking stops.',
        hazard: HazardType.earthquake,
        phase: DisasterPhase.during,
      ),
      ChecklistItem(
        id: 'chk-6',
        title: 'Inspect for gas leaks & cracks',
        description: 'Avoid open flames after shaking and evacuate if you smell gas.',
        hazard: HazardType.earthquake,
        phase: DisasterPhase.after,
      ),
      ChecklistItem(
        id: 'chk-7',
        title: 'Map higher-ground evacuation route',
        description: 'Know two safe routes away from flood-prone streets and underpasses.',
        hazard: HazardType.flood,
        phase: DisasterPhase.before,
      ),
      ChecklistItem(
        id: 'chk-8',
        title: 'Never walk or drive in floodwater',
        description: 'Just 15 cm of moving water can knock you down; turn around and stay safe.',
        hazard: HazardType.flood,
        phase: DisasterPhase.during,
      ),
      ChecklistItem(
        id: 'chk-9',
        title: 'Test smoke alarms monthly',
        description: 'Verify alarm batteries on every level of your home and near bedrooms.',
        hazard: HazardType.fire,
        phase: DisasterPhase.before,
        completed: true,
      ),
      ChecklistItem(
        id: 'chk-10',
        title: 'Plan two exits from every room',
        description: 'Keep hallways, doors, and escape windows clear of clutter.',
        hazard: HazardType.fire,
        phase: DisasterPhase.during,
      ),
      ChecklistItem(
        id: 'chk-11',
        title: 'Secure loose outdoor objects',
        description: 'Bring in patio items, planters, and loose sheets before high winds hit.',
        hazard: HazardType.cyclone,
        phase: DisasterPhase.before,
      ),
      ChecklistItem(
        id: 'chk-12',
        title: 'Prepare cooling & hydration plan',
        description: 'Store oral rehydration salts and check on elderly neighbors during heatwaves.',
        hazard: HazardType.heatwave,
        phase: DisasterPhase.before,
      ),
    ];
  }

  static List<KitItem> initialKitItems() {
    return const <KitItem>[
      KitItem(
        id: 'kit-1',
        name: 'Drinking water',
        category: KitCategory.waterFood,
        quantityHint: '3L per person per day (3-day supply)',
        essential: true,
        packed: true,
      ),
      KitItem(
        id: 'kit-2',
        name: 'Non-perishable food',
        category: KitCategory.waterFood,
        quantityHint: '3-day dry / canned rations + opener',
        essential: true,
      ),
      KitItem(
        id: 'kit-3',
        name: 'Oral rehydration salts (ORS)',
        category: KitCategory.waterFood,
        quantityHint: '6–10 packets',
        essential: false,
      ),
      KitItem(
        id: 'kit-4',
        name: 'First-aid kit & bandages',
        category: KitCategory.firstAid,
        quantityHint: 'Antiseptic, gauze, tape, scissors',
        essential: true,
        packed: true,
      ),
      KitItem(
        id: 'kit-5',
        name: 'Prescription medicines',
        category: KitCategory.firstAid,
        quantityHint: '7-day backup supply + copy of Rx',
        essential: true,
      ),
      KitItem(
        id: 'kit-6',
        name: 'N95 / dust masks',
        category: KitCategory.firstAid,
        quantityHint: '2 per household member',
        essential: true,
      ),
      KitItem(
        id: 'kit-7',
        name: 'ID & insurance copies',
        category: KitCategory.documents,
        quantityHint: 'Waterproof pouch + digital backup',
        essential: true,
      ),
      KitItem(
        id: 'kit-8',
        name: 'Emergency cash (small bills)',
        category: KitCategory.documents,
        quantityHint: 'Useful if ATMs & card networks fail',
        essential: false,
      ),
      KitItem(
        id: 'kit-9',
        name: 'LED flashlight & spare batteries',
        category: KitCategory.toolsLight,
        quantityHint: '1 per adult + extra battery pack',
        essential: true,
        packed: true,
      ),
      KitItem(
        id: 'kit-10',
        name: 'Emergency whistle',
        category: KitCategory.toolsLight,
        quantityHint: '1 loud whistle to signal rescuers',
        essential: true,
      ),
      KitItem(
        id: 'kit-11',
        name: 'Multi-tool & duct tape',
        category: KitCategory.toolsLight,
        quantityHint: 'Basic shelter & quick repairs',
        essential: false,
      ),
      KitItem(
        id: 'kit-12',
        name: 'Charged power bank & cables',
        category: KitCategory.commsPower,
        quantityHint: '10,000+ mAh kept topped up',
        essential: true,
      ),
      KitItem(
        id: 'kit-13',
        name: 'Hand-crank or battery radio',
        category: KitCategory.commsPower,
        quantityHint: 'Receive alerts without mobile data',
        essential: true,
      ),
    ];
  }

  static List<SafetyDrill> initialDrills() {
    return const <SafetyDrill>[
      SafetyDrill(
        id: 'drl-1',
        title: 'Drop, Cover, and Hold On',
        hazard: HazardType.earthquake,
        durationMinutes: 5,
        summary: 'Practice protecting your head and neck immediately when shaking starts.',
        steps: <String>[
          'Set a timer and call out "Earthquake drill — start".',
          'DROP onto your hands and knees away from glass and tall shelves.',
          'COVER your head and neck under a sturdy desk or interior wall corner.',
          'HOLD ON for 60 seconds until you imagine the shaking stopping.',
          'Review your nearest safe exit route after standing up.',
        ],
        completed: true,
      ),
      SafetyDrill(
        id: 'drl-2',
        title: 'Two-Minute Fire Exit Drill',
        hazard: HazardType.fire,
        durationMinutes: 10,
        summary: 'Confirm everyone can reach the outdoor assembly point calmly in under two minutes.',
        steps: <String>[
          'Pick a starting room and identify both primary and backup exits.',
          'Practice staying low as if avoiding rising smoke.',
          'Check the back of closed doors before opening them.',
          'Walk calmly to your outdoor meeting point without stopping for belongings.',
          'Verify all hallways and exit locks work smoothly.',
        ],
      ),
      SafetyDrill(
        id: 'drl-3',
        title: 'Flood Evacuation Walkthrough',
        hazard: HazardType.flood,
        durationMinutes: 12,
        summary: 'Locate higher ground and rehearse grabbing your go-bag quickly.',
        steps: <String>[
          'Place your emergency kit and waterproof document pouch in an accessible spot.',
          'Identify the lowest doorway or drain near your home.',
          'Trace two routes to higher ground avoiding bridges and low underpasses.',
          'Practice locating the main electrical breaker before leaving.',
          'Share the chosen shelter point with your emergency contacts.',
        ],
      ),
      SafetyDrill(
        id: 'drl-4',
        title: 'Offline Comms Check',
        hazard: HazardType.general,
        durationMinutes: 5,
        summary: 'Verify your backup contact card and power bank work without Wi-Fi.',
        steps: <String>[
          'Test your power bank charge level and charging cable.',
          'Write down two out-of-area family phone numbers on a card.',
          'Switch your phone briefly to airplane mode to confirm offline guides open.',
          'Verify your emergency contact entries inside Safora SOS.',
        ],
      ),
      SafetyDrill(
        id: 'drl-5',
        title: 'Basic First-Aid Readiness',
        hazard: HazardType.medical,
        durationMinutes: 8,
        summary: 'Check expiration dates and practice essential bleeding-control steps.',
        steps: <String>[
          'Check every bandage, antiseptic wipe, and medicine for expiry dates.',
          'Practice applying firm, direct pressure with a clean gauze pad.',
          'Review how to place someone in the recovery position.',
          'Restock any opened or expired supplies right away.',
        ],
      ),
    ];
  }

  static List<DisasterAlert> initialAlerts() {
    return const <DisasterAlert>[
      DisasterAlert(
        id: 'alt-1',
        title: 'Heavy Rain & Localized Flood Watch',
        hazard: HazardType.flood,
        severity: AlertSeverity.warning,
        area: 'Low-lying riverbanks & coastal wards',
        issuedAtLabel: 'Demo Advisory • Updated today',
        summary:
            'Persistent heavy rainfall can cause waterlogging on underpasses and rapid rises in small drains. Sample offline alert to help you practice response steps.',
        actions: <String>[
          'Keep your emergency go-bag and charged power bank ready.',
          'Move parked vehicles and valuables away from basement drains.',
          'Avoid walking or driving through standing or moving water.',
        ],
        isDemo: true,
      ),
      DisasterAlert(
        id: 'alt-2',
        title: 'Extreme Afternoon Heat Advisory',
        hazard: HazardType.heatwave,
        severity: AlertSeverity.critical,
        area: 'Urban heat-island zones',
        issuedAtLabel: 'Demo Advisory • Peak 12:00–16:00',
        summary:
            'Elevated daytime temperatures increase the risk of dehydration and heatstroke, especially for children, outdoor workers, and seniors.',
        actions: <String>[
          'Stay indoors in shaded or ventilated spaces during peak hours.',
          'Sip water and oral rehydration salts regularly.',
          'Check on elderly family members and neighbors twice a day.',
        ],
        isDemo: true,
      ),
      DisasterAlert(
        id: 'alt-3',
        title: 'Seismic Safety Check Reminder',
        hazard: HazardType.earthquake,
        severity: AlertSeverity.advisory,
        area: 'All household zones',
        issuedAtLabel: 'Demo Advisory • Monthly routine',
        summary:
            'Take five minutes this week to verify secured shelves, clear exit paths, and practice Drop, Cover, and Hold On with your family.',
        actions: <String>[
          'Inspect wardrobes, TVs, and water heaters for sturdy straps.',
          'Keep sturdy shoes and a flashlight beside each bed.',
          'Complete the Earthquake Drill in the Progress tab.',
        ],
        isDemo: true,
      ),
      DisasterAlert(
        id: 'alt-4',
        title: 'High Wind & Squall Precaution',
        hazard: HazardType.cyclone,
        severity: AlertSeverity.warning,
        area: 'Exposed rooftops & tree-lined streets',
        issuedAtLabel: 'Demo Advisory • Wind gusts possible',
        summary:
            'Sudden gusts can topple loose boards, branches, and rooftop items. Secure balconies and charge backup lamps ahead of dusk.',
        actions: <String>[
          'Bring loose plants, clothes racks, and tools indoors.',
          'Stay away from glass windows during strong gusts.',
          'Avoid sheltering beneath tall trees or unstable poles.',
        ],
        isDemo: true,
      ),
    ];
  }

  static List<EmergencyHotline> emergencyHotlines() {
    return const <EmergencyHotline>[
      EmergencyHotline(
        id: 'hot-112',
        label: 'National Emergency',
        number: '112',
        description: 'Single unified helpline for police, fire, and ambulance (India / EU / global GSM).',
        icon: Icons.sos_outlined,
      ),
      EmergencyHotline(
        id: 'hot-108',
        label: 'Ambulance / Medical',
        number: '108',
        description: 'Emergency medical response and patient transport.',
        icon: Icons.local_hospital_outlined,
      ),
      EmergencyHotline(
        id: 'hot-101',
        label: 'Fire & Rescue',
        number: '101',
        description: 'Fire emergencies, smoke incidents, and structural rescue.',
        icon: Icons.local_fire_department_outlined,
      ),
      EmergencyHotline(
        id: 'hot-100',
        label: 'Police Assistance',
        number: '100',
        description: 'Law enforcement and urgent public safety support.',
        icon: Icons.local_police_outlined,
      ),
      EmergencyHotline(
        id: 'hot-1070',
        label: 'Disaster Management',
        number: '1070',
        description: 'State emergency operations and disaster relief control room.',
        icon: Icons.support_agent_outlined,
      ),
    ];
  }

  static List<SafetyGuide> safetyGuides() {
    return const <SafetyGuide>[
      SafetyGuide(
        id: 'gd-earthquake',
        title: 'Earthquake Safety',
        hazard: HazardType.earthquake,
        subtitle: 'Protect yourself during sudden ground shaking and aftershocks.',
        beforeSteps: <String>[
          'Fasten tall bookshelves, mirrors, and heavy appliances to walls.',
          'Keep shoes, a whistle, and a flashlight near your bed.',
          'Identify safe cover spots under sturdy tables away from windows.',
        ],
        duringSteps: <String>[
          'DROP onto hands and knees immediately.',
          'COVER your head and neck under sturdy furniture or against an interior wall.',
          'HOLD ON until shaking completely stops.',
          'If outdoors, move to an open area away from buildings, trees, and power lines.',
        ],
        afterSteps: <String>[
          'Expect aftershocks and repeat Drop, Cover, and Hold On if needed.',
          'Check yourself and others for injuries before helping nearby neighbors.',
          'Smell for gas leaks; shut off utilities only if damage is visible.',
        ],
        dos: <String>[
          'Stay indoors until shaking stops.',
          'Use text messages instead of voice calls to save network capacity.',
          'Wear sturdy shoes to avoid broken glass.',
        ],
        donts: <String>[
          'Do not run toward stairs or doorways during active shaking.',
          'Do not use elevators.',
          'Do not light matches or candles if a gas leak is possible.',
        ],
      ),
      SafetyGuide(
        id: 'gd-flood',
        title: 'Flood Response',
        hazard: HazardType.flood,
        subtitle: 'Stay dry, avoid hidden hazards, and evacuate to higher ground safely.',
        beforeSteps: <String>[
          'Move important documents and electronics to upper shelves.',
          'Clear drains and gutters around your home.',
          'Confirm two evacuation routes to elevated shelters.',
        ],
        duringSteps: <String>[
          'Move to higher ground immediately when advised by authorities.',
          'Disconnect electrical appliances if water starts entering safely.',
          'Listen to battery-powered radio or official advisories.',
        ],
        afterSteps: <String>[
          'Wait for official clearance before returning home.',
          'Document property damage with photos before cleaning.',
          'Boil or purify tap water until declared safe.',
        ],
        dos: <String>[
          'Turn around — do not cross flooded roads.',
          'Wear rubber boots and gloves during cleanup.',
          'Discard food touched by floodwater.',
        ],
        donts: <String>[
          'Never walk, swim, or drive through moving floodwater.',
          'Never touch wet electrical panels or fallen wires.',
          'Never ignore evacuation orders to protect belongings.',
        ],
      ),
      SafetyGuide(
        id: 'gd-fire',
        title: 'Fire & Smoke Escape',
        hazard: HazardType.fire,
        subtitle: 'Act in seconds to escape heat and toxic smoke.',
        beforeSteps: <String>[
          'Install smoke alarms on every floor and test them monthly.',
          'Keep an ABC fire extinguisher near the kitchen exit.',
          'Practice crawling low beneath smoke with your household.',
        ],
        duringSteps: <String>[
          'Alert everyone nearby and evacuate immediately.',
          'Feel closed doors with the back of your hand before opening.',
          'Stay low to the floor where air is cooler and clearer.',
          'If clothes catch fire: Stop, Drop, and Roll.',
        ],
        afterSteps: <String>[
          'Call emergency services from outside at a safe distance.',
          'Do not re-enter until firefighters confirm it is safe.',
          'Seek medical checks for any smoke inhalation or burns.',
        ],
        dos: <String>[
          'Close doors behind you to slow fire spread.',
          'Head straight to your outdoor meeting point.',
          'Use stairs, never elevators.',
        ],
        donts: <String>[
          'Do not waste time collecting valuables.',
          'Do not open a hot door.',
          'Do not throw water on grease or electrical fires.',
        ],
      ),
      SafetyGuide(
        id: 'gd-cyclone',
        title: 'Cyclone & Severe Storm',
        hazard: HazardType.cyclone,
        subtitle: 'Prepare for destructive winds, heavy rain, and power outages.',
        beforeSteps: <String>[
          'Trim weak tree branches and secure loose balcony or roof items.',
          'Charge phones, flashlights, and power banks fully.',
          'Store at least 3 days of clean drinking water.',
        ],
        duringSteps: <String>[
          'Stay indoors in a windowless interior room on a lower safe floor.',
          'Stay alert even if winds suddenly calm — the eye may be passing.',
          'Keep your emergency kit and radio right beside you.',
        ],
        afterSteps: <String>[
          'Watch carefully for downed power lines and unstable structures.',
          'Avoid driving through debris-strewn streets.',
          'Check on elderly or vulnerable neighbors once safe.',
        ],
        dos: <String>[
          'Follow official storm tracks and shelter warnings.',
          'Unplug non-essential appliances to avoid surges.',
          'Keep emergency cash handy.',
        ],
        donts: <String>[
          'Do not stand near glass windows or sliding doors.',
          'Do not go outside during the calm eye of the storm.',
          'Do not spread unverified rumors online.',
        ],
      ),
      SafetyGuide(
        id: 'gd-heatwave',
        title: 'Extreme Heatwave',
        hazard: HazardType.heatwave,
        subtitle: 'Prevent dehydration, heat exhaustion, and heatstroke.',
        beforeSteps: <String>[
          'Stock oral rehydration salts (ORS) and lightweight breathable clothing.',
          'Shade sun-facing windows with curtains or reflective covers.',
          'Identify nearby air-conditioned or shaded cooling centers.',
        ],
        duringSteps: <String>[
          'Avoid strenuous outdoor work between 11:00 and 16:00.',
          'Drink small amounts of water frequently even before feeling thirsty.',
          'Cool skin with wet cloths or lukewarm showers.',
        ],
        afterSteps: <String>[
          'Continue hydrating and resting even after temperatures drop.',
          'Monitor anyone showing dizziness, nausea, or confusion.',
          'Watch for local power or water advisories.',
        ],
        dos: <String>[
          'Wear a wide-brim hat and light colors outdoors.',
          'Check on children, seniors, and pets frequently.',
          'Call emergency services for fainting or hot dry skin.',
        ],
        donts: <String>[
          'Never leave children or pets inside a parked vehicle.',
          'Avoid heavy alcohol or excessive caffeine in peak heat.',
          'Do not ignore muscle cramps or sudden headaches.',
        ],
      ),
      SafetyGuide(
        id: 'gd-medical',
        title: 'Medical & First Aid Basics',
        hazard: HazardType.medical,
        subtitle: 'Immediate stabilizing actions while waiting for medical help.',
        beforeSteps: <String>[
          'Keep an up-to-date first-aid kit at home and in your vehicle.',
          'Record allergies, blood group, and regular prescriptions.',
          'Learn basic CPR and choking first aid from certified trainers.',
        ],
        duringSteps: <String>[
          'Check scene safety first before approaching an injured person.',
          'Call emergency medical services immediately for severe emergencies.',
          'Apply firm, steady pressure with a clean cloth to control bleeding.',
          'Cool minor burns under running cool (not ice-cold) water for 20 minutes.',
        ],
        afterSteps: <String>[
          'Wash hands thoroughly and dispose of used dressings safely.',
          'Replace opened bandages and antiseptics in your kit.',
          'Share exact symptom timing and medications with responders.',
        ],
        dos: <String>[
          'Keep the person calm, warm, and comfortable.',
          'Place an unconscious breathing person on their side.',
          'Stay on the line with emergency dispatch until told to hang up.',
        ],
        donts: <String>[
          'Do not move someone with a suspected neck or spine injury unless in immediate danger.',
          'Do not apply ice, butter, or toothpaste to burns.',
          'Do not give food or water to a drowsy or unconscious person.',
        ],
      ),
    ];
  }
}
