import 'package:json_to_xml/src/constants.dart';
import 'package:json_to_xml/src/models.dart';
import 'package:json_to_xml/src/utils.dart';

String jsonToXml(
  Map<String, dynamic> jsonData, {
  bool beautify = false,
  bool selfClosing = true,
  InputData? entityMap,
  String attrKey = DEFAULTS.ATTR_KEY,
  String contentKey = DEFAULTS.CONTENT_KEY,
  DeclarationData? declaration,
  TypeHandler? typeHandler,
}) {
  final setEntities = createEntityHandler(
    isObj(entityMap) ? entityMap! : DEFAULTS.ENTITY_MAP,
  );

  String xmlString = setDeclaration(declaration, setEntities, beautify);

  void generateXmlString(String key, dynamic data, int level) {
    final tagAttr = isObj(data) ? (data?[attrKey] ?? DEFAULTS.EMPTY_OBJ) : DEFAULTS.EMPTY_OBJ;
    dynamic contentData = keyExists(data, contentKey) ? data[contentKey] : data;
    contentData = isFunc(contentData) ? contentData() : contentData;

    bool makeTag = DEFAULTS.MAKE_TAG;
    dynamic tagContent = contentData;

    if (isFunc(typeHandler)) {
      final result = typeHandler!(contentData);
      makeTag = result[0];
      tagContent = result[1];
    }

    tagContent = objIsEmpty(tagContent) ? DEFAULTS.EMPTY_STR : tagContent;
    final bool hasChidTags = checkChildTags(tagContent, attrKey, contentKey);
    final bool effectiveSelfClosing = selfClosing && !hasTagContent(tagContent, attrKey);

    // to avoid tag creation
    if (!makeTag || [attrKey, contentKey].contains(key)) {
      return;
    }

    // opening/selfClosing tag
    if (!isArr(tagContent)) {
      xmlString += key.isNotEmpty
          ? createTag(
              TAGS.OPENING,
              TagProps(
                attributes: tagAttr,
                level: level,
                name: key,
                setEntities: setEntities,
                beautify: beautify,
                selfClosing: effectiveSelfClosing,
                hasChidTags: hasChidTags,
                content: tagContent,
              ),
            )
          : DEFAULTS.EMPTY_STR;

      if (effectiveSelfClosing) {
        return;
      }
    }

    if (hasChidTags) {
      // generate child tags recursively
      if (isArr(tagContent)) {
        for (var d in (tagContent as List)) {
          generateXmlString(key, d, level);
        }
      } else {
        xmlString += makeBeautiful(DEFAULTS.NEW_LINE, DEFAULTS.LEVEL_INIT, beautify);
        for (var k in (tagContent as Map).keys) {
          generateXmlString(k as String, tagContent[k], level + DEFAULTS.LEVEL_INCREMENT);
        }
      }
    } else {
      xmlString += setStringVal(tagContent, false, setEntities);
    }

    // closing tag
    if (!isArr(tagContent)) {
      xmlString += key.isNotEmpty
          ? createTag(
              TAGS.CLOSING,
              TagProps(
                level: level,
                hasChidTags: hasChidTags,
                name: key,
                setEntities: setEntities,
                beautify: beautify,
                selfClosing: effectiveSelfClosing,
                attributes: tagAttr,
                content: tagContent,
              ),
            )
          : DEFAULTS.EMPTY_STR;
    }
  }

  String parseToXML(Map<String, dynamic> data) {
    if (isObj(data)) {
      for (var key in data.keys) {
        generateXmlString(key, data[key], DEFAULTS.LEVEL_INIT);
      }
    }
    return xmlString;
  }

  return parseToXML(jsonData);
}
