import 'package:flutter/material.dart';

class AppRouteObserver extends RouteObserver<ModalRoute<dynamic>> {
  final ValueNotifier<String?> currentRouteName = ValueNotifier(null);
  final List<Route<dynamic>> _routes = [];

  bool containsRoute(String routeName) =>
      _routes.any((route) => route.settings.name == routeName);

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _routes.add(route);
    _updateCurrentRoute();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    _routes.remove(route);
    _updateCurrentRoute();
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didRemove(route, previousRoute);
    _routes.remove(route);
    _updateCurrentRoute();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    if (oldRoute != null) {
      final index = _routes.indexOf(oldRoute);
      if (index >= 0) {
        if (newRoute == null) {
          _routes.removeAt(index);
        } else {
          _routes[index] = newRoute;
        }
      } else if (newRoute != null) {
        _routes.add(newRoute);
      }
    } else if (newRoute != null) {
      _routes.add(newRoute);
    }
    _updateCurrentRoute();
  }

  void _updateCurrentRoute() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      String? name;
      for (final route in _routes.reversed) {
        name = route.settings.name;
        if (name != null) break;
      }
      if (currentRouteName.value != name) currentRouteName.value = name;
    });
  }
}

final AppRouteObserver appRouteObserver = AppRouteObserver();
