part of image_story_editor;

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
