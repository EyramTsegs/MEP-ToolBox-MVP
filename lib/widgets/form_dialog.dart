import 'package:flutter/material.dart';

/// A form's externally owned controllers must outlive the dialog's exit animation.
/// Unlike showDialog's popped future, this also waits for overlay removal.
Future<T?> showFormDialog<T>({
 required BuildContext context,
 required WidgetBuilder builder,
 bool barrierDismissible = true,
}) async {
 final navigator = Navigator.of(context, rootNavigator: true);
 final route = DialogRoute<T>(
  context: context,
  builder: builder,
  barrierDismissible: barrierDismissible,
  barrierColor: DialogTheme.of(context).barrierColor ?? Colors.black54,
  themes: InheritedTheme.capture(from: context, to: navigator.context),
 );
 final result = await navigator.push(route);
 await route.completed;
 return result;
}
