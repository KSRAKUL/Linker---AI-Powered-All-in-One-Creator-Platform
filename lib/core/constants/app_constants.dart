/// App-wide constants for the Linker application.
class AppConstants {
  AppConstants._();

  static const String appName = 'Linker';
  static const String appTagline = 'Your links, your brand.';

  // Onboarding
  static const List<Map<String, String>> onboardingPages = [
    {
      'title': 'One Link for Everything',
      'subtitle': 'Share all your links, portfolio, and products with a single beautiful page.',
      'icon': '🔗',
    },
    {
      'title': 'AI-Powered Branding',
      'subtitle': 'Let AI craft your bio, suggest themes, and optimize your profile.',
      'icon': '✨',
    },
    {
      'title': 'Track Your Growth',
      'subtitle': 'Real-time analytics to understand your audience and grow your brand.',
      'icon': '📊',
    },
  ];

  // Durations
  static const Duration animDuration = Duration(milliseconds: 300);
  static const Duration animDurationSlow = Duration(milliseconds: 500);
  static const Duration splashDuration = Duration(seconds: 2);

  // Limits
  static const int maxBioLength = 160;
  static const int maxLinksCount = 50;
  static const int maxProductFileSize = 50 * 1024 * 1024; // 50 MB

  // Link Icon Options
  static const List<Map<String, dynamic>> linkIcons = [
    {'name': 'Globe', 'icon': 'language'},
    {'name': 'Instagram', 'icon': 'camera_alt'},
    {'name': 'Twitter/X', 'icon': 'tag'},
    {'name': 'YouTube', 'icon': 'play_circle'},
    {'name': 'LinkedIn', 'icon': 'work'},
    {'name': 'GitHub', 'icon': 'code'},
    {'name': 'TikTok', 'icon': 'music_note'},
    {'name': 'Email', 'icon': 'email'},
    {'name': 'Phone', 'icon': 'phone'},
    {'name': 'Location', 'icon': 'location_on'},
    {'name': 'Shopping', 'icon': 'shopping_bag'},
    {'name': 'Blog', 'icon': 'article'},
    {'name': 'Podcast', 'icon': 'podcasts'},
    {'name': 'Discord', 'icon': 'forum'},
    {'name': 'Spotify', 'icon': 'headphones'},
    {'name': 'Link', 'icon': 'link'},
  ];

  // Categories for profiles
  static const List<String> profileCategories = [
    'Creator',
    'Developer',
    'Designer',
    'Marketer',
    'Writer',
    'Photographer',
    'Musician',
    'Entrepreneur',
    'Student',
    'Freelancer',
    'Other',
  ];

  // Theme presets
  static const List<Map<String, dynamic>> themePresets = [
    {'name': 'Indigo Pro', 'primary': 0xFF4F46E5, 'bg': 0xFFF8FAFC},
    {'name': 'Ocean Blue', 'primary': 0xFF0EA5E9, 'bg': 0xFFF0F9FF},
    {'name': 'Emerald', 'primary': 0xFF10B981, 'bg': 0xFFF0FDF4},
    {'name': 'Sunset', 'primary': 0xFFF59E0B, 'bg': 0xFFFFFBEB},
    {'name': 'Rose', 'primary': 0xFFF43F5E, 'bg': 0xFFFFF1F2},
    {'name': 'Violet', 'primary': 0xFF8B5CF6, 'bg': 0xFFF5F3FF},
    {'name': 'Slate', 'primary': 0xFF475569, 'bg': 0xFFF8FAFC},
    {'name': 'Teal', 'primary': 0xFF14B8A6, 'bg': 0xFFF0FDFA},
  ];
}
