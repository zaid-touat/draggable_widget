library;

import 'package:flutter/material.dart';

class DraggableWidget extends StatefulWidget {
  final GlobalKey parentKey;
  final Offset initialOffset;
  final Widget child;

  const DraggableWidget({super.key,
    required this.parentKey,
    required this.initialOffset,
    required this.child,
  });

  @override
  State<StatefulWidget> createState() => _DraggableWidgetState();
}

class _DraggableWidgetState extends State<DraggableWidget> {

  final GlobalKey _key = GlobalKey();


  late GlobalKey _parentKey;
  late Offset _offset;
  late Widget _child;
  late Offset _minOffset;
  late Offset _maxOffset;
  bool _isDragging = false;



  @override
  void initState() {
    super.initState();
    _parentKey = widget.parentKey;
    _offset = widget.initialOffset;
    _child = widget.child;
    WidgetsBinding.instance.addPostFrameCallback((_) {_setBoundary(); });
    //Future.delayed(const Duration(seconds: 1),_setBoundary);
  }

  void _setBoundary() {
    //final RenderBox parentRenderBox = widget.parentKey.currentState!.context.findRenderObject() as RenderBox;
    final RenderBox parentRenderBox = _parentKey.currentContext?.findRenderObject() as RenderBox;
    final RenderBox renderBox = _key.currentContext?.findRenderObject() as RenderBox;

    try {
      //final Size parentSize = parentRenderBox.size;
      final Size parentSize = parentRenderBox.size;
      final Size size = renderBox.size;

      setState(() {
        _minOffset = const Offset(0, 0);
        _maxOffset = Offset(
            parentSize.width-size.width,
            parentSize.height-size.height
        );
      });
    } catch (e) {
      debugPrint('catch: $e');
    }
  }

  void _updatePosition(PointerMoveEvent pointerMoveEvent) {
    double newOffsetX = _offset.dx + (-pointerMoveEvent.delta.dx);
    double newOffsetY = _offset.dy + pointerMoveEvent.delta.dy;

    if (newOffsetX < _minOffset.dx) {
      newOffsetX = _minOffset.dx;
    } else if (newOffsetX > _maxOffset.dx) {
      newOffsetX = _maxOffset.dx;
    }

    if (newOffsetY < _minOffset.dy) {
      newOffsetY = _minOffset.dy;
    } else if (newOffsetY > _maxOffset.dy) {
      newOffsetY = _maxOffset.dy;
    }

    _isDragging = true;
    _offset = Offset(newOffsetX, newOffsetY);

    setState(() {});
  }

  @override
  void didUpdateWidget(covariant DraggableWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if(widget.parentKey != oldWidget.parentKey){
      _setBoundary();
    }
    if(widget.initialOffset != oldWidget.initialOffset) {
      _offset = widget.initialOffset;
      setState(() {});
    }
    if(widget.child != oldWidget.child) {
      _child = widget.child;
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 1000),
      curve: Curves.elasticOut,
      right: _offset.dx,
      top: _offset.dy,
      child: Listener(
        onPointerMove: (PointerMoveEvent pointerMoveEvent) {
          _updatePosition(pointerMoveEvent);

          //setState(() => _isDragging = true);
        },
        onPointerUp: (PointerUpEvent pointerUpEvent) {
          if (_isDragging) {
            setState(() {
              _isDragging = false;
            });
          } else {
          }
        },
        child: Container(
          key: _key,
          child: _child,
        ),
      ),
    );
  }
}