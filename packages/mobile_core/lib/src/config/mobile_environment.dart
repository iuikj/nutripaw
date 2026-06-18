class MobileEnvironment {
  const MobileEnvironment({
    required this.apiBaseUrl,
    required this.aguiBaseUrl,
    required this.aguiAgentName,
    required this.allowLocalHttp,
  });

  static const _defaultApiBaseUrl = 'http://10.0.2.2:8000/api/v1';
  static const _defaultAguiBaseUrl = 'http://10.0.2.2:8000';
  static const _defaultAguiAgentName = 'v2agent';

  final String apiBaseUrl;
  final String aguiBaseUrl;
  final String aguiAgentName;
  final bool allowLocalHttp;

  Uri get detailedPlanningUri => Uri.parse(aguiBaseUrl).replace(
        path: '/planning/detailed',
      );

  static Future<MobileEnvironment> load() async {
    return MobileEnvironment(
      apiBaseUrl: const String.fromEnvironment(
        'NUTRIPAW_API_BASE_URL',
        defaultValue: _defaultApiBaseUrl,
      ),
      aguiBaseUrl: const String.fromEnvironment(
        'NUTRIPAW_AGUI_BASE_URL',
        defaultValue: _defaultAguiBaseUrl,
      ),
      aguiAgentName: const String.fromEnvironment(
        'NUTRIPAW_AGUI_AGENT_NAME',
        defaultValue: _defaultAguiAgentName,
      ),
      allowLocalHttp: const bool.fromEnvironment(
        'NUTRIPAW_ALLOW_LOCAL_HTTP',
        defaultValue: true,
      ),
    );
  }
}
