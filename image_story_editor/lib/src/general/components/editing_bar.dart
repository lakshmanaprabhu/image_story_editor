import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../image_story_editor.dart';
import '../../controller/utils.dart';
import '../../models/editing_mode.dart';
import '../../views/crop_view.dart';
import '../constants.dart';
import 'icon_widget.dart';

/// The top editing bar containing crop, graphics (Stickers/Emojie), text and Painting
editingBar({required BuildContext context, required File file}) {
  return Container(
    height:
        MediaQuery.of(context).size.height * Constants.editingBarHeightRatio,
    padding: const EdgeInsets.symmetric(horizontal: 20.0),
    child: Row(
      children: [
        buildIcon(
          onTap: () async {
            Navigator.popUntil(context, (route) => route.isFirst);
          },
          icon: Icons.close,
        ),
        const Spacer(),
        Get.find<StoryEditorController>().editableItemInfo.isNotEmpty
            ? undo(onTap: () {
                Get.find<StoryEditorController>().editableItemInfo.removeLast();
              })
            : const SizedBox(),
        const SizedBox(width: 16.0),
        buildIcon(
            icon: Icons.crop,
            onTap: () {
              takeScreenshotAndReturnMemoryImage(getScreenshotKey)
                  .then((MemoryImage imageData) {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => CropView(image: file)));
              });
            }),
        const SizedBox(width: 16.0),
        // buildIcon(
        //     icon: Icons.emoji_emotions_outlined,
        //     onTap: () => Navigator.push(context,
        //         MaterialPageRoute(builder: (context) => const GraphicView()))),
        // const SizedBox(width: 16.0),
        // buildIcon(
        //     icon: Icons.title,
        //     onTap: () => Get.find<StoryEditorController>().editingModeSelected =
        //         EDITINGMODE.TEXT),
        // const SizedBox(width: 16.0),
        buildIcon(
          icon: Icons.edit,
          onTap: () {
            Get.find<StoryEditorController>().editingModeSelected =
                EDITINGMODE.DRAWING;
          },
        ),
        const SizedBox(width: 16.0),
        buildIcon(
          icon: Icons.check,
          onTap: () {},
        )
      ],
    ),
  );
}
