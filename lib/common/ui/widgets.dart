import 'package:blood_donor/common/ui/motion.dart';
import 'package:blood_donor/core/theme/app_theme.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

enum AppButtonStyle { filled, soft, outline, onRed }

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonStyle style;
  final bool expand;
  final bool compact;
  const AppButton(this.label,
      {super.key,
      required this.onPressed,
      this.icon,
      this.style = AppButtonStyle.filled,
      this.expand = true,
      this.compact = false});

  @override
  Widget build(BuildContext context) {
    final (Color background, Color foreground) = switch (style) {
      AppButtonStyle.filled => (AppColors.red, AppColors.white),
      AppButtonStyle.soft => (AppColors.blush, AppColors.red),
      AppButtonStyle.outline => (AppColors.white, AppColors.ink),
      AppButtonStyle.onRed => (AppColors.white, AppColors.red),
    };
    return Pressable(
      onTap: onPressed,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 180),
        opacity: onPressed != null ? 1 : .45,
        child: Container(
          width: expand ? double.infinity : null,
          constraints: BoxConstraints(minHeight: compact ? 44 : 54),
          padding: EdgeInsets.symmetric(
              horizontal: compact ? 16 : 22, vertical: compact ? 10 : 14),
          decoration: BoxDecoration(
            color: background,
            borderRadius: dropRadius(compact ? 14 : 18),
            border: style == AppButtonStyle.outline
                ? Border.all(color: AppColors.blushStrong, width: 1.4)
                : null,
            boxShadow: style == AppButtonStyle.filled && !compact
                ? AppShadow.red
                : null,
          ),
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: compact ? 18 : 20, color: foreground),
                const SizedBox(width: 9),
              ],
              Flexible(
                child: Text(label,
                    textAlign: TextAlign.center,
                    style: AppText.label.copyWith(
                        fontSize: compact ? 14 : 16, color: foreground)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Icon on a drop-shaped tile. Doubles as a small button when [onTap] is set.
class DropIcon extends StatelessWidget {
  final IconData icon;
  final double size;
  final bool filled;
  final VoidCallback? onTap;
  final String? tooltip;
  const DropIcon(this.icon,
      {super.key,
      this.size = 46,
      this.filled = false,
      this.onTap,
      this.tooltip});

  @override
  Widget build(BuildContext context) {
    final Widget tile = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: filled ? AppColors.red : AppColors.blush,
        borderRadius: dropRadius(size / 2),
      ),
      child: Icon(icon,
          size: size * .46, color: filled ? AppColors.white : AppColors.red),
    );
    if (onTap == null) return tile;
    return Pressable(onTap: onTap, semanticLabel: tooltip, child: tile);
  }
}

class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget> actions;
  final VoidCallback? onBack;
  final bool showBack;
  const AppTopBar(this.title,
      {super.key, this.actions = const [], this.onBack, this.showBack = true});

  @override
  Size get preferredSize => const Size.fromHeight(68);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      toolbarHeight: 68,
      titleSpacing: 20,
      scrolledUnderElevation: 0,
      title: Row(children: [
        if (showBack) ...[
          DropIcon(Icons.arrow_back_rounded,
              size: 44,
              tooltip: 'Back',
              onTap: onBack ?? () => Navigator.maybePop(context)),
          const SizedBox(width: 14),
        ],
        Expanded(
          child: Text(title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.title),
        ),
        for (final Widget action in actions)
          Padding(padding: const EdgeInsets.only(left: 8), child: action),
      ]),
    );
  }
}

class AppField extends StatelessWidget {
  final TextEditingController? controller;
  final String label;
  final String? hint;
  final String? helper;
  final IconData? icon;
  final Widget? suffix;
  final bool obscure;
  final bool readOnly;
  final VoidCallback? onTap;
  final int maxLines;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final TextCapitalization textCapitalization;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  const AppField(
      {super.key,
      this.controller,
      required this.label,
      this.hint,
      this.helper,
      this.icon,
      this.suffix,
      this.obscure = false,
      this.readOnly = false,
      this.onTap,
      this.maxLines = 1,
      this.keyboardType,
      this.textInputAction,
      this.autofillHints,
      this.textCapitalization = TextCapitalization.none,
      this.validator,
      this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.label),
        const SizedBox(height: 7),
        TextFormField(
          controller: controller,
          obscureText: obscure,
          readOnly: readOnly,
          onTap: onTap,
          maxLines: maxLines,
          keyboardType: keyboardType,
          textInputAction: textInputAction ??
              (maxLines > 1 ? TextInputAction.newline : TextInputAction.next),
          autofillHints: autofillHints,
          textCapitalization: textCapitalization,
          validator: validator,
          onChanged: onChanged,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          style: AppText.body.copyWith(fontWeight: FontWeight.w500),
          decoration: appInputDecoration(
              hint: hint, helper: helper, icon: icon, suffix: suffix),
        ),
      ],
    );
  }
}

