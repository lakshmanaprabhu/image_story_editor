part of image_story_editor;

class StoryEditorView extends StatefulWidget {
  final File file;
  const StoryEditorView({
    super.key,
    required this.file,
  });

  @override
  State<StoryEditorView> createState() => _StoryEditorViewState();
}

class _StoryEditorViewState extends State<StoryEditorView> {
  final StoryEditorController controller = Get.put(StoryEditorController());
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Obx(
          () => Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    controller.editingModeSelected == EDITINGMODE.NONE
                        ? Center(
                            child: BackgroundImage(
                                context: context, file: widget.file),
                          )
                        : BackgroundImage(context: context, file: widget.file),
                    // controller.editingModeSelected == EDITINGMODE.DRAWING
                    //     ? const PaintView(shouldShowControls: true)
                    //     : controller.editingModeSelected == EDITINGMODE.TEXT
                    //         ? const TextView()
                    // :
                    BasicView(file: widget.file)
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
