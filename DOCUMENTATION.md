# Flutter UI Engine Documentation

## 1. Overview
The **Flutter UI Engine** is a lightweight, dynamic user interface renderer for Flutter. It allows developers to render native Flutter widgets directly from structured JSON definitions.

By decoupling the UI layout payload from compiling, you can remotely update your app's interface simply by serving new JSON, opening up possibilities for server-driven UI, dynamic themes, remote A/B testing, and user-generated dashboards without requiring App Store updates.

## 2. Architecture
The engine is built around a simple pipeline that parses, registers, evaluates, and compiles JSON nodes into a robust deeply-nested widget tree.

### Architecture Diagram
```markdown
JSON Layout
↓
WidgetNode Tree
↓
UIRenderer
↓
WidgetRegistry
↓
Flutter Widgets
```

### Components
- **WidgetNode**: An intermediate Dart data structure mapping exactly to the schema of the source JSON. It strictly holds the node's `type`, `props`, and `children`.
- **WidgetDefinition**: Describes a widget type along with its `defaultProps`, `requiredProps`, and its `builder` function.
- **WidgetRegistry**: A central lookup table mapping widget string types (like `"button"`) to their respective `WidgetDefinition`. 
- **UIRenderer**: The runtime parser. It walks the `WidgetNode` tree, looks up the builder in the dictionary, merges the default props, checks validation against required props, and finally delegates actual creation to the registered builder function.

## 3. Installation
To use the engine in a Flutter application, include it as a path/git dependency in your project's `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_ui_engine:
    path: ../flutter_ui_engine
```

## 4. Usage

### 4.1 Initializing the Registry
Before evaluating JSON structures, make sure your app imports and registers the desired widget suites:

```dart
import 'package:flutter_ui_engine/flutter_ui_engine.dart';

void main() {
  final reg = WidgetRegistry.instance;
  registerLayoutWidgets(reg);
  registerContentWidgets(reg);
  registerAdvancedWidgets(reg);

  runApp(const MyApp());
}
```

### 4.2 Rendering JSON
To dynamically render JSON anywhere in your app, use `UIRenderer`:

```dart
final jsonDef = {
  "type": "column",
  "props": { "spacing": 16.0 },
  "children": [
    {
      "type": "heading",
      "props": { "text": "Hello World", "level": 1 }
    }
  ]
};