InputDecoration appInputDecoration(
    {String? hint, String? helper, IconData? icon, Widget? suffix}) {
  OutlineInputBorder border(Color color, [double width = 1.2]) =>
      OutlineInputBorder(
          borderRadius: dropRadius(16),
          borderSide: BorderSide(color: color, width: width));
  return InputDecoration(
    hintText: hint,
    helperText: helper,
    helperMaxLines: 2,
    errorMaxLines: 2,
    hintStyle: AppText.body.copyWith(color: const Color(0xFF8A7478)),
    helperStyle: AppText.caption,
    errorStyle: AppText.caption.copyWith(color: AppColors.redDeep),
    filled: true,
    fillColor: AppColors.blush,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    prefixIcon:
        icon == null ? null : Icon(icon, size: 21, color: AppColors.red),
    suffixIcon: suffix,
    border: border(AppColors.blush),
    enabledBorder: border(AppColors.blush),
    focusedBorder: border(AppColors.red, 1.6),
    errorBorder: border(AppColors.redDeep),
    focusedErrorBorder: border(AppColors.redDeep, 1.6),
    disabledBorder: border(AppColors.line),
  );
}

/// Show/hide button for password fields.
class ObscureToggle extends StatelessWidget {
  final bool obscured;
  final VoidCallback onTap;
  const ObscureToggle({super.key, required this.obscured, required this.onTap});

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: obscured ? 'Show password' : 'Hide password',
        onPressed: onTap,
        icon: Icon(
            obscured
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            color: AppColors.inkSoft,
            size: 21),
      );
}

/// One choice out of a few, as tappable tiles.
class ChoiceTile extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final double height;
  final TextStyle? textStyle;
  const ChoiceTile(this.label,
      {super.key,
      required this.selected,
      required this.onTap,
      this.height = 48,
      this.textStyle});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      child: Pressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          constraints: BoxConstraints(minHeight: height),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
              color: selected ? AppColors.red : AppColors.blush,
              borderRadius: dropRadius(16)),
          child: Text(label,
              textAlign: TextAlign.center,
              style: (textStyle ?? AppText.label)
                  .copyWith(color: selected ? AppColors.white : AppColors.ink)),
        ),
      ),
    );
  }
}

const List<String> bloodGroups = [
  'A+', 'B+', 'O+', 'AB+', 'A-', 'B-', 'O-', 'AB-' //
];

/// All eight groups visible at once, so nobody has to open a dropdown.
class BloodGroupPicker extends StatelessWidget {
  final String? selected;
  final ValueChanged<String> onSelected;
  const BloodGroupPicker(
      {super.key, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    Widget row(List<String> groups) => Row(children: [
          for (final String group in groups) ...[
            if (group != groups.first) const SizedBox(width: 8),
            Expanded(
              child: ChoiceTile(group,
                  height: 56,
                  textStyle: AppText.heading
                      .copyWith(fontSize: 18, fontWeight: FontWeight.w800),
                  selected: selected == group,
                  onTap: () => onSelected(group)),
            ),
          ],
        ]);
    return Column(children: [
      row(bloodGroups.sublist(0, 4)),
      const SizedBox(height: 8),
      row(bloodGroups.sublist(4)),
    ]);
  }
}

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color color;
  final Alignment tip;
  const AppCard(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(18),
      this.onTap,
      this.color = AppColors.white,
      this.tip = Alignment.topRight});

  @override
  Widget build(BuildContext context) {
    final Widget card = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: dropRadius(22, tip: tip),
        border:
            color == AppColors.white ? Border.all(color: AppColors.line) : null,
        boxShadow: color == AppColors.white ? AppShadow.card : null,
      ),
      child: child,
    );
    return onTap == null ? card : Pressable(onTap: onTap, child: card);
  }
}

/// Photo in the app's drop shape, with initials when there is no photo.
class DropAvatar extends StatelessWidget {
  final String? url;
  final String name;
  final double size;
  final ImageProvider? image;
  final Color ring;
  const DropAvatar(
      {super.key,
      this.url,
      required this.name,
      this.size = 52,
      this.image,
      this.ring = AppColors.blushStrong});

