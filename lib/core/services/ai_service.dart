import 'dart:math';

/// Local mock AI service for bio generation, theme suggestions, and profile review.
/// Replace with a real API (Gemini, OpenAI, etc.) for production.
class AIService {
  final _random = Random();

  /// Generate bio variations from input description.
  Future<Map<String, String>> generateBio(String input) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    final words = input.trim().split(' ');
    final topic = words.length > 2 ? words.sublist(0, 3).join(' ') : input;

    return {
      'professional':
          'Experienced professional specializing in $topic. Passionate about delivering innovative solutions and driving measurable impact. Let\'s connect and build something great.',
      'casual':
          'Hey! I\'m into $topic and love what I do 🚀 Always learning, always creating. Check out my links below!',
      'creator':
          '✨ $topic enthusiast | Building in public | Sharing my journey one link at a time. Follow along for insights, resources, and good vibes.',
    };
  }

  /// Suggest theme color palettes.
  Future<List<Map<String, dynamic>>> suggestThemes(String category) async {
    await Future.delayed(const Duration(milliseconds: 800));

    final themes = [
      {'name': 'Clean Indigo', 'primary': 0xFF4F46E5, 'bg': 0xFFF8FAFC, 'font': 'Poppins'},
      {'name': 'Ocean Breeze', 'primary': 0xFF0EA5E9, 'bg': 0xFFF0F9FF, 'font': 'Inter'},
      {'name': 'Emerald Pro', 'primary': 0xFF10B981, 'bg': 0xFFF0FDF4, 'font': 'Poppins'},
      {'name': 'Warm Sunset', 'primary': 0xFFF59E0B, 'bg': 0xFFFFFBEB, 'font': 'Inter'},
      {'name': 'Rose Garden', 'primary': 0xFFF43F5E, 'bg': 0xFFFFF1F2, 'font': 'Poppins'},
      {'name': 'Royal Violet', 'primary': 0xFF8B5CF6, 'bg': 0xFFF5F3FF, 'font': 'Inter'},
    ];

    themes.shuffle(_random);
    return themes.take(3).toList();
  }

  /// Review profile and return optimization suggestions.
  Future<List<Map<String, String>>> reviewProfile({
    required String bio,
    required int linkCount,
    required bool hasPhoto,
    required bool hasCover,
    required String category,
  }) async {
    await Future.delayed(const Duration(seconds: 1));

    final suggestions = <Map<String, String>>[];

    if (bio.isEmpty) {
      suggestions.add({
        'type': 'critical',
        'title': 'Add a bio',
        'description': 'Profiles with bios get 40% more clicks. Use the AI bio generator to create one!',
      });
    } else if (bio.length < 50) {
      suggestions.add({
        'type': 'improvement',
        'title': 'Expand your bio',
        'description': 'A longer bio helps visitors understand who you are. Aim for 80-160 characters.',
      });
    }

    if (!hasPhoto) {
      suggestions.add({
        'type': 'critical',
        'title': 'Add a profile photo',
        'description': 'Profiles with photos receive 60% more engagement.',
      });
    }

    if (!hasCover) {
      suggestions.add({
        'type': 'improvement',
        'title': 'Add a cover image',
        'description': 'A cover image makes your profile stand out and look more professional.',
      });
    }

    if (linkCount == 0) {
      suggestions.add({
        'type': 'critical',
        'title': 'Add your first link',
        'description': 'Your profile needs at least one link to be useful to visitors.',
      });
    } else if (linkCount < 3) {
      suggestions.add({
        'type': 'improvement',
        'title': 'Add more links',
        'description': 'Top profiles have 5-8 links. Add your social media, portfolio, or blog.',
      });
    }

    if (suggestions.isEmpty) {
      suggestions.add({
        'type': 'success',
        'title': 'Looking great! 🎉',
        'description': 'Your profile is well-optimized. Keep sharing it to grow your audience!',
      });
    }

    return suggestions;
  }

  /// Generate content suggestions based on category.
  Future<List<String>> suggestContent(String category) async {
    await Future.delayed(const Duration(milliseconds: 600));

    final suggestions = <String, List<String>>{
      'Developer': [
        'Add a link to your GitHub profile',
        'Showcase your best projects',
        'Add your Stack Overflow profile',
        'Share your blog or dev.to',
        'Add your resume or CV',
      ],
      'Designer': [
        'Link your Dribbble or Behance',
        'Add your portfolio website',
        'Share case studies',
        'Add your design blog',
        'Link your Figma community profile',
      ],
      'Creator': [
        'Add your YouTube channel',
        'Link your Instagram',
        'Share your newsletter',
        'Add your podcast',
        'Link your merch store',
      ],
    };

    return suggestions[category] ?? suggestions['Creator']!;
  }
}
