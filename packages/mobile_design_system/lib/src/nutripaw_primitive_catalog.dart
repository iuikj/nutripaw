class NutriPrimitiveSpec {
  const NutriPrimitiveSpec({
    required this.name,
    required this.webReference,
    required this.flutterContract,
    required this.flutterDeviation,
  });

  final String name;
  final String webReference;
  final String flutterContract;
  final String flutterDeviation;
}

abstract final class NutriPrimitiveCatalog {
  static const sheets = NutriPrimitiveSpec(
    name: 'NutriSheet',
    webReference:
        'apps/web/src/components/ui/drawer.jsx and WeightRecordSheet drawer structure',
    flutterContract:
        'Bottom sheet wrapper with safe-area footer, keyboard insets, scroll containment, drag handle, Android back close, and busy-state back swallowing.',
    flutterDeviation:
        'Uses Flutter showModalBottomSheet instead of Base UI Drawer; side drawers are deferred until a page needs them.',
  );

  static const toast = NutriPrimitiveSpec(
    name: 'NutriToastHost/NutriToast',
    webReference:
        'apps/web/src/components/ui/toast.jsx top stacked/collapsed toast providers',
    flutterContract:
        'Semantic app-level toast service with success, error, info, loading, and action variants; repeated messages merge into a count.',
    flutterDeviation:
        'Implemented as an in-app Flutter overlay rather than Snackbar or a native Android toast.',
  );

  static const dialog = NutriPrimitiveSpec(
    name: 'NutriConfirmDialog',
    webReference:
        'apps/web/src/components/ui/alert-dialog.jsx and ConfirmDialog.jsx',
    flutterContract:
        'Blocking confirm/alert dialogs with destructive styling and async pending state.',
    flutterDeviation:
        'Uses Material AlertDialog composition with NutriPaw buttons.',
  );

  static const disclosure = NutriPrimitiveSpec(
    name: 'NutriDisclosure',
    webReference: 'apps/web/src/components/ui/collapsible.jsx',
    flutterContract:
        'Animated expand/collapse content with a stable full-width header.',
    flutterDeviation:
        'Uses native Flutter animation primitives rather than Base UI state data attributes.',
  );

  static const fields = NutriPrimitiveSpec(
    name:
        'NutriField, NutriTextField, NutriTextarea, NutriSelect, NutriOtpField',
    webReference:
        'apps/web/src/components/ui/field.jsx, input.jsx, textarea.jsx, select.jsx, otp-field.jsx',
    flutterContract:
        'Field wrappers own label, helper, error, disabled/loading, icon, full-width layout, and validation surface.',
    flutterDeviation:
        'Uses Flutter TextField/DropdownButton internals behind project-owned APIs.',
  );

  static const menu = NutriPrimitiveSpec(
    name: 'NutriActionMenuButton/NutriActionList',
    webReference:
        'apps/web/src/components/ui/menu.jsx and DrawerMenu mobile action-sheet patterns',
    flutterContract:
        'Action-sheet menu wrapper with icons, disabled state, destructive state, and safe-area sheet behavior.',
    flutterDeviation:
        'Mobile-first sheet menu; desktop anchored menu can be added behind the same item API later.',
  );

  static const pickers = NutriPrimitiveSpec(
    name: 'Nutri date, number, and weight pickers',
    webReference:
        'apps/web/src/components/ui/date-picker.jsx, WheelPicker.jsx, WeightScale.jsx',
    flutterContract:
        'Project-owned wrappers for date picking and wheel-style number/weight selection.',
    flutterDeviation:
        'Date uses Flutter showDatePicker; wheel/weight controls are native Flutter list wheels.',
  );

  static const skeletons = NutriPrimitiveSpec(
    name: 'NutriSkeleton and NutriLoadingSpinner',
    webReference: 'apps/web/src/components/ui/Skeleton.jsx and spinner.jsx',
    flutterContract:
        'Reusable shimmer rectangles, circles, text blocks, avatar rows, and compact loading spinner.',
    flutterDeviation:
        'Uses Flutter animation controller and honors reduced-animation media settings.',
  );

  static const markdown = NutriPrimitiveSpec(
    name: 'NutriMarkdown',
    webReference:
        'Agent and plan-result Markdown surfaces in the web/API planning flow',
    flutterContract:
        'Project-owned Markdown renderer with NutriPaw typography, links, lists, blockquotes, code styling, and safe image fallback.',
    flutterDeviation:
        'Wraps flutter_markdown so feature pages do not depend on the raw third-party widget.',
  );

  static const all = [
    sheets,
    toast,
    dialog,
    disclosure,
    fields,
    menu,
    pickers,
    skeletons,
    markdown,
  ];
}
