import 'package:json_to_xml/json_to_xml.dart';

void main() {
  print(
    jsonToXml({
      "SolarSystem": {
        "Galaxy": "\"MilkyWay\"",
        "Planet": [
          {"position": "1", "name": "<Mercury>", "distance": "58"},
          {"position": "2", "name": "Venus", "distance": "108"},
        ],
        "Planet1": {
          "@": {"position": "3", "distance": "149"},
          "name": "Earth",
        },
        "Planet2": {
          "@": {"position": "4", "distance": 227},
          "#": {
            "name": {
              "#": "mars",
              "@": {"has-water": "true"},
            },
            "moon": [null, "Europa", "Deimos"],
          },
        },
      },
    }, beautify: true),
  );
}
