import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class Step5UploadPhotos extends StatefulWidget {
  final Map<String, String> errors;
  final File? mainPhoto;
  final List<File> additionalPhotos;
  final String? formFirstName;
  final String? formLastName;
  final ValueChanged<File?> onMainPhotoChanged;
  final ValueChanged<List<File>> onAdditionalPhotosChanged;

  const Step5UploadPhotos({
    super.key,
    required this.errors,
    required this.mainPhoto,
    required this.additionalPhotos,
    required this.formFirstName,
    required this.formLastName,
    required this.onMainPhotoChanged,
    required this.onAdditionalPhotosChanged,
  });

  @override
  State<Step5UploadPhotos> createState() => _Step5UploadPhotosState();
}

class _Step5UploadPhotosState extends State<Step5UploadPhotos> {
  final ImagePicker _picker = ImagePicker();

  Widget _shell(BuildContext context, {required Widget child}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff171a22) : Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: isDark ? Colors.white10 : const Color(0xfff0d9e3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.06),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }

  Future<void> _pickMainPhoto() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 88,
    );
    if (file == null) return;
    widget.onMainPhotoChanged(File(file.path));
  }

  Future<void> _pickAdditionalPhotos() async {
    final files = await _picker.pickMultiImage(imageQuality: 88);
    if (files.isEmpty) return;

    final selected = files.map((e) => File(e.path)).toList();
    final remaining = 5 - widget.additionalPhotos.length;
    if (remaining <= 0) return;

    widget.onAdditionalPhotosChanged([
      ...widget.additionalPhotos,
      ...selected.take(remaining),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mainPhoto = widget.mainPhoto;
    final additionalPhotos = widget.additionalPhotos;
    final fullName = [
      widget.formFirstName ?? '',
      widget.formLastName ?? '',
    ].where((e) => e.trim().isNotEmpty).join(' ');

    return _shell(
      context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Upload Photos',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          Text(
            'Add one main photo and up to five additional photos.',
            style: TextStyle(
              fontSize: 13.5,
              color: isDark ? Colors.white70 : Colors.black54,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xff202531) : const Color(0xfffafafa),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isDark ? Colors.white10 : const Color(0xffececec),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Main Photo',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                if (mainPhoto != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.file(
                      mainPhoto,
                      height: 260,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  )
                else
                  Container(
                    height: 260,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isDark
                            ? Colors.white24
                            : const Color(0xffe5e7eb),
                      ),
                      color: isDark ? const Color(0xff171a22) : Colors.white,
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.image_outlined,
                            size: 44,
                            color: Color(0xffe91e63),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            fullName.isEmpty
                                ? 'No main photo selected'
                                : '$fullName, add your main photo',
                            style: TextStyle(
                              color: isDark
                                  ? Colors.white
                                  : const Color(0xff1f2937),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: _pickMainPhoto,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xffde1c51),
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Choose Main Photo'),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (mainPhoto != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.mainPhoto!.path
                              .split(Platform.pathSeparator)
                              .last,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: isDark ? Colors.white70 : Colors.black54,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _pickMainPhoto,
                        child: const Text('Change'),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 14),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xff202531) : const Color(0xfffafafa),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isDark ? Colors.white10 : const Color(0xffececec),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Additional Photos',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      '${additionalPhotos.length}/5',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: additionalPhotos.length >= 5
                        ? null
                        : _pickAdditionalPhotos,
                    icon: const Icon(Icons.add_photo_alternate_outlined),
                    label: const Text('Add Photos'),
                  ),
                ),
                const SizedBox(height: 12),
                if (additionalPhotos.isEmpty)
                  Text(
                    'No additional photos selected yet.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: isDark ? Colors.white70 : Colors.black54,
                    ),
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: additionalPhotos.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 0.9,
                        ),
                    itemBuilder: (context, index) {
                      final file = additionalPhotos[index];
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.file(file, fit: BoxFit.cover),
                            Positioned(
                              right: 8,
                              top: 8,
                              child: GestureDetector(
                                onTap: () {
                                  final updated = [...additionalPhotos]
                                    ..removeAt(index);
                                  widget.onAdditionalPhotosChanged(updated);
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: const BoxDecoration(
                                    color: Colors.black54,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.close,
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),

          if (widget.errors['submit'] != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xff3a1c24)
                    : const Color(0xfffff1f2),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isDark
                      ? const Color(0xff68404a)
                      : const Color(0xfffecaca),
                ),
              ),
              child: Text(
                widget.errors['submit']!,
                style: TextStyle(
                  color: isDark
                      ? const Color(0xffffb4ab)
                      : const Color(0xffb91c1c),
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
