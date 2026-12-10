import 'package:app/core/router/nav_history.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parent page (Back with no history)', () {
    test('detail pages go to their list, top-level pages go Home', () {
      expect(parentRoute('/contacts/abc'), '/contacts');
      expect(parentRoute('/land/parcels/7'), '/land');
      expect(parentRoute('/goat-farm/animals/g1'), '/goat-farm');
      expect(parentRoute('/settings/themes'), '/settings');
      expect(parentRoute('/admin/users'), '/admin');
      expect(parentRoute('/admin-panel/platform/logs'), '/admin-panel/platform');
      expect(parentRoute('/settings'), homeRoute);
      expect(parentRoute('/goat-farm'), homeRoute);
    });
  });

  group('Back returns through the pages the user opened', () {
    test('Home → Settings → Themes, then Back, Back, and on Home Back leaves the app', () {
      final history = NavHistory();
      for (final page in ['/dashboard', '/settings', '/settings/themes']) {
        history.visit(page);
      }
      expect(history.back('/settings/themes'), '/settings');
      history.visit('/settings'); // the router reports the page Back opened
      expect(history.back('/settings'), homeRoute);
      history.visit(homeRoute);
      expect(history.back(homeRoute), isNull, reason: 'Home is the root: the system closes the app');
    });

    test('tab to tab: Back goes to the previous tab', () {
      final history = NavHistory();
      for (final page in ['/dashboard', '/goat-farm', '/notifications', '/ai-assistant']) {
        history.visit(page);
      }
      expect(history.back('/ai-assistant'), '/notifications');
      history.visit('/notifications');
      expect(history.back('/notifications'), '/goat-farm');
    });

    test('opening Home starts a fresh history', () {
      final history = NavHistory();
      for (final page in ['/dashboard', '/crops', '/dashboard', '/staff']) {
        history.visit(page);
      }
      expect(history.entries, ['/dashboard', '/staff']);
      expect(history.back('/staff'), homeRoute);
    });

    test('a page already in the history cuts it back (no loops)', () {
      final history = NavHistory();
      for (final page in ['/dashboard', '/goat-farm', '/notifications', '/settings', '/goat-farm']) {
        history.visit(page);
      }
      expect(history.entries, ['/dashboard', '/goat-farm']);
      expect(history.canGoForward, isFalse, reason: 'opening a page is not a Back step: Forward pages are dropped');
      expect(history.back('/goat-farm'), homeRoute);
    });

    test('opening the page just before is a Back step: no loop, Forward kept', () {
      final history = NavHistory();
      for (final page in ['/dashboard', '/settings', '/settings/fonts', '/settings']) {
        history.visit(page);
      }
      expect(history.current, '/settings');
      expect(history.canGoForward, isTrue);
      expect(history.back('/settings'), homeRoute, reason: 'Back never returns to the page it came from');
    });

    test('visiting the same page again changes nothing (rebuilds are safe)', () {
      final history = NavHistory();
      history
        ..visit('/dashboard')
        ..visit('/contacts')
        ..visit('/contacts')
        ..visit('/contacts');
      expect(history.entries, ['/dashboard', '/contacts']);
    });

    test('opened straight on a detail page: Back goes up the route tree', () {
      final history = NavHistory();
      history.visit('/land/parcels/7');
      expect(history.back('/land/parcels/7'), '/land');
      history.visit('/land');
      expect(history.back('/land'), homeRoute);
    });

    test('the history is capped', () {
      final history = NavHistory(limit: 5);
      history.visit('/dashboard');
      for (var i = 0; i < 20; i++) {
        history.visit('/contacts/$i');
      }
      expect(history.entries.length, 5);
      expect(history.entries.last, '/contacts/19');
    });
  });

  group('Forward returns to the pages that Back left', () {
    test('Back then Forward, with the buttons available only where a page exists', () {
      final history = NavHistory();
      for (final page in ['/dashboard', '/goat-farm', '/settings']) {
        history.visit(page);
      }
      expect(history.canGoBack('/settings'), isTrue);
      expect(history.canGoForward, isFalse, reason: 'nothing ahead of the newest page');

      expect(history.back('/settings'), '/goat-farm');
      history.visit('/goat-farm');
      expect(history.canGoForward, isTrue);

      expect(history.forward('/goat-farm'), '/settings');
      history.visit('/settings');
      expect(history.canGoForward, isFalse);
      expect(history.forward('/settings'), isNull);
    });

    test('Back to Home keeps Forward; Back is not available on Home', () {
      final history = NavHistory();
      history
        ..visit('/dashboard')
        ..visit('/goat-farm');
      expect(history.back('/goat-farm'), homeRoute);
      history.visit(homeRoute); // arriving with Back is not a fresh start
      expect(history.canGoBack(homeRoute), isFalse);
      expect(history.back(homeRoute), isNull);
      expect(history.canGoForward, isTrue);
      expect(history.forward(homeRoute), '/goat-farm');
    });

    test('opening Home from a tab starts fresh: no Back, no Forward', () {
      final history = NavHistory();
      for (final page in ['/dashboard', '/goat-farm', '/settings']) {
        history.visit(page);
      }
      history.back('/settings');
      history
        ..visit('/goat-farm')
        ..visit(homeRoute); // the Home tab, not Back
      expect(history.entries, [homeRoute]);
      expect(history.canGoForward, isFalse);
    });

    test('opening another page after Back drops the Forward pages', () {
      final history = NavHistory();
      for (final page in ['/dashboard', '/goat-farm', '/settings']) {
        history.visit(page);
      }
      history.back('/settings');
      history
        ..visit('/goat-farm')
        ..visit('/ai-assistant');
      expect(history.canGoForward, isFalse);
      expect(history.entries, ['/dashboard', '/goat-farm', '/ai-assistant']);
      expect(history.back('/ai-assistant'), '/goat-farm');
    });

    test('opening the page Forward would open is a Forward step', () {
      final history = NavHistory();
      for (final page in ['/dashboard', '/settings', '/settings/themes']) {
        history.visit(page);
      }
      history.back('/settings/themes');
      history
        ..visit('/settings')
        ..visit('/settings/themes'); // the Themes row tapped again
      expect(history.entries, ['/dashboard', '/settings', '/settings/themes']);
      expect(history.canGoForward, isFalse);
      expect(history.back('/settings/themes'), '/settings');
    });

    test('system Back on a detail page (the router closes it) keeps Forward', () {
      final history = NavHistory();
      for (final page in ['/dashboard', '/settings', '/settings/themes']) {
        history.visit(page);
      }
      history.visit('/settings'); // the router popped Themes without calling back()
      expect(history.current, '/settings');
      expect(history.canGoForward, isTrue);
      expect(history.forward('/settings'), '/settings/themes');
    });

    test('a detail page opened from elsewhere, closed by the router: its list goes before it', () {
      final history = NavHistory();
      for (final page in ['/dashboard', '/notifications', '/contacts/abc']) {
        history.visit(page);
      }
      history.visit('/contacts'); // the router shows the page below the detail page
      expect(history.entries, ['/dashboard', '/notifications', '/contacts', '/contacts/abc']);
      expect(history.forward('/contacts'), '/contacts/abc');
      history.visit('/contacts/abc');
      expect(history.back('/contacts/abc'), '/contacts');
      history.visit('/contacts');
      expect(history.back('/contacts'), '/notifications');
    });

    test('opened straight on a detail page: Back goes up, Forward comes back down', () {
      final history = NavHistory();
      history.visit('/land/parcels/7');
      expect(history.back('/land/parcels/7'), '/land');
      history.visit('/land');
      expect(history.canGoForward, isTrue);
      expect(history.forward('/land'), '/land/parcels/7');
    });

    test('the cap keeps the page on screen and drops the farthest pages first', () {
      final history = NavHistory(limit: 2);
      history.visit('/contacts/1');
      expect(history.back('/contacts/1'), '/contacts');
      history.visit('/contacts');
      expect(history.back('/contacts'), homeRoute);
      history.visit(homeRoute);
      expect(history.entries, [homeRoute, '/contacts'], reason: 'the farthest Forward page went first');
      expect(history.forward(homeRoute), '/contacts');
      history.visit('/contacts');
      expect(history.canGoForward, isFalse);
    });
  });
}
