import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../image_story_editor.dart';
import '../general/components/deletion_bar.dart';
import '../general/components/editing_bar.dart';

/// the basic skeleton of all editing bars
class BasicView extends StatelessWidget {
  final File file;
  const BasicView({super.key, required this.file});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Obx(
          () => Get.find<StoryEditorController>().isDeletionEligible
              ? deletionBar(context: context)
              : editingBar(file: file, context: context),
        ),
      ],
    );
  }
}
