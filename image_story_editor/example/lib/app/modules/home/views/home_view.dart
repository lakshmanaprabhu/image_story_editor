import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_story_editor/image_story_editor.dart';

class HomeView extends StatelessWidget {
  const HomeView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Image Story Editor'),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () async {
            final picker = ImagePicker();
            final XFile? pickedFile = await picker.pickImage(
                source: ImageSource.gallery, maxWidth: 768);
            final File imageFile = File(pickedFile!.path);

            Get.to(StoryEditorView(
              file: imageFile,
            ));
          },
          child: const Text(
            'Pick Image..!',
            style: TextStyle(fontSize: 20),
          ),
        ),
      ),
    );
  }
}
