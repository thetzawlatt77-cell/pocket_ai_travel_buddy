import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../widgets/translator_widgets.dart';
import '../services/camera_service.dart';
import '../services/translation_service.dart';
import 'model_download_screen.dart';
import 'dart:io';

class TranslatorScreen extends StatefulWidget {
  const TranslatorScreen({super.key});

  @override
  State<TranslatorScreen> createState() => _TranslatorScreenState();
}

class _TranslatorScreenState extends State<TranslatorScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pocket Translator'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(
              icon: Icon(Icons.camera_alt),
              text: 'Camera',
            ),
            Tab(
              icon: Icon(Icons.photo_library),
              text: 'Gallery',
            ),
            Tab(
              icon: Icon(Icons.history),
              text: 'History',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          CameraTranslatorTab(),
          GalleryTranslatorTab(),
          TranslationHistoryTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ModelDownloadScreen(),
            ),
          );
        },
        child: const Icon(Icons.download),
        tooltip: 'Download ML Models',
      ),
    );
  }
}

class CameraTranslatorTab extends StatefulWidget {
  const CameraTranslatorTab({super.key});

  @override
  State<CameraTranslatorTab> createState() => _CameraTranslatorTabState();
}

class _CameraTranslatorTabState extends State<CameraTranslatorTab> {
  String _sourceLanguage = 'Auto Detect';
  String _targetLanguage = 'English';
  File? _capturedImage;
  TranslationResult? _translationResult;

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, appProvider, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Camera preview or captured image
              SizedBox(
                height: 300,
                child: GestureDetector(
                  onTap: _captureImage,
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
                      ),
                    ),
                    child: _capturedImage != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(
                              _capturedImage!,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.camera_alt,
                                size: 64,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Tap to capture text',
                                style: Theme.of(context).textTheme.headlineSmall,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Point your camera at text to translate',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Language selection
              Row(
                children: [
                  Expanded(
                    child: LanguageSelector(
                      label: 'From',
                      selectedLanguage: _sourceLanguage,
                      onLanguageSelected: (language) {
                        setState(() {
                          _sourceLanguage = language;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  IconButton(
                    onPressed: _swapLanguages,
                    icon: const Icon(Icons.swap_horiz),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: LanguageSelector(
                      label: 'To',
                      selectedLanguage: _targetLanguage,
                      onLanguageSelected: (language) {
                        setState(() {
                          _targetLanguage = language;
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: appProvider.isLoading ? null : _captureImage,
                      icon: appProvider.isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.camera_alt),
                      label: Text(appProvider.isLoading ? 'Processing...' : 'Capture'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _showTextInputDialog,
                      icon: const Icon(Icons.text_fields),
                      label: const Text('Type Text'),
                    ),
                  ),
                ],
              ),
              
              // Translation result
              if (_translationResult != null) ...[
                const SizedBox(height: 24),
                TranslationResultWidget(
                  originalText: _translationResult!.originalText,
                  translatedText: _translationResult!.translatedText,
                  culturalNote: _translationResult!.culturalNote,
                  sourceLanguage: _translationResult!.sourceLanguage,
                  targetLanguage: _translationResult!.targetLanguage,
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _swapLanguages() {
    if (_sourceLanguage != 'Auto Detect') {
      setState(() {
        final temp = _sourceLanguage;
        _sourceLanguage = _targetLanguage;
        _targetLanguage = temp;
      });
    }
  }

  Future<void> _captureImage() async {
    try {
      final appProvider = Provider.of<AppProvider>(context, listen: false);
      appProvider.setLoading(true);
      appProvider.clearError();

      final imageFile = await CameraService().showImageSourceDialog(context);
      if (imageFile != null) {
        setState(() {
          _capturedImage = imageFile;
        });

        // Extract text from image and translate
        final translationResult = await TranslationService().translateImage(
          imagePath: imageFile.path,
          sourceLanguage: _sourceLanguage,
          targetLanguage: _targetLanguage,
        );

        setState(() {
          _translationResult = translationResult;
        });

        // Save to history
        await appProvider.addTranslation(translationResult.toTranslationHistory());

        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Text translated successfully!')),
          );
        }
      }
    } catch (e) {
      final appProvider = Provider.of<AppProvider>(context, listen: false);
      appProvider.setError('Translation failed: $e');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Translation failed: $e')),
        );
      }
    } finally {
      final appProvider = Provider.of<AppProvider>(context, listen: false);
      appProvider.setLoading(false);
    }
  }

  Future<void> _showTextInputDialog() async {
    final textController = TextEditingController();
    
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enter Text to Translate'),
        content: TextField(
          controller: textController,
          decoration: const InputDecoration(
            hintText: 'Type your text here...',
            border: OutlineInputBorder(),
          ),
          maxLines: 5,
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, textController.text),
            child: const Text('Translate'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      await _translateText(result);
    }
  }

  Future<void> _translateText(String text) async {
    try {
      final appProvider = Provider.of<AppProvider>(context, listen: false);
      appProvider.setLoading(true);
      appProvider.clearError();

      final translationResult = await TranslationService().translateText(
        text: text,
        sourceLanguage: _sourceLanguage,
        targetLanguage: _targetLanguage,
      );

      setState(() {
        _translationResult = translationResult;
        _capturedImage = null; // Clear captured image when typing text
      });

      // Save to history
      await appProvider.addTranslation(translationResult.toTranslationHistory());

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Text translated successfully!')),
        );
      }
    } catch (e) {
      final appProvider = Provider.of<AppProvider>(context, listen: false);
      appProvider.setError('Translation failed: $e');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Translation failed: $e')),
        );
      }
    } finally {
      final appProvider = Provider.of<AppProvider>(context, listen: false);
      appProvider.setLoading(false);
    }
  }
}

class GalleryTranslatorTab extends StatefulWidget {
  const GalleryTranslatorTab({super.key});

  @override
  State<GalleryTranslatorTab> createState() => _GalleryTranslatorTabState();
}

class _GalleryTranslatorTabState extends State<GalleryTranslatorTab> {
  String _sourceLanguage = 'Auto Detect';
  String _targetLanguage = 'English';
  File? _selectedImage;
  TranslationResult? _translationResult;

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, appProvider, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Gallery access button or selected image
              SizedBox(
                height: 300,
                child: GestureDetector(
                  onTap: _pickImageFromGallery,
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
                      ),
                    ),
                    child: _selectedImage != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(
                              _selectedImage!,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.photo_library,
                                size: 64,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Select from Gallery',
                                style: Theme.of(context).textTheme.headlineSmall,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Choose an image with text to translate',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                ),
                              ),
                              const SizedBox(height: 24),
                              ElevatedButton.icon(
                                onPressed: appProvider.isLoading ? null : _pickImageFromGallery,
                                icon: appProvider.isLoading
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      )
                                    : const Icon(Icons.photo_library),
                                label: Text(appProvider.isLoading ? 'Processing...' : 'Choose Image'),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              // Language selection
              Row(
                children: [
                  Expanded(
                    child: LanguageSelector(
                      label: 'From',
                      selectedLanguage: _sourceLanguage,
                      onLanguageSelected: (language) {
                        setState(() {
                          _sourceLanguage = language;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  IconButton(
                    onPressed: _swapLanguages,
                    icon: const Icon(Icons.swap_horiz),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: LanguageSelector(
                      label: 'To',
                      selectedLanguage: _targetLanguage,
                      onLanguageSelected: (language) {
                        setState(() {
                          _targetLanguage = language;
                        });
                      },
                    ),
                  ),
                ],
              ),
              
              // Translation result
              if (_translationResult != null) ...[
                const SizedBox(height: 24),
                TranslationResultWidget(
                  originalText: _translationResult!.originalText,
                  translatedText: _translationResult!.translatedText,
                  culturalNote: _translationResult!.culturalNote,
                  sourceLanguage: _translationResult!.sourceLanguage,
                  targetLanguage: _translationResult!.targetLanguage,
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _swapLanguages() {
    if (_sourceLanguage != 'Auto Detect') {
      setState(() {
        final temp = _sourceLanguage;
        _sourceLanguage = _targetLanguage;
        _targetLanguage = temp;
      });
    }
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final appProvider = Provider.of<AppProvider>(context, listen: false);
      appProvider.setLoading(true);
      appProvider.clearError();

      final imageFile = await CameraService().pickImageFromGallery();
      if (imageFile != null) {
        setState(() {
          _selectedImage = imageFile;
        });

        // Extract text from image and translate
        final translationResult = await TranslationService().translateImage(
          imagePath: imageFile.path,
          sourceLanguage: _sourceLanguage,
          targetLanguage: _targetLanguage,
        );

        setState(() {
          _translationResult = translationResult;
        });

        // Save to history
        await appProvider.addTranslation(translationResult.toTranslationHistory());

        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Text translated successfully!')),
          );
        }
      }
    } catch (e) {
      final appProvider = Provider.of<AppProvider>(context, listen: false);
      appProvider.setError('Translation failed: $e');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Translation failed: $e')),
        );
      }
    } finally {
      final appProvider = Provider.of<AppProvider>(context, listen: false);
      appProvider.setLoading(false);
    }
  }
}

class TranslationHistoryTab extends StatefulWidget {
  const TranslationHistoryTab({super.key});

  @override
  State<TranslationHistoryTab> createState() => _TranslationHistoryTabState();
}

class _TranslationHistoryTabState extends State<TranslationHistoryTab> {
  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, appProvider, child) {
        if (appProvider.translationHistory.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.history,
                  size: 64,
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
                ),
                const SizedBox(height: 16),
                Text(
                  'No translations yet',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'Start translating to see your history here',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16.0),
          itemCount: appProvider.translationHistory.length,
          itemBuilder: (context, index) {
            final translation = appProvider.translationHistory[index];
            return TranslationHistoryCard(translation: translation);
          },
        );
      },
    );
  }
}
