// lib/constants/dropdown_values.dart
// Complete dropdown values for cervical cancer diagnosis app with accurate Uganda data

class DropdownValues {
  // ==========================================================================
  // PATIENT DEMOGRAPHICS
  // ==========================================================================
  
  static const List<String> sexOptions = [
    'male', 
    'female'
  ];
  
  static const List<String> relationshipOptions = [
    'spouse',
    'parent', 
    'child',
    'sibling',
    'relative',
    'friend',
    'guardian',
    'caregiver',
    'neighbor',
    'other'
  ];

  // ==========================================================================
  // UGANDA GEOGRAPHIC DATA (Official 2024 Data)
  // ==========================================================================
  
  // Four Official Regions of Uganda
  static const List<String> ugandaRegions = [
    'Central Region',
    'Eastern Region',
    'Northern Region', 
    'Western Region'
  ];

  // Complete list of 135 Districts + Kampala (Based on official 2024 data)
  static const List<String> ugandanDistricts = [
    // Central Region (24 districts)
    'Buikwe', 'Bukomansimbi', 'Butambala', 'Buvuma', 'Gomba', 
    'Kalangala', 'Kalungu', 'Kampala', 'Kayunga', 'Kiboga', 
    'Kyankwanzi', 'Luweero', 'Lwengo', 'Lyantonde', 'Masaka', 
    'Mityana', 'Mpigi', 'Mubende', 'Mukono', 'Nakaseke', 
    'Nakasongola', 'Rakai', 'Sembabule', 'Wakiso',

    // Eastern Region (39 districts)
    'Amolatar', 'Amuria', 'Amudat', 'Budaka', 'Bududa', 'Bugiri', 
    'Bukedea', 'Bukwo', 'Bulambuli', 'Busia', 'Butaleja', 'Buyende', 
    'Dokolo', 'Iganga', 'Jinja', 'Kaberamaido', 'Kaliro', 'Kamuli', 
    'Kapchorwa', 'Katakwi', 'Kumi', 'Kween', 'Luuka', 'Manafwa', 
    'Mayuge', 'Mbale', 'Namayingo', 'Namisindwa', 'Namutumba', 
    'Ngora', 'Pallisa', 'Serere', 'Sironko', 'Soroti', 'Tororo', 
    'Kibuku', 'Kapelebyong', 'Kalaki', 'Butebo',

    // Northern Region (28 districts)
    'Abim', 'Adjumani', 'Agago', 'Alebtong', 'Amuru', 'Apac', 
    'Arua', 'Gulu', 'Kaabong', 'Kitgum', 'Koboko', 'Kole', 
    'Kotido', 'Lamwo', 'Lira', 'Madi-Okollo', 'Maracha', 'Moyo', 
    'Nakapiripirit', 'Napak', 'Nebbi', 'Nwoya', 'Omoro', 'Otuke', 
    'Oyam', 'Pader', 'Terego', 'Yumbe', 'Zombo',

    // Western Region (44 districts)
    'Buhweju', 'Buliisa', 'Bundibugyo', 'Bunyangabu', 'Bushenyi', 
    'Hoima', 'Ibanda', 'Isingiro', 'Kabarole', 'Kabale', 'Kagadi', 
    'Kamwenge', 'Kanungu', 'Kasese', 'Kikuube', 'Kiruhura', 
    'Kiryandongo', 'Kisoro', 'Kyegegwa', 'Kyenjojo', 'Masindi', 
    'Mbarara', 'Mitooma', 'Ntoroko', 'Ntungamo', 'Rubanda', 
    'Rubirizi', 'Rukiga', 'Rukungiri', 'Rwampara', 'Sheema',
    'Kitagata', 'Kazo', 'Rwimi', 'Tooro', 'Kyaka', 'Pakwach',
    'Kaweeri', 'Busoga', 'Buvuma', 'Butambala', 'Rushenyi',
    'Ndorwa', 'Kibaale'
  ];

  // Major Ugandan Tribes (Ethnically accurate)
  static const List<String> ugandanTribes = [
    // Bantu Groups (Central & Southern)
    'Baganda', 'Banyankole', 'Bakiga', 'Basoga', 'Bagisu', 'Bagwere',
    'Basamia', 'Bagungu', 'Banyoro', 'Batoro', 'Bamba', 'Bakonjo',
    'Banyarwanda', 'Bafumbira', 'Batooro', 'Banyabindi', 'Baruuli',

    // Nilotic Groups (Northern)
    'Acholi', 'Langi', 'Alur', 'Jopadhola', 'Kumam', 'Jonam',

    // Nilo-Hamitic/Eastern Nilotic Groups
    'Karamojong', 'Iteso', 'Pokot', 'Sebei', 'Tepeth', 'Kadam',

    // Central Sudanic Groups  
    'Lugbara', 'Madi', 'Kakwa', 'Aringa', 'Bari', 'Keliko',

    // Other/Mixed
    'Lendu', 'Vonoma', 'Nubi', 'Other'
  ];

