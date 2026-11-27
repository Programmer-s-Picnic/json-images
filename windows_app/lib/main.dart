import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter_windows/webview_flutter_windows.dart';
import 'package:window_manager/window_manager.dart';
import 'windows_voice_typing.dart';

String? _startupTimedUrl;
String? _startupExternalUrl;
bool _incognitoProcess = false;
String? _incognitoProfilePath;

String _appDataPath(String fileName) {
  final base = Platform.environment['APPDATA'] ?? Directory.current.path;
  return '$base\\LearnWithChampakDesktop\\$fileName';
}

Future<Map<String, dynamic>?> _readWindowBounds() async {
  try {
    final file = File(_appDataPath('window_bounds.json'));
    if (!await file.exists()) return null;
    final decoded = jsonDecode(await file.readAsString());
    return decoded is Map<String, dynamic> ? decoded : null;
  } catch (_) {
    return null;
  }
}

Future<void> _writeWindowBounds(Rect bounds) async {
  try {
    final file = File(_appDataPath('window_bounds.json'));
    await file.parent.create(recursive: true);
    await file.writeAsString(
      jsonEncode({
        'x': bounds.left,
        'y': bounds.top,
        'width': bounds.width,
        'height': bounds.height,
      }),
      flush: true,
    );
  } catch (_) {}
}

void main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();

  _incognitoProcess = args.contains('--incognito');
  for (var i = 0; i < args.length; i++) {
    if (args[i] == '--timed-open' && i + 1 < args.length) {
      _startupTimedUrl = args[i + 1];
      break;
    }
    if (args[i].startsWith('--timed-open=')) {
      _startupTimedUrl = args[i].substring('--timed-open='.length);
      break;
    }
    final arg = args[i].trim();
    if (arg.startsWith('http://') || arg.startsWith('https://')) {
      _startupExternalUrl = arg;
    }
  }

  final saved = _incognitoProcess ? null : await _readWindowBounds();
  final width = ((saved?['width'] as num?)?.toDouble() ?? 1280).clamp(900.0, 3840.0);
  final height = ((saved?['height'] as num?)?.toDouble() ?? 820).clamp(600.0, 2160.0);
  final hasSavedPosition = saved?['x'] is num && saved?['y'] is num;

  final options = WindowOptions(
    size: Size(width, height),
    minimumSize: const Size(900, 600),
    center: !hasSavedPosition,
    backgroundColor: Colors.white,
    title: _incognitoProcess ? "Champak's Browser — Incognito" : "Champak's Browser",
  );

  await windowManager.waitUntilReadyToShow(options, () async {
    if (hasSavedPosition) {
      await windowManager.setPosition(
        Offset(
          (saved!['x'] as num).toDouble(),
          (saved['y'] as num).toDouble(),
        ),
      );
    }
    await windowManager.setPreventClose(true);
    await windowManager.show();
    await windowManager.focus();
  });

  runApp(const LearnWithChampakWindowsApp());
}

class LearnWithChampakWindowsApp extends StatelessWidget {
  const LearnWithChampakWindowsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: _incognitoProcess ? "Champak's Browser — Incognito" : "Champak's Browser",
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff075985)),
        useMaterial3: true,
      ),
      home: const DesktopHomePage(),
    );
  }
}

class BrowserTab {
  BrowserTab({
    required this.controller,
    required this.title,
    required this.url,
    this.privacyBlur = false,
  });

  final WebviewController controller;
  String title;
  String url;
  bool privacyBlur;
  bool ready = false;
  bool googleAuthHelpShown = false;
}

class _ToolbarAction {
  _ToolbarAction({
    required this.id,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.important = false,
  });

  final String id;
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool important;
}

class _WeatherDay {
  const _WeatherDay({
    required this.date,
    required this.code,
    required this.maxTemp,
    required this.minTemp,
    required this.rainChance,
  });

  final DateTime date;
  final int code;
  final double maxTemp;
  final double minTemp;
  final int rainChance;
}

class _LocalClockPanel extends StatefulWidget {
  const _LocalClockPanel();

  @override
  State<_LocalClockPanel> createState() => _LocalClockPanelState();
}

class _LocalClockPanelState extends State<_LocalClockPanel> {
  late DateTime _now;
  Timer? _timer;

  static const _weekdays = <String>[
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
  ];
  static const _months = <String>[
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _timeText =>
      '${_now.hour.toString().padLeft(2, '0')}:${_now.minute.toString().padLeft(2, '0')}:${_now.second.toString().padLeft(2, '0')}';

  String get _dateText =>
      '${_weekdays[_now.weekday - 1]}, ${_now.day} ${_months[_now.month - 1]} ${_now.year}';

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 54,
          height: 54,
          child: CustomPaint(
            painter: _AnalogClockPainter(_now),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 112,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _timeText,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _dateText,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xffffdd80),
                  fontWeight: FontWeight.w700,
                  fontSize: 10.5,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AnalogClockPainter extends CustomPainter {
  const _AnalogClockPainter(this.now);

  final DateTime now;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 2;

    canvas.drawCircle(
      center,
      radius,
      Paint()..color = const Color(0x22ffffff),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(0xaaffffff)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    for (var i = 0; i < 12; i++) {
      final angle = (i * 30 - 90) * math.pi / 180;
      final outer = Offset(
        center.dx + math.cos(angle) * (radius - 3),
        center.dy + math.sin(angle) * (radius - 3),
      );
      final inner = Offset(
        center.dx + math.cos(angle) * (radius - (i % 3 == 0 ? 8 : 6)),
        center.dy + math.sin(angle) * (radius - (i % 3 == 0 ? 8 : 6)),
      );
      canvas.drawLine(
        inner,
        outer,
        Paint()
          ..color = i % 3 == 0 ? const Color(0xffffdd80) : const Color(0x99ffffff)
          ..strokeWidth = i % 3 == 0 ? 2 : 1,
      );
    }

    final second = now.second.toDouble();
    final minute = now.minute + second / 60;
    final hour = (now.hour % 12) + minute / 60;

    void hand(double value, double maxValue, double length, double width, Color color) {
      final angle = (value / maxValue * 360 - 90) * math.pi / 180;
      canvas.drawLine(
        center,
        Offset(
          center.dx + math.cos(angle) * radius * length,
          center.dy + math.sin(angle) * radius * length,
        ),
        Paint()
          ..color = color
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round,
      );
    }

    hand(hour, 12, 0.52, 3.4, Colors.white);
    hand(minute, 60, 0.72, 2.5, const Color(0xffffdd80));
    hand(second, 60, 0.82, 1.2, const Color(0xffff8a80));

    canvas.drawCircle(center, 2.8, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _AnalogClockPainter oldDelegate) =>
      oldDelegate.now.second != now.second;
}


class _DefaultAssociationTile extends StatelessWidget {
  const _DefaultAssociationTile({
    required this.label,
    required this.description,
    required this.icon,
  });

  final String label;
  final String description;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xffdde5ea)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xff075985)),
          const SizedBox(width: 12),
          SizedBox(
            width: 78,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.w900)),
          ),
          Expanded(
            child: Text(description, style: const TextStyle(color: Colors.black54)),
          ),
          const Icon(Icons.open_in_new, size: 18, color: Colors.black45),
        ],
      ),
    );
  }
}

class DesktopHomePage extends StatefulWidget {
  const DesktopHomePage({super.key});

  @override
  State<DesktopHomePage> createState() => _DesktopHomePageState();
}

class _DesktopHomePageState extends State<DesktopHomePage> with WindowListener {
  static const List<String> _defaultToolbarOrder = <String>[
    'voice-type',
    'home',
    'learn',
    'inside-kashi',
    'youtube',
    'whatsapp',
    'google',
    'google-signin',
    'g-account',
    'gmail',
    'add-bookmark',
    'bookmarks',
    'history',
    'incognito',
    'rotate-tabs',
    'developer',
    'download',
    'open-file',
    'downloads',
    'screenshot',
    'privacy',
    'default-browser',
    'github-code',
    'disclaimer',
    'win-update',
    'apk',
  ];

  static const homeUrl = 'https://www.learnwithchampak.live';
  static const insideKashiUrl = 'https://insidekashi.com';
  static const youtubeUrl = 'https://youtube.com/@champaksworld';
  static const whatsappUrl = 'https://web.whatsapp.com';
  static const googleSignInUrl = 'https://accounts.google.com/signin';
  static const googleMyAccountUrl = 'https://myaccount.google.com';
  static const googleMailUrl = 'https://mail.google.com';
  static const googleSearchUrl = 'https://www.google.com';
  static const apkUrl = 'https://programmer-s-picnic.github.io/json-images/tv/champak-tv.apk';
  static const windowsInstallerUrl = 'https://programmer-s-picnic.github.io/json-images/windows/learn-with-champak-windows-setup.exe';
  static const versionUrl = 'https://programmer-s-picnic.github.io/json-images/windows/learn-with-champak-windows-version.json';
  static const githubCodeUrl = 'https://github.com/Programmer-s-Picnic/json-images/tree/main/windows_app';
  static const contactEmail = 'champaksworld@gmail.com';
  static const contactPhone = '+91 9335874326';
  static const whatsappNumber = '919335874326';
  static const defaultBrowserAppName = "Champak's Browser";
  static const desktopUserAgent = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/134.0.0.0 Safari/537.36 Edg/134.0.0.0';

  static const newTabLinkScript = r'''
(function(){
  if (window.__lwcInternalTabsInstalled) return;
  window.__lwcInternalTabsInstalled = true;

  function isOpenableHttpUrl(url){
    try {
      var u = new URL(url, location.href);
      return (u.protocol === 'http:' || u.protocol === 'https:');
    } catch(e) {
      return false;
    }
  }

  function shouldIgnoreAnchor(a){
    if (!a) return true;
    var raw = (a.getAttribute('href') || '').trim();
    if (!raw) return true;
    var lower = raw.toLowerCase();
    if (raw === '#' || lower.indexOf('javascript:') === 0 || lower.indexOf('mailto:') === 0 || lower.indexOf('tel:') === 0) return true;
    if (a.hasAttribute('download')) return true;
    try {
      var u = new URL(a.href, location.href);
      if ((u.protocol !== 'http:' && u.protocol !== 'https:')) return true;
      if (u.href.split('#')[0] === location.href.split('#')[0] && u.hash) return true;
    } catch(e) { return true; }
    return false;
  }

  function post(url, reason, label){
    try {
      var u = new URL(url, location.href);
      if (!isOpenableHttpUrl(u.href)) return;
      window.chrome.webview.postMessage(JSON.stringify({
        type: 'lwc-open-new-tab',
        url: u.href,
        reason: reason || 'link',
        label: label || '',
        sourceUrl: location.href
      }));
    } catch(e) {}
  }

  document.addEventListener('auxclick', function(e){
    var a = e.target && e.target.closest ? e.target.closest('a[href]') : null;
    if (e.button !== 1 || shouldIgnoreAnchor(a)) return;
    e.preventDefault();
    e.stopPropagation();
    post(a.href, 'middle-click', a.textContent || a.title || a.href);
  }, true);

  document.addEventListener('click', function(e){
    var a = e.target && e.target.closest ? e.target.closest('a[href]') : null;
    if (shouldIgnoreAnchor(a)) return;
    e.preventDefault();
    e.stopPropagation();
    post(a.href, 'click', a.textContent || a.title || a.href);
  }, true);

  document.addEventListener('contextmenu', function(e){
    try {
      e.preventDefault();
      e.stopPropagation();
      var a = e.target && e.target.closest ? e.target.closest('a[href]') : null;
      var linkUrl = '';
      var linkText = '';
      if (a) {
        try { linkUrl = new URL(a.href, location.href).href; } catch(_) {}
        linkText = (a.textContent || a.title || '').trim();
      }
      var selectedText = '';
      try { selectedText = (window.getSelection ? window.getSelection().toString() : '').trim(); } catch(_) {}
      window.chrome.webview.postMessage(JSON.stringify({
        type: 'lwc-context-menu',
        x: e.clientX || 0,
        y: e.clientY || 0,
        linkUrl: linkUrl,
        linkText: linkText,
        selectedText: selectedText,
        pageUrl: location.href,
        pageTitle: document.title || ''
      }));
    } catch(_) {}
  }, true);

  var originalOpen = window.open;
  window.open = function(url, name, features){
    if (url && isOpenableHttpUrl(url)) {
      try { post(new URL(url, location.href).href, 'window-open', name || ''); } catch(e) {}
      return null;
    }
    return originalOpen.apply(window, arguments);
  };
})();
''';

  // Runs in each WebView2 document to remember the last real editable field.
  // The Windows speech panel types into the field with native keyboard focus.
  // A per-process token prevents arbitrary pages from forging the shortcut.
  static const voiceTypingTargetScript = r'''
(function () {
  if (window.__lwcVoiceInstalled) return;
  window.__lwcVoiceInstalled = true;
  var lastEditable = null;

  function editable(node) {
    if (!node || node.nodeType !== 1) return null;
    if (node.tagName === 'TEXTAREA') return node;
    if (node.tagName === 'INPUT') {
      var type = String(node.type || 'text').toLowerCase();
      return /^(text|search|url|email|tel|number)$/.test(type) ? node : null;
    }
    var host = node.closest ? node.closest('[contenteditable]') : null;
    return host && host.isContentEditable ? host : null;
  }

  function usable(node) {
    return !!(node && node.isConnected && !node.disabled &&
      !node.readOnly && node.getAttribute('aria-disabled') !== 'true');
  }

  document.addEventListener('focusin', function (event) {
    var node = editable(event.target);
    if (usable(node)) lastEditable = node;
  }, true);

  // Clicking outside a field inside the website ends that field's targeting.
  document.addEventListener('pointerdown', function (event) {
    if (!editable(event.target)) lastEditable = null;
  }, true);

  window.__lwcRestoreVoiceTarget = function () {
    var active = document.activeElement;
    if (active && active.tagName === 'INPUT' &&
        String(active.type).toLowerCase() === 'password') return false;
    var candidate = editable(active);
    var target = usable(candidate) ? candidate :
      (usable(lastEditable) ? lastEditable : null);
    if (!target) return false;
    target.focus();
    return document.activeElement === target ||
      !!(target.contains && target.contains(document.activeElement));
  };

  document.addEventListener('keydown', function (event) {
    if (!event.isTrusted || !event.ctrlKey || !event.altKey ||
        event.repeat || (event.code !== 'KeyM' &&
        String(event.key).toLowerCase() !== 'm')) return;
    if (!window.__lwcRestoreVoiceTarget()) return;
    event.preventDefault();
    event.stopPropagation();
    try {
      window.chrome.webview.postMessage(JSON.stringify({
        type: 'lwc-voice-hotkey',
        token: __LWC_VOICE_TOKEN__
      }));
    } catch (_) {}
  }, true);
})();
''';

  final TextEditingController _addressController = TextEditingController(text: homeUrl);
  final FocusNode _addressFocusNode = FocusNode(debugLabel: 'Browser address bar');
  final String _voiceHotkeyToken =
      '${DateTime.now().microsecondsSinceEpoch}-${math.Random.secure().nextInt(0x7fffffff)}';
  bool _voiceTypingLaunching = false;
  final GlobalKey _webViewAreaKey = GlobalKey();
  final List<BrowserTab> _tabs = [];
  final List<Map<String, String>> _history = [];
  final List<Map<String, String>> _bookmarks = [];
  final List<Map<String, String>> _customToolbarLinks = [];
  List<String> _toolbarOrder = List<String>.from(_defaultToolbarOrder);
  final Set<String> _hiddenToolbarItems = <String>{};

  Timer? _sessionSaveTimer;
  Timer? _windowBoundsSaveTimer;
  Timer? _weatherRefreshTimer;
  Timer? _tabRotationTimer;
  bool _restoringSession = false;
  bool _incognitoEnvironmentReady = false;
  bool _suppressSessionPersistence = false;
  int _current = 0;
  bool _fullScreen = false;
  bool _checking = false;
  bool _windowHasFocus = true;
  bool _privacyHidden = false;
  bool _isDefaultBrowser = false;
  bool _weatherLoading = false;
  bool _tabRotationActive = false;
  bool _tabRotationPaused = false;
  int _tabRotationSeconds = 30;
  DateTime? _tabRotationDeadline;
  Duration _tabRotationPausedRemaining = Duration.zero;
  bool _weatherAutomaticLocation = true;
  String? _weatherSavedLocationName;
  double? _weatherSavedLatitude;
  double? _weatherSavedLongitude;
  String? _lastDownloadedPath;
  String _status = 'Starting browser...';
  String _weatherLocation = 'Finding local weather...';
  String _weatherCurrent = 'Weather loading...';
  String _weatherFeelsLike = '';
  int? _weatherCode;
  double? _weatherTemperature;
  DateTime? _weatherUpdatedAt;
  List<_WeatherDay> _weatherForecast = const [];

