import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../entities/arguments/title_message_argument.dart';

class OkDialog extends StatelessWidget {
  const OkDialog({super.key, this.args});

  final TitleMessageArgument? args;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(args?.title ?? 'Confirmation'),
      content: Text(args?.message ?? 'Are you sure you want to proceed?'),
      actions: [
        TextButton(
          onPressed: () {
            args?.onAction?.call();
            Router.neglect(context, () => context.pop());
          },
          child: const Text('OK'),
        ),
      ],
    );
  }
}
