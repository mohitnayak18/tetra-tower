import 'package:flutter/material.dart';

enum ControlAction {
  moveLeft,
  moveRight,
  rotate,
  drop,
  laneLeft,
  laneCenter,
  laneRight,
}

class ControlPanel extends StatelessWidget {
  final Function(ControlAction action) onAction;

  const ControlPanel({super.key, required this.onAction});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // _laneSelector(),
              // const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _button(
                    icon: Icons.arrow_left,
                    action: ControlAction.moveLeft,
                  ),

                  const SizedBox(width: 12),

                  _button(
                    icon: Icons.rotate_right,
                    action: ControlAction.rotate,
                  ),

                  const SizedBox(width: 12),

                  _button(
                    icon: Icons.arrow_right,
                    action: ControlAction.moveRight,
                  ),
                ],
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: 220,
                child: ElevatedButton.icon(
                  onPressed: () => onAction(ControlAction.drop),
                  icon: const Icon(Icons.arrow_downward),
                  label: const Text(
                    'DROP',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget _laneSelector() {
  //   return Container(
  //     padding: const EdgeInsets.all(8),
  //     decoration: BoxDecoration(
  //       color: Colors.black54,
  //       borderRadius: BorderRadius.circular(16),
  //     ),
  // child: Row(
  //   mainAxisSize: MainAxisSize.min,
  //   children: [
  //     _laneButton(
  //       title: 'L',
  //       action: ControlAction.laneLeft,
  //     ),

  //     const SizedBox(width: 8),

  //     _laneButton(
  //       title: 'C',
  //       action: ControlAction.laneCenter,
  //     ),

  //     const SizedBox(width: 8),

  //     _laneButton(
  //       title: 'R',
  //       action: ControlAction.laneRight,
  //     ),
  //   ],
  // ),
  //   );
  // }

  Widget _laneButton({required String title, required ControlAction action}) {
    return ElevatedButton(
      onPressed: () => onAction(action),
      child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }

  Widget _button({required IconData icon, required ControlAction action}) {
    return SizedBox(
      width: 70,
      height: 70,
      child: ElevatedButton(
        onPressed: () => onAction(action),
        child: Icon(icon, size: 30),
      ),
    );
  }
}