  @override
  Widget build(BuildContext context) {
    final String initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part.characters.first.toUpperCase())
        .join();
    final Widget fallback = Container(
      color: AppColors.blush,
      alignment: Alignment.center,
      child: initials.isEmpty
          ? Icon(Icons.person_rounded, color: AppColors.red, size: size * .5)
          : Text(initials,
              textScaler: TextScaler.noScaling,
              style: AppText.heading
                  .copyWith(fontSize: size * .34, color: AppColors.red)),
    );
    final String source = url ?? '';
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2.5),
      decoration:
          BoxDecoration(color: ring, borderRadius: dropRadius(size / 2)),
      child: ClipRRect(
        borderRadius: dropRadius(size / 2 - 2.5),
        child: image != null
            ? Image(image: image!, fit: BoxFit.cover)
            : source.startsWith('http')
                ? CachedNetworkImage(
                    imageUrl: source,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => fallback,
                    errorWidget: (_, __, ___) => fallback)
                : fallback,
      ),
    );
  }
}

/// A blood group inside an upright drop.
class BloodDropBadge extends StatelessWidget {
  final String group;
  final double size;
  final bool inverted;
  const BloodDropBadge(this.group,
      {super.key, this.size = 52, this.inverted = false});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Blood group $group',
      excludeSemantics: true,
      child: ClipPath(
        clipper: const BloodDropClipper(),
        child: Container(
          width: size * .82,
          height: size,
          color: inverted ? AppColors.white : AppColors.red,
          alignment: const Alignment(0, .42),
          child: Text(group,
              textScaler: TextScaler.noScaling,
              style: AppText.heading.copyWith(
                  fontSize: size * (group.length > 2 ? .26 : .32),
                  fontWeight: FontWeight.w800,
                  color: inverted ? AppColors.red : AppColors.white)),
        ),
      ),
    );
  }
}

class InfoLine extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  final int maxLines;
  const InfoLine(this.icon, this.text,
      {super.key, this.color = AppColors.inkSoft, this.maxLines = 2});

  @override
  Widget build(BuildContext context) {
    if (text.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 7),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: 17, color: AppColors.red),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(text,
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption.copyWith(fontSize: 14, color: color)),
        ),
      ]),
    );
  }
}

class StatusPill extends StatelessWidget {
  final String label;
  final bool filled;
  final IconData? icon;
  const StatusPill(this.label, {super.key, this.filled = false, this.icon});

  @override
  Widget build(BuildContext context) {
    final Color foreground = filled ? AppColors.white : AppColors.redDeep;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
          color: filled ? AppColors.red : AppColors.blushStrong,
          borderRadius: dropRadius(12)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[
          Icon(icon, size: 14, color: foreground),
          const SizedBox(width: 5),
        ],
        Flexible(
          child: Text(label,
              style: AppText.label.copyWith(fontSize: 12.5, color: foreground)),
        ),
      ]),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const SectionTitle(this.title, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(child: Text(title, style: AppText.heading)),
        if (trailing != null) trailing!,
      ]);
}

/// Shown when a list has nothing in it, with what to do next.
class EmptyView extends StatelessWidget {
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  const EmptyView(
      {super.key,
      required this.title,
      required this.message,
      this.actionLabel,
      this.onAction});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Reveal(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const SizedBox(width: 190, child: PulseLine(height: 64, beats: 1)),
            const SizedBox(height: 22),
            Text(title, textAlign: TextAlign.center, style: AppText.title),
            const SizedBox(height: 8),
            Text(message,
                textAlign: TextAlign.center,
                style: AppText.body.copyWith(color: AppColors.inkSoft)),
            if (actionLabel != null) ...[
              const SizedBox(height: 22),
              AppButton(actionLabel!,
                  onPressed: onAction, expand: false, compact: true),
            ],
          ]),
        ),
      ),
    );
  }
}

/// [EmptyView] that still lets the user pull to refresh.
class RefreshableEmpty extends StatelessWidget {
  final String title;
  final String message;
  const RefreshableEmpty(
      {super.key, required this.title, required this.message});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (_, box) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: Center(child: EmptyView(title: title, message: message)),
          ),
        ),
      );
}

