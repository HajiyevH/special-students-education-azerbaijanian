import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../../domain/entities/card.dart';
import '../../../domain/entities/grammar_variation.dart';
import '../../../domain/entities/word_type.dart';
import '../../../services/audio_service.dart';
import '../../providers/app_providers.dart';

/// Screen for creating and editing cards
class CardEditorScreen extends ConsumerStatefulWidget {
  final AacCard? card;
  final String categoryId;

  const CardEditorScreen({super.key, this.card, required this.categoryId});

  @override
  ConsumerState<CardEditorScreen> createState() => _CardEditorScreenState();
}

class _CardEditorScreenState extends ConsumerState<CardEditorScreen> {
  late final String _cardId;
  late TextEditingController _labelAzController;
  late TextEditingController _rootFormController;
  String? _imageUri;
  String? _audioUri;
  late WordType _wordType;
  late GrammarRole _grammarRole;
  late PriorityLevel _priorityLevel;
  late bool _isCore;
  bool _isRecording = false;
  final _formKey = GlobalKey<FormState>();
  AudioService? _recordingService;

  @override
  void initState() {
    super.initState();
    _cardId = widget.card?.id ?? const Uuid().v4();
    _labelAzController = TextEditingController(
      text: widget.card?.labelAz ?? '',
    );
    _imageUri = widget.card?.imageUri;
    _rootFormController = TextEditingController(
      text: widget.card?.rootForm ?? '',
    );
    _audioUri = widget.card?.audioUri;
    _wordType = widget.card?.wordType ?? WordType.noun;
    _grammarRole = widget.card?.grammarRole ?? GrammarRole.directObject;
    _priorityLevel = widget.card?.priorityLevel ?? PriorityLevel.level1;
    _isCore = widget.card?.isCore ?? false;
  }

