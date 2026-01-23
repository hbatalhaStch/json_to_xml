import 'package:json_to_xml/json_to_xml.dart';

void main() {
  print(
    jsonToXml(
      {
        "anexo_cli": {
          "header": {
            "@": {"ano": 2026, "mes": "01", "cd_af": "204", "nif": "259793531"},
          },
          "linhas": {
            "linha": [
              {
                "@": {
                  "origem": "CV",
                  "nif": "262007320",
                  "designacao": "262007320",
                  "serie": "DEV",
                  "tp_doc": "NC",
                  "num_doc": 1,
                  "data": "2026-01-06",
                  "vl_fatura": 5200,
                  "vl_base_incid": 5000,
                  "tx_iva": 4,
                  "iva_liq": "",
                  "nao_liq_imp": "",
                  "linha_dest_mod": "",
                },
              },
            ],
          },
          "dt_entrega": "01-01-2026",
          "total_fatura": 30884,
          "total_base_incid": "",
          "total_liquidado": "",
        },
      },
      beautify: true,
    ),
  );
}