/// A few options next to each other with one drop sliding between them.
class SegmentedDrops extends StatelessWidget {
  final List<String> options;
  final int selected;
  final ValueChanged<int> onSelected;
  const SegmentedDrops(
      {super.key,
      required this.options,
      required this.selected,
      required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final double step = options.length < 2 ? 0 : 2 / (options.length - 1);
    return Container(
      height: 54,
      padding: const EdgeInsets.all(5),
      decoration:
          BoxDecoration(color: AppColors.blush, borderRadius: dropRadius(20)),
      child: Stack(children: [
        AnimatedAlign(
          alignment: Alignment(-1 + step * selected, 0),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 320),
          curve: Curves.easeInOutCubic,
          child: FractionallySizedBox(
            widthFactor: 1 / options.length,
            heightFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                  color: AppColors.red, borderRadius: dropRadius(16)),
            ),
          ),
        ),
        Row(children: [
          for (final (int index, String option) in options.indexed)
            Expanded(
              child: Semantics(
                selected: index == selected,
                child: Pressable(
                  onTap: () => onSelected(index),
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 260),
                      style: AppText.label.copyWith(
                          color: index == selected
                              ? AppColors.white
                              : AppColors.inkSoft),
                      child: Text(option,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ),
              ),
            ),
        ]),
      ]),
    );
  }
}

/// A drop-shaped checkbox with its text, tappable as one row.
class CheckRow extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const CheckRow(this.label,
      {super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: value,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(!value),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: value ? AppColors.red : AppColors.white,
                border: Border.all(
                    color: value ? AppColors.red : AppColors.inkSoft,
                    width: 1.5),
                borderRadius: dropRadius(10),
              ),
              child: value
                  ? const Icon(Icons.check_rounded,
                      size: 18, color: AppColors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: AppText.body)),
          ]),
        ),
      ),
    );
  }
}

/// On and off. The knob is a drop that rolls to the other side.
class DropSwitch extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const DropSwitch(
      {super.key,
      required this.label,
      required this.value,
      required this.onChanged});

  @override
  Widget build(BuildContext context) {
    const Duration duration = Duration(milliseconds: 240);
    return Semantics(
      label: label,
      toggled: value,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(!value),
        child: SizedBox(
          height: 48,
          child: Center(
            child: AnimatedContainer(
              duration: duration,
              width: 54,
              height: 32,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                  color: value ? AppColors.red : AppColors.blushStrong,
                  borderRadius: BorderRadius.circular(16)),
              child: AnimatedAlign(
                duration: duration,
                curve: Curves.easeOutBack,
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                child: AnimatedRotation(
                  duration: duration,
                  turns: value ? 0 : -.25,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                        color: AppColors.white, borderRadius: dropRadius(12)),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Placeholder cards while a list loads.
class SkeletonList extends StatelessWidget {
  final int count;
  final double itemHeight;
  final EdgeInsetsGeometry padding;
  const SkeletonList(
      {super.key,
      this.count = 4,
      this.itemHeight = 132,
      this.padding = const EdgeInsets.all(20)});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.blush,
      highlightColor: AppColors.blushStrong,
      child: ListView.separated(
        padding: padding,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: count,
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemBuilder: (_, __) => Container(
          height: itemHeight,
          decoration: BoxDecoration(
              color: AppColors.blush, borderRadius: dropRadius(22)),
        ),
      ),
    );
  }
}

/// A row that opens something, for menus.
class MenuRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  const MenuRow(
      {super.key,
      required this.icon,
      required this.title,
      this.subtitle,
      this.onTap,
      this.trailing});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: dropRadius(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
        child: Row(children: [
          DropIcon(icon, size: 42),
          const SizedBox(width: 14),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: AppText.label.copyWith(fontSize: 15)),
              if (subtitle != null) Text(subtitle!, style: AppText.caption),
            ]),
          ),
          const SizedBox(width: 8),
          trailing ??
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.inkSoft, size: 22),
        ]),
      ),
    );
  }
}

/// English / Urdu switch used on every text that exists in both.
class LanguageToggle extends StatelessWidget {
  final bool isUrdu;
  final VoidCallback onTap;
  const LanguageToggle({super.key, required this.isUrdu, required this.onTap});

  @override
  Widget build(BuildContext context) {
    Widget option(String text, bool selected) => AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
              color: selected ? AppColors.red : Colors.transparent,
              borderRadius: dropRadius(14)),
          child: Text(text,
              style: AppText.label.copyWith(
                  fontSize: 13,
                  color: selected ? AppColors.white : AppColors.inkSoft)),
        );
    return Pressable(
      semanticLabel: isUrdu ? 'Switch to English' : 'Switch to Urdu',
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration:
            BoxDecoration(color: AppColors.blush, borderRadius: dropRadius(18)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          option('EN', !isUrdu),
          option('اردو', isUrdu),
        ]),
      ),
    );
  }
}
