import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../entities/arguments/title_message_argument.dart';

class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog({super.key, this.args});

  final TitleMessageArgument? args;

  @override
  Widget build(BuildContext context) {
    final extra = GoRouterState.of(context).extra;
    if (extra is! TitleMessageArgument?) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Router.neglect(
          context,
          () => context.pop(),
        ); // Close the dialog if args are not provided
      });
      return const SizedBox.shrink();
    }
    return AlertDialog(
      title: Text(args?.title ?? 'Confirmation'),
      content: Text(args?.message ?? 'Are you sure you want to proceed?'),
      actions: [
        TextButton(
          onPressed: () {
            args?.onAction?.call();
            Router.neglect(context, () => context.pop());
          },
          child: const Text('Confirm'),
        ),
        TextButton(
          onPressed: () {
            Router.neglect(context, () => context.pop());
          },
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}
