
class PlaceModel {
  final String name;
  final double lat;
  final double lng;
  PlaceModel({required this.name, required this.lat, required this.lng});
  factory PlaceModel.from(Map<String, dynamic> json) {
    return PlaceModel(
      name: json['display_name'],
      lat: double.parse(json['lat']),
      lng: double.parse(json['lon']),
    );
  }
}
