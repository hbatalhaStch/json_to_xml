import 'package:json_to_xml/src/constants.dart';
import 'package:json_to_xml/src/models.dart';

bool isObj(dynamic v) => v is Map;
bool isArr(dynamic v) => v is List;
bool isStr(dynamic v) => v is String;
bool isFunc(dynamic v) => v is Function;

String makeBeautiful(String char, {int? level, bool enable = false}) {
  String str = char;

  if (!enable) {
    return DEFAULTS.EMPTY_STR;
  }

  if (char == DEFAULTS.SPACE) {
    str = DEFAULTS.EMPTY_STR;
    if (level != null && level > 0) {
      for (int i = 0; i < level; i++) {
        str += char;
      }
    }
    return str;
  }
  return str;
}

String Function(String) createEntityHandler(InputData? entityMap) {
  final RegExp? entityMapRegex = entityMap != null && entityMap.isNotEmpty
      ? RegExp(entityMap.keys.join('|'), caseSensitive: false)
      : null;

  return (String str) {
    if (entityMapRegex == null) return str;
    return str.replaceAllMapped(entityMapRegex, (match) {
      return entityMap?[match.group(0)] ?? DEFAULTS.EMPTY_STR;
    });
  };
}

bool checkChildTags(dynamic data, String attrKey, String contentKey) {
  return isObj(data) && data.keys.any((tagName) => ![attrKey, contentKey].contains(tagName));
}

class CreateTag {
  static String opening(TagProps tagProps) {
    return '${makeBeautiful(DEFAULTS.SPACE, level: tagProps.level, enable: tagProps.beautify)}'
        '<${tagProps.name}${setAttributes(tagProps.attributes, tagProps.setEntities)}>';
  }

  static String selfClosing(TagProps tagProps) {
    return '${makeBeautiful(DEFAULTS.SPACE, level: tagProps.level, enable: tagProps.beautify)}'
        '<${tagProps.name}${setAttributes(tagProps.attributes, tagProps.setEntities)}/>'
        '${makeBeautiful(DEFAULTS.NEW_LINE, enable: tagProps.beautify)}';
  }

  static String closing(TagProps tagProps) {
    return '${tagProps.hasChidTags ? makeBeautiful(DEFAULTS.SPACE, level: tagProps.level, enable: tagProps.beautify) : DEFAULTS.EMPTY_STR}'
        '</${tagProps.name}>'
        '${makeBeautiful(DEFAULTS.NEW_LINE, enable: tagProps.beautify)}';
  }
}

// Alternative approach using a Map if you prefer
final Map<String, String Function(TagProps)> createTag = {
  TAGS.OPENING: CreateTag.opening,
  TAGS.SELF_CLOSING: CreateTag.selfClosing,
  TAGS.CLOSING: CreateTag.closing,
};

String setStringVal(
  dynamic inputData,
  bool doubleQuotes,
  String Function(String)? setEntities,
) {
  dynamic strVal = isFunc(inputData) ? inputData() : inputData;

  if (isStr(strVal)) {
    strVal = setEntities != null ? setEntities(strVal as String) : strVal;
  }

  return doubleQuotes ? '"$strVal"' : '$strVal';
}

String setAttributes(
  dynamic attributes,
  String Function(String)? setEntities,
) {
  String str = DEFAULTS.EMPTY_STR;

  if (attributes != null && attributes is Map) {
    attributes.forEach((key, value) {
      str += ' $key=${setStringVal(value, true, setEntities)}';
    });
  }

  return str;
}

String setDeclaration(
  DeclarationData? decAttrs,
  String Function(String)? setEntities, {
  bool beauti = false,
}) {
  final Map<String, dynamic> attrs = {
    ...DEFAULTS.DECLARATION,
    if (decAttrs != null) ...{
      if (decAttrs.version != null) 'version': decAttrs.version,
      if (decAttrs.standalone != null) 'standalone': decAttrs.standalone,
      if (decAttrs.encoding != null) 'encoding': decAttrs.encoding,
      ...decAttrs.additionalProperties,
    },
  };

  return '<?xml${setAttributes(attrs, setEntities)}?>'
      '${makeBeautiful(DEFAULTS.NEW_LINE, enable: beauti)}';
}
