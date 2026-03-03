import 'dart:convert';

import 'package:map_location/model/model.dart';
import 'package:http/http.dart' as http;

class MapService {
  Future<List<PlaceModel>> searchPlaces(String query) async {
    if (query.isEmpty) return [];
    final response = await http.get(
      Uri.parse(
        "https://nominatim.openstreetmap.org/search?q=$query&format=json&limit=5",
      ),
      headers: {"User-Agent": "flutter_app"},
    );
    if(response.statusCode==200){
      final List data=jsonDecode(response.body);
      return data.map((e) => PlaceModel.from(e),).toList();
    }return [];

  }
}
