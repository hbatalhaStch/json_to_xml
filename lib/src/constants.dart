class TAGS {
  static const String OPENING = 'OPENING';
  static const String CLOSING = 'CLOSING';
  static const String SELF_CLOSING = 'SELF_CLOSING';
}

class DEFAULTS {
  static const String SPACE = '\t';
  static const String NEW_LINE = '\n';
  static const String ATTR_KEY = '@';
  static const String CONTENT_KEY = '#';
  static const String EMPTY_STR = '';

  static const Map<String, String> DECLARATION = {
    'version': '1.0',
  };

  static const Map<String, String> ENTITY_MAP = {
    '<': '&lt;',
    '>': '&gt;',
  };

  static List<dynamic> TYPE_HANDLER(dynamic val) => [true, val];
}