  @override
  void dispose() {
    _labelAzController.dispose();
    _rootFormController.dispose();
    if (_isRecording)
      _recordingService?.stopRecording().catchError((Object _) => null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.card == null ? 'Yeni Kart' : 'Kartı Redaktə Et'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Label field (Azerbaijani)
              TextFormField(
                controller: _labelAzController,
                decoration: const InputDecoration(
                  labelText: 'Söz',
                  hintText: 'məs. "Alma"',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.label),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Sözü daxil edin';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _rootFormController,
                decoration: const InputDecoration(
                  labelText: 'Əsas forma',
                  hintText: 'məs. getmək, kitab, qəzəbli',
                  helperText: 'Feil üçün məsdər; isim üçün tək forma.',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (_wordType == WordType.verb &&
                      value != null &&
                      value.trim().isNotEmpty &&
                      !value.trim().endsWith('maq') &&
                      !value.trim().endsWith('mək'))
                    return 'Feilin məsdər formasını daxil edin';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<WordType>(
                initialValue: _wordType,
                decoration: const InputDecoration(
                  labelText: 'Sözün növü',
                  border: OutlineInputBorder(),
                ),
                items: WordType.values
                    .map(
                      (type) => DropdownMenuItem(
                        value: type,
                        child: Text(type.labelAz),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    _wordType = value;
                    _grammarRole = switch (value) {
                      WordType.verb => GrammarRole.verb,
                      WordType.pronoun => GrammarRole.subject,
                      WordType.adjective => GrammarRole.modifier,
                      WordType.social => GrammarRole.social,
                      WordType.question => GrammarRole.question,
                      _ => GrammarRole.directObject,
                    };
                  });
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<GrammarRole>(
                key: ValueKey(_grammarRole),
                initialValue: _grammarRole,
                decoration: const InputDecoration(
                  labelText: 'Cümlədə rolu',
                  border: OutlineInputBorder(),
                ),
                items: GrammarRole.values
                    .map(
                      (role) => DropdownMenuItem(
                        value: role,
                        child: Text(_roleLabel(role)),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _grammarRole = value);
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<PriorityLevel>(
                initialValue: _priorityLevel,
                decoration: const InputDecoration(
                  labelText: 'Görünmə səviyyəsi',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: PriorityLevel.level1,
                    child: Text('Həmişə göstər'),
                  ),
                  DropdownMenuItem(
                    value: PriorityLevel.level2,
                    child: Text('Daha çox bölməsində göstər'),
                  ),
                  DropdownMenuItem(
                    value: PriorityLevel.storage,
                    child: Text('Gizli saxla'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _priorityLevel = value);
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Əsas söz'),
                subtitle: const Text('Bütün kateqoriyalarda istifadə olunur'),
                value: _isCore,
                onChanged: (value) => setState(() => _isCore = value),
              ),
              const SizedBox(height: 16),

              // Image picker section
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.image, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Şəkil',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (_imageUri != null && _imageUri!.isNotEmpty)
                        _buildImagePreview()
                      else
                        Container(
                          height: 120,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.image_not_supported,
                                  size: 40,
                                  color: Colors.grey,
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Şəkil seçilməyib',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: _pickImage,
                        icon: const Icon(Icons.folder_open),
                        label: const Text('Şəkil seç'),
                      ),
                      if (_imageUri != null && _imageUri!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: TextButton(
                            onPressed: () {
                              setState(() => _imageUri = null);
                            },
                            child: const Text('Şəkili Sil'),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Audio recorder section
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.mic, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Səs',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (_audioUri != null && _audioUri!.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.green[50],
                            border: Border.all(color: Colors.green),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle,
                                color: Colors.green,
                              ),
                              const SizedBox(width: 8),
                              const Expanded(child: Text('Səs qeyd olundu')),
                              IconButton(
                                icon: const Icon(Icons.play_arrow),
                                onPressed: () {
                                  final audioService = ref.read(
                                    audioServiceProvider,
                                  );
                                  audioService.play(_audioUri);
                                },
                              ),
                            ],
                          ),
                        )
                      else
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.mic_off, color: Colors.grey),
                              SizedBox(width: 8),
                              Text(
                                'Səs qeyd olunmayıb',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 12),
                      if (!_isRecording)
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _startRecording,
                                icon: const Icon(Icons.fiber_manual_record),
                                label: const Text('Səs yaz'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _pickAudioFile,
                                icon: const Icon(Icons.folder_open),
                                label: const Text('Səs seç'),
                              ),
                            ),
                          ],
                        )
                      else
                        ElevatedButton.icon(
                          onPressed: _stopRecording,
                          icon: const Icon(Icons.stop_circle),
                          label: const Text('Qeyd Tamam'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      if (_audioUri != null && _audioUri!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: TextButton(
                            onPressed: () {
                              setState(() => _audioUri = null);
                            },
                            child: const Text('Səsi Sil'),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Ləğv et'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _saveCard,
                      child: const Text('Yadda saxla'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
    try {
      if (_imageUri!.startsWith('asset://')) {
        final assetPath = _imageUri!.replaceFirst('asset://', '');
        return Container(
          height: 120,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.green),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              assetPath,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: Colors.grey[300],
                child: const Icon(
                  Icons.broken_image,
                  size: 40,
                  color: Colors.grey,
                ),
              ),
            ),
          ),
        );
      } else if (_imageUri!.startsWith('file://')) {
        final relativePath = _imageUri!.replaceFirst('file://', '');
        // The file should be in the app documents directory
        // Try to resolve it using the file service, but for now construct the path
        return FutureBuilder<String>(
          future: getApplicationDocumentsDirectory().then((dir) => dir.path),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const SizedBox(
                height: 120,
                child: CircularProgressIndicator(),
              );
            }
            final absolutePath = '${snapshot.data}/$relativePath';
            return Container(
              height: 120,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  File(absolutePath),
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: Colors.grey[300],
                    child: const Icon(
                      Icons.broken_image,
                      size: 40,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ),
            );
          },
        );
      }
    } catch (e) {
      // Fallback for any errors
    }
    return Container(
      height: 120,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Colors.grey[300],
      ),
      child: const Icon(
        Icons.image_not_supported,
        size: 40,
        color: Colors.grey,
      ),
    );
  }

  Future<void> _pickImage() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        final filePath = result.files.single.path!;
        final fileService = ref.read(fileServiceProvider);

        // Generate card ID (use existing if editing, or new one)
        final cardId = _cardId;

        // Save the image
        final savedUri = await fileService.saveImage(cardId, File(filePath));

        setState(() {
          _imageUri = savedUri;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Şəkil seçilmədi: $e')));
    }
  }

  Future<void> _pickAudioFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        final filePath = result.files.single.path!;
        final fileService = ref.read(fileServiceProvider);

        // Generate card ID (use existing if editing, or new one)
        final cardId = _cardId;

        // Save the audio
        final savedUri = await fileService.saveAudio(cardId, File(filePath));

        setState(() {
          _audioUri = savedUri;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Səs seçilmədi: $e')));
    }
  }

  Future<void> _startRecording() async {
    try {
      final audioService = ref.read(audioServiceProvider);
      _recordingService = audioService;
      final recordingDir = await getApplicationDocumentsDirectory();
      final recordingPath =
          '${recordingDir.path}/recording_${DateTime.now().millisecondsSinceEpoch}.m4a';

      await audioService.startRecording(recordingPath);
      if (!mounted) {
        await audioService.stopRecording();
        return;
      }
      setState(() => _isRecording = true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Qeyd başlana bilmədi: $e')));
    }
  }

  Future<void> _stopRecording() async {
    try {
      final recordingPath = await _recordingService?.stopRecording();
      if (!mounted) return;

      if (recordingPath != null) {
        final fileService = ref.read(fileServiceProvider);

        // Generate card ID
        final cardId = _cardId;

        // Save the recording
        final savedUri = await fileService.saveAudio(
          cardId,
          File(recordingPath),
        );
        if (!mounted) return;

        setState(() {
          _audioUri = savedUri;
          _isRecording = false;
        });

        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Səs qeyd olundu')));
      } else {
        setState(() => _isRecording = false);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isRecording = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Qeyd dayandırıla bilmədi: $e')));
    }
  }

  Future<void> _saveCard() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final cardRepo = ref.read(cardRepositoryProvider);
      final now = DateTime.now();

      final original = widget.card;
      final card = AacCard(
        id: _cardId,
        categoryId: _isCore ? original?.categoryId : widget.categoryId,
        labelAz: _labelAzController.text.trim(),
        imageUri: _imageUri,
        audioUri: _audioUri,
        sortOrder: widget.card?.sortOrder ?? 0,
        isHidden: widget.card?.isHidden ?? false,
        wordType: _wordType,
        isCore: _isCore,
        priorityLevel: _priorityLevel,
        grammarRole: _grammarRole,
        rootForm: _rootFormController.text.trim().isEmpty
            ? null
            : _rootFormController.text.trim(),
        createdAt: widget.card?.createdAt ?? now,
        updatedAt: now,
      );

      if (widget.card == null) {
        await cardRepo.insert(card);
      } else {
        await cardRepo.update(card);
      }

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.card == null ? 'Kart əlavə olundu' : 'Kart güncəlləndi',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Xəta: $e')));
    }
  }
}

String _roleLabel(GrammarRole role) => switch (role) {
  GrammarRole.subject => 'Mübtəda (kim?)',
  GrammarRole.directObject => 'Tamamlıq (nə?)',
  GrammarRole.indirectObject => 'Kimə? / Nəyə?',
  GrammarRole.verb => 'Hərəkət',
  GrammarRole.modifier => 'Əlamət',
  GrammarRole.adverb => 'Zaman / Tərz',
  GrammarRole.question => 'Sual',
  GrammarRole.negation => 'İnkar',
  GrammarRole.social => 'Ünsiyyət',
};
