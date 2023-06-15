part of image_story_editor;

class ColorPickerSlider extends StatefulWidget {
  const ColorPickerSlider({Key? key}) : super(key: key);

  @override
  State<ColorPickerSlider> createState() => _ColorPickerSliderState();
}

class _ColorPickerSliderState extends State<ColorPickerSlider> {
  final StoryEditorController storyEditorController =
      Get.find<StoryEditorController>();
  @override
  Widget build(BuildContext context) {
    return RotatedBox(
      quarterTurns: 1,
      child: HuePicker(
        trackHeight: 10,
        controller: HueController(storyEditorController.hueController.value),
        onChanged: (HSVColor color) {
          setState(() {
            storyEditorController.hueController.value = color;
          });
        },
      ),
    );
  }
}
