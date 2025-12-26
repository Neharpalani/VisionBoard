import 'dart:math';
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(VisionBoardApp());
}

class VisionBoardApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: VisionBoardScreen(),
    );
  }
}

class VisionBoardScreen extends StatefulWidget {
  @override
  _VisionBoardScreenState createState() => _VisionBoardScreenState();
}

class _VisionBoardScreenState extends State<VisionBoardScreen> {
  File? backgroundImage; // Store background image
  List<Widget> boardItems = [];

  void _addImage() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        if (backgroundImage == null) {
          // Set first image as background
          backgroundImage = File(pickedFile.path);
        } else {
          // Add as draggable item
          boardItems.add(DraggableWidget(
            child: Image.file(File(pickedFile.path), width: 100, height: 100),
          ));
        }
      });
    }
  }

  void _addText() {
    setState(() {
      boardItems.add(DraggableWidget(child: EditableTextWidget()));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(title: Text("Vision Board")),
      body: Stack(
        children: [
          // Background Image (Non-movable)
          if (backgroundImage != null)
            Positioned.fill(
              child: Image.file(
                backgroundImage!,
                fit: BoxFit.cover, // Fill screen
              ),
            ),

          // Draggable Items
          ...boardItems,
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: 'text',
            child: Icon(Icons.text_fields),
            onPressed: _addText,
          ),
          SizedBox(height: 10),
          FloatingActionButton(
            heroTag: 'image',
            child: Icon(Icons.image),
            onPressed: _addImage,
          ),
        ],
      ),
    );
  }
}

// Draggable Widget (Resizable & Rotatable)
class DraggableWidget extends StatefulWidget {
  final Widget child;
  DraggableWidget({required this.child});

  @override
  _DraggableWidgetState createState() => _DraggableWidgetState();
}

class _DraggableWidgetState extends State<DraggableWidget> {
  double top = 100;
  double left = 100;
  double width = 100;
  double height = 100;
  double rotation = 0.0;
  Offset _startPosition = Offset.zero;
  double _startRotation = 0.0;
  bool isSelected = false; // Track selection

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      left: left,
      child: GestureDetector(
        onTap: () {
          setState(() {
            isSelected = !isSelected; // Toggle selection on tap
          });
        },
        onPanUpdate: (details) {
          if (isSelected) {
            setState(() {
              left += details.delta.dx;
              top += details.delta.dy;
            });
          }
        },
        child: Stack(
          children: [
            Transform.rotate(
              angle: rotation,
              child: Container(
                width: width,
                height: height,
                decoration: BoxDecoration(
                  border: isSelected
                      ? Border.all(color: Colors.blue, width: 2)
                      : null,
                ),
                child: widget.child,
              ),
            ),

            // Show resize handles only if selected
            if (isSelected) _buildResizeHandle("top"),
            if (isSelected) _buildResizeHandle("bottom"),
            if (isSelected) _buildResizeHandle("left"),
            if (isSelected) _buildResizeHandle("right"),
          ],
        ),
      ),
    );
  }

  // Resize Handle Builder
  Widget _buildResizeHandle(String direction) {
    return Positioned(
      top: direction == "top"
          ? -10
          : direction == "bottom"
              ? height - 5
              : height / 2 - 5,
      left: direction == "left"
          ? -10
          : direction == "right"
              ? width - 5
              : width / 2 - 5,
      child: GestureDetector(
        onPanUpdate: (details) {
          _updateResize(details, direction);
        },
        child: Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
        ),
      ),
    );
  }

  // Function to Resize Image
  void _updateResize(DragUpdateDetails details, String direction) {
    setState(() {
      if (direction == "right") {
        width = (width + details.delta.dx).clamp(50, 300);
      } else if (direction == "left") {
        double newWidth = (width - details.delta.dx).clamp(50, 300);
        double newLeft = left + (width - newWidth);
        width = newWidth;
        left = newLeft;
      } else if (direction == "top") {
        double newHeight = (height - details.delta.dy).clamp(50, 300);
        double newTop = top + (height - newHeight);
        height = newHeight;
        top = newTop;
      } else if (direction == "bottom") {
        height = (height + details.delta.dy).clamp(50, 300);
      }
    });
  }
}

// Editable Text Widget
class EditableTextWidget extends StatefulWidget {
  @override
  _EditableTextWidgetState createState() => _EditableTextWidgetState();
}

class _EditableTextWidgetState extends State<EditableTextWidget> {
  TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      child: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.black),
          borderRadius: BorderRadius.circular(5),
        ),
        child: TextField(
          controller: _controller,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          decoration: InputDecoration(border: InputBorder.none),
        ),
      ),
    );
  }
}
