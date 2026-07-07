import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

class MessagePage extends StatelessWidget{
  const MessagePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Text('消息')
        ],
      ),
    );
  }
}