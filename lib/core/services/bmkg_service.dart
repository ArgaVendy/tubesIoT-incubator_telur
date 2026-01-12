import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

class BmkgService {
  static const _url =
      'https://data.bmkg.go.id/DataMKG/MEWS/DigitalForecast/DigitalForecast-JawaBarat.xml';

  Future<double> fetchOutsideTemperature() async {
    final response = await http.get(Uri.parse(_url));

    if (response.statusCode == 200) {
      final document = XmlDocument.parse(response.body);
      final tempElement = document
          .findAllElements('parameter')
          .firstWhere((e) => e.getAttribute('id') == 't')
          .findAllElements('value')
          .first;

      return double.parse(tempElement.text);
    } else {
      throw Exception('Failed to load BMKG data');
    }
  }
}
