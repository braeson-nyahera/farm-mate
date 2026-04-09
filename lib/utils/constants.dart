class AppConstants {
  // App Information
  static const String appName = 'Farm Mate';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Livestock Breeding Management System';

  // Firebase Collections
  static const String usersCollection = 'users';
  static const String animalsCollection = 'animals';
  static const String breedingRecordsCollection = 'breeding_records';
  static const String medicalRecordsCollection = 'medical_records';
  static const String tasksCollection = 'tasks';
  static const String notificationsCollection = 'notifications';

  // User Roles
  static const String roleFarmer = 'farmer';
  static const String roleVeterinarian = 'veterinarian';
  static const String roleAssistant = 'assistant';

  // Animal Species
  static const List<String> animalSpecies = [
    'cattle',
    'goat',
    'sheep',
    'pig',
    'horse',
    'chicken',
    'duck',
    'turkey',
  ];

  // Animal Breeds by Species
  static const Map<String, List<String>> animalBreeds = {
    'cattle': [
      'Friesian',
      'Ayrshire',
      'Guernsey',
      'Jersey',
      'Zebu',
      'Ankole',
      'Boran',
      'Sahiwal',
    ],
    'goat': [
      'Boer',
      'Kiko',
      'Nubian',
      'Saanen',
      'Toggenburg',
      'Alpine',
      'LaMancha',
      'Small East African',
    ],
    'sheep': [
      'Dorper',
      'Merino',
      'Suffolk',
      'Hampshire',
      'Romney',
      'Red Maasai',
      'Blackhead Persian',
    ],
    'pig': [
      'Large White',
      'Landrace',
      'Yorkshire',
      'Duroc',
      'Hampshire',
      'Pietrain',
    ],
    'horse': [
      'Thoroughbred',
      'Arabian',
      'Quarter Horse',
      'Clydesdale',
      'Friesian',
    ],
    'chicken': [
      'Rhode Island Red',
      'Leghorn',
      'Sussex',
      'Plymouth Rock',
      'Orpington',
      'Australorp',
      'Kuroiler',
      'Indigenous',
    ],
    'duck': ['Pekin', 'Mallard', 'Khaki Campbell', 'Rouen', 'Muscovy'],
    'turkey': ['Bronze', 'Bourbon Red', 'Narragansett', 'Royal Palm'],
  };

  // Gestation Periods (in days)
  static const Map<String, int> gestationPeriods = {
    'cattle': 283,
    'goat': 150,
    'sheep': 147,
    'pig': 114,
    'horse': 340,
    'chicken': 21,
    'duck': 28,
    'turkey': 28,
  };

  // Task Types
  static const List<String> taskTypes = [
    'vaccination',
    'breeding',
    'feeding',
    'medical',
    'general',
    'maintenance',
  ];

  // Task Priorities
  static const List<String> taskPriorities = [
    'low',
    'medium',
    'high',
    'urgent',
  ];

  // Medical Treatment Types
  static const List<String> medicalTreatmentTypes = [
    'vaccination',
    'treatment',
    'checkup',
    'surgery',
    'deworming',
    'vitamin_supplement',
  ];

  // Breeding Methods
  static const List<String> breedingMethods = [
    'natural',
    'ai', // Artificial Insemination
  ];

  // Animal Status
  static const List<String> animalStatuses = [
    'active',
    'sold',
    'deceased',
    'transferred',
  ];

  // Task Status
  static const List<String> taskStatuses = [
    'pending',
    'completed',
    'overdue',
    'cancelled',
  ];

  // Breeding Record Status
  static const List<String> breedingStatuses = [
    'bred',
    'confirmed_pregnant',
    'delivered',
    'failed',
  ];

  // Notification Types
  static const List<String> notificationTypes = [
    'task_reminder',
    'breeding_alert',
    'medical_reminder',
    'general',
  ];

  // Date Formats
  static const String dateFormat = 'dd/MM/yyyy';
  static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';
  static const String timeFormat = 'HH:mm';

  // Validation Rules
  static const int minPasswordLength = 6;
  static const int maxNameLength = 50;
  static const int maxDescriptionLength = 500;
  static const int maxNotesLength = 1000;

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Image Settings
  static const int maxImageSizeMB = 5;
  static const double imageQuality = 0.8;
  static const int thumbnailSize = 200;

  // Default Values
  static const String defaultUserRole = roleFarmer;
  static const String defaultTaskPriority = 'medium';
  static const String defaultAnimalStatus = 'active';
  static const String defaultTaskStatus = 'pending';

  // Error Messages
  static const String errorGeneral = 'An error occurred. Please try again.';
  static const String errorNetwork =
      'Network error. Please check your connection.';
  static const String errorAuth = 'Authentication failed. Please login again.';
  static const String errorPermission =
      'You do not have permission to perform this action.';
  static const String errorValidation =
      'Please check your input and try again.';

  // Success Messages
  static const String successSave = 'Saved successfully!';
  static const String successUpdate = 'Updated successfully!';
  static const String successDelete = 'Deleted successfully!';
  static const String successLogin = 'Login successful!';
  static const String successRegister = 'Registration successful!';

  // URLs
  static const String supportEmail = 'support@farmmate.app';
  static const String privacyPolicyUrl = 'https://farmmate.app/privacy';
  static const String termsOfServiceUrl = 'https://farmmate.app/terms';

  // Local Storage Keys
  static const String keyIsFirstLaunch = 'is_first_launch';
  static const String keyUserPreferences = 'user_preferences';
  static const String keyOfflineData = 'offline_data';
  static const String keyLastSync = 'last_sync';

  // Regular Expressions
  static const String emailRegex =
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
  static const String phoneRegex = r'^\+?[1-9]\d{1,14}$';
  static const String nameRegex = r'^[a-zA-Z\s]{2,50}$';

  // Chart Colors
  static const List<String> chartColors = [
    '#2E7D32', // Primary Green
    '#FF8F00', // Secondary Orange
    '#1976D2', // Blue
    '#D32F2F', // Red
    '#7B1FA2', // Purple
    '#388E3C', // Green
    '#F57C00', // Orange
    '#0097A7', // Cyan
    '#5D4037', // Brown
    '#616161', // Grey
  ];
}
