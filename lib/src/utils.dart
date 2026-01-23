import 'package:json_to_xml/src/constants.dart';
import 'package:json_to_xml/src/models.dart';

bool isObj(dynamic val) => val != null && val is Map;

bool isFunc(dynamic val) => val is Function;

bool isStr(dynamic val) => val is String;

bool isArr(dynamic val) => val is List;

bool isUndef(dynamic val) => val == null;

bool keyExists(dynamic val, String key) => isObj(val) && val.containsKey(key);

bool objIsEmpty(dynamic val) {
  if (!isObj(val)) return false;

  if (val is Map && val.isEmpty) return true;
  if (val is List && val.isEmpty) return true;

  return false;
}

String makeBeautiful(String char, [int level = 0, bool? enable]) {
  enable = enable ?? DEFAULTS.BEAUTIFY;
  String str = char;

  if (!enable) {
    return DEFAULTS.EMPTY_STR;
  }

  if (char == DEFAULTS.SPACE) {
    str = DEFAULTS.EMPTY_STR;
    if (level > 0) {
      for (int i = DEFAULTS.LEVEL_INIT; i < level; i += DEFAULTS.LEVEL_INCREMENT) {
        str += char;
      }
    }
    return str;
  }

  return str;
}

SetEntities createEntityHandler(InputData entityMap) {
  final entityMapData = entityMap;
  final RegExp? entityMapRegex = entityMapData.isNotEmpty
      ? RegExp(entityMapData.keys.join('|'), caseSensitive: false)
      : null;

  return (String str) {
    if (entityMapRegex == null) return str;
    return str.replaceAllMapped(entityMapRegex, (match) {
      return entityMapData[match.group(0)] ?? DEFAULTS.EMPTY_STR;
    });
  };
}

bool checkChildTags(dynamic data, String attrKey, String contentKey) {
  if (isObj(data) && !isArr(data)) {
    final dataKeys = (data as Map).keys.toList();
    return dataKeys.isNotEmpty &&
        (dataKeys.any((k) => k == contentKey && isObj(data[k])) ||
            dataKeys.any((k) => ![attrKey, contentKey].contains(k)));
  } else if (isArr(data)) {
    return (data as List).isNotEmpty;
  }
  return false;
}

String createTag(String tagType, TagProps tagProps) {
  switch (tagType) {
    case TAGS.OPENING:
      return '${makeBeautiful(DEFAULTS.SPACE, tagProps.level, tagProps.beautify)}'
          '<${tagProps.name}${setAttributes(tagProps.attributes, tagProps.setEntities)}'
          '${!tagProps.selfClosing ? '>' : '/>${makeBeautiful(DEFAULTS.NEW_LINE, DEFAULTS.LEVEL_INIT, tagProps.beautify)}'}';

    case TAGS.CLOSING:
      return '${tagProps.hasChidTags ? makeBeautiful(DEFAULTS.SPACE, tagProps.level, tagProps.beautify) : DEFAULTS.EMPTY_STR}'
          '</${tagProps.name}>${makeBeautiful(DEFAULTS.NEW_LINE, DEFAULTS.LEVEL_INIT, tagProps.beautify)}';

    default:
      return DEFAULTS.EMPTY_STR;
  }
}

String setStringVal(dynamic inputData, bool doubleQuotes, SetEntities? setEntities) {
  dynamic v = isFunc(inputData) ? inputData() : inputData;

  if (isStr(v)) {
    v = setEntities != null ? setEntities(v as String) : v;
  }

  return doubleQuotes ? '"$v"' : '$v';
}

String setAttributes(dynamic attributes, SetEntities? setEntities) {
  String str = DEFAULTS.EMPTY_STR;

  if (attributes != null && attributes is Map) {
    for (var a in attributes.keys) {
      str += ' $a=${setStringVal(attributes[a], DEFAULTS.DOUBLE_QUOTES, setEntities)}';
    }
  }

  return str;
}

String setDeclaration(DeclarationData? decAttrs, SetEntities? setEntities, [bool? enableBeautify]) {
  enableBeautify = enableBeautify ?? DEFAULTS.BEAUTIFY;

  final Map<String, dynamic> attrs = decAttrs != null
      ? {
          if (decAttrs.version != null) 'version': decAttrs.version,
          if (decAttrs.standalone != null) 'standalone': decAttrs.standalone,
          if (decAttrs.encoding != null) 'encoding': decAttrs.encoding,
        }
      : Map<String, dynamic>.from(DEFAULTS.DECLARATION);

  return '<?xml${setAttributes(attrs, setEntities)}?>${makeBeautiful(DEFAULTS.NEW_LINE, DEFAULTS.LEVEL_INIT, enableBeautify)}';
}

bool hasTagContent(dynamic data, String attrKey) {
  if (isObj(data)) {
    return (data as Map).keys.any((key) => key != attrKey);
  }
  return data != null;
}
