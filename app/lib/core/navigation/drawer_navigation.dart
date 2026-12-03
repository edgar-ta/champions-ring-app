import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

void navigateFromDrawer(BuildContext context, String location) {
  final scaffold = Scaffold.maybeOf(context);
  if (scaffold?.hasDrawer ?? false) {
    scaffold!.closeDrawer();
  }
  context.go(location);
}