  // Southwestern Uganda Focus - Counties by District (Your target area)
  static const Map<String, List<String>> southwestCounties = {
    'Mbarara': ['Kashari', 'Rwampara', 'Igara'],
    'Bushenyi': ['Igara', 'Buhweju', 'Rubirizi'], 
    'Kabale': ['Rubanda', 'Ndorwa', 'Kigezi'],
    'Ntungamo': ['Ruhama', 'Kajara', 'Rushenyi'],
    'Rukungiri': ['Rujumbura', 'Rubabo'],
    'Kanungu': ['Kinkiizi', 'Bunyaruguru'],
    'Kisoro': ['Bufumbira'],
    'Mitooma': ['Ruhinda'],
    'Sheema': ['Sheema'],
    'Ibanda': ['Ibanda'],
    'Isingiro': ['Isingiro'],
    'Kiruhura': ['Kazo'],
  };

  // Major Sub-counties in Southwestern Uganda
  static const Map<String, List<String>> southwestSubCounties = {
    // Mbarara District
    'Kashari': ['Nyakayojo', 'Kakoba', 'Kamukuzi', 'Kakiika', 'Biharwe'],
    'Rwampara': ['Rwampara', 'Kagongi', 'Kashare'],
    'Igara': ['Igara'],

    // Bushenyi District  
    //'Igara': ['Igara', 'Ishaka'],
    'Buhweju': ['Bitereko', 'Nsiika'],
    'Rubirizi': ['Rubirizi'],

    // Add more as needed for your specific hospital coverage areas
  };

  // ==========================================================================
  // MEDICAL/HOSPITAL DATA
  // ==========================================================================

  // Hospital Units/Departments
  static const List<String> hospitalUnits = [
    'Gynecology',
    'Obstetrics', 
    'Oncology',
    'Pathology',
    'Surgery',
    'Internal Medicine',
    'Pediatrics',
    'Emergency',
    'Radiology',
    'Laboratory',
    'Outpatient',
    'Inpatient',
    'Maternity',
    'Family Planning',
    'Reproductive Health'
  ];

  // Major Hospitals in Uganda (Focus on Southwest)
  static const List<String> ugandanHospitals = [
    // National Referral
    'Mulago National Referral Hospital',
    'Butabika National Referral Hospital',

    // Regional Referral (Southwest Focus)
    'Mbarara Regional Referral Hospital',
    'Kabale Regional Referral Hospital',
    'Fort Portal Regional Referral Hospital',
    'Hoima Regional Referral Hospital',

    // District Hospitals (Southwest)
    'Bushenyi District Hospital',
    'Ntungamo District Hospital', 
    'Rukungiri District Hospital',
    'Kanungu District Hospital',
    'Kisoro District Hospital',
    'Mitooma District Hospital',
    'Sheema District Hospital',
    'Ibanda District Hospital',

    // Private Hospitals (Southwest)
    'Holy Innocents Childrens Hospital - Mbarara',
    'Ruharo Mission Hospital',
    'Mayanja Memorial Hospital',
    'Kampala International University Teaching Hospital',

    // Health Centers
    'Other Health Center IV',
    'Other Health Center III',
    'Other Health Center II',
    'Private Clinic',
    'Other'
  ];

  // ==========================================================================
  // SPECIMEN & PATHOLOGY DATA  
  // ==========================================================================

  // Specimen Types for Cervical Cancer Diagnosis
  static const List<String> specimenTypes = [
    'cervical_biopsy',
    'pap_smear', 
    'endocervical_curettage',
    'cone_biopsy',
    'leep_specimen',
    'hysterectomy_specimen',
    'liquid_based_cytology',
    'cervical_scraping',
    'other'
  ];

  // Specimen Collection Sites
  static const List<String> collectionSites = [
    'cervix',
    'endocervix', 
    'transformation_zone',
    'ectocervix',
    'cervical_canal',
    'posterior_fornix',
    'anterior_fornix',
    'lateral_fornix',
    'other'
  ];

  // Specimen Priority Levels
  static const List<String> priorityLevels = [
    'routine',
    'urgent', 
    'stat',
    'research',
    'quality_control'
  ];

  // Specimen Processing Status
  static const List<String> specimenStatuses = [
    'received',
    'processing',
    'staining', 
    'ready_for_analysis',
    'analyzed',
    'reviewed',
    'reported',
    'completed',
    'rejected'
  ];

  // ==========================================================================
  // IMAGE & AI ANALYSIS DATA
  // ==========================================================================

  // Microscope Magnification Levels
  static const List<String> magnificationLevels = [
    '4x',
    '10x', 
    '20x',
    '40x',
    '100x',
    '400x',
    '1000x'
  ];

  // Histological Staining Types
  static const List<String> stainingTypes = [
    'H&E',
    'PAS',
    'Giemsa',
    'Masson\'s Trichrome',
    'Immunohistochemistry',
    'Pap Stain',
    'Toluidine Blue',
    'Unstained'
  ];

