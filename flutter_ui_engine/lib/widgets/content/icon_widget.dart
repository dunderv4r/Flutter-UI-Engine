import 'package:flutter/material.dart';
import '../../core/widget_registry.dart';

// ─────────────────────────────────────────────────────────────────────────────
// iconBuilder
// ─────────────────────────────────────────────────────────────────────────────

/// Builds a Material [Icon] widget from a string name.
///
/// ### Supported props
///
/// | Key | Type | Default | Description |
/// |---|---|---|---|
/// | `name` | `String` | `"widgets"` | Icon name (see table below) |
/// | `size` | `double` | `24` | Icon size in logical pixels |
/// | `color` | `int` | theme `primary` | Icon colour |
/// | `tooltip` | `String` | — | Tooltip message on long-press |
/// | `circle` | `bool` | `false` | Wrap in a circle background |
/// | `circleColor` | `int` | — | Background circle colour |
/// | `circlePadding` | `double` | `0.4× size` | Padding inside circle |
///
/// ### Supported icon names (sample)
///
/// `home` · `search` · `settings` · `person` · `favorite` · `star` ·
/// `share` · `menu` · `close` · `add` · `remove` · `edit` · `delete` ·
/// `check` · `check_circle` · `cancel` · `info` · `warning` · `error` ·
/// `arrow_back` · `arrow_forward` · `chevron_right` · `chevron_left` ·
/// `expand_more` · `expand_less` · `notifications` · `mail` · `call` ·
/// `camera` · `image` · `video` · `music` · `play` · `pause` · `stop` ·
/// `upload` · `download` · `lock` · `unlock` · `visibility` · `cloud` ·
/// `map` · `location` · `calendar` · `clock` · `bolt` · `refresh` ·
/// `code` · `language` · `palette` · `dashboard` · `list` · `grid` ·
/// `thumb_up` · `thumb_down` · `bookmark` · `label` · `tag`
///
/// ### Example JSON
///
/// ```json
/// {
///   "type": "icon",
///   "props": {
///     "name": "favorite",
///     "size": 32,
///     "color": 4294901760,
///     "circle": true,
///     "circleColor": 4294951115
///   }
/// }
/// ```
Widget iconBuilder(Map<String, dynamic> props, List<Widget> children) {
  final name = props['name'] as String? ?? 'widgets';
  final size = (props['size'] as num?)?.toDouble() ?? 24;
  final color = props['color'] is int ? Color(props['color'] as int) : null;
  final tooltip = props['tooltip'] as String?;
  final showCircle = props['circle'] == true;
  final circleColor =
      props['circleColor'] is int ? Color(props['circleColor'] as int) : null;
  final circlePadding =
      (props['circlePadding'] as num?)?.toDouble() ?? size * 0.4;

  Widget icon = Icon(_resolve(name), size: size, color: color);

  if (showCircle) {
    icon = Container(
      padding: EdgeInsets.all(circlePadding),
      decoration: BoxDecoration(
        color: circleColor ?? Colors.grey.shade200,
        shape: BoxShape.circle,
      ),
      child: icon,
    );
  }

  if (tooltip != null) {
    icon = Tooltip(message: tooltip, child: icon);
  }

  return icon;
}

// ── Icon name → IconData ──────────────────────────────────────────────────────

IconData _resolve(String name) => _iconMap[name] ?? Icons.widgets;

