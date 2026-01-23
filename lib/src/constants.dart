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

  static const Map<String, String> DECLARATION = {'version': '1.0'};

  static const Map<String, String> ENTITY_MAP = {"<": "&lt;", ">": "&gt;", "&": "&amp;", "'": "&apos;", "\"": "&quot;"};

  static List<dynamic> TYPE_HANDLER(dynamic val) => [true, val];

  static const int LEVEL_INIT = 0;
  static const int LEVEL_INCREMENT = 1;

  static const bool DOUBLE_QUOTES = true;
  static const bool MAKE_TAG = true;
  static const bool BEAUTIFY = true;
  static const bool SELF_CLOSING = true;

  static Map<String, dynamic> get EMPTY_OBJ => {};
  static List<dynamic> get EMPTY_ARR => [];
}
