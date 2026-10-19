import 'package:flutter/material.dart';

import 'theme.dart';

/// Keeps both automatic back navigation and actions visible on the blue bar.
class WorkspaceAppBar extends StatelessWidget implements PreferredSizeWidget {
  const WorkspaceAppBar({super.key, required this.title, this.actions});
  final Widget title;
  final List<Widget>? actions;
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        iconButtonTheme: IconButtonThemeData(
          style: (theme.iconButtonTheme.style ?? const ButtonStyle()).copyWith(
            foregroundColor: const WidgetStatePropertyAll(Colors.white),
            overlayColor: WidgetStateProperty.resolveWith(
              (states) =>
                  states.contains(WidgetState.focused) ||
                      states.contains(WidgetState.hovered)
                  ? focus
                  : null,
            ),
            side: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.focused)
                  ? const BorderSide(color: Colors.white, width: 2)
                  : null,
            ),
          ),
        ),
      ),
      child: AppBar(title: title, actions: actions),
    );
  }
}

/// Unknown progress stays unknown, including when motion is disabled.
class WorkspaceProgress extends StatelessWidget {
  const WorkspaceProgress({
    super.key,
    required this.label,
    this.linear = false,
  });
  final String label;
  final bool linear;
  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return Semantics(
        label: label,
        child: const ExcludeSemantics(child: Icon(Icons.hourglass_top)),
      );
    }
    return linear
        ? LinearProgressIndicator(semanticsLabel: label)
        : CircularProgressIndicator(semanticsLabel: label);
  }
}

Future<T?> showWorkspaceDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) => showDialog<T>(
  context: context,
  builder: builder,
  barrierDismissible: barrierDismissible,
  animationStyle: MediaQuery.disableAnimationsOf(context)
      ? AnimationStyle.noAnimation
      : null,
);

class WorkspaceHeading extends StatelessWidget {
  const WorkspaceHeading(this.title, {super.key, required this.subtitle});
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.only(bottom: 16),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: cobalt, width: 2)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(title, style: Theme.of(context).textTheme.headlineMedium),
        ),
        const SizedBox(height: 8),
        Text(subtitle, style: const TextStyle(color: mutedInk)),
      ],
    ),
  );
}

/// The reference's window chrome, without decorative imitation controls.
class WorkspaceWindow extends StatelessWidget {
  const WorkspaceWindow({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
  });
  final String title;
  final IconData icon;
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      color: silver,
      border: Border.all(color: controlBorder),
      boxShadow: const [
        BoxShadow(color: decorativeBorder, offset: Offset(3, 3)),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ColoredBox(
          color: cobalt,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(icon, color: Colors.white, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 3),
        ColoredBox(
          color: Colors.white,
          child: Padding(padding: const EdgeInsets.all(20), child: child),
        ),
      ],
    ),
  );
}

class WorkspaceSectionLabel extends StatelessWidget {
  const WorkspaceSectionLabel(this.label, {super.key, required this.icon});
  final String label;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, color: cobalt, size: 20),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
            color: focus,
          ),
        ),
      ),
    ],
  );
}

/// Informational journey, never a shortcut around processing/export gates.
class WorkspaceJourney extends StatelessWidget {
  const WorkspaceJourney({super.key, required this.current});
  final int current;
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final (index, label) in ['Import', 'Review', 'Save'].indexed)
        Semantics(
          selected: index == current,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: index == current ? cobalt : Colors.white,
              border: Border.all(
                color: index == current ? cobalt : decorativeBorder,
              ),
            ),
            child: Text(
              '0${index + 1} / $label',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: index == current ? Colors.white : mutedInk,
              ),
            ),
          ),
        ),
    ],
  );
}

class WorkspaceSurface extends StatelessWidget {
  const WorkspaceSurface({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(padding: const EdgeInsets.all(16), child: child),
  );
}

class WorkspaceNotice extends StatelessWidget {
  const WorkspaceNotice({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.error = false,
  });
  final IconData icon;
  final String title;
  final String message;
  final bool error;
  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: error,
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceMuted,
        border: Border(
          left: BorderSide(color: error ? errorInk : cobalt, width: 3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: error ? errorInk : cobalt),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: error ? errorInk : ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(message, style: const TextStyle(color: mutedInk)),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