const Map<String, IconData> _iconMap = {
  // Navigation
  'home': Icons.home,
  'menu': Icons.menu,
  'close': Icons.close,
  'search': Icons.search,
  'arrow_back': Icons.arrow_back,
  'arrow_forward': Icons.arrow_forward,
  'arrow_upward': Icons.arrow_upward,
  'arrow_downward': Icons.arrow_downward,
  'chevron_right': Icons.chevron_right,
  'chevron_left': Icons.chevron_left,
  'expand_more': Icons.expand_more,
  'expand_less': Icons.expand_less,
  'more_vert': Icons.more_vert,
  'more_horiz': Icons.more_horiz,

  // Actions
  'add': Icons.add,
  'remove': Icons.remove,
  'edit': Icons.edit,
  'delete': Icons.delete,
  'save': Icons.save,
  'share': Icons.share,
  'copy': Icons.copy,
  'paste': Icons.paste,
  'cut': Icons.cut,
  'undo': Icons.undo,
  'redo': Icons.redo,
  'refresh': Icons.refresh,
  'filter': Icons.filter_list,
  'sort': Icons.sort,
  'upload': Icons.upload,
  'download': Icons.download,
  'send': Icons.send,

  // Status
  'check': Icons.check,
  'check_circle': Icons.check_circle,
  'cancel': Icons.cancel,
  'info': Icons.info,
  'warning': Icons.warning,
  'error': Icons.error,
  'help': Icons.help,
  'bolt': Icons.bolt,
  'star': Icons.star,
  'star_border': Icons.star_border,
  'star_half': Icons.star_half,
  'thumb_up': Icons.thumb_up,
  'thumb_down': Icons.thumb_down,

  // People & Social
  'person': Icons.person,
  'people': Icons.people,
  'group': Icons.group,
  'account_circle': Icons.account_circle,
  'face': Icons.face,
  'favorite': Icons.favorite,
  'favorite_border': Icons.favorite_border,
  'notifications': Icons.notifications,
  'notifications_none': Icons.notifications_none,
  'mail': Icons.mail,
  'email': Icons.email,
  'call': Icons.call,
  'chat': Icons.chat,
  'forum': Icons.forum,
  'comment': Icons.comment,

  // Media
  'camera': Icons.camera_alt,
  'image': Icons.image,
  'photo': Icons.photo,
  'video': Icons.videocam,
  'music': Icons.music_note,
  'play': Icons.play_arrow,
  'pause': Icons.pause,
  'stop': Icons.stop,
  'skip_next': Icons.skip_next,
  'skip_prev': Icons.skip_previous,
  'volume_up': Icons.volume_up,
  'volume_off': Icons.volume_off,

  // Content
  'bookmark': Icons.bookmark,
  'bookmark_border': Icons.bookmark_border,
  'label': Icons.label,
  'tag': Icons.tag,
  'link': Icons.link,
  'attach': Icons.attach_file,
  'list': Icons.list,
  'grid': Icons.grid_view,
  'dashboard': Icons.dashboard,
  'table': Icons.table_chart,

  // Location & Map
  'map': Icons.map,
  'location': Icons.location_on,
  'navigation': Icons.navigation,
  'directions': Icons.directions,

  // Date & Time
  'calendar': Icons.calendar_today,
  'clock': Icons.access_time,
  'schedule': Icons.schedule,
  'timer': Icons.timer,

  // Finance
  'money': Icons.attach_money,
  'credit_card': Icons.credit_card,
  'shopping_cart': Icons.shopping_cart,
  'store': Icons.store,

  // Tech
  'code': Icons.code,
  'terminal': Icons.terminal,
  'bug': Icons.bug_report,
  'settings': Icons.settings,
  'tune': Icons.tune,
  'build': Icons.build,
  'api': Icons.api,
  'cloud': Icons.cloud,
  'cloud_upload': Icons.cloud_upload,
  'cloud_download': Icons.cloud_download,
  'database': Icons.storage,
  'language': Icons.language,

  // Design
  'palette': Icons.palette,
  'brush': Icons.brush,
  'format_bold': Icons.format_bold,
  'format_italic': Icons.format_italic,

  // Security
  'lock': Icons.lock,
  'unlock': Icons.lock_open,
  'visibility': Icons.visibility,
  'visibility_off': Icons.visibility_off,
  'shield': Icons.shield,

  // Misc
  'widgets': Icons.widgets,
  'apps': Icons.apps,
  'rocket': Icons.rocket_launch,
  'celebration': Icons.celebration,
  'emoji_events': Icons.emoji_events,
  'lightbulb': Icons.lightbulb,
  'psychology': Icons.psychology,
};

// ── Registration ──────────────────────────────────────────────────────────────

/// Registers [iconBuilder] under the type `"icon"`.
void registerIconWidget(WidgetRegistry registry) {
  registry.register(
    WidgetDefinition(
      type: 'icon',
      builder: iconBuilder,
      defaultProps: const {
        'name': 'widgets',
        'size': 24,
        'circle': false,
      },
    ),
    overwrite: true,
  );
}
