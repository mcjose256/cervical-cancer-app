fi# Cervical Cancer Diagnosis App - Lib Structure

## Directory Structure

```
lib/
├── constants/                    # App-wide constants
│   ├── app_constants.dart       # API endpoints, collection names
│   ├── colors.dart             # Color scheme
│   └── dropdown_values.dart    # Dropdown options
│
├── models/                      # Data models
│   ├── patient.dart            # Patient model
│   ├── specimen.dart           # Specimen model
│   ├── image_model.dart        # Image model
│   └── ai_analysis.dart        # AI Analysis model
│
├── services/                    # Backend services
│   ├── firebase_service.dart   # Firebase configuration
│   ├── patient_service.dart    # Patient CRUD operations
│   ├── specimen_service.dart   # Specimen CRUD operations
│   ├── image_service.dart      # Image handling
│   └── ai_service.dart         # AI model integration
│
├── screens/                     # UI screens
│   ├── common/                 # Shared screens
│   ├── patient/                # Patient-related screens
│   ├── specimen/               # Specimen-related screens
│   ├── image/                  # Image-related screens
│   └── analysis/               # Analysis-related screens
│
├── widgets/                     # Reusable UI components
│   ├── common/                 # Shared widgets
│   └── forms/                  # Form-specific widgets
│
├── providers/                   # State management
│   ├── patient_provider.dart   # Patient state management
│   ├── specimen_provider.dart  # Specimen state management
│   ├── image_provider.dart     # Image state management
│   └── analysis_provider.dart  # Analysis state management
│
├── utils/                       # Utility functions
│   ├── validators.dart         # Input validation
│   ├── date_helper.dart        # Date formatting utilities
│   ├── file_helper.dart        # File operations
│   └── network_helper.dart     # Network utilities
│
└── main.dart                    # App entry point
```

## Implementation Order

1. constants/colors.dart
2. constants/dropdown_values.dart  
3. models/patient.dart
4. widgets/common/custom_text_field.dart
5. widgets/common/custom_dropdown.dart

All files are empty and ready for step-by-step implementation!