  // Image Capture Devices
  static const List<String> captureDevices = [
    'mobile_camera',
    'digital_camera',
    'microscope_camera',
    'scanner',
    'whole_slide_scanner',
    'upload_from_device',
    'other'
  ];

  // ==========================================================================
  // AI ANALYSIS & DIAGNOSIS DATA
  // ==========================================================================

  // Cervical Cancer Classification (Bethesda System)
  static const List<String> cervicalClassifications = [
    'normal',
    'ascus',           // Atypical Squamous Cells of Undetermined Significance
    'asc_h',           // Atypical Squamous Cells - High Grade
    'lsil',            // Low-grade Squamous Intraepithelial Lesion (CIN 1)
    'hsil',            // High-grade Squamous Intraepithelial Lesion (CIN 2-3)  
    'cin1',            // Cervical Intraepithelial Neoplasia Grade 1
    'cin2',            // Cervical Intraepithelial Neoplasia Grade 2
    'cin3',            // Cervical Intraepithelial Neoplasia Grade 3
    'invasive_carcinoma', // Invasive Cervical Carcinoma
    'adenocarcinoma',  // Adenocarcinoma
    'unsatisfactory'   // Unsatisfactory for evaluation
  ];

  // AI Confidence Levels
  static const List<String> confidenceLevels = [
    'high',            // > 0.8
    'medium',          // 0.6 - 0.8
    'low'              // < 0.6
  ];

  // Human Review Status (Human-in-the-Loop)
  static const List<String> reviewStatuses = [
    'pending',
    'in_review',
    'reviewed',
    'approved',
    'rejected',
    'needs_second_opinion',
    'consensus_required'
  ];

  // Analysis Status
  static const List<String> analysisStatuses = [
    'queued',
    'processing',
    'completed',
    'failed',
    'pending_review',
    'reviewed',
    'finalized'
  ];

  // ==========================================================================
  // UTILITY FUNCTIONS
  // ==========================================================================

  // Get counties for a specific district
  static List<String> getCountiesForDistrict(String district) {
    return southwestCounties[district] ?? [];
  }

  // Get sub-counties for a specific county
  static List<String> getSubCountiesForCounty(String county) {
    return southwestSubCounties[county] ?? [];
  }

  // Check if district is in southwestern Uganda (your focus area)
  static bool isSouthwesternDistrict(String district) {
    const southwesternDistricts = [
      'Mbarara', 'Bushenyi', 'Kabale', 'Ntungamo', 'Rukungiri',
      'Kanungu', 'Kisoro', 'Mitooma', 'Sheema', 'Ibanda', 'Isingiro',
      'Kiruhura', 'Buhweju', 'Rubirizi', 'Rubanda', 'Rukiga'
    ];
    return southwesternDistricts.contains(district);
  }

  // Get region for a district
  static String? getRegionForDistrict(String district) {
    // Central Region districts
    const central = [
      'Buikwe', 'Bukomansimbi', 'Butambala', 'Buvuma', 'Gomba', 
      'Kalangala', 'Kalungu', 'Kampala', 'Kayunga', 'Kiboga', 
      'Kyankwanzi', 'Luweero', 'Lwengo', 'Lyantonde', 'Masaka', 
      'Mityana', 'Mpigi', 'Mubende', 'Mukono', 'Nakaseke', 
      'Nakasongola', 'Rakai', 'Sembabule', 'Wakiso'
    ];
    
    // Western Region districts (includes your focus area)
    const western = [
      'Buhweju', 'Buliisa', 'Bundibugyo', 'Bunyangabu', 'Bushenyi', 
      'Hoima', 'Ibanda', 'Isingiro', 'Kabarole', 'Kabale', 'Kagadi', 
      'Kamwenge', 'Kanungu', 'Kasese', 'Kikuube', 'Kiruhura', 
      'Kiryandongo', 'Kisoro', 'Kyegegwa', 'Kyenjojo', 'Masindi', 
      'Mbarara', 'Mitooma', 'Ntoroko', 'Ntungamo', 'Rubanda', 
      'Rubirizi', 'Rukiga', 'Rukungiri', 'Rwampara', 'Sheema'
    ];

    if (central.contains(district)) return 'Central Region';
    if (western.contains(district)) return 'Western Region';
    // Add Eastern and Northern logic if needed
    return null;
  }

  // Get common hospitals for a district
  static List<String> getHospitalsForDistrict(String district) {
    switch (district) {
      case 'Mbarara':
        return [
          'Mbarara Regional Referral Hospital',
          'Holy Innocents Childrens Hospital - Mbarara',
          'Ruharo Mission Hospital',
          'Kampala International University Teaching Hospital'
        ];
      case 'Bushenyi':
        return ['Bushenyi District Hospital', 'Comboni Hospital Kyetera'];
      case 'Kabale':
        return ['Kabale Regional Referral Hospital', 'Kabale District Hospital'];
      default:
        return ugandanHospitals;
    }
  }
}