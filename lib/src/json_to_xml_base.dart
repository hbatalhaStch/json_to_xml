library;

import 'dart:core';

import 'package:json_to_xml/src/constants.dart';
import 'package:json_to_xml/src/models.dart';
import 'package:json_to_xml/src/utils.dart';

String jsonToXml(
  dynamic jsonData, {
  bool? beautify,
  InputData? entityMap,
  String attrKey = DEFAULTS.ATTR_KEY,
  String contentKey = DEFAULTS.CONTENT_KEY,
  DeclarationData? declaration,
  TypeHandler? typeHandler,
}) {
  final setEntities = createEntityHandler({
    ...DEFAULTS.ENTITY_MAP,
    ...(entityMap ?? {}),
  });

  String xmlString = setDeclaration(declaration, setEntities, beauti: beautify ?? false);

  void generateXmlString(String key, dynamic data, int level) {
    dynamic encodeXMLCharacters(dynamic input) {
      if (input is! String) {
        return input;
      }

      const Map<String, String> xmlSpecialChars = {
        '&': '&amp;',
        '<': '&lt;',
        '>': '&gt;',
        '"': '&quot;',
        "'": '&apos;',
      };

      return input.replaceAllMapped(
        RegExp(
          r'[&<>"'
          "']",
        ),
        (match) => xmlSpecialChars[match.group(0)] ?? match.group(0)!,
      );
    }

    // Handles an array of tags
    if (isArr(data)) {
      for (var d in (data as List)) {
        generateXmlString(key, d, level);
      }
      return;
    }

    if (typeHandler != null) {
      final result = typeHandler(data);
      final bool tag = result[0] as bool;
      final filteredData = result[1];

      // to avoid tag creation
      if (!tag || [attrKey, contentKey].contains(key)) {
        return;
      }

      data = filteredData;
    } else {
      if ([attrKey, contentKey].contains(key)) {
        return;
      }
    }

    final attributes = (data is Map) ? (data[attrKey] ?? {}) : {};

    // creates opening tag
    if (key.isNotEmpty) {
      final tagProps = TagProps(
        name: key,
        attributes: attributes,
        level: level,
        hasChidTags: false, // placeholder
        content: null, // placeholder
        setEntities: setEntities,
        beautify: beautify ?? false,
      );
      xmlString += createTag[TAGS.OPENING]!(tagProps);
    }

    final bool hasChildTags = checkChildTags(data, attrKey, contentKey);
    final content = encodeXMLCharacters(data != null && isObj(data) ? (data as Map)[contentKey] : data);
    final bool contentIsNested = isObj(content) && (content as Map).keys.isNotEmpty;

    if (hasChildTags) {
      xmlString += makeBeautiful(DEFAULTS.NEW_LINE, enable: beautify ?? false);
      // Generate child tags recursively
      for (var k in (data).keys) {
        generateXmlString(k.toString(), data[k], level + 1);
      }
    } else {
      // Content value
      if (contentIsNested) {
        generateXmlString('', content, level);
      } else {
        xmlString += setStringVal(content, false, setEntities);
      }
    }

    // Closing tag
    if (key.isNotEmpty) {
      final tagProps = TagProps(
        name: key,
        attributes: attributes,
        level: level,
        hasChidTags: hasChildTags || contentIsNested,
        content: content,
        setEntities: setEntities,
        beautify: beautify ?? false,
      );
      xmlString += createTag[TAGS.CLOSING]!(tagProps);
    }
  }

  String parseToXml(dynamic data) {
    // If the input data is JSON Array
    if (isArr(data)) {
      (data as List).asMap().forEach((i, d) {
        generateXmlString(i.toString(), d, 0);
      });
    }
    // If the input data is JSON Object
    else if (data is Map) {
      for (var key in data.keys) {
        generateXmlString(key.toString(), data[key], 0);
      }
    }
    return xmlString;
  }

  return parseToXml(jsonData);
}
