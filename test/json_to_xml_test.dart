import 'package:json_to_xml/json_to_xml.dart';
import 'package:test/test.dart';

void main() {
  group('Basic JSON to XML Conversion', () {
    test('should convert simple object to XML', () {
      final json = {'root': 'value'};
      final xml = jsonToXml(json);

      expect(xml, contains('<?xml version="1.0"?>'));
      expect(xml, contains('<root>value</root>'));
    });

    test('should convert nested object to XML', () {
      final json = {
        'root': {'child': 'value'},
      };
      final xml = jsonToXml(json);

      expect(xml, contains('<root>'));
      expect(xml, contains('<child>value</child>'));
      expect(xml, contains('</root>'));
    });

    test('should convert object with multiple children', () {
      final json = {
        'root': {
          'child1': 'value1',
          'child2': 'value2',
        },
      };
      final xml = jsonToXml(json);

      expect(xml, contains('<child1>value1</child1>'));
      expect(xml, contains('<child2>value2</child2>'));
    });

    test('should handle empty object', () {
      final json = {'root': {}};
      final xml = jsonToXml(json);

      expect(xml, equals('<?xml version="1.0"?><root/>'));
    });

    test('should handle self-closing tag', () {
      final json = {
        "root": {
          "header": {
            "@": {"year": 2026, "month": "01", "value": "204"},
          },
        },
      };
      final xml = jsonToXml(json);

      expect(xml, equals('<?xml version="1.0"?><root><header year="2026" month="01" value="204"/></root>'));
    });
  });

  group('Arrays', () {
    test('should convert array of values', () {
      final json = {
        'root': {
          'item': ['value1', 'value2', 'value3'],
        },
      };
      final xml = jsonToXml(json);

      expect(xml, contains('<item>value1</item>'));
      expect(xml, contains('<item>value2</item>'));
      expect(xml, contains('<item>value3</item>'));
    });

    test('should convert array of objects', () {
      final json = {
        'root': {
          'item': [
            {'name': 'John'},
            {'name': 'Jane'},
          ],
        },
      };
      final xml = jsonToXml(json);

      expect(xml, contains('<name>John</name>'));
      expect(xml, contains('<name>Jane</name>'));
    });
  });

  group('Attributes', () {
    test('should convert attributes with @ key', () {
      final json = {
        'root': {
          '@': {'id': '123', 'type': 'test'},
          '#': 'content',
        },
      };
      final xml = jsonToXml(json);

      expect(xml, contains('id="123"'));
      expect(xml, contains('type="test"'));
      expect(xml, contains('>content<'));
    });

    test('should use custom attribute key', () {
      final json = {
        'root': {
          'attr': {'id': '123'},
          'content': 'value',
        },
      };
      final xml = jsonToXml(json, attrKey: 'attr', contentKey: 'content');

      expect(xml, contains('id="123"'));
      expect(xml, contains('>value<'));
    });

    test('should handle element with attributes and children', () {
      final json = {
        'root': {
          '@': {'version': '1.0'},
          'child': 'value',
        },
      };
      final xml = jsonToXml(json);

      expect(xml, contains('<root version="1.0">'));
      expect(xml, contains('<child>value</child>'));
    });
  });

  group('XML Declaration', () {
    test('should include default XML declaration', () {
      final json = {'root': 'value'};
      final xml = jsonToXml(json);

      expect(xml, startsWith('<?xml version="1.0"?>'));
    });

    test('should use custom declaration', () {
      final json = {'root': 'value'};
      final declaration = DeclarationData(
        version: '1.1',
        encoding: 'UTF-8',
        standalone: 'yes',
      );
      final xml = jsonToXml(json, declaration: declaration);

      expect(xml, contains('version="1.1"'));
      expect(xml, contains('encoding="UTF-8"'));
      expect(xml, contains('standalone="yes"'));
    });
  });

  group('Beautify/Formatting', () {
    test('should format XML with indentation when beautify is true', () {
      final json = {
        'root': {'child': 'value'},
      };
      final xml = jsonToXml(json, beautify: true);

      expect(xml, contains('\n'));
      expect(xml, contains('\t'));
    });

    test('should not format XML when beautify is false', () {
      final json = {
        'root': {'child': 'value'},
      };
      final xml = jsonToXml(json, beautify: false);

      // Should have minimal whitespace
      expect(xml.contains('\n\t'), isFalse);
    });
  });

  group('Special Characters and Entity Encoding', () {
    test('should encode XML special characters in content', () {
      final json = {'root': 'value with <>&"\' characters'};
      final xml = jsonToXml(json);

      expect(xml, contains('&lt;'));
      expect(xml, contains('&gt;'));
      expect(xml, contains('&amp;'));
      expect(xml, contains('&quot;'));
      expect(xml, contains('&apos;'));
    });

    test('should encode special characters in attributes', () {
      final json = {
        'root': {
          '@': {'attr': 'value with <> characters'},
          '#': 'content',
        },
      };
      final xml = jsonToXml(json);

      expect(xml, contains('attr='));
      expect(xml, contains('&lt;'));
      expect(xml, contains('&gt;'));
    });

    test('should use custom entity map', () {
      final json = {'root': 'test & value'};
      final customEntityMap = {
        '&': '[AMP]',
      };
      final xml = jsonToXml(json, entityMap: customEntityMap);

      expect(xml, contains('[AMP]'));
    });
  });

  group('Type Handler', () {
    test('should filter data using type handler', () {
      final json = {
        'root': {'keep': 'this', 'remove': 'that'},
      };

      List<dynamic> customTypeHandler(dynamic data) {
        if (data is Map && data.containsKey('remove')) {
          final filtered = Map.from(data)..remove('remove');
          return [true, filtered];
        }
        return [true, data];
      }

      final xml = jsonToXml(json, typeHandler: customTypeHandler);

      expect(xml, contains('<keep>this</keep>'));
      expect(xml, isNot(contains('<remove>')));
    });

    test('should skip tag creation when type handler returns false', () {
      final json = {
        'root': {'skip': 'this', 'keep': 'that'},
      };

      List<dynamic> customTypeHandler(dynamic data) {
        // Skip if it's a string equal to 'this'
        if (data == 'this') {
          return [false, data];
        }
        return [true, data];
      }

      final xml = jsonToXml(json, typeHandler: customTypeHandler);

      expect(xml, isNot(contains('this')));
      expect(xml, contains('<keep>that</keep>'));
    });
  });

  group('Edge Cases', () {
    test('should handle null values', () {
      final json = {'root': null};
      final xml = jsonToXml(json);

      expect(xml, equals('<?xml version="1.0"?><root/>'));
    });

    test('should handle boolean values', () {
      final json = {
        'root': {'isTrue': true, 'isFalse': false},
      };
      final xml = jsonToXml(json);

      expect(xml, contains('<isTrue>true</isTrue>'));
      expect(xml, contains('<isFalse>false</isFalse>'));
    });

    test('should handle numeric values', () {
      final json = {
        'root': {'integer': 42, 'decimal': 3.14},
      };
      final xml = jsonToXml(json);

      expect(xml, contains('<integer>42</integer>'));
      expect(xml, contains('<decimal>3.14</decimal>'));
    });

    test('should handle deeply nested structures', () {
      final json = {
        'level1': {
          'level2': {
            'level3': {'level4': 'deep value'},
          },
        },
      };
      final xml = jsonToXml(json);

      expect(xml, contains('<level1>'));
      expect(xml, contains('<level2>'));
      expect(xml, contains('<level3>'));
      expect(xml, contains('<level4>deep value</level4>'));
    });

    test('should handle mixed content types', () {
      final json = {
        'root': {
          'string': 'text',
          'number': 123,
          'boolean': true,
          'array': [1, 2, 3],
          'object': {'nested': 'value'},
        },
      };
      final xml = jsonToXml(json);

      expect(xml, contains('<string>text</string>'));
      expect(xml, contains('<number>123</number>'));
      expect(xml, contains('<boolean>true</boolean>'));
      expect(xml, contains('<nested>value</nested>'));
    });
  });

  group('Real-world Examples', () {
    test('should convert a person record', () {
      final json = {
        'person': {
          '@': {'id': 'p123'},
          'name': 'John Doe',
          'age': 30,
          'address': {'street': '123 Main St', 'city': 'Springfield', 'zip': '12345'},
        },
      };
      final xml = jsonToXml(json, beautify: true);

      expect(xml, contains('id="p123"'));
      expect(xml, contains('<name>John Doe</name>'));
      expect(xml, contains('<age>30</age>'));
      expect(xml, contains('<street>123 Main St</street>'));
    });

    test('should convert a product catalog', () {
      final json = {
        'catalog': {
          'product': [
            {
              '@': {'sku': 'ABC123'},
              'name': 'Widget',
              'price': 19.99,
            },
            {
              '@': {'sku': 'XYZ789'},
              'name': 'Gadget',
              'price': 29.99,
            },
          ],
        },
      };
      final xml = jsonToXml(json);

      expect(xml, contains('sku="ABC123"'));
      expect(xml, contains('<name>Widget</name>'));
      expect(xml, contains('<price>19.99</price>'));
      expect(xml, contains('sku="XYZ789"'));
      expect(xml, contains('<name>Gadget</name>'));
    });

    test('should convert RSS feed structure', () {
      final json = {
        'rss': {
          '@': {'version': '2.0'},
          'channel': {
            'title': 'My Blog',
            'link': 'https://example.com',
            'item': [
              {'title': 'First Post', 'description': 'This is the first post'},
              {'title': 'Second Post', 'description': 'This is the second post'},
            ],
          },
        },
      };
      final xml = jsonToXml(json, beautify: true);

      expect(xml, contains('version="2.0"'));
      expect(xml, contains('<title>My Blog</title>'));
      expect(xml, contains('<title>First Post</title>'));
      expect(xml, contains('<description>This is the first post</description>'));
    });
  });
}