Widget build(BuildContext context) {
  return UIRenderer(registry: WidgetRegistry.instance).renderJson(jsonDef);
}
```

---

## 5. Widget Dictionary

### Layout Widgets

#### `container`
- **Description:** A general-purpose wrapper used to size, align, pad, and decorate a child widget. It handles backgrounds, borders, padding, and layout alignment.
- **Props:**
  - `padding` (double / Map): Inner spacing. Default `0`
  - `margin` (double / Map): Outer spacing. Default `0`
  - `color` (int): Background layer color represented as `0xAARRGGBB`.
  - `width` (double): Explicit width constraint. 
  - `height` (double): Explicit height constraint.
  - `borderRadius` (double / Map): Corner rounding. Default `0`
  - `alignment` (String): `"topLeft"`, `"center"`, etc. Default `"topLeft"`
  - `shadow` (Map): Includes `blur`, `offsetX`, `offsetY`, `color`, `spread`.
  - `gradient` (Map): Includes `colors` [int], `begin`, `end`.
- **Example JSON:**
```json
{
  "type": "container",
  "props": {
    "padding": 16.0,
    "borderRadius": 8.0,
    "color": 4284900964,
    "alignment": "center"
  },
  "children": [ ... ]
}
```
- **Screenshot Description:** A rounded purple rectangle with padded inner content centered horizontally and vertically.

#### `column`
- **Description:** Arranges its children in a vertical line alongside a specific cross and main axis alignment rule set.
- **Props:**
  - `spacing` (double): Gap between children in logical pixels. Default `0.0`.
  - `mainAxisAlignment` (String): `"start"`, `"center"`, `"end"`, `"spaceBetween"`, `"spaceAround"`, `"spaceEvenly"`. Default `"start"`.
  - `crossAxisAlignment` (String): `"start"`, `"center"`, `"end"`, `"stretch"`, `"baseline"`. Default `"center"`.
  - `mainAxisSize` (String): `"min"` or `"max"`. Default `"min"`.
- **Example JSON:**
```json
{
  "type": "column",
  "props": {
    "spacing": 12.0,
    "crossAxisAlignment": "stretch"
  },
  "children": [ ... ]
}
```
- **Screenshot Description:** Elements stacked vertically with a 12px gap between each component, all stretched to meet the maximum horizontal width.

#### `row`
- **Description:** Arranges its children in a horizontal line. Optionally supports wrapping for overflowing content.
- **Props:**
  - `spacing` (double): Gap between children horizontally. Default `0.0`.
  - `mainAxisAlignment` (String): Controls horizontal alignment. Default `"start"`.
  - `crossAxisAlignment` (String): Controls vertical alignment. Default `"center"`.
  - `wrap` (bool): Uses wrapping logic rather than forcing a strict flex row layout. Default `false`.
  - `runSpacing` (double): Vertical gap if `wrap` is active. Default `0.0`.
- **Example JSON:**
```json
{
  "type": "row",
  "props": {
    "spacing": 16.0,
    "mainAxisAlignment": "spaceBetween"
  },
  "children": [ ... ]
}
```
- **Screenshot Description:** Items placed in a single horizontal row, with empty space distributed evenly between the items to push them to the outer edges.

#### `spacer`
- **Description:** Takes up the remaining available space along the main axis of a `row` or `column`.
- **Props:**
  - `flex` (int): Flex factor pushing the space scaling behavior.
  - `width` (double): Explicit width override if `flex` is null.
  - `height` (double): Explicit height override if `flex` is null.
- **Example JSON:**
```json
{
  "type": "spacer",
  "props": {
    "flex": 1
  }
}
```
- **Screenshot Description:** An invisible flexible block forcing a left-aligned button and a right-aligned button completely onto opposite ends of a row.

#### `divider`
- **Description:** Traces a thin horizontal or vertical line to visually partition elements.
- **Props:**
  - `thickness` (double): Extent of the line drawn. Default `1.0`.
  - `color` (int): Line color format. Default Material color.
  - `indent` (double): Primary leading empty space. Default `0`.
  - `endIndent` (double): Primary trailing empty space. Default `0`.
  - `height` (double): Space it takes up vertically if horizontal. Default `16.0`.
  - `vertical` (bool): If true, renders a vertical bar instead. Default `false`.
- **Example JSON:**
```json
{
  "type": "divider",
  "props": {
    "thickness": 2.0,
    "color": 4293586144,
    "indent": 16.0
  }
}
```
- **Screenshot Description:** A 2-pixel thick horizontal grey line padded with 16 pixels empty indentation on the left.

---

### Content Widgets

#### `text`
- **Description:** Essential widget for displaying a string of styled text.
- **Props:**
  - `text` (String): **Required**. The string to display.
  - `fontSize` (double): Standard text size mapping. Default `14.0`.
  - `fontWeight` (String): `"normal"`, `"bold"`, `"w100"` - `"w900"`.
  - `color` (int): Text color encoding format. Default Material.
  - `align` (String): `"left"`, `"center"`, `"right"`, `"justify"`. Default `"left"`.
  - `italic` (bool): Renders text slanted.
  - `selectable` (bool): Enables native selection mechanisms. Default `false`.
- **Example JSON:**
```json
{
  "type": "text",
  "props": {
    "text": "The quick brown fox jumps over the lazy dog.",
    "fontSize": 16.0,
    "fontWeight": "w500",
    "color": 4278190080
  }
}
```
- **Screenshot Description:** Medium weight black text displaying a standard reading sentence.

#### `heading`
- **Description:** Semantic headings from Level 1 to 6 mapped to logical typographic scales mimicking standard HTML tags.
- **Props:**
  - `text` (String): **Required**. The string content.
  - `level` (int): Level `1` through `6`. Default `1`.
  - `color` (int): The color overriding the semantic theme.
  - `align` (String): `"left"`, `"center"`, `"right"`, `"justify"`.
  - `uppercase` (bool): Up-casts the string text visibly. Default `false`.
  - `letterSpacing` (double): Controls character distance natively.
- **Example JSON:**
```json
{
  "type": "heading",
  "props": {
    "text": "Main System Settings",
    "level": 2,
    "color": 4284900964,
    "uppercase": true,
    "letterSpacing": 1.5
  }
}
```
- **Screenshot Description:** Heavy, large uppercase purple text functioning as a page header title.

#### `button`
- **Description:** An interactive pressable surface allowing for multiple visual configurations including elevated, outlined, and text modes.
- **Props:**
  - `text` (String): **Required**. Action label text.
  - `fullWidth` (bool): Button fills horizontal constraints. Default `false`.
  - `outlined` (bool): Triggers standard border based rendering rather than solid color. Default `false`.
  - `textButton` (bool): Disables standard background bounding boxes. Default `false`.
  - `disabled` (bool): Prevents interaction and greys out UI logic. Default `false`.
  - `icon` (String): Material Icon mapping name.
  - `color` (int): Overriding primary seed mapping.
- **Example JSON:**
```json
{
  "type": "button",
  "props": {
    "text": "Submit Forms",
    "fullWidth": true,
    "color": 4283105523
  }
}
```
- **Screenshot Description:** A wide blue filled pill button spanning the screen width with white 'Submit Forms' text.

#### `image`
- **Description:** Handles remote and localized photo representations properly via cache networking logic and aspect-ratio enforcing fits.
- **Props:**
  - `src` (String): **Required**. Remote HTTP url or localized asset link.
  - `fit` (String): `"contain"`, `"cover"`, `"fill"`. Default `"cover"`.
  - `width` (double): Fixed width extent constraint.
  - `height` (double): Fixed height extent constraint.
  - `borderRadius` (double): Internal rounded corner cropping. Default `0.0`.
  - `circular` (bool): Maps standard bounding rect natively to circle clipping masks. Default `false`.
- **Example JSON:**
```json
{
  "type": "image",
  "props": {
    "src": "https://picsum.photos/300/300",
    "height": 150.0,
    "borderRadius": 12.0
  }
}
```
- **Screenshot Description:** A square photo clipped properly to rounded bounding boxes.

#### `icon`
- **Description:** Access point to `MaterialIcons` native fonts handling explicit generic colors, sizing limits, and backgrounds.
- **Props:**
  - `name` (String): **Required**. Name representing the visual id (e.g., `'star'`).
  - `size` (double): Diameter mapping. Default `24.0`.
  - `color` (int): Primary painted layout color. Default `0xFF000000`.
  - `circle` (bool): Wraps the icon natively in an empty circular background layer. Default `false`.
  - `circleColor` (int): Background layer shading config.
- **Example JSON:**
```json
{
  "type": "icon",
  "props": {
    "name": "home",
    "size": 32.0,
    "color": 4284900964,
    "circle": true,
    "circleColor": 4293848814
  }
}
```
- **Screenshot Description:** A 32px purple house icon sitting perfectly inside a lightly shaded circular enclosure edge.

#### `blockquote`
- **Description:** Specialized content layout combining left vertical colored bars and semantic attribution details properly styled for quotes.
- **Props:**
  - `quote` (String): **Required**. Large body sentence data mapped directly.
  - `author` (String): **Required**. Footnote tracking context logic for the speaker.
  - `accentColor` (int): Bar layout identity coloring payload. Default Material.
  - `fontSize` (double): Base size manipulation. Default `16.0`.
- **Example JSON:**
```json
{
  "type": "blockquote",
  "props": {
    "quote": "The best code is no code at all.",
    "author": "Jeff Atwood",
    "accentColor": 4278243025,
    "fontSize": 18.0
  }
}
```
- **Screenshot Description:** Italic text bordered closely on the left by a dark green vertical rectangle strip, finished with a smaller attribution label beneath it.

---

### Advanced Widgets

#### `carousel`
- **Description:** A horizontal, infinitely scrollable PageView supporting intervals and snap controls for rendering multiple sibling sub-views securely.
- **Props:**
  - `height` (double): **Required**. Force bounds for internal slides.
  - `autoPlay` (bool): Triggers internal native timer looping instances mapping back payload logic. Default `false`.
  - `autoPlayInterval` (int): Timings measured entirely natively using milliseconds (ms). Default `3000`.
  - `viewportFraction` (double): Scale representations used. Default `0.9`.
  - `showIndicators` (bool): Toggle default small dot mapping configurations tracking active pages over screen bottom edges. Default `false`.
  - `borderRadius` (double): Outer bounding clip mappings. Default `0.0`.
- **Example JSON:**
```json
{
  "type": "carousel",
  "props": {
    "height": 200.0,
    "autoPlay": true,
    "showIndicators": true,
    "borderRadius": 12.0
  },
  "children": [ ... ]
}
```
- **Screenshot Description:** A horizontally swipeable gallery component automatically transitioning between distinct colored container elements marked by small dots below.

#### `gallery`
- **Description:** Native masonry representations wrapping image elements into tight columned grids that cleanly optimize native space consumption.
- **Props:**
  - `images` (List<String>): **Required**. URL array datasets identifying direct targets logic inputs.
  - `columns` (int): Screen split ratios handled natively spanning space. Default `2`.
  - `spacing` (double): Axis offsets mapping gutter behaviors internally. Default `8.0`.
  - `borderRadius` (double): Target child internal overrides mapped natively per unit layer. Default `8.0`.
- **Example JSON:**
```json
{
  "type": "gallery",
  "props": {
    "images": [
      "https://picsum.photos/200?random=1",
      "https://picsum.photos/200?random=2"
    ],
    "columns": 2,
    "spacing": 10.0
  }
}
```
- **Screenshot Description:** A 2-column masonry grid densely packing uneven photos without maintaining rigid horizontal grid gutters correctly cleanly snapping corners.

#### `tabs`
- **Description:** Wraps layouts correctly identifying states cleanly over `DefaultTabController` tracking mechanisms. Converts multiple payload children logically switching active visual mappings accurately.
- **Props:**
  - `tabs` (List<Map>): **Required**. Meta definition identifying tab bars containing keys like `label` and `icon`.
- **Example JSON:**
```json
{
  "type": "tabs",
  "props": {
    "tabs": [
      { "label": "Details", "icon": "info" },
      { "label": "Specs", "icon": "settings" }
    ]
  },
  "children": [ ... ] 
}
```
- **Screenshot Description:** An active tab bar with highlighted text buttons mapping directly toward swappable internal child views smoothly animating.

#### `accordion`
- **Description:** Provides collapsible list views implementing headers correctly tracking open/closed nested arrays mapping to specific body contents. 
- **Props:**
  - `items` (List<Map>): **Required**. Content pairs mappings specifically `{title, content}` identifying internal array node states.
  - `allowMultiple` (bool): Switches mapping mechanics handling open nodes tracking mechanisms seamlessly internally. Default `false`.
- **Example JSON:**
```json
{
  "type": "accordion",
  "props": {
    "allowMultiple": false,
    "items": [
      { "title": "Shipping", "content": "Takes 2-3 business days natively tracking details correctly." }
    ]
  }
}
```
- **Screenshot Description:** A list of tappable white boxes, where touching "Shipping" slides down to reveal deeply hidden sentence context strings.

#### `video`
- **Description:** High fidelity interactive module linking streaming targets correctly utilizing aspect ratio trackings via internal controllers matching native progress bar states internally.
- **Props:**
  - `url` (String): **Required**. Http network string links cleanly identified natively.
  - `autoPlay` (bool): Starts playing natively automatically initially tracking loads directly natively. Default `false`.
  - `looping` (bool): Loops payloads endlessly correctly looping instances. Default `false`.
  - `aspectRatio` (double): Overrides box constraints directly mimicking target scales effectively matching 16:9 instances effectively (1.7778). Default `1.7778`.
- **Example JSON:**
```json
{
  "type": "video",
  "props": {
    "url": "https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4",
    "autoPlay": false,
    "looping": true
  }
}
```
- **Screenshot Description:** A 16:9 embedded MP4 player natively tracking progress bars securely underneath butterfly clip views cleanly.

#### `map`
- **Description:** Extends Google Maps implementations correctly natively handling GPS coordinates rendering point bounds tightly wrapped without breaking bounds contexts implicitly mapped tightly natively.
- **Props:**
  - `lat` (double): **Required**. Primary targeted mapping target explicitly mapping y-axis equivalents loosely.
  - `lng` (double): **Required**. Primary targeted explicitly mapped x-axis instances conceptually matching coordinates tightly natively correctly mappings directly natively.
  - `zoom` (double): Camera zoom levels handling ranges natively accurately correctly accurately correctly. Default `14.0`.
  - `markers` (List<Map>): Identifies locations natively mapping arrays tracking variables mapping cleanly.
  - `height` (double): Constrains target maps heavily. Default `250.0`.
- **Example JSON:**
```json
{
  "type": "map",
  "props": {
    "lat": 37.422,
    "lng": -122.084,
    "zoom": 15.0,
    "height": 300.0,
    "markers": [
      { "id": "m1", "lat": 37.422, "lng": -122.084, "title": "Googleplex Headquarters Mapping Natively" }
    ]
  }
}
```
- **Screenshot Description:** An embedded view mapping heavily zooming toward Google Headquarters featuring small red destination marker nodes efficiently.
