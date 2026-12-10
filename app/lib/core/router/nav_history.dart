import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The app's home page: Back on it leaves the app; opening it starts a fresh
/// history (it is the root of every path).
const homeRoute = '/dashboard';

/// Path segments that only group detail pages and have no page of their own
/// (`/land/parcels/:id`, `/goat-farm/animals/:id`), skipped when going up.
const _groupOnlySegments = {'parcels', 'animals'};

/// The page above [location] in the route tree: `/contacts/abc` → `/contacts`,
/// `/land/parcels/7` → `/land`, `/settings/themes` → `/settings`; a top-level
/// page goes to Home.
String parentRoute(String location) {
  final segments = Uri.parse(location).pathSegments.where((s) => s.isNotEmpty).toList();
  if (segments.length <= 1) return homeRoute;
  segments.removeLast();
  while (segments.length > 1 && _groupOnlySegments.contains(segments.last)) {
    segments.removeLast();
  }
  return '/${segments.join('/')}';
}

bool _isHome(String location) => Uri.parse(location).path == homeRoute;

/// Where Back and Forward go. The app moves between pages with `context.go`
/// (one page at a time, no stacked screens), so the system Back button alone
/// would close the app; this keeps the pages the user opened, oldest first,
/// with a cursor on the page on screen, like a web browser:
///
/// * Back moves the cursor one page back; Forward moves it forward again.
///   With no page before the cursor, Back goes up the route tree (detail →
///   list → Home) and keeps the page it left as the next Forward step.
/// * Opening a page in any other way (a tab, a link, the menu) drops the
///   Forward pages, as a browser does. A page that is already in the list
///   cuts the list back to it (no loops). Exceptions: the page just before
///   or just after the one on screen counts as a Back or Forward step, and
///   the page above a detail page goes in just before it (see [visit]).
/// * Opening Home that way starts a fresh history: Home is the root, Back is
///   not available on it and the system Back leaves the app there. Arriving
///   on Home with Back keeps the Forward pages.
class NavHistory {
  NavHistory({this.limit = 40});

  final int limit;
  final List<String> _entries = [];

  /// Index of the page on screen in [_entries]; -1 while nothing is recorded.
  int _cursor = -1;

  /// Every remembered page, oldest first, including the Forward pages.
  List<String> get entries => List.unmodifiable(_entries);

  /// The page on screen as last recorded (null before the first visit).
  String? get current => _cursor >= 0 ? _entries[_cursor] : null;

  /// Back is available everywhere except on Home (off Home there is always
  /// a previous page or a parent page to go to).
  bool canGoBack(String current) => !_isHome(current);

  /// Forward is available after Back, until another page is opened.
  bool get canGoForward => _cursor >= 0 && _cursor < _entries.length - 1;

  /// Records the page the user is now on (called on every route change;
  /// the page on screen again, e.g. a rebuild or a Back/Forward arrival,
  /// changes nothing).
  ///
  /// A step to a neighbouring page counts as a Back or Forward step, so the
  /// other direction stays available. This matters for detail pages (a
  /// setting, a contact, an animal): there the system Back is handled by
  /// the router itself, which closes the detail page and shows the page
  /// below it, without passing through [back].
  void visit(String location) {
    if (_cursor >= 0 && _entries[_cursor] == location) return;
    if (_isHome(location)) {
      _entries
        ..clear()
        ..add(location);
      _cursor = 0;
      return;
    }
    if (_cursor >= 0) {
      // One step back: the page before this one.
      if (_cursor > 0 && _entries[_cursor - 1] == location) {
        _cursor--;
        return;
      }
      // Up to the page above this one that was not opened before it (e.g.
      // a detail page opened from search, closed with the system Back): it
      // goes before this page, which stays as the Forward step.
      if (location == parentRoute(_entries[_cursor])) {
        _entries.insert(_cursor, location);
        _trim();
        return;
      }
      // One step forward: the page Forward would open.
      if (canGoForward && _entries[_cursor + 1] == location) {
        _cursor++;
        return;
      }
    }
    // A new page: the Forward pages are dropped.
    _entries.removeRange(_cursor + 1, _entries.length);
    final existing = _entries.indexOf(location);
    if (existing >= 0) {
      _entries.removeRange(existing + 1, _entries.length);
      _cursor = existing;
      return;
    }
    _entries.add(location);
    _cursor = _entries.length - 1;
    _trim();
  }

  /// Keeps at most [limit] pages: the oldest go first, then (when the page
  /// on screen is the oldest) the farthest Forward pages.
  void _trim() {
    while (_entries.length > limit) {
      if (_cursor > 0) {
        _entries.removeAt(0);
        _cursor--;
      } else {
        _entries.removeLast();
      }
    }
  }

  /// The page Back opens from [current], or null on Home (Back leaves the app).
  String? back(String current) {
    visit(current);
    if (_cursor > 0) {
      _cursor--;
      return _entries[_cursor];
    }
    if (_isHome(current)) return null;
    // Nothing before this page: go up the route tree; this page stays as
    // the next Forward step.
    _entries.insert(0, parentRoute(current));
    _cursor = 0;
    _trim();
    return _entries[_cursor];
  }

  /// The page Forward opens from [current], or null when there is none.
  String? forward(String current) {
    visit(current);
    if (!canGoForward) return null;
    _cursor++;
    return _entries[_cursor];
  }

  void clear() {
    _entries.clear();
    _cursor = -1;
  }
}

final navHistoryProvider = Provider<NavHistory>((ref) => NavHistory());