  BrowserTab? get _tab => _tabs.isEmpty || _current < 0 || _current >= _tabs.length ? null : _tabs[_current];
  WebviewController? get _controller => _tab?.controller;

  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
    HardwareKeyboard.instance.addHandler(_handleVoiceKeyboardShortcut);
    if (!_incognitoProcess) {
      unawaited(_loadWeatherLocationAndRefresh());
      _weatherRefreshTimer = Timer.periodic(
        const Duration(minutes: 30),
        (_) => unawaited(_refreshWeather(silent: true)),
      );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _startBrowser();
      if (_incognitoProcess) return;
      await _refreshDefaultBrowserState();
      final promptShown = await _defaultPromptShownForCurrentVersion();
      if (mounted &&
          _startupTimedUrl == null &&
          !_isDefaultBrowser &&
          !promptShown) {
        await _markDefaultPromptShown();
        _askDefaultBrowserFirstRun();
      }
    });
  }

  String _weatherDescription(int code) {
    if (code == 0) return 'Clear sky';
    if (code == 1) return 'Mainly clear';
    if (code == 2) return 'Partly cloudy';
    if (code == 3) return 'Overcast';
    if (code == 45 || code == 48) return 'Fog';
    if (code >= 51 && code <= 57) return 'Drizzle';
    if (code >= 61 && code <= 67) return 'Rain';
    if (code >= 71 && code <= 77) return 'Snow';
    if (code >= 80 && code <= 82) return 'Rain showers';
    if (code >= 85 && code <= 86) return 'Snow showers';
    if (code >= 95) return 'Thunderstorm';
    return 'Variable weather';
  }

  IconData _weatherIcon(int? code) {
    if (code == null) return Icons.cloud_queue;
    if (code == 0) return Icons.wb_sunny;
    if (code <= 2) return Icons.wb_cloudy;
    if (code == 3 || code == 45 || code == 48) return Icons.cloud;
    if ((code >= 51 && code <= 67) || (code >= 80 && code <= 82)) return Icons.grain;
    if ((code >= 71 && code <= 77) || (code >= 85 && code <= 86)) return Icons.ac_unit;
    if (code >= 95) return Icons.thunderstorm;
    return Icons.cloud_queue;
  }

  String _shortDay(DateTime date) {
    const days = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[date.weekday - 1];
  }

  Future<void> _loadWeatherLocationAndRefresh() async {
    try {
      final file = File(_weatherLocationFilePath);
      if (await file.exists()) {
        final decoded = jsonDecode(await file.readAsString());
        if (decoded is Map && decoded['mode']?.toString() == 'manual') {
          final latitude = (decoded['latitude'] as num?)?.toDouble();
          final longitude = (decoded['longitude'] as num?)?.toDouble();
          final name = decoded['name']?.toString().trim();
          if (latitude != null && longitude != null && name != null && name.isNotEmpty) {
            _weatherAutomaticLocation = false;
            _weatherSavedLatitude = latitude;
            _weatherSavedLongitude = longitude;
            _weatherSavedLocationName = name;
          }
        }
      }
    } catch (_) {}
    await _refreshWeather();
  }

  Future<void> _saveWeatherLocation() async {
    try {
      final file = File(_weatherLocationFilePath);
      await file.parent.create(recursive: true);
      await file.writeAsString(
        jsonEncode(
          _weatherAutomaticLocation
              ? <String, dynamic>{
                  'mode': 'automatic',
                  'savedAt': DateTime.now().toIso8601String(),
                }
              : <String, dynamic>{
                  'mode': 'manual',
                  'name': _weatherSavedLocationName,
                  'latitude': _weatherSavedLatitude,
                  'longitude': _weatherSavedLongitude,
                  'savedAt': DateTime.now().toIso8601String(),
                },
        ),
        flush: true,
      );
    } catch (_) {}
  }

  Future<void> _chooseWeatherLocation() async {
    final controller = TextEditingController(
      text: _weatherAutomaticLocation ? '' : (_weatherSavedLocationName ?? ''),
    );

    final choice = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.location_on_outlined, color: Color(0xff075985)),
            SizedBox(width: 10),
            Text('Weather Location'),
          ],
        ),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _weatherAutomaticLocation
                    ? 'Current default: Automatic location'
                    : 'Current default: ${_weatherSavedLocationName ?? _weatherLocation}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: controller,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'City or place',
                  hintText: 'Example: Varanasi, Lucknow, Delhi',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
                onSubmitted: (_) => Navigator.pop(dialogContext, 'manual'),
              ),
              const SizedBox(height: 10),
              const Text(
                'Choose a city to make it the default weather location. You can switch back to automatic detection at any time.',
                style: TextStyle(color: Colors.black54),
              ),
            ],
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.pop(dialogContext, 'automatic'),
            icon: const Icon(Icons.my_location),
            label: const Text('Use Automatic Location'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(dialogContext, 'manual'),
            icon: const Icon(Icons.save_outlined),
            label: const Text('Set Default'),
          ),
        ],
      ),
    );

    if (!mounted || choice == null) {
      controller.dispose();
      return;
    }

    if (choice == 'automatic') {
      setState(() {
        _weatherAutomaticLocation = true;
        _weatherSavedLocationName = null;
        _weatherSavedLatitude = null;
        _weatherSavedLongitude = null;
        _status = 'Weather location set to automatic';
      });
      await _saveWeatherLocation();
      controller.dispose();
      await _refreshWeather();
      return;
    }

    final query = controller.text.trim();
    controller.dispose();
    if (query.isEmpty) {
      if (mounted) setState(() => _status = 'Enter a city or place for weather');
      return;
    }

    if (mounted) {
      setState(() {
        _weatherLoading = true;
        _weatherCurrent = 'Finding $query...';
        _status = 'Finding weather location: $query';
      });
    }

    try {
      final uri = Uri.https(
        'geocoding-api.open-meteo.com',
        '/v1/search',
        <String, String>{
          'name': query,
          'count': '1',
          'language': 'en',
          'format': 'json',
        },
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) {
        throw HttpException('Location search HTTP ${response.statusCode}');
      }

      final decoded = jsonDecode(response.body);
      final results = decoded is Map && decoded['results'] is List
          ? decoded['results'] as List
          : const [];
      if (results.isEmpty || results.first is! Map) {
        throw const FormatException('No matching location found');
      }

      final result = results.first as Map;
      final latitude = (result['latitude'] as num?)?.toDouble();
      final longitude = (result['longitude'] as num?)?.toDouble();
      if (latitude == null || longitude == null) {
        throw const FormatException('Location coordinates unavailable');
      }

      final name = result['name']?.toString().trim() ?? query;
      final admin = result['admin1']?.toString().trim() ?? '';
      final country = result['country']?.toString().trim() ?? '';
      final parts = <String>[
        if (name.isNotEmpty) name,
        if (admin.isNotEmpty && admin != name) admin,
        if (country.isNotEmpty) country,
      ];
      final displayName = parts.isEmpty ? query : parts.join(', ');

      if (!mounted) return;
      setState(() {
        _weatherAutomaticLocation = false;
        _weatherSavedLocationName = displayName;
        _weatherSavedLatitude = latitude;
        _weatherSavedLongitude = longitude;
        _weatherLocation = displayName;
        _status = 'Default weather location set to $displayName';
      });
      await _saveWeatherLocation();
    } catch (e) {
      if (mounted) {
        setState(() {
          _weatherLoading = false;
          _weatherCurrent = 'Location not found';
          _weatherFeelsLike = 'Try a more specific city or place name';
          _status = 'Could not set weather location: $e';
        });
      }
      return;
    } finally {
      _weatherLoading = false;
    }

    await _refreshWeather();
  }

  Future<void> _refreshWeather({bool silent = false}) async {
    if (_weatherLoading) return;
    _weatherLoading = true;
    if (mounted && !silent) {
      setState(() {
        _weatherCurrent = 'Updating weather...';
      });
    }

    try {
      late final double latitude;
      late final double longitude;
      late final List<String> locationParts;

      if (!_weatherAutomaticLocation &&
          _weatherSavedLatitude != null &&
          _weatherSavedLongitude != null) {
        latitude = _weatherSavedLatitude!;
        longitude = _weatherSavedLongitude!;
        locationParts = <String>[
          if ((_weatherSavedLocationName ?? '').isNotEmpty) _weatherSavedLocationName!,
        ];
      } else {
        final locationResponse = await http
            .get(Uri.parse('https://ipwho.is/'))
            .timeout(const Duration(seconds: 8));
        if (locationResponse.statusCode != 200) {
          throw HttpException('Location HTTP ${locationResponse.statusCode}');
        }

        final locationData = jsonDecode(locationResponse.body);
        if (locationData is! Map || locationData['success'] == false) {
          throw const FormatException('Local location unavailable');
        }

        final autoLatitude = (locationData['latitude'] as num?)?.toDouble();
        final autoLongitude = (locationData['longitude'] as num?)?.toDouble();
        if (autoLatitude == null || autoLongitude == null) {
          throw const FormatException('Location coordinates unavailable');
        }
        latitude = autoLatitude;
        longitude = autoLongitude;

        final city = locationData['city']?.toString().trim() ?? '';
        final region = locationData['region']?.toString().trim() ?? '';
        final country = locationData['country']?.toString().trim() ?? '';
        locationParts = <String>[
          if (city.isNotEmpty) city,
          if (region.isNotEmpty && region != city) region,
          if (country.isNotEmpty) country,
        ];
      }

      final weatherUri = Uri.https(
        'api.open-meteo.com',
        '/v1/forecast',
        <String, String>{
          'latitude': latitude.toString(),
          'longitude': longitude.toString(),
          'current': 'temperature_2m,apparent_temperature,weather_code,wind_speed_10m',
          'daily': 'weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max',
          'forecast_days': '4',
          'timezone': 'auto',
        },
      );

      final weatherResponse =
          await http.get(weatherUri).timeout(const Duration(seconds: 10));
      if (weatherResponse.statusCode != 200) {
        throw HttpException('Weather HTTP ${weatherResponse.statusCode}');
      }

      final weatherData = jsonDecode(weatherResponse.body);
      if (weatherData is! Map) throw const FormatException('Weather response invalid');

      final current = weatherData['current'];
      final daily = weatherData['daily'];
      if (current is! Map || daily is! Map) {
        throw const FormatException('Weather data incomplete');
      }

      final temp = (current['temperature_2m'] as num?)?.toDouble();
      final feels = (current['apparent_temperature'] as num?)?.toDouble();
      final code = (current['weather_code'] as num?)?.toInt();
      final wind = (current['wind_speed_10m'] as num?)?.toDouble();

      final times = daily['time'] is List ? daily['time'] as List : const [];
      final codes = daily['weather_code'] is List ? daily['weather_code'] as List : const [];
      final maxTemps = daily['temperature_2m_max'] is List ? daily['temperature_2m_max'] as List : const [];
      final minTemps = daily['temperature_2m_min'] is List ? daily['temperature_2m_min'] as List : const [];
      final rain = daily['precipitation_probability_max'] is List
          ? daily['precipitation_probability_max'] as List
          : const [];

      final count = <int>[
        times.length,
        codes.length,
        maxTemps.length,
        minTemps.length,
        rain.length,
        4,
      ].reduce(math.min);

      final forecast = <_WeatherDay>[];
      for (var i = 0; i < count; i++) {
        final date = DateTime.tryParse(times[i]?.toString() ?? '');
        if (date == null) continue;
        forecast.add(
          _WeatherDay(
            date: date,
            code: (codes[i] as num?)?.toInt() ?? 0,
            maxTemp: (maxTemps[i] as num?)?.toDouble() ?? 0,
            minTemp: (minTemps[i] as num?)?.toDouble() ?? 0,
            rainChance: (rain[i] as num?)?.round() ?? 0,
          ),
        );
      }

      if (!mounted) return;
      setState(() {
        _weatherLocation =
            locationParts.isEmpty ? 'Local weather' : locationParts.join(', ');
        _weatherTemperature = temp;
        _weatherCode = code;
        _weatherCurrent = code == null
            ? (temp == null ? 'Weather available' : '${temp.round()}°C')
            : '${temp == null ? '' : '${temp.round()}°C • '}${_weatherDescription(code)}';
        _weatherFeelsLike = [
          if (feels != null) 'Feels ${feels.round()}°C',
          if (wind != null) 'Wind ${wind.round()} km/h',
        ].join(' • ');
        _weatherForecast = forecast;
        _weatherUpdatedAt = DateTime.now();
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _weatherLocation = 'Local weather';
        _weatherCurrent = 'Weather unavailable';
        _weatherFeelsLike = 'Click to retry';
        _weatherCode = null;
        _weatherTemperature = null;
      });
    } finally {
      _weatherLoading = false;
    }
  }

  Widget _localClockWeatherPanel() {
    return Container(
      constraints: const BoxConstraints(minWidth: 330, maxWidth: 370),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0x20000000),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _LocalClockPanel(),
          Container(
            width: 1,
            height: 50,
            margin: const EdgeInsets.symmetric(horizontal: 10),
            color: Colors.white24,
          ),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: _showWeatherForecast,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
                child: Row(
                  children: [
                    Icon(
                      _weatherIcon(_weatherCode),
                      color: const Color(0xffffdd80),
                      size: 26,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _weatherLocation,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 10.5,
                            ),
                          ),
                          Text(
                            _weatherCurrent,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xffffdd80),
                              fontWeight: FontWeight.w900,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            _weatherFeelsLike,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 9.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_weatherLoading)
                      const SizedBox(
                        width: 13,
                        height: 13,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.5,
                          color: Colors.white,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showWeatherForecast() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Row(
          children: [
            Icon(_weatherIcon(_weatherCode), color: const Color(0xff075985)),
            const SizedBox(width: 10),
            Expanded(child: Text('Local Weather • $_weatherLocation')),
          ],
        ),
        content: SizedBox(
          width: 620,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(_weatherIcon(_weatherCode), size: 40),
                title: Text(
                  _weatherCurrent,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                ),
                subtitle: Text(
                  [
                    if (_weatherFeelsLike.isNotEmpty) _weatherFeelsLike,
                    if (_weatherUpdatedAt != null)
                      'Updated ${_weatherUpdatedAt!.hour.toString().padLeft(2, '0')}:${_weatherUpdatedAt!.minute.toString().padLeft(2, '0')}',
                    _weatherAutomaticLocation
                        ? 'Location is estimated from this internet connection.'
                        : 'Using your saved default weather location.',
                  ].join('\n'),
                ),
              ),
              const Divider(),
              if (_weatherForecast.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(18),
                  child: Text('Forecast is not available. Use Refresh Weather to try again.'),
                )
              else
                ..._weatherForecast.map(
                  (day) => ListTile(
                    dense: true,
                    leading: Icon(_weatherIcon(day.code)),
                    title: Text(
                      '${_shortDay(day.date)} • ${_weatherDescription(day.code)}',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text('Rain chance ${day.rainChance}%'),
                    trailing: Text(
                      '${day.maxTemp.round()}° / ${day.minTemp.round()}°',
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.pop(dialogContext);
              unawaited(_chooseWeatherLocation());
            },
            icon: const Icon(Icons.location_on_outlined),
            label: const Text('Change Location'),
          ),
          TextButton.icon(
            onPressed: () {
              Navigator.pop(dialogContext);
              unawaited(_refreshWeather());
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Refresh Weather'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _startBrowser() async {
    if (_incognitoProcess) {
      _suppressSessionPersistence = true;
      _toolbarOrder = const <String>[
        'voice-type', 'home', 'learn', 'inside-kashi', 'google',
        'google-signin', 'incognito',
        'download', 'open-file', 'downloads', 'screenshot', 'privacy',
      ];
      try {
        await _prepareWebView2Environment();
        await _newTab('about:blank', false);
        if (mounted) {
          setState(() => _status =
              'Incognito: isolated private profile. Close this window to clear it.');
        }
      } catch (e) {
        if (mounted) {
          setState(() => _status = 'Incognito could not start securely: $e');
        }
      }
      return;
    }
    await _loadHistory();
    await _loadBookmarks();
    await _loadToolbarLayout();
    await _loadTabRotationSettings();
    await _prepareWebView2Environment();

    final timedUrl = _startupTimedUrl;
    final externalUrl = _startupExternalUrl;

    if (timedUrl != null && timedUrl.trim().isNotEmpty) {
      _suppressSessionPersistence = true;
      await _newTab(timedUrl, false);
      if (mounted) setState(() => _status = 'Timed site opened automatically');
    } else if (externalUrl != null && externalUrl.trim().isNotEmpty) {
      await _newTab(externalUrl);
      if (mounted) setState(() => _status = 'Opened link from Windows');
    } else {
      await _restorePreviousSessionOrStartFresh();
    }

    await _checkUpdate();
  }

  String get _historyFilePath => _appDataPath('browser_history.json');
  String get _bookmarksFilePath => _appDataPath('browser_bookmarks.json');
  String get _toolbarLayoutFilePath => _appDataPath('toolbar_layout.json');
  String get _tabRotationSettingsFilePath => _appDataPath('tab_rotation.json');
  String get _weatherLocationFilePath => _appDataPath('weather_location.json');
  String get _defaultPromptStateFilePath => _appDataPath('default_browser_prompt.json');

  Future<void> _loadToolbarLayout() async {
    try {
      final file = File(_toolbarLayoutFilePath);
      if (!await file.exists()) return;
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map) return;

      final rawOrder = decoded['order'];
      final rawHidden = decoded['hidden'];
      final rawCustom = decoded['customLinks'];

      _customToolbarLinks
        ..clear()
        ..addAll(
          rawCustom is List
              ? rawCustom.whereType<Map>().map((item) => <String, String>{
                    'id': item['id']?.toString() ?? '',
                    'label': item['label']?.toString() ?? '',
                    'url': item['url']?.toString() ?? '',
                  }).where((item) =>
                      item['id']!.startsWith('custom-link-') &&
                      item['label']!.trim().isNotEmpty &&
                      item['url']!.trim().isNotEmpty)
              : const Iterable<Map<String, String>>.empty(),
        );

      final validIds = <String>{
        ..._defaultToolbarOrder,
        ..._customToolbarLinks.map((item) => item['id']!),
      };

      final savedOrder = rawOrder is List
          ? rawOrder.map((e) => e.toString()).where(validIds.contains).toList()
          : <String>[];
      final completeOrder = <String>[
        if (!savedOrder.contains('voice-type')) 'voice-type',
        if (!savedOrder.contains('google-signin')) 'google-signin',
        ...savedOrder,
        ..._defaultToolbarOrder.where((id) => !savedOrder.contains(id)),
        ..._customToolbarLinks
            .map((item) => item['id']!)
            .where((id) => !savedOrder.contains(id)),
      ];

      final hidden = rawHidden is List
          ? rawHidden.map((e) => e.toString()).where(validIds.contains).toSet()
          : <String>{};

      if (!mounted) {
        _toolbarOrder = completeOrder;
        _hiddenToolbarItems
          ..clear()
          ..addAll(hidden);
        return;
      }

      setState(() {
        _toolbarOrder = completeOrder;
        _hiddenToolbarItems
          ..clear()
          ..addAll(hidden);
      });
    } catch (_) {}
  }

  Future<void> _saveToolbarLayout() async {
    if (_incognitoProcess) return;
    try {
      final file = File(_toolbarLayoutFilePath);
      await file.parent.create(recursive: true);
      await file.writeAsString(
        jsonEncode({
          'order': _toolbarOrder,
          'hidden': _hiddenToolbarItems.toList(),
          'customLinks': _customToolbarLinks,
          'savedAt': DateTime.now().toIso8601String(),
        }),
        flush: true,
      );
    } catch (_) {}
  }

  Future<void> _loadTabRotationSettings() async {
    try {
      final file = File(_tabRotationSettingsFilePath);
      if (!await file.exists()) return;
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map) return;
      final seconds = (decoded['seconds'] as num?)?.toInt();
      if (seconds != null) {
        _tabRotationSeconds = seconds.clamp(5, 600).toInt();
      }
    } catch (_) {}
  }

  Future<void> _saveTabRotationSettings() async {
    if (_incognitoProcess) return;
    try {
      final file = File(_tabRotationSettingsFilePath);
      await file.parent.create(recursive: true);
      await file.writeAsString(
        jsonEncode({
          'seconds': _tabRotationSeconds,
          'savedAt': DateTime.now().toIso8601String(),
        }),
        flush: true,
      );
    } catch (_) {}
  }

  void _resetToolbarLayout() {
    setState(() {
      _toolbarOrder = <String>[
        ..._defaultToolbarOrder,
        ..._customToolbarLinks.map((item) => item['id']!).where((id) => id.isNotEmpty),
      ];
      _hiddenToolbarItems.clear();
      _status = 'Toolbar restored to default layout';
    });
    unawaited(_saveToolbarLayout());
  }

  Future<bool> _defaultPromptShownForCurrentVersion() async {
    try {
      final file = File(_defaultPromptStateFilePath);
      if (!await file.exists()) return false;
      final decoded = jsonDecode(await file.readAsString());
      return decoded is Map && decoded['version']?.toString() == '3.7.0';
    } catch (_) {
      return false;
    }
  }

  Future<void> _markDefaultPromptShown() async {
    try {
      final file = File(_defaultPromptStateFilePath);
      await file.parent.create(recursive: true);
      await file.writeAsString(
        jsonEncode({
          'version': '3.7.0',
          'shownAt': DateTime.now().toIso8601String(),
        }),
        flush: true,
      );
    } catch (_) {}
  }

  Future<void> _loadBookmarks() async {
    try {
      final file = File(_bookmarksFilePath);
      if (!await file.exists()) return;
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! List) return;
      _bookmarks
        ..clear()
        ..addAll(
          decoded.whereType<Map>().map((item) => {
                'url': item['url']?.toString() ?? '',
                'title': item['title']?.toString() ?? '',
                'savedAt': item['savedAt']?.toString() ?? '',
              }).where((item) => item['url']!.isNotEmpty),
        );
    } catch (_) {}
  }

  Future<void> _saveBookmarks() async {
    if (_incognitoProcess) return;
    try {
      final file = File(_bookmarksFilePath);
      await file.parent.create(recursive: true);
      await file.writeAsString(jsonEncode(_bookmarks), flush: true);
    } catch (_) {}
  }

  Future<void> _bookmarkCurrentPage() async {
    if (_incognitoProcess) {
      if (mounted) setState(() => _status =
          'Bookmarks cannot be saved from incognito');
      return;
    }
    final tab = _tab;
    if (tab == null) return;
    final url = tab.url.trim();
    if (!(url.startsWith('http://') || url.startsWith('https://'))) {
      if (mounted) setState(() => _status = 'Open a web page before adding a bookmark');
      return;
    }

    final existing = _bookmarks.indexWhere((item) => item['url'] == url);
    if (existing >= 0) {
      if (mounted) setState(() => _status = 'This page is already bookmarked');
      return;
    }

    _bookmarks.insert(0, {
      'url': url,
      'title': tab.title.trim().isEmpty ? url : tab.title.trim(),
      'savedAt': DateTime.now().toIso8601String(),
    });
    await _saveBookmarks();
    if (mounted) setState(() => _status = 'Bookmark saved');
  }

  void _showBookmarks() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setLocalState) => AlertDialog(
          title: const Text('Bookmarks'),
          content: SizedBox(
            width: 720,
            height: 520,
            child: _bookmarks.isEmpty
                ? const Center(
                    child: Text('No bookmarks yet. Use Add Bookmark on any web page.'),
                  )
                : ListView.builder(
                    itemCount: _bookmarks.length,
                    itemBuilder: (context, index) {
                      final item = _bookmarks[index];
                      return ListTile(
                        leading: const Icon(Icons.bookmark),
                        title: Text(
                          item['title'] ?? item['url'] ?? 'Bookmark',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          item['url'] ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: () {
                          Navigator.pop(dialogContext);
                          _newTab(item['url'] ?? homeUrl);
                        },
                        trailing: IconButton(
                          tooltip: 'Delete bookmark',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            _bookmarks.removeAt(index);
                            await _saveBookmarks();
                            setLocalState(() {});
                            if (mounted) setState(() => _status = 'Bookmark deleted');
                          },
                        ),
                      );
                    },
                  ),
          ),
          actions: [
            TextButton.icon(
              onPressed: _bookmarks.isEmpty
                  ? null
                  : () async {
                      _bookmarks.clear();
                      await _saveBookmarks();
                      setLocalState(() {});
                      if (mounted) setState(() => _status = 'All bookmarks cleared');
                    },
              icon: const Icon(Icons.delete_sweep),
              label: const Text('Clear All'),
            ),
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(dialogContext);
                _bookmarkCurrentPage();
              },
              icon: const Icon(Icons.bookmark_add),
              label: const Text('Add Current Page'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _loadHistory() async {
    try {
      final file = File(_historyFilePath);
      if (!await file.exists()) return;
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! List) return;
      _history
        ..clear()
        ..addAll(
          decoded.whereType<Map>().map((item) => {
                'url': item['url']?.toString() ?? '',
                'title': item['title']?.toString() ?? '',
                'visitedAt': item['visitedAt']?.toString() ?? '',
              }).where((item) => item['url']!.isNotEmpty),
        );
    } catch (_) {}
  }

  Future<void> _saveHistory() async {
    if (_incognitoProcess) return;
    try {
      final file = File(_historyFilePath);
      await file.parent.create(recursive: true);
      await file.writeAsString(jsonEncode(_history.take(100).toList()), flush: true);
    } catch (_) {}
  }

  void _addHistory(String url, String title) {
    if (_incognitoProcess) return;
    if (!(url.startsWith('http://') || url.startsWith('https://'))) return;
    _history.removeWhere((item) => item['url'] == url);
    _history.insert(0, {
      'url': url,
      'title': title.trim().isEmpty ? url : title.trim(),
      'visitedAt': DateTime.now().toIso8601String(),
    });
    if (_history.length > 100) _history.removeRange(100, _history.length);
    unawaited(_saveHistory());
  }

  void _showHistory() {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Browsing History'),
        content: SizedBox(
          width: 700,
          height: 520,
          child: _history.isEmpty
              ? const Center(child: Text('No browsing history yet.'))
              : ListView.builder(
                  itemCount: _history.length,
                  itemBuilder: (context, index) {
                    final item = _history[index];
                    final visited = DateTime.tryParse(item['visitedAt'] ?? '');
                    final timeText = visited == null
                        ? ''
                        : '${visited.toLocal().day.toString().padLeft(2, '0')}/'
                            '${visited.toLocal().month.toString().padLeft(2, '0')}/'
                            '${visited.toLocal().year} '
                            '${visited.toLocal().hour.toString().padLeft(2, '0')}:'
                            '${visited.toLocal().minute.toString().padLeft(2, '0')}';
                    return ListTile(
                      leading: const Icon(Icons.history),
                      title: Text(
                        item['title'] ?? item['url'] ?? 'Page',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '${item['url'] ?? ''}${timeText.isEmpty ? '' : '\n$timeText'}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        _newTab(item['url'] ?? homeUrl);
                      },
                    );
                  },
                ),
        ),
        actions: [
          TextButton.icon(
            onPressed: _history.isEmpty
                ? null
                : () async {
                    _history.clear();
                    await _saveHistory();
                    if (mounted) {
                      Navigator.pop(context);
                      setState(() => _status = 'Browsing history cleared');
                    }
                  },
            icon: const Icon(Icons.delete_sweep),
            label: const Text('Clear History'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  String get _sessionFilePath {
    final base = Platform.environment['APPDATA'] ?? Directory.current.path;
    return '$base\\LearnWithChampakDesktop\\browser_session.json';
  }

  Future<Map<String, dynamic>?> _readSavedSession() async {
    try {
      final file = File(_sessionFilePath);
      if (!await file.exists()) return null;
      final decoded = jsonDecode(await file.readAsString());
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> _sessionSnapshot() => {
        'savedAt': DateTime.now().toIso8601String(),
        'current': _current,
        'tabs': _tabs
            .map((tab) => {
                  'title': tab.title,
                  'url': tab.url,
                  'privacyBlur': tab.privacyBlur,
                })
            .toList(),
      };

  void _scheduleSessionSave() {
    if (_incognitoProcess || _restoringSession || _suppressSessionPersistence) return;
    _sessionSaveTimer?.cancel();
    _sessionSaveTimer = Timer(const Duration(milliseconds: 250), _saveSessionNow);
  }

  Future<void> _saveSessionNow() async {
    if (_incognitoProcess || _restoringSession || _suppressSessionPersistence || _tabs.isEmpty) return;
    try {
      final file = File(_sessionFilePath);
      await file.parent.create(recursive: true);
      await file.writeAsString(jsonEncode(_sessionSnapshot()), flush: true);
    } catch (_) {}
  }

  void _saveSessionNowSync() {
    if (_incognitoProcess || _restoringSession || _suppressSessionPersistence || _tabs.isEmpty) return;
    try {
      final file = File(_sessionFilePath);
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(jsonEncode(_sessionSnapshot()), flush: true);
    } catch (_) {}
  }

  Future<void> _deleteSavedSession() async {
    _sessionSaveTimer?.cancel();
    try {
      final file = File(_sessionFilePath);
      if (await file.exists()) await file.delete();
    } catch (_) {}
  }

  Future<void> _restorePreviousSessionOrStartFresh() async {
    if (_incognitoProcess) {
      await _newTab('about:blank', false);
      return;
    }
    final saved = await _readSavedSession();
    final rawTabs = saved?['tabs'];
    final savedTabs = rawTabs is List
        ? rawTabs
            .whereType<Map>()
            .map((item) => <String, dynamic>{
                  'title': item['title']?.toString() ?? 'Tab',
                  'url': item['url']?.toString() ?? '',
                  'privacyBlur': item['privacyBlur'] == true,
                })
            .where((item) => (item['url']?.toString() ?? '').isNotEmpty && item['url'] != 'about:blank')
            .toList()
        : <Map<String, dynamic>>[];

    if (savedTabs.isEmpty) {
      await _newTab('about:blank');
      return;
    }

    if (!mounted) return;
    final reopen = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('Previous browsing session found'),
        content: Text(
          '${savedTabs.length} ${savedTabs.length == 1 ? 'tab was' : 'tabs were'} still open when Learn With Champak Desktop last closed.\n\n'
          'Reopen them, or discard the old session and start with a blank tab?',
        ),
        actions: [
          TextButton.icon(
            autofocus: true,
            onPressed: () => Navigator.pop(context, false),
            icon: const Icon(Icons.delete_outline),
            label: const Text('DISCARD & START FRESH'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(context, true),
            icon: const Icon(Icons.restore),
            label: Text('REOPEN ${savedTabs.length} ${savedTabs.length == 1 ? 'TAB' : 'TABS'}'),
          ),
        ],
      ),
    );

    if (reopen != true) {
      await _deleteSavedSession();
      await _newTab('about:blank');
      if (mounted) setState(() => _status = 'Previous tabs discarded');
      return;
    }

    _restoringSession = true;
    try {
      for (final item in savedTabs) {
        await _newTab(item['url']!.toString(), false, item['privacyBlur'] == true);
      }
      if (_tabs.isNotEmpty) {
        final savedCurrent = saved?['current'];
        final desired = savedCurrent is int ? savedCurrent : 0;
        _current = desired.clamp(0, _tabs.length - 1).toInt();
        _addressController.text = _tab?.url == 'about:blank' ? '' : (_tab?.url ?? '');
      }
    } finally {
      _restoringSession = false;
    }
    await _saveSessionNow();
    if (mounted) setState(() => _status = 'Previous session restored');
  }

  static const _timedTaskName = 'LearnWithChampakTimedSite';

  String get _timedSiteFilePath {
    final base = Platform.environment['APPDATA'] ?? Directory.current.path;
    return '$base\\LearnWithChampakDesktop\\timed_site.json';
  }

  Future<Map<String, dynamic>?> _readTimedSiteConfig() async {
    try {
      final file = File(_timedSiteFilePath);
      if (!await file.exists()) return null;
      final value = jsonDecode(await file.readAsString());
      return value is Map<String, dynamic> ? value : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeTimedSiteConfig(Map<String, dynamic> value) async {
    final file = File(_timedSiteFilePath);
    await file.parent.create(recursive: true);
    await file.writeAsString(jsonEncode(value), flush: true);
  }

  Future<void> _deleteTimedSiteConfig() async {
    try {
      final file = File(_timedSiteFilePath);
      if (await file.exists()) await file.delete();
    } catch (_) {}
  }

  Future<bool> _createTimedSiteTask({
    required String url,
    required String mode,
    required TimeOfDay dailyTime,
    required int intervalMinutes,
  }) async {
    final normalised = _normaliseUrl(url);
    final uri = Uri.tryParse(normalised);
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) return false;

    final exe = Platform.resolvedExecutable;
    final taskCommand = '"$exe" --timed-open "$normalised"';
    final args = <String>[
      '/Create',
      '/F',
      '/TN',
      _timedTaskName,
      '/TR',
      taskCommand,
    ];

    if (mode == 'interval') {
      if (intervalMinutes < 1 || intervalMinutes > 1439) return false;
      args.addAll(['/SC', 'MINUTE', '/MO', '$intervalMinutes']);
    } else {
      final hh = dailyTime.hour.toString().padLeft(2, '0');
      final mm = dailyTime.minute.toString().padLeft(2, '0');
      args.addAll(['/SC', 'DAILY', '/ST', '$hh:$mm']);
    }

    try {
      final result = await Process.run('schtasks.exe', args, runInShell: false);
      if (result.exitCode != 0) {
        if (mounted) setState(() => _status = 'Could not create Windows timed task: ${result.stderr}');
        return false;
      }
      await _writeTimedSiteConfig({
        'enabled': true,
        'url': normalised,
        'mode': mode,
        'hour': dailyTime.hour,
        'minute': dailyTime.minute,
        'intervalMinutes': intervalMinutes,
      });
      return true;
    } catch (e) {
      if (mounted) setState(() => _status = 'Timed task error: $e');
      return false;
    }
  }

  Future<void> _disableTimedSiteTask() async {
    try {
      await Process.run(
        'schtasks.exe',
        ['/Delete', '/F', '/TN', _timedTaskName],
        runInShell: false,
      );
    } catch (_) {}
    await _deleteTimedSiteConfig();
    if (mounted) setState(() => _status = 'Timed site opening disabled');
  }

  String _timedConfigSummary(Map<String, dynamic>? config) {
    if (config == null || config['enabled'] != true) return 'No timed site is configured.';
    final url = config['url']?.toString() ?? '';
    final mode = config['mode']?.toString() ?? 'daily';
    if (mode == 'interval') {
      return 'Every ${config['intervalMinutes'] ?? '?'} minutes → $url';
    }
    final h = (config['hour'] as num?)?.toInt() ?? 0;
    final m = (config['minute'] as num?)?.toInt() ?? 0;
    return 'Daily at ${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')} → $url';
  }

  Future<void> _showTimedSiteDialog() async {
    if (_incognitoProcess) return;
    final config = await _readTimedSiteConfig();
    if (!mounted) return;

    final currentUrl = _tab?.url;
    final urlController = TextEditingController(
      text: config?['url']?.toString() ??
          ((currentUrl != null && currentUrl != 'about:blank') ? currentUrl : homeUrl),
    );
    final intervalController = TextEditingController(
      text: (config?['intervalMinutes'] ?? 30).toString(),
    );
    var mode = config?['mode']?.toString() == 'interval' ? 'interval' : 'daily';
    var dailyTime = TimeOfDay(
      hour: (config?['hour'] as num?)?.toInt() ?? TimeOfDay.now().hour,
      minute: (config?['minute'] as num?)?.toInt() ?? TimeOfDay.now().minute,
    );
    var saving = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setLocalState) => AlertDialog(
          title: const Text('Timed Site Open'),
          content: SizedBox(
            width: 560,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(_timedConfigSummary(config)),
                const SizedBox(height: 14),
                TextField(
                  controller: urlController,
                  decoration: const InputDecoration(
                    labelText: 'Website URL',
                    hintText: 'https://example.com',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: mode,
                  decoration: const InputDecoration(
                    labelText: 'Open mode',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'daily', child: Text('Daily at a fixed time')),
                    DropdownMenuItem(value: 'interval', child: Text('Repeat at an interval')),
                  ],
                  onChanged: (value) {
                    if (value != null) setLocalState(() => mode = value);
                  },
                ),
                const SizedBox(height: 12),
                if (mode == 'daily')
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Daily time'),
                    subtitle: Text(dailyTime.format(dialogContext)),
                    trailing: FilledButton.icon(
                      onPressed: () async {
                        final picked = await showTimePicker(
                          context: dialogContext,
                          initialTime: dailyTime,
                        );
                        if (picked != null) setLocalState(() => dailyTime = picked);
                      },
                      icon: const Icon(Icons.schedule),
                      label: const Text('Choose'),
                    ),
                  )
                else
                  TextField(
                    controller: intervalController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Interval in minutes',
                      helperText: '1–1439 minutes',
                      border: OutlineInputBorder(),
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            if (config != null)
              TextButton.icon(
                onPressed: saving
                    ? null
                    : () async {
                        setLocalState(() => saving = true);
                        await _disableTimedSiteTask();
                        if (dialogContext.mounted) Navigator.pop(dialogContext);
                      },
                icon: const Icon(Icons.timer_off),
                label: const Text('Disable'),
              ),
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton.icon(
              onPressed: saving
                  ? null
                  : () async {
                      final interval = int.tryParse(intervalController.text.trim()) ?? 0;
                      final url = _normaliseUrl(urlController.text);
                      final uri = Uri.tryParse(url);
                      if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
                        setState(() => _status = 'Enter a valid http/https URL');
                        return;
                      }
                      if (mode == 'interval' && (interval < 1 || interval > 1439)) {
                        setState(() => _status = 'Interval must be between 1 and 1439 minutes');
                        return;
                      }
                      setLocalState(() => saving = true);
                      final ok = await _createTimedSiteTask(
                        url: url,
                        mode: mode,
                        dailyTime: dailyTime,
                        intervalMinutes: interval,
                      );
                      if (!mounted) return;
                      if (ok) {
                        setState(() {
                          _status = mode == 'daily'
                              ? 'Timed site scheduled daily at ${dailyTime.format(context)}'
                              : 'Timed site scheduled every $interval minutes';
                        });
                        if (dialogContext.mounted) Navigator.pop(dialogContext);
                      } else {
                        setLocalState(() => saving = false);
                      }
                    },
              icon: const Icon(Icons.alarm_add),
              label: Text(saving ? 'Saving...' : 'Save Schedule'),
            ),
          ],
        ),
      ),
    );

    urlController.dispose();
    intervalController.dispose();
  }

  Future<void> _prepareWebView2Environment() async {
    try {
      final String userDataPath;
      if (_incognitoProcess) {
        // Every incognito window runs in a separate process with its own
        // WebView2 data folder. Ordinary cookies and logins are never shared.
        final folder = await Directory.systemTemp.createTemp('champaks_browser_incognito_');
        _incognitoProfilePath = folder.path;
        userDataPath = folder.path;
      } else {
        final base = Platform.environment['APPDATA'] ?? Directory.current.path;
        userDataPath = '$base\\LearnWithChampakDesktop\\WebView2UserData';
        await Directory(userDataPath).create(recursive: true);
      }
      await WebviewController.initializeEnvironment(
        userDataPath: userDataPath,
        additionalArguments: '--enable-features=NetworkService',
      );
      if (_incognitoProcess) _incognitoEnvironmentReady = true;
      if (mounted) setState(() => _status = _incognitoProcess
          ? 'Private WebView2 environment ready'
          : 'WebView2 session storage ready');
    } catch (e) {
      // Fail closed: an incognito session must NEVER use the normal profile.
      if (_incognitoProcess) rethrow;
      if (mounted) setState(() => _status = 'WebView2 default session will be used: $e');
    }
  }

  Future<void> _deleteIncognitoProfile() async {
    final path = _incognitoProfilePath;
    if (!_incognitoProcess || path == null) return;
    final profile = Directory(path);
    // WebView2 may briefly retain file handles after closing its controllers.
    for (var attempt = 0; attempt < 12; attempt++) {
      try {
        if (await profile.exists()) await profile.delete(recursive: true);
        _incognitoProfilePath = null;
        return;
      } catch (_) {
        await Future<void>.delayed(const Duration(milliseconds: 300));
      }
    }
  }

  Future<void> _openIncognitoTab() async {
    if (_incognitoProcess) {
      await _newTab('about:blank', false);
      return;
    }
    try {
      // WebviewController shares a profile within a process. Keep private
      // browsing in a separate private window and separate process.
      await Process.start(
        Platform.resolvedExecutable,
        const ['--incognito'],
        mode: ProcessStartMode.detached,
        runInShell: false,
      );
      if (mounted) setState(() => _status = 'Incognito window opened');
    } catch (e) {
      if (mounted) setState(() => _status = 'Could not open incognito: $e');
    }
  }

  Future<void> _saveWindowBoundsNow() async {
    if (_incognitoProcess) return;
    try {
      final bounds = await windowManager.getBounds();
      if (bounds.width >= 300 && bounds.height >= 300) {
        await _writeWindowBounds(bounds);
      }
    } catch (_) {}
  }

  void _scheduleWindowBoundsSave() {
    if (_incognitoProcess) return;
    _windowBoundsSaveTimer?.cancel();
    _windowBoundsSaveTimer = Timer(
      const Duration(milliseconds: 250),
      () => unawaited(_saveWindowBoundsNow()),
    );
  }

  @override
  void onWindowFocus() {
    _windowHasFocus = true;
    if (mounted) {
      setState(() => _privacyHidden = false);
    }
    if (!_incognitoProcess) unawaited(_refreshDefaultBrowserState());
  }

  @override
  void onWindowBlur() {
    _windowHasFocus = false;
    if (mounted) {
      setState(() => _privacyHidden = _tab?.privacyBlur == true);
    }
  }

  @override
  void onWindowMove() => _scheduleWindowBoundsSave();

  @override
  void onWindowResize() => _scheduleWindowBoundsSave();

  @override
  void onWindowMoved() => _scheduleWindowBoundsSave();

  @override
  void onWindowResized() => _scheduleWindowBoundsSave();

  @override
  void onWindowClose() async {
    _windowBoundsSaveTimer?.cancel();
    if (_incognitoProcess) {
      _sessionSaveTimer?.cancel();
      for (final tab in _tabs) {
        try {
          await tab.controller.dispose();
        } catch (_) {}
      }
      _tabs.clear();
      await _deleteIncognitoProfile();
    } else {
      await _saveWindowBoundsNow();
      await _saveSessionNow();
    }
    await windowManager.setPreventClose(false);
    await windowManager.destroy();
  }

  @override
  void dispose() {
    _windowBoundsSaveTimer?.cancel();
    _sessionSaveTimer?.cancel();
    _weatherRefreshTimer?.cancel();
    _tabRotationTimer?.cancel();
    windowManager.removeListener(this);
    HardwareKeyboard.instance.removeHandler(_handleVoiceKeyboardShortcut);
    _saveSessionNowSync();
    _addressController.dispose();
    _addressFocusNode.dispose();
    for (final tab in _tabs) {
      tab.controller.dispose();
    }
    super.dispose();
  }

  Future<void> _newTab([
    String url = homeUrl,
    bool saveSession = true,
    bool privacyBlur = false,
  ]) async {
    if (_incognitoProcess && !_incognitoEnvironmentReady) {
      if (mounted) setState(() =>
          _status = 'Cannot open a private tab: isolated profile unavailable');
      return;
    }
    final safeUrl = _normaliseUrl(url);
    final controller = WebviewController();
    final tab = BrowserTab(
      controller: controller,
      title: 'New Tab',
      url: safeUrl,
      privacyBlur: privacyBlur,
    );

    setState(() {
      _tabs.add(tab);
      _current = _tabs.length - 1;
      _addressController.text = safeUrl == 'about:blank' ? '' : safeUrl;
      _status = 'Opening new tab...';
    });
    if (saveSession) _scheduleSessionSave();

    try {
      await controller.initialize();
      await controller.setBackgroundColor(Colors.white);
      await controller.setPopupWindowPolicy(WebviewPopupWindowPolicy.allow);
      await controller.setUserAgent(desktopUserAgent);
      await controller.addScriptToExecuteOnDocumentCreated(newTabLinkScript);
      await controller.addScriptToExecuteOnDocumentCreated(
        voiceTypingTargetScript.replaceAll(
          '__LWC_VOICE_TOKEN__', jsonEncode(_voiceHotkeyToken),
        ),
      );

      controller.webMessage.listen(_handleWebMessage);

      controller.url.listen((value) {
        if (value.isEmpty) return;
        final previousUrl = tab.url;
        tab.url = value;
        // Google explicitly blocks authentication in embedded WebView2.
        // Offer to restart sign-in in a supported full browser instead.
        if (_isGoogleAuthUrl(value) && !tab.googleAuthHelpShown) {
          tab.googleAuthHelpShown = true;
          final sourceUri = Uri.tryParse(previousUrl);
          final source = sourceUri != null &&
                  (sourceUri.scheme == 'https' || sourceUri.scheme == 'http') &&
                  !_isGoogleAuthUrl(previousUrl)
              ? previousUrl : null;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _tabs.contains(tab)) {
              _showGoogleSignInHelp(sourceUrl: source);
            }
          });
        }
        _addHistory(value, tab.title);
        _scheduleSessionSave();
        if (mounted && _tab == tab) {
          setState(() => _addressController.text = value == 'about:blank' ? '' : value);
        }
      });

      controller.title.listen((value) {
        if (value.isNotEmpty) {
          tab.title = value;
          _addHistory(tab.url, value);
        }
        _scheduleSessionSave();
        if (mounted) setState(() {});
      });

      controller.loadingState.listen((state) {
        if (mounted && _tab == tab) {
          setState(() => _status = state == LoadingState.loading ? 'Loading...' : 'Ready');
        }
      });

      controller.onDownloadEvent.listen((event) {
        if (event.resultFilePath.isNotEmpty) {
          _lastDownloadedPath = event.resultFilePath;
        }
        if (!mounted) return;
        if (event.kind == WebviewDownloadEventKind.downloadStarted) {
          setState(() => _status = 'Download started');
        } else if (event.kind == WebviewDownloadEventKind.downloadCompleted) {
          setState(() => _status = 'Download complete: ' + event.resultFilePath);
        } else if (event.kind == WebviewDownloadEventKind.downloadProgress &&
            event.totalBytesToReceive > 0) {
          final percent = ((event.bytesReceived * 100) / event.totalBytesToReceive).round();
          setState(() => _status = 'Downloading... ' + percent.toString() + '%');
        }
      });

      await controller.loadUrl(safeUrl);
      tab.ready = true;
      if (saveSession) _scheduleSessionSave();
      if (mounted) setState(() => _status = 'Ready');
    } catch (e) {
      if (mounted) setState(() => _status = 'WebView2 is required. Error: $e');
    }
  }

  bool _handleVoiceKeyboardShortcut(KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.keyM) return false;
    final keys = HardwareKeyboard.instance.logicalKeysPressed;
    final control = keys.contains(LogicalKeyboardKey.controlLeft) ||
        keys.contains(LogicalKeyboardKey.controlRight);
    final alt = keys.contains(LogicalKeyboardKey.altLeft) ||
        keys.contains(LogicalKeyboardKey.altRight);
    if (!control || !alt) return false;
    unawaited(_startVoiceTyping(addressBar: _addressFocusNode.hasFocus));
    return true;
  }

  Future<void> _startVoiceTyping({required bool addressBar}) async {
    if (_voiceTypingLaunching || !mounted) return;
    _voiceTypingLaunching = true;
    try {
      if (addressBar) {
        await WebviewController.releaseFocus();
        if (!mounted) return;
        _addressFocusNode.requestFocus();
        _addressController.selection = TextSelection(
          baseOffset: 0,
          extentOffset: _addressController.text.length,
        );
      } else {
        final tab = _tab;
        if (tab == null || !tab.ready) {
          setState(() => _status = 'Open a website text box before using Voice Type');
          return;
        }
        // Flutter toolbar buttons steal native focus from WebView2. Restore
        // the previously focused page input before sending the Windows hotkey.
        FocusManager.instance.primaryFocus?.unfocus();
        final result = await tab.controller.executeScript(
          'window.__lwcRestoreVoiceTarget ? '
          'window.__lwcRestoreVoiceTarget() : false;',
        );
        if (result != true && result.toString() != 'true') {
          if (mounted) setState(() => _status =
              'Click a website text field first (password fields are excluded)');
          return;
        }
        await tab.controller.focus();
      }

      // Ctrl+Alt+M may still be releasing; avoid injecting Ctrl+Alt+Win+H.
      await Future<void>.delayed(const Duration(milliseconds: 250));
      if (!mounted) return;
      WindowsVoiceTyping.openForFocusedField();
      setState(() => _status =
          'Windows voice typing requested. Speak when Windows shows Listening. '
          'Use its microphone control to stop. Change language with Win+Space.');
    } catch (error) {
      if (mounted) setState(() => _status =
          'Could not start Windows voice typing: $error');
    } finally {
      _voiceTypingLaunching = false;
    }
  }

  void _voiceTypeAddressBar() {
    unawaited(_startVoiceTyping(addressBar: true));
  }

  void _voiceTypeWebsiteField() {
    unawaited(_startVoiceTyping(addressBar: false));
  }

  void _handleWebMessage(dynamic message) {
    try {
      final Object? decoded = message is String ? jsonDecode(message) : message;
      if (decoded is! Map) return;

      final type = decoded['type']?.toString() ?? '';
      if (type == 'lwc-voice-hotkey') {
        if (decoded['token'] != _voiceHotkeyToken ||
            !_windowHasFocus || _controller?.hasNativeFocus != true) return;
        unawaited(_startVoiceTyping(addressBar: false));
        return;
      }
      if (type == 'lwc-open-new-tab') {
        final url = decoded['url']?.toString() ?? '';
        if (!_isInternalTabUrl(url)) return;
        if (_isGoogleAuthUrl(url)) {
          _showGoogleSignInHelp(sourceUrl: decoded['sourceUrl']?.toString());
          return;
        }
        _newTab(url);
        if (mounted) setState(() => _status = 'Opened link in a new app tab');
        return;
      }

      if (type == 'lwc-context-menu') {
        final x = (decoded['x'] as num?)?.toDouble() ?? 0;
        final y = (decoded['y'] as num?)?.toDouble() ?? 0;
        final linkUrl = decoded['linkUrl']?.toString() ?? '';
        final selectedText = decoded['selectedText']?.toString() ?? '';
        final pageUrl = decoded['pageUrl']?.toString() ?? (_tab?.url ?? '');
        unawaited(
          _showWebContextMenu(
            x: x,
            y: y,
            linkUrl: linkUrl,
            selectedText: selectedText,
            pageUrl: pageUrl,
          ),
        );
      }
    } catch (_) {}
  }


  String get _screenshotsDirectoryPath {
    final userProfile = Platform.environment['USERPROFILE'];
    if (userProfile != null && userProfile.trim().isNotEmpty) {
      return '$userProfile\\Pictures\\Learn With Champak Screenshots';
    }
    return '$_downloadsDirectoryPath\\Learn With Champak Screenshots';
  }

  String _safeScreenshotFilePart(String value) {
    var cleaned = value
        .replaceAll(RegExp(r'[<>:"/\\|?*]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (cleaned.isEmpty) cleaned = 'Tab';
    if (cleaned.length > 70) cleaned = cleaned.substring(0, 70).trim();
    return cleaned;
  }

  Future<void> _openScreenshotFile(String path) async {
    final file = File(path);
    if (!await file.exists()) {
      if (mounted) setState(() => _status = 'Screenshot file not found');
      return;
    }

    try {
      final launched = await launchUrl(
        Uri.file(file.path, windows: true),
        mode: LaunchMode.externalApplication,
      );
      if (launched) return;
    } catch (_) {}

    try {
      await Process.start(
        'rundll32.exe',
        <String>['url.dll,FileProtocolHandler', file.path],
        runInShell: false,
      );
      return;
    } catch (_) {}

    try {
      await Process.start('explorer.exe', <String>[file.path], runInShell: false);
    } catch (_) {
      if (mounted) setState(() => _status = 'Could not open screenshot image');
    }
  }

  Future<void> _openScreenshotsFolder() async {
    try {
      final directory = Directory(_screenshotsDirectoryPath);
      await directory.create(recursive: true);
      await Process.start('explorer.exe', <String>[directory.path], runInShell: false);
    } catch (_) {}
  }

  Future<void> _takeTabScreenshot() async {
    final tab = _tab;
    if (tab == null || !tab.ready) {
      if (mounted) setState(() => _status = 'Open a tab before taking a screenshot');
      return;
    }

    if (mounted) setState(() => _status = 'Taking tab screenshot...');

    try {
      await WidgetsBinding.instance.endOfFrame;
      final renderObject = _webViewAreaKey.currentContext?.findRenderObject();
      if (renderObject is! RenderRepaintBoundary) {
        throw StateError('Tab capture area is not ready');
      }

      final media = MediaQuery.maybeOf(context);
      final pixelRatio = (media?.devicePixelRatio ?? 1.0).clamp(1.0, 2.0).toDouble();
      final image = await renderObject.toImage(pixelRatio: pixelRatio);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();

      if (png == null) {
        throw StateError('Could not encode screenshot');
      }

      final now = DateTime.now();
      String two(int value) => value.toString().padLeft(2, '0');
      final stamp =
          '${now.year}-${two(now.month)}-${two(now.day)}_${two(now.hour)}-${two(now.minute)}-${two(now.second)}';
      final title = _safeScreenshotFilePart(tab.title);
      final directory = Directory(_screenshotsDirectoryPath);
      await directory.create(recursive: true);

      var file = File('${directory.path}\\$stamp - $title.png');
      var suffix = 2;
      while (await file.exists()) {
        file = File('${directory.path}\\$stamp - $title ($suffix).png');
        suffix++;
      }
      await file.writeAsBytes(png.buffer.asUint8List(), flush: true);

      if (!mounted) return;
      setState(() => _status = 'Tab screenshot saved: ${file.uri.pathSegments.last}');

      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.camera_alt_outlined, color: Color(0xff075985)),
              SizedBox(width: 10),
              Text('Tab Screenshot Saved'),
            ],
          ),
          content: SizedBox(
            width: 560,
            child: SelectableText(
              file.path,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          actions: [
            TextButton.icon(
              onPressed: () async {
                Navigator.pop(dialogContext);
                await _openScreenshotsFolder();
              },
              icon: const Icon(Icons.folder_open),
              label: const Text('Open Folder'),
            ),
            TextButton.icon(
              onPressed: () async {
                Navigator.pop(dialogContext);
                await _openScreenshotFile(file.path);
              },
              icon: const Icon(Icons.image_outlined),
              label: const Text('Open Image'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() => _status = 'Could not take tab screenshot: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Screenshot failed: $e')),
        );
      }
    }
  }

  Future<void> _showWebContextMenu({
    required double x,
    required double y,
    required String linkUrl,
    required String selectedText,
    required String pageUrl,
  }) async {
    if (!mounted) return;

    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox?;
    final webBox = _webViewAreaKey.currentContext?.findRenderObject() as RenderBox?;
    if (overlay == null) return;

    final anchor = webBox?.localToGlobal(Offset(x, y)) ??
        Offset(overlay.size.width / 2, overlay.size.height / 2);
    final left = anchor.dx
        .clamp(0.0, math.max(0.0, overlay.size.width - 1))
        .toDouble();
    final top = anchor.dy
        .clamp(0.0, math.max(0.0, overlay.size.height - 1))
        .toDouble();
    final position = RelativeRect.fromRect(
      Rect.fromLTWH(left, top, 1, 1),
      Offset.zero & overlay.size,
    );

    final hasLink = _isInternalTabUrl(linkUrl);
    final hasSelection = selectedText.trim().isNotEmpty;
    final items = <PopupMenuEntry<String>>[];

    if (hasLink) {
      items.addAll(const [
        PopupMenuItem(value: 'link-here', child: ListTile(leading: Icon(Icons.open_in_browser), title: Text('Open Link Here'), dense: true)),
        PopupMenuItem(value: 'link-tab', child: ListTile(leading: Icon(Icons.add_box), title: Text('Open Link in New Tab'), dense: true)),
        PopupMenuItem(value: 'link-copy', child: ListTile(leading: Icon(Icons.link), title: Text('Copy Link Address'), dense: true)),
        PopupMenuItem(value: 'link-download', child: ListTile(leading: Icon(Icons.download), title: Text('Download Link'), dense: true)),
        PopupMenuItem(value: 'link-outside', child: ListTile(leading: Icon(Icons.open_in_new), title: Text('Open Link Outside'), dense: true)),
        PopupMenuDivider(),
      ]);
    }

    if (hasSelection) {
      items.addAll(const [
        PopupMenuItem(value: 'selection-copy', child: ListTile(leading: Icon(Icons.copy), title: Text('Copy Selected Text'), dense: true)),
        PopupMenuItem(value: 'selection-search', child: ListTile(leading: Icon(Icons.search), title: Text('Search Selected Text'), dense: true)),
        PopupMenuDivider(),
      ]);
    }

    items.addAll([
      const PopupMenuItem(value: 'back', child: ListTile(leading: Icon(Icons.arrow_back), title: Text('Back'), dense: true)),
      const PopupMenuItem(value: 'forward', child: ListTile(leading: Icon(Icons.arrow_forward), title: Text('Forward'), dense: true)),
      const PopupMenuItem(value: 'reload', child: ListTile(leading: Icon(Icons.refresh), title: Text('Reload'), dense: true)),
      const PopupMenuDivider(),
      const PopupMenuItem(value: 'bookmark', child: ListTile(leading: Icon(Icons.bookmark_add), title: Text('Bookmark This Page'), dense: true)),
      const PopupMenuItem(value: 'copy-page', child: ListTile(leading: Icon(Icons.content_copy), title: Text('Copy Page Address'), dense: true)),
      const PopupMenuItem(value: 'download-page', child: ListTile(leading: Icon(Icons.download_for_offline), title: Text('Download Current Page/File'), dense: true)),
      const PopupMenuItem(value: 'screenshot', child: ListTile(leading: Icon(Icons.camera_alt_outlined), title: Text('Take Tab Screenshot'), dense: true)),
      const PopupMenuItem(value: 'downloads', child: ListTile(leading: Icon(Icons.folder_open), title: Text('Open Downloads'), dense: true)),
      const PopupMenuItem(value: 'outside-page', child: ListTile(leading: Icon(Icons.launch), title: Text('Open Page Outside'), dense: true)),
      const PopupMenuDivider(),
      PopupMenuItem(
        value: 'fullscreen',
        child: ListTile(
          leading: Icon(_fullScreen ? Icons.fullscreen_exit : Icons.fullscreen),
          title: Text(_fullScreen ? 'Exit Full Screen' : 'Full Screen'),
          dense: true,
        ),
      ),
    ]);

    final choice = await showMenu<String>(
      context: context,
      position: position,
      items: items,
      elevation: 12,
    );
    if (choice == null || !mounted) return;

    switch (choice) {
      case 'link-here':
        _load(linkUrl);
        break;
      case 'link-tab':
        await _newTab(linkUrl);
        break;
      case 'link-copy':
        await Clipboard.setData(ClipboardData(text: linkUrl));
        if (mounted) setState(() => _status = 'Link copied');
        break;
      case 'link-download':
        await _downloadUrl(linkUrl);
        break;
      case 'link-outside':
        await _launchExternalUri(Uri.parse(linkUrl));
        break;
      case 'selection-copy':
        await Clipboard.setData(ClipboardData(text: selectedText));
        if (mounted) setState(() => _status = 'Selected text copied');
        break;
      case 'selection-search':
        await _newTab(
          'https://www.google.com/search?q=' + Uri.encodeQueryComponent(selectedText),
        );
        break;
      case 'back':
        await _safeBack();
        break;
      case 'forward':
        await _safeForward();
        break;
      case 'reload':
        await _controller?.reload();
        break;
      case 'bookmark':
        await _bookmarkCurrentPage();
        break;
      case 'copy-page':
        await Clipboard.setData(ClipboardData(text: pageUrl));
        if (mounted) setState(() => _status = 'Page address copied');
        break;
      case 'download-page':
        await _downloadUrl(pageUrl);
        break;
      case 'screenshot':
        await _takeTabScreenshot();
        break;
      case 'downloads':
        await _openDownloadsFolder();
        break;
      case 'outside-page':
        final uri = Uri.tryParse(pageUrl);
        if (uri != null) await _launchExternalUri(uri);
        break;
      case 'fullscreen':
        _toggleFullScreen();
        break;
    }
  }

  bool _isInternalTabUrl(String value) {
    try {
      final uri = Uri.parse(_normaliseUrl(value));
      return uri.scheme == 'http' || uri.scheme == 'https';
    } catch (_) {
      return false;
    }
  }

  void _toggleFullScreen() {
    setState(() {
      _fullScreen = !_fullScreen;
      _status = _fullScreen ? 'Full screen enabled' : 'Full screen exited';
    });
  }

  void _togglePrivacyBlur() {
    final tab = _tab;
    if (tab == null) return;
    setState(() {
      tab.privacyBlur = !tab.privacyBlur;
      _privacyHidden = !_windowHasFocus && tab.privacyBlur;
      _status = tab.privacyBlur
          ? 'Privacy Blur enabled for this tab'
          : 'Privacy Blur disabled for this tab';
    });
    _scheduleSessionSave();
  }

  int get _tabRotationRemainingSeconds {
    if (!_tabRotationActive) return _tabRotationSeconds;
    if (_tabRotationPaused) {
      return math.max(0, _tabRotationPausedRemaining.inMilliseconds / 1000).ceil();
    }
    final deadline = _tabRotationDeadline;
    if (deadline == null) return _tabRotationSeconds;
    return math.max(0, deadline.difference(DateTime.now()).inMilliseconds / 1000).ceil();
  }

  double get _tabRotationProgress {
    if (!_tabRotationActive) return 0;
    final totalMs = _tabRotationSeconds * 1000.0;
    if (totalMs <= 0) return 0;
    final remainingMs = _tabRotationPaused
        ? _tabRotationPausedRemaining.inMilliseconds.toDouble()
        : math.max(
            0,
            (_tabRotationDeadline ?? DateTime.now())
                .difference(DateTime.now())
                .inMilliseconds,
          ).toDouble();
    return (1 - (remainingMs / totalMs)).clamp(0.0, 1.0).toDouble();
  }

  void _armTabRotation({Duration? remaining}) {
    _tabRotationTimer?.cancel();
    if (!_tabRotationActive || _tabRotationPaused) return;

    final duration = remaining != null && remaining > Duration.zero
        ? remaining
        : Duration(seconds: _tabRotationSeconds);
    _tabRotationDeadline = DateTime.now().add(duration);

    _tabRotationTimer = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (!mounted || !_tabRotationActive || _tabRotationPaused) return;
      final deadline = _tabRotationDeadline;
      if (deadline == null) return;

      if (!DateTime.now().isBefore(deadline)) {
        _tabRotationTimer?.cancel();
        if (_tabs.length < 2) {
          _stopTabRotation(message: 'Tab rotation stopped — open at least two tabs');
          return;
        }
        final next = (_current + 1) % _tabs.length;
        _switchTab(next, fromRotation: true);
        _armTabRotation();
      } else {
        setState(() {});
      }
    });
  }

  void _startTabRotation() {
    if (_tabs.length < 2) {
      setState(() => _status = 'Open at least two tabs to start rotation');
      return;
    }
    setState(() {
      _tabRotationActive = true;
      _tabRotationPaused = false;
      _tabRotationPausedRemaining = Duration.zero;
      _status = 'Rotating tabs every $_tabRotationSeconds seconds';
    });
    _armTabRotation();
  }

  void _pauseTabRotation() {
    if (!_tabRotationActive || _tabRotationPaused) return;
    final remaining = (_tabRotationDeadline ?? DateTime.now()).difference(DateTime.now());
    _tabRotationTimer?.cancel();
    setState(() {
      _tabRotationPaused = true;
      _tabRotationPausedRemaining =
          remaining > Duration.zero ? remaining : Duration(seconds: _tabRotationSeconds);
      _status = 'Tab rotation paused';
    });
  }

  void _resumeTabRotation() {
    if (!_tabRotationActive || !_tabRotationPaused) return;
    final remaining = _tabRotationPausedRemaining;
    setState(() {
      _tabRotationPaused = false;
      _status = 'Tab rotation resumed';
    });
    _armTabRotation(remaining: remaining);
  }

  void _stopTabRotation({String message = 'Tab rotation stopped'}) {
    _tabRotationTimer?.cancel();
    if (!mounted) return;
    setState(() {
      _tabRotationActive = false;
      _tabRotationPaused = false;
      _tabRotationDeadline = null;
      _tabRotationPausedRemaining = Duration.zero;
      _status = message;
    });
  }

  Future<void> _showTabRotationDialog() async {
    var seconds = _tabRotationSeconds.toDouble();

    final action = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setLocalState) => AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.autorenew, color: Color(0xff075985)),
              const SizedBox(width: 10),
              const Expanded(child: Text('Rotate Tabs')),
              if (_tabRotationActive)
                Chip(
                  avatar: Icon(
                    _tabRotationPaused ? Icons.pause : Icons.play_arrow,
                    size: 16,
                  ),
                  label: Text(_tabRotationPaused ? 'Paused' : 'Running'),
                ),
            ],
          ),
          content: SizedBox(
            width: 560,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Automatically show each open tab in sequence. The countdown restarts when you manually choose a tab.',
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xffe0f2fe), Color(0xfffff7d6)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xffbae6fd)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.timer_outlined, size: 30, color: Color(0xff075985)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${seconds.round()} seconds per tab',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Slider(
                  value: seconds,
                  min: 5,
                  max: 180,
                  divisions: 35,
                  label: '${seconds.round()} sec',
                  onChanged: (value) => setLocalState(() => seconds = value),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [10, 15, 30, 45, 60, 120]
                      .map(
                        (value) => ChoiceChip(
                          label: Text('${value}s'),
                          selected: seconds.round() == value,
                          onSelected: (_) => setLocalState(() => seconds = value.toDouble()),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
          actions: [
            if (_tabRotationActive)
              TextButton.icon(
                onPressed: () => Navigator.pop(dialogContext, 'stop'),
                icon: const Icon(Icons.stop_circle_outlined),
                label: const Text('Stop'),
              ),
            if (_tabRotationActive)
              TextButton.icon(
                onPressed: () => Navigator.pop(
                  dialogContext,
                  _tabRotationPaused ? 'resume' : 'pause',
                ),
                icon: Icon(_tabRotationPaused ? Icons.play_arrow : Icons.pause),
                label: Text(_tabRotationPaused ? 'Resume' : 'Pause'),
              ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.pop(dialogContext, 'apply'),
              icon: const Icon(Icons.autorenew),
              label: Text(_tabRotationActive ? 'Apply & Restart' : 'Start Rotation'),
            ),
          ],
        ),
      ),
    );

    if (action == null || !mounted) return;
    switch (action) {
      case 'stop':
        _stopTabRotation();
        return;
      case 'pause':
        _pauseTabRotation();
        return;
      case 'resume':
        _resumeTabRotation();
        return;
      case 'apply':
        setState(() => _tabRotationSeconds = seconds.round().clamp(5, 600).toInt());
        await _saveTabRotationSettings();
        _startTabRotation();
        return;
    }
  }

  void _switchTab(int index, {bool fromRotation = false}) {
    if (index < 0 || index >= _tabs.length) return;
    setState(() {
      _current = index;
      _privacyHidden = !_windowHasFocus && (_tab?.privacyBlur == true);
      _addressController.text = _tab?.url == 'about:blank' ? '' : (_tab?.url ?? homeUrl);
      _status = fromRotation ? 'Rotated to tab ${index + 1}' : 'Tab ${index + 1}';
    });
    _scheduleSessionSave();

    if (_tabRotationActive && !_tabRotationPaused && !fromRotation) {
      _armTabRotation();
    }
  }

  void _closeTab(int index) {
    if (index < 0 || index >= _tabs.length) return;
    if (_tabs.length <= 1) {
      if (_incognitoProcess) {
        unawaited(windowManager.close());
      } else {
        _load('about:blank');
      }
      return;
    }

    final oldCurrent = _current;
    final old = _tabs.removeAt(index);
    old.controller.dispose();

    if (index < oldCurrent) {
      _current = oldCurrent - 1;
    } else if (index == oldCurrent) {
      _current = index.clamp(0, _tabs.length - 1).toInt();
    } else {
      _current = oldCurrent.clamp(0, _tabs.length - 1).toInt();
    }

    setState(() {
      _addressController.text = _tab?.url == 'about:blank' ? '' : (_tab?.url ?? homeUrl);
      _status = 'Tab closed';
    });
    _scheduleSessionSave();

    if (_tabRotationActive) {
      if (_tabs.length < 2) {
        _stopTabRotation(message: 'Tab rotation stopped — only one tab remains');
      } else if (!_tabRotationPaused) {
        _armTabRotation();
      }
    }
  }

  void _showTabs() {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Open Tabs'),
        content: SizedBox(
          width: 620,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: _tabs.length,
            itemBuilder: (context, index) {
              final tab = _tabs[index];
              return ListTile(
                leading: CircleAvatar(child: Text('${index + 1}')),
                title: Text(tab.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text(tab.url, maxLines: 1, overflow: TextOverflow.ellipsis),
                selected: index == _current,
                onTap: () {
                  Navigator.pop(context);
                  _switchTab(index);
                },
                trailing: IconButton(
                  tooltip: 'Close tab',
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    Navigator.pop(context);
                    _closeTab(index);
                  },
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          FilledButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _newTab(homeUrl);
            },
            icon: const Icon(Icons.add),
            label: const Text('New Tab'),
          ),
        ],
      ),
    );
  }

  String _normaliseUrl(String value) {
    final input = value.trim();
    if (input.isEmpty) return 'about:blank';
    if (input.startsWith('http://') || input.startsWith('https://') || input == 'about:blank') return input;
    if (input.startsWith('www.') || (input.contains('.') && !input.contains(' '))) return 'https://$input';
    return 'https://www.google.com/search?q=${Uri.encodeComponent(input)}';
  }

  Future<void> _load(String value) async {
    final url = _normaliseUrl(value);
    if (_isGoogleAuthUrl(url)) {
      _showGoogleSignInHelp();
      return;
    }
    _tab?.url = url;
    _addressController.text = url == 'about:blank' ? '' : url;
    setState(() => _status = 'Opening $url');
    _scheduleSessionSave();
    await _controller?.setUserAgent(desktopUserAgent);
    await _controller?.loadUrl(url);
  }

  static bool _isGoogleAuthUrl(String value) {
    final uri = Uri.tryParse(value);
    if (uri == null) return false;
    return (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.toLowerCase() == 'accounts.google.com';
  }

  // Never launch auth in the embedded WebView2 or through the Windows default
  // handler: the user may have set Champak's Browser itself as default.
  // Start the supported, full Microsoft Edge executable directly.
  Future<void> _openInEdgeForSignIn(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasAuthority ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      if (mounted) setState(() => _status = 'Cannot open an invalid web address');
      return;
    }
    final env = Platform.environment;
    // Windows environment key casing is not guaranteed (e.g. ProgramFiles(x86)).
    String? envValue(String name) {
      for (final entry in env.entries) {
        if (entry.key.toUpperCase() == name) return entry.value;
      }
      return null;
    }

    final paths = <String>{
      for (final variable in const ['PROGRAMFILES(X86)', 'PROGRAMFILES', 'LOCALAPPDATA'])
        if ((envValue(variable) ?? '').isNotEmpty)
          '${envValue(variable)}\\Microsoft\\Edge\\Application\\msedge.exe',
    };
    for (final path in paths) {
      if (!await File(path).exists()) continue;
      try {
        await Process.start(path, [url],
            mode: ProcessStartMode.detached, runInShell: false);
        if (mounted) setState(() => _status =
            'Opened Microsoft Edge for Google sign-in. '
            'Edge login does not carry over to embedded browser tabs.');
        return;
      } catch (_) {}
    }
    try {
      await Process.start('msedge.exe', [url],
          mode: ProcessStartMode.detached, runInShell: false);
      if (mounted) setState(() => _status = 'Opened Google sign-in in Microsoft Edge');
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: url));
      if (mounted) {
        setState(() => _status =
            'Microsoft Edge was not found. Link copied; paste it into a supported browser.');
      }
    }
  }

  Future<void> _openGoogleSignInInEdge() =>
      _openInEdgeForSignIn(googleSignInUrl);

  Future<void> _openGoogleAccountInEdge() =>
      _openInEdgeForSignIn(googleMyAccountUrl);

  Future<void> _openGmailInEdge() =>
      _openInEdgeForSignIn(googleMailUrl);

  void _showGoogleSignInHelp({String? sourceUrl}) {
    if (!mounted) return;
    // Restart at the originating website, rather than transferring an OAuth
    // redirect whose state/cookies belong to the embedded browser.
    final source = Uri.tryParse(sourceUrl ?? '');
    final restartUrl = source != null &&
            source.hasAuthority &&
            (source.scheme == 'https' || source.scheme == 'http')
        ? source.origin : googleSignInUrl;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.verified_user, color: Color(0xff075985)),
            SizedBox(width: 12),
            Expanded(child: Text('Google sign-in needs Microsoft Edge')),
          ],
        ),
        content: const Text(
          'Google blocks sign-in inside embedded WebView2 browsers. '
          'This is a Google security restriction; changing the user-agent '
          'or trying another internal tab will not fix it.\\n\\n'
          'Open the website in Microsoft Edge and sign in there instead. '
          'If a website uses Sign in with Google, start that sign-in again '
          'in Edge. Edge cookies and login sessions are not shared with '
          'Champak\'s Browser.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Keep Browsing'),
          ),
          FilledButton.icon(
            icon: const Icon(Icons.open_in_new),
            label: const Text('Open in Edge'),
            onPressed: () {
              Navigator.pop(dialogContext);
              unawaited(_openInEdgeForSignIn(restartUrl));
            },
          ),
        ],
      ),
    );
  }

  Future<String?> _regQueryValue(String key, String valueName) async {
    try {
      final result = await Process.run(
        'reg.exe',
        ['query', key, '/v', valueName],
        runInShell: false,
      );
      if (result.exitCode != 0) return null;

      final output = result.stdout.toString();
      for (final line in const LineSplitter().convert(output)) {
        final trimmed = line.trim();
        if (!trimmed.startsWith(valueName)) continue;
        final parts = trimmed.split(RegExp(r'\s+'));
        if (parts.length >= 3) {
          return parts.sublist(2).join(' ').trim();
        }
      }
    } catch (_) {}
    return null;
  }

  Future<bool> _detectDefaultBrowser() async {
    if (!Platform.isWindows) return false;

    const httpKey =
        r'HKCU\Software\Microsoft\Windows\Shell\Associations\UrlAssociations\http\UserChoice';
    const httpsKey =
        r'HKCU\Software\Microsoft\Windows\Shell\Associations\UrlAssociations\https\UserChoice';

    final httpProgId = await _regQueryValue(httpKey, 'ProgId');
    final httpsProgId = await _regQueryValue(httpsKey, 'ProgId');

    bool isChampakProgId(String? value) {
      final normalized = value?.trim().toLowerCase() ?? '';
      return normalized == 'learnwithchampakhtml' ||
          normalized.contains('learnwithchampak') ||
          normalized.contains('learn_with_champak');
    }

    return isChampakProgId(httpProgId) && isChampakProgId(httpsProgId);
  }

  Future<void> _refreshDefaultBrowserState() async {
    final value = await _detectDefaultBrowser();
    if (!mounted) return;
    if (_isDefaultBrowser != value) {
      setState(() => _isDefaultBrowser = value);
    }
  }

  Future<bool> _regAdd(
    String key, {
    String? valueName,
    required String data,
  }) async {
    try {
      final args = <String>['add', key];
      if (valueName == null) {
        args.add('/ve');
      } else {
        args.addAll(['/v', valueName]);
      }
      args.addAll(['/t', 'REG_SZ', '/d', data, '/f']);
      final result = await Process.run('reg.exe', args, runInShell: false);
      return result.exitCode == 0;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _ensureCurrentUserBrowserRegistration() async {
    if (!Platform.isWindows) return false;

    final exe = Platform.resolvedExecutable;
    final icon = '$exe,0';
    final command = '"$exe" "%1"';
    const appName = defaultBrowserAppName;
    const capabilitiesPath = r'Software\LearnWithChampakDesktop\Capabilities';
    const capabilitiesKey = r'HKCU\Software\LearnWithChampakDesktop\Capabilities';
    const progIdKey = r'HKCU\Software\Classes\LearnWithChampakHTML';

    final results = <bool>[];

    results.add(await _regAdd(
      r'HKCU\Software\RegisteredApplications',
      valueName: appName,
      data: capabilitiesPath,
    ));

    results.add(await _regAdd(
      capabilitiesKey,
      valueName: 'ApplicationName',
      data: appName,
    ));
    results.add(await _regAdd(
      capabilitiesKey,
      valueName: 'ApplicationDescription',
      data: 'Learn With Champak desktop web browser',
    ));
    results.add(await _regAdd(
      capabilitiesKey,
      valueName: 'ApplicationIcon',
      data: icon,
    ));

    results.add(await _regAdd(
      r'HKCU\Software\LearnWithChampakDesktop\Capabilities\URLAssociations',
      valueName: 'http',
      data: 'LearnWithChampakHTML',
    ));
    results.add(await _regAdd(
      r'HKCU\Software\LearnWithChampakDesktop\Capabilities\URLAssociations',
      valueName: 'https',
      data: 'LearnWithChampakHTML',
    ));
    results.add(await _regAdd(
      r'HKCU\Software\LearnWithChampakDesktop\Capabilities\FileAssociations',
      valueName: '.htm',
      data: 'LearnWithChampakHTML',
    ));
    results.add(await _regAdd(
      r'HKCU\Software\LearnWithChampakDesktop\Capabilities\FileAssociations',
      valueName: '.html',
      data: 'LearnWithChampakHTML',
    ));

    results.add(await _regAdd(
      progIdKey,
      data: 'Learn With Champak HTML Document',
    ));
    results.add(await _regAdd(
      progIdKey,
      valueName: 'FriendlyTypeName',
      data: 'Learn With Champak Web Link',
    ));
    results.add(await _regAdd(
      progIdKey,
      valueName: 'URL Protocol',
      data: '',
    ));
    results.add(await _regAdd(
      r'HKCU\Software\Classes\LearnWithChampakHTML\DefaultIcon',
      data: icon,
    ));
    results.add(await _regAdd(
      r'HKCU\Software\Classes\LearnWithChampakHTML\shell\open\command',
      data: command,
    ));

    return results.every((ok) => ok);
  }

  Future<bool> _launchSettingsUri(String uri) async {
    // Do not pass ms-settings: URIs to explorer.exe. On some Windows
    // installations Explorer interprets them as file-system locations and
    // opens Documents instead of Settings.
    try {
      final parsed = Uri.parse(uri);
      final launched = await launchUrl(
        parsed,
        mode: LaunchMode.externalApplication,
      );
      if (launched) return true;
    } catch (_) {}

    // Windows shell fallback.
    try {
      final result = await Process.run(
        'cmd.exe',
        ['/d', '/c', 'start', '', uri],
        runInShell: false,
      );
      if (result.exitCode == 0) return true;
    } catch (_) {}

    // Final protocol-handler fallback.
    try {
      final result = await Process.run(
        'rundll32.exe',
        ['url.dll,FileProtocolHandler', uri],
        runInShell: false,
      );
      return result.exitCode == 0;
    } catch (_) {
      return false;
    }
  }

  Future<void> _openWindowsDefaultApps() async {
    final userRegistered = await _ensureCurrentUserBrowserRegistration();
    final encodedName = Uri.encodeComponent(defaultBrowserAppName);

    var opened = false;
    if (userRegistered) {
      opened = await _launchSettingsUri(
        'ms-settings:defaultapps?registeredAppUser=' + encodedName,
      );
    }

    if (!opened) {
      opened = await _launchSettingsUri(
        'ms-settings:defaultapps?registeredAppMachine=' + encodedName,
      );
    }

    if (!opened) {
      opened = await _launchSettingsUri('ms-settings:defaultapps');
    }

    if (!mounted) return;
    setState(() {
      _status = opened
          ? "Windows Default Apps opened. Press Set default for Champak's Browser."
          : "Open Windows Settings > Apps > Default apps > Champak's Browser.";
    });
  }

  void _showDefaultBrowserSetup() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        titlePadding: EdgeInsets.zero,
        title: Container(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 16),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xff022c43), Color(0xff075985)],
            ),
            borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
          ),
          child: const Row(
            children: [
              Icon(Icons.public, color: Colors.white, size: 28),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Default Browser',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
        ),
        content: SizedBox(
          width: 720,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xfff8fafc),
                    border: Border.all(color: const Color(0xffd8e3ea)),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 25,
                        backgroundImage: AssetImage('assets/champak_roy.jpg'),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isDefaultBrowser
                                  ? "Champak's Browser is your default browser"
                                  : "Make Champak's Browser your default browser",
                              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _isDefaultBrowser
                                  ? 'HTTP and HTTPS links are currently assigned to this browser.'
                                  : 'Windows will show the final confirmation screen.',
                              style: const TextStyle(color: Colors.black54),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      if (_isDefaultBrowser)
                        const Chip(
                          avatar: Icon(Icons.verified, size: 18),
                          label: Text('Default'),
                        )
                      else
                        FilledButton.icon(
                          onPressed: () {
                            Navigator.pop(dialogContext);
                            _openWindowsDefaultApps();
                          },
                          icon: const Icon(Icons.check_circle_outline),
                          label: const Text('Set default'),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Set default link and file types',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 8),
                const _DefaultAssociationTile(
                  label: 'HTTP',
                  description: 'Web links using http://',
                  icon: Icons.link,
                ),
                const _DefaultAssociationTile(
                  label: 'HTTPS',
                  description: 'Secure web links using https://',
                  icon: Icons.lock_outline,
                ),
                const _DefaultAssociationTile(
                  label: '.htm',
                  description: 'HTML document',
                  icon: Icons.description_outlined,
                ),
                const _DefaultAssociationTile(
                  label: '.html',
                  description: 'HTML document',
                  icon: Icons.description_outlined,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Windows controls the actual default-app choice. This browser registers these types, then opens the Windows Default Apps page where you confirm the change.',
                  style: TextStyle(color: Colors.black54, height: 1.35),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () async {
              final ok = await _ensureCurrentUserBrowserRegistration();
              await _refreshDefaultBrowserState();
              if (mounted) {
                setState(() => _status = _isDefaultBrowser
                    ? "Champak's Browser is already the Windows default"
                    : (ok
                        ? 'Default-browser registration refreshed'
                        : 'Could not refresh default-browser registration'));
              }
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Refresh status'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
          if (!_isDefaultBrowser)
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(dialogContext);
                _openWindowsDefaultApps();
              },
              icon: const Icon(Icons.settings),
              label: const Text('Open Windows Settings'),
            ),
        ],
      ),
    );
  }

  void _askDefaultBrowserFirstRun() {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Set as default browser?'),
        content: const Text(
          "Champak's Browser will register itself for this Windows user, then open its own Default Apps page. "
          'Windows requires you to confirm the default browser choice there.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Later')),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              _showDefaultBrowserSetup();
            },
            child: const Text('Set default'),
          ),
        ],
      ),
    );
  }

  String get _downloadsDirectoryPath {
    final home = Platform.environment['USERPROFILE'] ?? Directory.current.path;
    return home + r'\Downloads';
  }

  String _safeDownloadFileName(String value) {
    var name = value.trim();
    if (name.isEmpty) {
      name = 'download_' + DateTime.now().millisecondsSinceEpoch.toString();
    }
    name = name.replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), '_');
    while (name.endsWith('.') || name.endsWith(' ')) {
      name = name.substring(0, name.length - 1);
    }
    return name.isEmpty
        ? 'download_' + DateTime.now().millisecondsSinceEpoch.toString()
        : name;
  }

  String? _contentDispositionFileName(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final utf8Match = RegExp(
      r'''filename\*=UTF-8''([^;]+)''',
      caseSensitive: false,
    ).firstMatch(value);
    if (utf8Match != null) {
      try {
        return Uri.decodeComponent(utf8Match.group(1)!.trim());
      } catch (_) {
        return utf8Match.group(1)!.trim();
      }
    }
    final match = RegExp(
      r'''filename="?([^";]+)"?''',
      caseSensitive: false,
    ).firstMatch(value);
    return match?.group(1)?.trim();
  }

  String _downloadFileName(Uri uri, Map<String, String> headers) {
    final fromHeader = _contentDispositionFileName(headers['content-disposition']);
    if (fromHeader != null && fromHeader.isNotEmpty) {
      return _safeDownloadFileName(fromHeader);
    }

    if (uri.pathSegments.isNotEmpty && uri.pathSegments.last.trim().isNotEmpty) {
      try {
        return _safeDownloadFileName(Uri.decodeComponent(uri.pathSegments.last));
      } catch (_) {
        return _safeDownloadFileName(uri.pathSegments.last);
      }
    }

    final contentType = headers['content-type']?.toLowerCase() ?? '';
    final ext = contentType.contains('text/html')
        ? '.html'
        : contentType.contains('application/pdf')
            ? '.pdf'
            : '';
    return 'download_' + DateTime.now().millisecondsSinceEpoch.toString() + ext;
  }

  Future<String> _uniqueDownloadPath(String fileName) async {
    final dir = Directory(_downloadsDirectoryPath);
    await dir.create(recursive: true);

    final safeName = _safeDownloadFileName(fileName);
    var path = dir.path + '\\' + safeName;
    if (!await File(path).exists()) return path;

    final dot = safeName.lastIndexOf('.');
    final base = dot > 0 ? safeName.substring(0, dot) : safeName;
    final ext = dot > 0 ? safeName.substring(dot) : '';
    var index = 1;
    while (await File(path).exists()) {
      path = dir.path + '\\' + base + ' (' + index.toString() + ')' + ext;
      index++;
    }
    return path;
  }

  Future<void> _downloadCurrentUrl() async {
    await _downloadUrl(_tab?.url ?? '');
  }

  Future<void> _downloadUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
      if (mounted) setState(() => _status = 'Open a downloadable HTTP/HTTPS address first');
      return;
    }

    http.Client? client;
    IOSink? sink;
    try {
      if (mounted) setState(() => _status = 'Starting download...');

      final request = http.Request('GET', uri);
      request.headers['User-Agent'] = desktopUserAgent;

      final cookies = await _controller?.getCookies(url) ?? <WebviewCookie>[];
      if (cookies.isNotEmpty) {
        request.headers['Cookie'] =
            cookies.map((cookie) => cookie.name + '=' + cookie.value).join('; ');
      }

      client = http.Client();
      final response = await client.send(request);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException('HTTP ' + response.statusCode.toString());
      }

      final fileName = _downloadFileName(uri, response.headers);
      final path = await _uniqueDownloadPath(fileName);
      final file = File(path);
      sink = file.openWrite();

      var received = 0;
      final total = response.contentLength ?? 0;
      await for (final chunk in response.stream) {
        sink.add(chunk);
        received += chunk.length;
        if (mounted && total > 0) {
          final percent = ((received * 100) / total).round();
          setState(() => _status = 'Downloading ' + fileName + '... ' + percent.toString() + '%');
        }
      }
      await sink.flush();
      await sink.close();
      sink = null;

      _lastDownloadedPath = path;
      if (mounted) setState(() => _status = 'Download complete: ' + path);
    } catch (e) {
      if (mounted) setState(() => _status = 'Download failed: ' + e.toString());
    } finally {
      if (sink != null) {
        try {
          await sink.close();
        } catch (_) {}
      }
      client?.close();
    }
  }

  Future<File?> _findLatestDownloadedFile() async {
    try {
      final dir = Directory(_downloadsDirectoryPath);
      if (!await dir.exists()) return null;
      final files = await dir
          .list()
          .where((entity) => entity is File)
          .cast<File>()
          .where((file) {
            final lower = file.path.toLowerCase();
            return !lower.endsWith('.crdownload') &&
                !lower.endsWith('.tmp') &&
                !lower.endsWith('.partial');
          })
          .toList();
      if (files.isEmpty) return null;

      final dated = <MapEntry<File, DateTime>>[];
      for (final file in files) {
        try {
          dated.add(MapEntry(file, (await file.stat()).modified));
        } catch (_) {}
      }
      if (dated.isEmpty) return null;
      dated.sort((a, b) => b.value.compareTo(a.value));
      return dated.first.key;
    } catch (_) {
      return null;
    }
  }

  Future<void> _openLastDownloadedFile() async {
    File? file;
    final remembered = _lastDownloadedPath;
    if (remembered != null && remembered.isNotEmpty) {
      final candidate = File(remembered);
      if (await candidate.exists()) file = candidate;
    }
    file ??= await _findLatestDownloadedFile();

    if (file == null) {
      await _openDownloadsFolder();
      if (mounted) setState(() => _status = 'No downloaded file found; opened Downloads folder');
      return;
    }

    final downloadedFile = file;
    try {
      await Process.start(
        'powershell.exe',
        ['-NoProfile', '-Command', r'Start-Process -FilePath $args[0]', downloadedFile.path],
        runInShell: false,
      );
      _lastDownloadedPath = downloadedFile.path;
      if (mounted) setState(() => _status = 'Opened ' + downloadedFile.path);
    } catch (_) {
      await _openDownloadsFolder();
      if (mounted) setState(() => _status = 'Could not open file directly; opened Downloads folder');
    }
  }

  Future<void> _openDownloadsFolder() async {
    try {
      await Directory(_downloadsDirectoryPath).create(recursive: true);
      await Process.start('explorer.exe', [_downloadsDirectoryPath], runInShell: false);
    } catch (_) {}
  }

  Future<void> _launchExternalUri(Uri uri) async {
    if (_isGoogleAuthUrl(uri.toString())) {
      await _openInEdgeForSignIn(uri.toString());
      return;
    }
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && mounted) {
        setState(() => _status = 'Could not open ' + uri.toString());
      }
    } catch (e) {
      if (mounted) setState(() => _status = 'Could not open link: ' + e.toString());
    }
  }

  void _showHowToUse() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.school, color: Color(0xff075985)),
            SizedBox(width: 10),
            Text("How to use Champak's Browser"),
          ],
        ),
        content: const SizedBox(
          width: 680,
          child: SingleChildScrollView(
            child: Text(
              '1. Type a website address or search in the address bar and press Go.\n\n'
              '2. Use New Tab, Tabs and Close to work with several learning pages at once.\n\n'
              '3. Use Add Bookmark to save the current page. Open Bookmarks to revisit or remove saved pages.\n\n'
              '4. Use Download to save the current HTTP/HTTPS address into your Windows Downloads folder. '
              'Open File opens the most recent downloaded file, while Downloads opens the folder.\n\n'
              '5. Screenshot saves the visible current tab as a PNG in Pictures → Learn With Champak Screenshots. History shows recently visited pages. Privacy hides the selected tab when this browser loses focus.\n\n'
              '6. Timed lets you schedule a learning website to open automatically.\n\n'
              '7. Default Browser registers Champak\'s Desktop Browser with Windows and opens Default Apps, where Windows asks you to confirm it.\n\n'
              '8. Use Learn With Champak, Inside Kashi, YouTube, WhatsApp Web, Google and the other shortcuts for quick access. '
              'Google Sign-in, G Account and Gmail open Microsoft Edge because Google blocks '
              'authentication in embedded WebView2. Sign-in in Edge stays in Edge; '
              'it cannot sign in the embedded website tab.\n\n'
              '9. Right-click anywhere on a web page for browser actions. Right-click a link for Open Here, New Tab, Copy Link, Download Link or Open Outside. Selected text can be copied or searched directly.\n\n'
              '10. Incognito opens a separate private window with its own tabs, '
              'cookies and sign-ins. Incognito tabs are not saved to session restore '
              'or browsing history. The temporary profile is deleted when the '
              'private window closes normally. Downloads and screenshots you save '
              'remain on disk. Websites, your network and internet provider may '
              'still see your activity.\n\n'
              '11. For voice typing in the address bar, click its microphone. '
              'For text boxes inside websites, click the text box first, '
              'then choose Voice Type or press Ctrl+Alt+M. This opens the '
              'Windows Win+H speech panel: wait for Listening and speak. '
              'To dictate in Hindi on Windows 11, install/select Hindi in '
              'Windows language settings, switching with Win+Space. '
              'Internet and a working microphone are required; Windows '
              'processes speech online. Password fields are excluded. '
              'Use the Windows voice typing panel to stop listening.\n\n'
              'This browser is strictly for learning purposes.',
              style: TextStyle(fontSize: 15, height: 1.4),
            ),
          ),
        ),
        actions: [
          FilledButton.icon(
            onPressed: () => Navigator.pop(dialogContext),
            icon: const Icon(Icons.check),
            label: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  Future<void> _showContactChampak() async {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final messageController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundImage: AssetImage('assets/champak_roy.jpg'),
            ),
            SizedBox(width: 12),
            Expanded(child: Text('Contact Champak Roy')),
          ],
        ),
        content: SizedBox(
          width: 650,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Learn With Champak',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xff075985)),
                ),
                const SizedBox(height: 6),
                const SelectableText('Email: champaksworld@gmail.com'),
                const SelectableText('WhatsApp / Phone: +91 9335874326'),
                const SizedBox(height: 16),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Your name', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: emailController,
                  decoration: const InputDecoration(labelText: 'Your email', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: messageController,
                  minLines: 4,
                  maxLines: 8,
                  decoration: const InputDecoration(labelText: 'Message', border: OutlineInputBorder()),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () async {
              await Clipboard.setData(const ClipboardData(text: contactPhone));
              if (mounted) setState(() => _status = 'Phone number copied: ' + contactPhone);
            },
            icon: const Icon(Icons.copy),
            label: const Text('Copy Phone'),
          ),
          TextButton.icon(
            onPressed: () {
              final text = [
                'Hello Champak Roy,',
                if (nameController.text.trim().isNotEmpty) 'My name is ' + nameController.text.trim() + '.',
                if (emailController.text.trim().isNotEmpty) 'Email: ' + emailController.text.trim(),
                if (messageController.text.trim().isNotEmpty) messageController.text.trim(),
              ].join('\n');
              final uri = Uri.https('wa.me', '/$whatsappNumber', {'text': text});
              _launchExternalUri(uri);
            },
            icon: const Icon(Icons.chat),
            label: const Text('WhatsApp'),
          ),
          FilledButton.icon(
            onPressed: () {
              final subject = nameController.text.trim().isEmpty
                  ? "Champak's Browser contact"
                  : "Champak's Browser contact from " + nameController.text.trim();
              final body = [
                if (nameController.text.trim().isNotEmpty) 'Name: ' + nameController.text.trim(),
                if (emailController.text.trim().isNotEmpty) 'Email: ' + emailController.text.trim(),
                '',
                messageController.text.trim(),
              ].join('\n');
              final uri = Uri(
                scheme: 'mailto',
                path: contactEmail,
                queryParameters: {'subject': subject, 'body': body},
              );
              _launchExternalUri(uri);
            },
            icon: const Icon(Icons.email),
            label: const Text('Send Email'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );

    nameController.dispose();
    emailController.dispose();
    messageController.dispose();
  }

  void _showDisclaimer() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Disclaimer'),
        content: const SizedBox(
          width: 560,
          child: Text(
            'This browser is strictly for learning purposes.\n\n'
            'Websites, downloads and external services opened through the browser remain subject to their own terms, '
            'privacy policies and security practices.',
            style: TextStyle(fontSize: 15, height: 1.4),
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.pop(dialogContext);
              _newTab(githubCodeUrl);
            },
            icon: const Icon(Icons.code),
            label: const Text('View Code on GitHub'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _openDeveloperTools() async {
    final controller = _controller;
    if (controller == null) {
      if (mounted) setState(() => _status = 'Open a web page before using Developer Mode');
      return;
    }

    try {
      await controller.openDevTools();
      if (mounted) setState(() => _status = 'WebView2 DevTools opened');
    } catch (e) {
      if (mounted) setState(() => _status = 'Could not open DevTools: $e');
    }
  }

  Future<void> _viewPageSource() async {
    final controller = _controller;
    if (controller == null) {
      if (mounted) setState(() => _status = 'Open a web page before viewing source');
      return;
    }

    try {
      final raw = await controller.executeScript('document.documentElement.outerHTML');
      final source = raw?.toString() ?? '';
      final readable = source.replaceAll('><', '>\n<');
      final lines = const LineSplitter().convert(readable);
      final width = lines.length.toString().length;
      final numbered = <String>[];
      for (var i = 0; i < lines.length; i++) {
        numbered.add('${(i + 1).toString().padLeft(width)}  ${lines[i]}');
      }
      final numberedSource = numbered.join('\n');

      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.code, color: Color(0xff075985)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Page Source — ${_tab?.title ?? 'Current Page'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 980,
            height: 620,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xff0f172a),
                borderRadius: BorderRadius.circular(10),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(14),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SelectableText(
                    numberedSource.isEmpty ? '(No source returned)' : numberedSource,
                    style: const TextStyle(
                      color: Color(0xffe2e8f0),
                      fontFamily: 'Consolas',
                      fontSize: 12.5,
                      height: 1.35,
                    ),
                  ),
                ),
              ),
            ),
          ),
          actions: [
            TextButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: source));
                if (mounted) setState(() => _status = 'Page source copied');
              },
              icon: const Icon(Icons.copy),
              label: const Text('Copy Source'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) setState(() => _status = 'Could not read page source: $e');
    }
  }

  Future<void> _showJavaScriptRunner() async {
    final controller = _controller;
    if (controller == null) {
      if (mounted) setState(() => _status = 'Open a web page before running JavaScript');
      return;
    }

    final scriptController = TextEditingController(text: 'document.title');
    var resultText = 'Enter JavaScript and press Run.';
    var running = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setLocalState) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.javascript, color: Color(0xff075985)),
              SizedBox(width: 10),
              Text('Run JavaScript'),
            ],
          ),
          content: SizedBox(
            width: 800,
            height: 520,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Runs in the current page. Use only code you understand.',
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 10),
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: scriptController,
                    expands: true,
                    minLines: null,
                    maxLines: null,
                    textAlignVertical: TextAlignVertical.top,
                    style: const TextStyle(fontFamily: 'Consolas', fontSize: 13),
                    decoration: const InputDecoration(
                      labelText: 'JavaScript',
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    FilledButton.icon(
                      onPressed: running
                          ? null
                          : () async {
                              final script = scriptController.text.trim();
                              if (script.isEmpty) return;
                              setLocalState(() {
                                running = true;
                                resultText = 'Running...';
                              });
                              try {
                                final value = await controller.executeScript(script);
                                String display;
                                try {
                                  display = const JsonEncoder.withIndent('  ').convert(value);
                                } catch (_) {
                                  display = value?.toString() ?? 'null';
                                }
                                if (dialogContext.mounted) {
                                  setLocalState(() {
                                    resultText = display;
                                    running = false;
                                  });
                                }
                              } catch (e) {
                                if (dialogContext.mounted) {
                                  setLocalState(() {
                                    resultText = 'Error: $e';
                                    running = false;
                                  });
                                }
                              }
                            },
                      icon: const Icon(Icons.play_arrow),
                      label: Text(running ? 'Running...' : 'Run'),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: () => scriptController.text =
                          "document.querySelectorAll('a').length",
                      icon: const Icon(Icons.auto_fix_high),
                      label: const Text('Example'),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: resultText));
                      },
                      icon: const Icon(Icons.copy),
                      label: const Text('Copy Result'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(
                  flex: 2,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xfff1f5f9),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xffcbd5e1)),
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(12),
                      child: SelectableText(
                        resultText,
                        style: const TextStyle(fontFamily: 'Consolas', fontSize: 12.5),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );

    scriptController.dispose();
  }

  Future<void> _showPageInfo() async {
    final controller = _controller;
    final tab = _tab;
    if (controller == null || tab == null) {
      if (mounted) setState(() => _status = 'Open a web page before viewing page information');
      return;
    }

    if (mounted) setState(() => _status = 'Reading page information...');

    try {
      final raw = await controller.executeScript(r'''
(() => {
  function safe(fn) {
    try { return fn(); } catch (e) { return 'Unavailable'; }
  }
  return JSON.stringify({
    url: location.href,
    title: document.title,
    protocol: location.protocol.replace(':', '').toUpperCase(),
    viewport: window.innerWidth + ' × ' + window.innerHeight,
    documentSize: document.documentElement.scrollWidth + ' × ' + document.documentElement.scrollHeight,
    readyState: document.readyState,
    language: navigator.language,
    userAgent: navigator.userAgent,
    links: document.links.length,
    images: document.images.length,
    scripts: document.scripts.length,
    forms: document.forms.length,
    localStorageItems: safe(() => localStorage.length),
    sessionStorageItems: safe(() => sessionStorage.length)
  });
})()
''');

      Map<String, dynamic> info = <String, dynamic>{};
      if (raw is String && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          info = decoded.map((key, value) => MapEntry(key.toString(), value));
        }
      }

      final currentUrl = info['url']?.toString() ?? tab.url;
      var cookieCount = 0;
      try {
        cookieCount = (await controller.getCookies(currentUrl)).length;
      } catch (_) {}

      final entries = <MapEntry<String, String>>[
        MapEntry('Title', info['title']?.toString() ?? tab.title),
        MapEntry('URL', currentUrl),
        MapEntry('Protocol', info['protocol']?.toString() ?? ''),
        MapEntry('Viewport', info['viewport']?.toString() ?? ''),
        MapEntry('Document size', info['documentSize']?.toString() ?? ''),
        MapEntry('Ready state', info['readyState']?.toString() ?? ''),
        MapEntry('Language', info['language']?.toString() ?? ''),
        MapEntry('Links', info['links']?.toString() ?? '0'),
        MapEntry('Images', info['images']?.toString() ?? '0'),
        MapEntry('Scripts', info['scripts']?.toString() ?? '0'),
        MapEntry('Forms', info['forms']?.toString() ?? '0'),
        MapEntry('Cookies', cookieCount.toString()),
        MapEntry('Local storage items', info['localStorageItems']?.toString() ?? ''),
        MapEntry('Session storage items', info['sessionStorageItems']?.toString() ?? ''),
        MapEntry('User agent', info['userAgent']?.toString() ?? desktopUserAgent),
      ];

      final copyText = entries.map((e) => '${e.key}: ${e.value}').join('\n');

      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.info_outline, color: Color(0xff075985)),
              SizedBox(width: 10),
              Text('Page Information'),
            ],
          ),
          content: SizedBox(
            width: 780,
            height: 560,
            child: ListView.separated(
              itemCount: entries.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final entry = entries[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 150,
                        child: Text(
                          entry.key,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: SelectableText(entry.value)),
                    ],
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: currentUrl));
                if (mounted) setState(() => _status = 'Page URL copied');
              },
              icon: const Icon(Icons.link),
              label: const Text('Copy URL'),
            ),
            TextButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: copyText));
                if (mounted) setState(() => _status = 'Page information copied');
              },
              icon: const Icon(Icons.copy_all),
              label: const Text('Copy Info'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) setState(() => _status = 'Could not read page information: $e');
    }
  }

  void _showDeveloperMenu() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 18),
          child: Wrap(
            runSpacing: 4,
            children: [
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xff075985),
                  child: Icon(Icons.code, color: Colors.white),
                ),
                title: const Text(
                  'Developer Mode v1',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
                subtitle: Text(
                  _tab == null
                      ? 'Open a page to use developer tools'
                      : (_tab!.title.trim().isEmpty ? _tab!.url : _tab!.title),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              ListTile(
                leading: const Icon(Icons.developer_mode),
                title: const Text('Open DevTools'),
                subtitle: const Text('Elements, Console, Network, Sources, Storage and more'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _openDeveloperTools();
                },
              ),
              ListTile(
                leading: const Icon(Icons.code),
                title: const Text('View Page Source'),
                subtitle: const Text('HTML source with line numbers and copy support'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _viewPageSource();
                },
              ),
              ListTile(
                leading: const Icon(Icons.javascript),
                title: const Text('Run JavaScript'),
                subtitle: const Text('Execute JavaScript in the current page and inspect the result'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _showJavaScriptRunner();
                },
              ),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('Page Info'),
                subtitle: const Text('URL, viewport, document size, cookies, storage and page counts'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _showPageInfo();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showBrandMenu() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 18),
          child: Wrap(
            runSpacing: 8,
            children: [
              const ListTile(
                leading: CircleAvatar(
                  radius: 24,
                  backgroundImage: AssetImage('assets/champak_roy.jpg'),
                ),
                title: Text("Champak's Browser", style: TextStyle(fontWeight: FontWeight.w900)),
                subtitle: Text('Learn With Champak • Designed by Champak Roy'),
              ),
              ListTile(
                leading: const Icon(Icons.login),
                title: const Text('Google Sign-in in Microsoft Edge'),
                subtitle: const Text('Google blocks authentication inside WebView2'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _openGoogleSignInInEdge();
                },
              ),
              ListTile(
                leading: const Icon(Icons.visibility_off_outlined),
                title: Text(_incognitoProcess ? 'New Incognito Tab' : 'New Incognito Window'),
                subtitle: const Text('Private profile, separate from normal browsing'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _openIncognitoTab();
                },
              ),
              ListTile(
                leading: const Icon(Icons.mic),
                title: const Text('Voice Type into Website'),
                subtitle: const Text('Click a text field first; Ctrl+Alt+M also works'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _voiceTypeWebsiteField();
                },
              ),
              ListTile(
                leading: const Icon(Icons.menu_book),
                title: const Text('How to Use'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _showHowToUse();
                },
              ),
              ListTile(
                leading: const Icon(Icons.contact_mail),
                title: const Text('Contact Champak Roy'),
                subtitle: const Text('champaksworld@gmail.com • +91 9335874326'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _showContactChampak();
                },
              ),
              ListTile(
                leading: Icon(_isDefaultBrowser ? Icons.verified : Icons.check_circle_outline),
                title: Text(_isDefaultBrowser ? 'Default Browser ✓' : 'Default Browser'),
                subtitle: Text(
                  _isDefaultBrowser
                      ? 'Already the Windows default for HTTP and HTTPS'
                      : 'Register and open Windows Default Apps',
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _showDefaultBrowserSetup();
                },
              ),
              ListTile(
                leading: const Icon(Icons.tune),
                title: const Text('Manage Toolbar'),
                subtitle: const Text('Add links, show/hide buttons and change their order'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _showToolbarManager();
                },
              ),
              ListTile(
                leading: const Icon(Icons.developer_mode),
                title: const Text('Developer Mode'),
                subtitle: const Text('DevTools, source, JavaScript and page information'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _showDeveloperMenu();
                },
              ),
              ListTile(
                leading: const Icon(Icons.code),
                title: const Text('Code on GitHub'),
                subtitle: const Text('Programmer-s-Picnic / json-images / windows_app'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _newTab(githubCodeUrl);
                },
              ),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('Disclaimer'),
                subtitle: const Text('This browser is strictly for learning purposes.'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _showDisclaimer();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _safeBack() async {
    try {
      await _controller?.goBack();
    } catch (_) {
      setState(() => _status = 'No back page');
    }
  }

  Future<void> _safeForward() async {
    try {
      await _controller?.goForward();
    } catch (_) {
      setState(() => _status = 'No forward page');
    }
  }

  Future<void> _checkUpdate() async {
    setState(() => _checking = true);
    try {
      final response = await http.get(Uri.parse(versionUrl));
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      setState(() => _status = 'Latest Windows version: ${data['versionName'] ?? 'unknown'}');
    } catch (_) {
      setState(() => _status = 'Windows update link ready');
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  String _normalizeToolbarUrl(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return '';
    final parsed = Uri.tryParse(value);
    if (parsed != null && (parsed.scheme == 'http' || parsed.scheme == 'https')) {
      return parsed.toString();
    }
    final withScheme = Uri.tryParse('https://$value');
    if (withScheme != null && withScheme.host.isNotEmpty) {
      return withScheme.toString();
    }
    return '';
  }

  Future<void> _addOrEditToolbarLink({String? id}) async {
    final existing = id == null
        ? null
        : _customToolbarLinks.cast<Map<String, String>?>().firstWhere(
              (item) => item?['id'] == id,
              orElse: () => null,
            );
    final labelController = TextEditingController(text: existing?['label'] ?? '');
    final urlController = TextEditingController(text: existing?['url'] ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Row(
          children: [
            Icon(id == null ? Icons.add_link : Icons.edit),
            const SizedBox(width: 10),
            Text(id == null ? 'Add Toolbar Link' : 'Edit Toolbar Link'),
          ],
        ),
        content: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: labelController,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Button label',
                  hintText: 'Example: My Website',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: urlController,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'Link',
                  hintText: 'https://example.com',
                  prefixIcon: Icon(Icons.link),
                  border: OutlineInputBorder(),
                ),
                onSubmitted: (_) => Navigator.pop(dialogContext, true),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(dialogContext, true),
            icon: const Icon(Icons.save),
            label: Text(id == null ? 'Add Link' : 'Save'),
          ),
        ],
      ),
    );

    if (saved != true) {
      labelController.dispose();
      urlController.dispose();
      return;
    }

    final label = labelController.text.trim();
    final url = _normalizeToolbarUrl(urlController.text);
    labelController.dispose();
    urlController.dispose();

    if (label.isEmpty || url.isEmpty) {
      if (mounted) {
        setState(() => _status = 'Enter a valid label and web address');
      }
      return;
    }

    setState(() {
      if (id == null) {
        final newId = 'custom-link-${DateTime.now().microsecondsSinceEpoch}';
        _customToolbarLinks.add(<String, String>{
          'id': newId,
          'label': label,
          'url': url,
        });
        _toolbarOrder.add(newId);
        _status = '$label added to toolbar';
      } else {
        final index = _customToolbarLinks.indexWhere((item) => item['id'] == id);
        if (index >= 0) {
          _customToolbarLinks[index] = <String, String>{
            'id': id,
            'label': label,
            'url': url,
          };
          _status = '$label updated';
        }
      }
    });
    await _saveToolbarLayout();
  }

  Future<void> _deleteCustomToolbarLink(String id) async {
    final index = _customToolbarLinks.indexWhere((item) => item['id'] == id);
    if (index < 0) return;
    final label = _customToolbarLinks[index]['label'] ?? 'Link';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove Toolbar Link?'),
        content: Text('Remove "$label" from the toolbar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _customToolbarLinks.removeWhere((item) => item['id'] == id);
      _toolbarOrder.remove(id);
      _hiddenToolbarItems.remove(id);
      _status = '$label removed from toolbar';
    });
    await _saveToolbarLayout();
  }

  Map<String, _ToolbarAction> _toolbarActions() {
    final actions = <String, _ToolbarAction>{
        'voice-type': _ToolbarAction(
          id: 'voice-type',
          label: 'Voice Type',
          icon: Icons.mic,
          onPressed: _voiceTypeWebsiteField,
          important: true,
        ),
        'home': _ToolbarAction(
          id: 'home',
          label: 'Home',
          icon: Icons.home,
          onPressed: () => _load(homeUrl),
        ),
        'learn': _ToolbarAction(
          id: 'learn',
          label: 'Learn With Champak',
          icon: Icons.school,
          onPressed: () => _newTab(homeUrl),
          important: true,
        ),
        'inside-kashi': _ToolbarAction(
          id: 'inside-kashi',
          label: 'Inside Kashi',
          icon: Icons.temple_hindu,
          onPressed: () => _newTab(insideKashiUrl),
        ),
        'youtube': _ToolbarAction(
          id: 'youtube',
          label: 'YouTube',
          icon: Icons.smart_display,
          onPressed: () => _newTab(youtubeUrl),
        ),
        'whatsapp': _ToolbarAction(
          id: 'whatsapp',
          label: 'WhatsApp Web',
          icon: Icons.chat,
          onPressed: () => _newTab(whatsappUrl),
        ),
        'google': _ToolbarAction(
          id: 'google',
          label: 'Google',
          icon: Icons.search,
          onPressed: () => _newTab(googleSearchUrl),
        ),
        'google-signin': _ToolbarAction(
          id: 'google-signin',
          label: 'Google Sign-in',
          icon: Icons.login,
          onPressed: _openGoogleSignInInEdge,
          important: true,
        ),
        'g-account': _ToolbarAction(
          id: 'g-account',
          label: 'G Account (Edge)',
          icon: Icons.account_circle,
          onPressed: _openGoogleAccountInEdge,
        ),
        'gmail': _ToolbarAction(
          id: 'gmail',
          label: 'Gmail (Edge)',
          icon: Icons.mail,
          onPressed: _openGmailInEdge,
        ),
        'add-bookmark': _ToolbarAction(
          id: 'add-bookmark',
          label: 'Add Bookmark',
          icon: Icons.bookmark_add,
          onPressed: _bookmarkCurrentPage,
          important: true,
        ),
        'bookmarks': _ToolbarAction(
          id: 'bookmarks',
          label: 'Bookmarks',
          icon: Icons.bookmarks,
          onPressed: _showBookmarks,
          important: true,
        ),
        'history': _ToolbarAction(
          id: 'history',
          label: 'History',
          icon: Icons.history,
          onPressed: _showHistory,
        ),
        'incognito': _ToolbarAction(
          id: 'incognito',
          label: _incognitoProcess ? 'New Private Tab' : 'Incognito',
          icon: Icons.visibility_off_outlined,
          onPressed: _openIncognitoTab,
          important: true,
        ),
        'rotate-tabs': _ToolbarAction(
          id: 'rotate-tabs',
          label: _tabRotationActive
              ? (_tabRotationPaused ? 'Rotate Paused' : 'Rotate ${_tabRotationRemainingSeconds}s')
              : 'Rotate Tabs',
          icon: _tabRotationPaused ? Icons.pause_circle_outline : Icons.autorenew,
          onPressed: _showTabRotationDialog,
          important: _tabRotationActive,
        ),
        'developer': _ToolbarAction(
          id: 'developer',
          label: 'Developer',
          icon: Icons.developer_mode,
          onPressed: _showDeveloperMenu,
          important: true,
        ),
        'download': _ToolbarAction(
          id: 'download',
          label: 'Download',
          icon: Icons.download,
          onPressed: _downloadCurrentUrl,
          important: true,
        ),
        'open-file': _ToolbarAction(
          id: 'open-file',
          label: 'Open File',
          icon: Icons.file_open,
          onPressed: _openLastDownloadedFile,
          important: true,
        ),
        'downloads': _ToolbarAction(
          id: 'downloads',
          label: 'Downloads',
          icon: Icons.folder_open,
          onPressed: _openDownloadsFolder,
        ),
        'screenshot': _ToolbarAction(
          id: 'screenshot',
          label: 'Screenshot',
          icon: Icons.camera_alt_outlined,
          onPressed: _takeTabScreenshot,
          important: true,
        ),
        'privacy': _ToolbarAction(
          id: 'privacy',
          label: _tab?.privacyBlur == true ? 'Privacy On' : 'Privacy',
          icon: Icons.visibility_off,
          onPressed: _togglePrivacyBlur,
        ),
        'default-browser': _ToolbarAction(
          id: 'default-browser',
          label: _isDefaultBrowser ? 'Default ✓' : 'Set Default',
          icon: _isDefaultBrowser ? Icons.verified : Icons.check_circle,
          onPressed: _showDefaultBrowserSetup,
          important: !_isDefaultBrowser,
        ),
        'github-code': _ToolbarAction(
          id: 'github-code',
          label: 'GitHub Code',
          icon: Icons.code,
          onPressed: () => _newTab(githubCodeUrl),
        ),
        'disclaimer': _ToolbarAction(
          id: 'disclaimer',
          label: 'Disclaimer',
          icon: Icons.info_outline,
          onPressed: _showDisclaimer,
        ),
        'win-update': _ToolbarAction(
          id: 'win-update',
          label: 'Win Update',
          icon: Icons.system_update_alt,
          onPressed: () => _newTab(windowsInstallerUrl),
        ),
        'apk': _ToolbarAction(
          id: 'apk',
          label: 'APK',
          icon: Icons.android,
          onPressed: () => _newTab(apkUrl),
        ),
      };

    for (final item in _customToolbarLinks) {
      final id = item['id'] ?? '';
      final label = item['label'] ?? 'Link';
      final url = item['url'] ?? '';
      if (id.isEmpty || url.isEmpty) continue;
      actions[id] = _ToolbarAction(
        id: id,
        label: label,
        icon: Icons.link,
        onPressed: () => _newTab(url),
        important: true,
      );
    }
    return actions;
  }

  double _estimatedToolbarActionWidth(_ToolbarAction action) {
    final textWidth = action.label.length * (action.important ? 8.4 : 7.7);
    final base = action.important ? 58.0 : 52.0;
    return (textWidth + base).clamp(84.0, 190.0).toDouble();
  }

  Future<void> _showToolbarOverflowDialog(List<_ToolbarAction> actions) async {
    if (actions.isEmpty || !mounted) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.apps, color: Color(0xff075985)),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'More Browser Tools',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
            IconButton(
              tooltip: 'Close',
              onPressed: () => Navigator.pop(dialogContext),
              icon: const Icon(Icons.close),
            ),
          ],
        ),
        content: SizedBox(
          width: 620,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 520),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: actions.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, index) {
                final action = actions[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: action.important
                        ? const Color(0xffffc107)
                        : const Color(0xff075985),
                    foregroundColor: action.important ? Colors.black : Colors.white,
                    child: Icon(action.icon, size: 20),
                  ),
                  title: Text(
                    action.label,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pop(dialogContext);
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) action.onPressed();
                    });
                  },
                );
              },
            ),
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.pop(dialogContext);
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _showToolbarManager();
              });
            },
            icon: const Icon(Icons.tune),
            label: const Text('Manage Toolbar'),
          ),
        ],
      ),
    );
  }

  Widget _managedToolbarBar() {
    return SizedBox(
      height: 46,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final actionMap = _toolbarActions();
          final ordered = <_ToolbarAction>[];
          for (final id in _toolbarOrder) {
            if (_hiddenToolbarItems.contains(id)) continue;
            final action = actionMap[id];
            if (action != null) ordered.add(action);
          }

          const manageReserve = 112.0;
          const moreReserve = 118.0;
          final available = math.max(0.0, constraints.maxWidth - manageReserve);
          var used = 0.0;
          final visible = <_ToolbarAction>[];
          final overflow = <_ToolbarAction>[];

          for (final action in ordered) {
            final estimate = _estimatedToolbarActionWidth(action);
            final canFit = visible.length < 14 &&
                used + estimate + moreReserve <= available;
            if (canFit) {
              visible.add(action);
              used += estimate;
            } else {
              overflow.add(action);
            }
          }

          return Row(
            children: [
              ...visible.map(_managedToolbarButton),
              if (overflow.isNotEmpty)
                _toolbarButton(
                  'More (' + overflow.length.toString() + ')',
                  Icons.more_horiz,
                  () => _showToolbarOverflowDialog(overflow),
                  important: true,
                ),
              _toolbarButton(
                'Manage',
                Icons.tune,
                _showToolbarManager,
                important: true,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _managedToolbarButton(_ToolbarAction action) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onSecondaryTapDown: (details) =>
          _showToolbarItemContextMenu(action.id, details.globalPosition),
      child: _toolbarButton(
        action.label,
        action.icon,
        action.onPressed,
        important: action.important,
      ),
    );
  }

  void _moveToolbarItem(String id, int delta) {
    final index = _toolbarOrder.indexOf(id);
    final target = index + delta;
    if (index < 0 || target < 0 || target >= _toolbarOrder.length) return;

    setState(() {
      final item = _toolbarOrder.removeAt(index);
      _toolbarOrder.insert(target, item);
      _status = 'Toolbar entry moved';
    });
    unawaited(_saveToolbarLayout());
  }

  Future<void> _showToolbarItemContextMenu(String id, Offset position) async {
    final actions = _toolbarActions();
    final action = actions[id];
    if (action == null || !mounted) return;

    final index = _toolbarOrder.indexOf(id);
    final choice = await showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(position.dx, position.dy, 0, 0),
      items: <PopupMenuEntry<String>>[
        PopupMenuItem(
          value: 'hide',
          child: ListTile(
            dense: true,
            leading: const Icon(Icons.visibility_off),
            title: Text('Hide ${action.label}'),
          ),
        ),
        PopupMenuItem(
          value: 'left',
          enabled: index > 0,
          child: const ListTile(
            dense: true,
            leading: Icon(Icons.arrow_back),
            title: Text('Move Left'),
          ),
        ),
        PopupMenuItem(
          value: 'right',
          enabled: index >= 0 && index < _toolbarOrder.length - 1,
          child: const ListTile(
            dense: true,
            leading: Icon(Icons.arrow_forward),
            title: Text('Move Right'),
          ),
        ),
        if (id.startsWith('custom-link-')) ...[
          const PopupMenuDivider(),
          PopupMenuItem(
            value: 'edit',
            child: ListTile(
              dense: true,
              leading: const Icon(Icons.edit),
              title: Text('Edit ${action.label}'),
            ),
          ),
          PopupMenuItem(
            value: 'delete',
            child: ListTile(
              dense: true,
              leading: const Icon(Icons.delete_outline),
              title: Text('Remove ${action.label}'),
            ),
          ),
        ],
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: 'manage',
          child: ListTile(
            dense: true,
            leading: Icon(Icons.tune),
            title: Text('Manage Toolbar'),
          ),
        ),
      ],
      elevation: 12,
    );

    switch (choice) {
      case 'hide':
        setState(() {
          _hiddenToolbarItems.add(id);
          _status = '${action.label} hidden from toolbar';
        });
        unawaited(_saveToolbarLayout());
        break;
      case 'left':
        _moveToolbarItem(id, -1);
        break;
      case 'right':
        _moveToolbarItem(id, 1);
        break;
      case 'edit':
        unawaited(_addOrEditToolbarLink(id: id));
        break;
      case 'delete':
        unawaited(_deleteCustomToolbarLink(id));
        break;
      case 'manage':
        _showToolbarManager();
        break;
    }
  }

  void _showToolbarManager() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setLocalState) {
          final actions = _toolbarActions();

          void refresh() {
            if (mounted) setState(() {});
            setLocalState(() {});
            unawaited(_saveToolbarLayout());
          }

          return AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.tune),
                SizedBox(width: 10),
                Text('Manage Toolbar'),
              ],
            ),
            content: SizedBox(
              width: 680,
              height: 610,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Choose which shortcut entries appear and change their order. '
                    'You can also add your own web links and right-click visible buttons for quick controls.',
                  ),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: () async {
                      await _addOrEditToolbarLink();
                      refresh();
                    },
                    icon: const Icon(Icons.add_link),
                    label: const Text('Add Link to Toolbar'),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: ListView.builder(
                      itemCount: _toolbarOrder.length,
                      itemBuilder: (context, index) {
                        final id = _toolbarOrder[index];
                        final action = actions[id];
                        if (action == null) return const SizedBox.shrink();
                        final visible = !_hiddenToolbarItems.contains(id);

                        return Card(
                          margin: const EdgeInsets.only(bottom: 6),
                          child: ListTile(
                            leading: Icon(action.icon),
                            title: Text(
                              action.label,
                              style: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                            subtitle: Text(visible ? 'Visible' : 'Hidden'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (id.startsWith('custom-link-'))
                                  IconButton(
                                    tooltip: 'Edit link',
                                    onPressed: () async {
                                      await _addOrEditToolbarLink(id: id);
                                      refresh();
                                    },
                                    icon: const Icon(Icons.edit),
                                  ),
                                if (id.startsWith('custom-link-'))
                                  IconButton(
                                    tooltip: 'Remove link',
                                    onPressed: () async {
                                      await _deleteCustomToolbarLink(id);
                                      refresh();
                                    },
                                    icon: const Icon(Icons.delete_outline),
                                  ),
                                IconButton(
                                  tooltip: 'Move up / left',
                                  onPressed: index == 0
                                      ? null
                                      : () {
                                          final item = _toolbarOrder.removeAt(index);
                                          _toolbarOrder.insert(index - 1, item);
                                          refresh();
                                        },
                                  icon: const Icon(Icons.arrow_upward),
                                ),
                                IconButton(
                                  tooltip: 'Move down / right',
                                  onPressed: index == _toolbarOrder.length - 1
                                      ? null
                                      : () {
                                          final item = _toolbarOrder.removeAt(index);
                                          _toolbarOrder.insert(index + 1, item);
                                          refresh();
                                        },
                                  icon: const Icon(Icons.arrow_downward),
                                ),
                                Switch(
                                  value: visible,
                                  onChanged: (value) {
                                    if (value) {
                                      _hiddenToolbarItems.remove(id);
                                    } else {
                                      _hiddenToolbarItems.add(id);
                                    }
                                    refresh();
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton.icon(
                onPressed: () {
                  _hiddenToolbarItems.clear();
                  refresh();
                },
                icon: const Icon(Icons.visibility),
                label: const Text('Show All'),
              ),
              TextButton.icon(
                onPressed: () {
                  _toolbarOrder = <String>[
                    ..._defaultToolbarOrder,
                    ..._customToolbarLinks
                        .map((item) => item['id']!)
                        .where((id) => id.isNotEmpty),
                  ];
                  _hiddenToolbarItems.clear();
                  refresh();
                },
                icon: const Icon(Icons.restart_alt),
                label: const Text('Reset Default'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Done'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _toolbarButton(String text, IconData icon, VoidCallback onPressed, {bool important = false}) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: important
          ? FilledButton.icon(
              onPressed: onPressed,
              icon: Icon(icon, size: 16),
              label: Text(text),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.amber,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
              ),
            )
          : FilledButton.icon(
              onPressed: onPressed,
              icon: Icon(icon, size: 15),
              label: Text(text),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
                textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
              ),
            ),
    );
  }

  Widget _tabButton(int index) {
    final tab = _tabs[index];
    final selected = index == _current;
    final rawTitle = tab.title.trim().isEmpty ? 'New Tab' : tab.title.trim();
    final title = (!_windowHasFocus && tab.privacyBlur) ? 'Private Tab' : rawTitle;

    return Container(
      constraints: const BoxConstraints(maxWidth: 260, minWidth: 150),
      margin: const EdgeInsets.only(right: 6, top: 4, bottom: 4),
      decoration: BoxDecoration(
        color: selected ? Colors.amber : const Color(0xff0b395d),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: selected ? Colors.amberAccent : Colors.white24),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(13),
              onTap: () => _switchTab(index),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Row(
                  children: [
                    Icon(_incognitoProcess ? Icons.visibility_off_outlined : Icons.language,
                         size: 16, color: selected ? Colors.black : Colors.white),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${index + 1}. $title',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: selected ? Colors.black : Colors.white,
                          fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => _closeTab(index),
            child: Padding(
              padding: const EdgeInsets.all(7),
              child: Icon(Icons.close, size: 16, color: selected ? Colors.black : Colors.white70),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabRotationIndicator() {
    if (!_tabRotationActive) return const SizedBox.shrink();

    final remaining = _tabRotationRemainingSeconds;
    final progress = _tabRotationProgress;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: _showTabRotationDialog,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        width: 190,
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: _tabRotationPaused
                ? const [Color(0xff475569), Color(0xff334155)]
                : const [Color(0xff0369a1), Color(0xff0f766e)],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white38),
          boxShadow: const [
            BoxShadow(
              blurRadius: 10,
              offset: Offset(0, 3),
              color: Color(0x33000000),
            ),
          ],
        ),
        child: Row(
          children: [
            Transform.rotate(
              angle: _tabRotationPaused ? 0 : progress * math.pi * 2,
              child: Icon(
                _tabRotationPaused ? Icons.pause : Icons.autorenew,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _tabRotationPaused ? 'Rotation paused' : 'Next tab in ${remaining}s',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 11.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 4,
                      backgroundColor: Colors.white24,
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: _tabRotationPaused ? _resumeTabRotation : _pauseTabRotation,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Icon(
                  _tabRotationPaused ? Icons.play_arrow : Icons.pause,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabStrip() {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: const Color(0xff02182a),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        children: [
          Text(_incognitoProcess ? 'Incognito tabs' : 'Tabs',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          const SizedBox(width: 8),
          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _tabs.length,
              itemBuilder: (context, index) => _tabButton(index),
            ),
          ),
          _tabRotationIndicator(),
          if (!_tabRotationActive)
            _toolbarButton('Rotate', Icons.autorenew, _showTabRotationDialog, important: true),
          _toolbarButton('New', Icons.add_box,
              () => _newTab(_incognitoProcess ? 'about:blank' : homeUrl),
              important: true),
          _toolbarButton(_incognitoProcess ? 'Private +' : 'Incognito',
              Icons.visibility_off_outlined, _openIncognitoTab, important: true),
          _toolbarButton('List', Icons.tab, _showTabs, important: true),
          if (!_incognitoProcess)
            _toolbarButton('Timed', Icons.alarm, _showTimedSiteDialog, important: true),
        ],
      ),
    );
  }

  Widget _header() {
    if (_fullScreen) {
      return Positioned(
        left: 12,
        top: 12,
        child: FilledButton.icon(
          onPressed: _toggleFullScreen,
          icon: const Icon(Icons.fullscreen_exit, size: 18),
          label: const Text('Exit Full Screen'),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [Color(0xff022c43), Color(0xff075985), Color(0xff0b6f9f)]),
        boxShadow: [BoxShadow(blurRadius: 7, color: Colors.black26, offset: Offset(0, 2))],
      ),
      child: Column(
        children: [
          Row(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(28),
                onTap: _showContactChampak,
                child: const CircleAvatar(
                  radius: 25,
                  backgroundColor: Colors.white,
                  backgroundImage: AssetImage('assets/champak_roy.jpg'),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Champak's Browser",
                      style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900),
                    ),
                    Text(
                      _incognitoProcess
                          ? 'INCOGNITO • Browsing history and session tabs are not saved'
                          : 'Learn With Champak • Designed by Champak Roy • Strictly for learning purposes',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Color(0xffffdd80), fontSize: 12.5, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      _incognitoProcess
                          ? 'Private profile • Websites, networks and downloads may retain records'
                          : (_privacyHidden ? 'Private Tab' : (_tab?.title ?? 'Browser')),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (!_incognitoProcess) _localClockWeatherPanel(),
              const SizedBox(width: 8),
              _toolbarButton('How to Use', Icons.menu_book, _showHowToUse, important: true),
              _toolbarButton('Contact', Icons.contact_mail, _showContactChampak, important: true),
              _toolbarButton('Menu', Icons.menu, _showBrandMenu),
            ],
          ),
          const SizedBox(height: 7),
          _tabStrip(),
          const SizedBox(height: 7),
          Row(
            children: [
              _toolbarButton('Back', Icons.arrow_back, _safeBack),
              _toolbarButton('Forward', Icons.arrow_forward, _safeForward),
              _toolbarButton('Reload', Icons.refresh, () => _controller?.reload()),
              Expanded(
                child: TextField(
                  controller: _addressController,
                  focusNode: _addressFocusNode,
                  onSubmitted: _load,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText: 'Type a website, search, or paste a link',
                    prefixIcon: const Icon(Icons.language),
                    suffixIcon: IconButton(
                      tooltip: 'Voice type in address bar (Ctrl+Alt+M)',
                      icon: const Icon(Icons.mic, color: Color(0xff075985)),
                      onPressed: _voiceTypeAddressBar,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _toolbarButton('Go', Icons.play_arrow, () => _load(_addressController.text), important: true),
              _toolbarButton(
                _fullScreen ? 'Exit Full Screen' : 'Full Screen',
                _fullScreen ? Icons.fullscreen_exit : Icons.fullscreen,
                _toggleFullScreen,
              ),
            ],
          ),
          const SizedBox(height: 6),
          _managedToolbarBar(),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.school_outlined, color: Color(0xffffdd80), size: 15),
              const SizedBox(width: 5),
              const Text(
                'Learn With Champak',
                style: TextStyle(color: Color(0xffffdd80), fontWeight: FontWeight.w900, fontSize: 12),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _status,
                  style: const TextStyle(color: Colors.white70, fontSize: 11.5),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (_checking)
                const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tab = _tab;
    return Scaffold(
      backgroundColor: const Color(0xff031526),
      body: Stack(
        children: [
          Column(
            children: [
              if (!_fullScreen) _header(),
              Expanded(
                child: tab == null || !tab.ready
                    ? Center(child: Text(_status, style: const TextStyle(color: Colors.white)))
                    : Stack(
                        fit: StackFit.expand,
                        children: [
                          RepaintBoundary(
                            key: _webViewAreaKey,
                            child: Webview(
                              tab.controller,
                              permissionRequested: (_, __, ___) => WebviewPermissionDecision.allow,
                            ),
                          ),
                          if (_privacyHidden)
                            ClipRect(
                              child: BackdropFilter(
                                filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                                child: Container(
                                  color: const Color(0xcc031526),
                                  alignment: Alignment.center,
                                  child: const Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.visibility_off, color: Colors.white, size: 52),
                                      SizedBox(height: 14),
                                      Text(
                                        'PRIVATE TAB',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 26,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 1.3,
                                        ),
                                      ),
                                      SizedBox(height: 6),
                                      Text(
                                        'Return to Learn With Champak to reveal this tab',
                                        style: TextStyle(color: Colors.white70, fontSize: 15),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
              ),
            ],
          ),
          if (_fullScreen) _header(),
        ],
      ),
    );
  }
}
