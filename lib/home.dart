

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:map_location/model/model.dart';
import 'package:map_location/service%20page/map_service.dart';
import 'package:url_launcher/url_launcher.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final mapController = MapController();
  final apiService = MapService();
  final searchController = TextEditingController();
  List<PlaceModel> places = [];
  LatLng? currentlocation;
  LatLng? selectedLocation;
  //get current location
  Future<void> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    final position = await Geolocator.getCurrentPosition();
    currentlocation = LatLng(position.altitude, position.longitude);
    mapController.move(currentlocation!, 15);
    setState(() {});
  }

  //search place

  Future<void> searchPlaces(String text) async {
    final result = await apiService.searchPlaces(text);
    setState(() {
      places = result;
    });
  }

  //select place

  void selectplace(PlaceModel place) {
    selectedLocation = LatLng(place.lat, place.lng);
    mapController.move(selectedLocation!, 15);
    searchController.text = place.name;
    setState(() {
      places.clear();
    });
  }

  //navigation
  Future<void> navigate() async {
    LatLng? target = selectedLocation ?? currentlocation;
    if (target == null) return;
    final url = Uri.parse(
      "https://www.google.com/maps/dir/?api=1&destination=${target.latitude},${target.longitude}",
    );
    await launchUrl(url,mode: LaunchMode.externalApplication);
  }

@override
  void initState() {
    // TODO: implement initState
    super.initState();
    getCurrentLocation();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Map Search"),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: getCurrentLocation,
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: navigate,
        child: const Icon(Icons.navigation),
      ),

      body: Stack(
        children: [
          /// MAP
          FlutterMap(
            mapController: mapController,

            options: MapOptions(
              initialCenter: currentlocation ?? const LatLng(20.5937, 78.9629),
              initialZoom: 5,
            ),

            children: [
              TileLayer(
                urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                userAgentPackageName: "flutter_app",
              ),

              MarkerLayer(
                markers: [
                  /// CURRENT LOCATION
                  if (currentlocation != null)
                    Marker(
                      point: currentlocation!,
                      width: 40,
                      height: 40,
                      child: const Icon(Icons.my_location, color: Colors.blue),
                    ),

                  /// SELECTED PLACE
                  if (selectedLocation != null)
                    Marker(
                      point: selectedLocation!,
                      width: 50,
                      height: 50,
                      child: const Icon(
                        Icons.location_pin,
                        color: Colors.red,
                        size: 40,
                      ),
                    ),
                ],
              ),
            ],
          ),

          /// SEARCH BOX
          Positioned(
            top: 10,
            left: 10,
            right: 10,

            child: Column(
              children: [
                TextField(
                  controller: searchController,
                  onChanged: searchPlaces,
                  decoration: const InputDecoration(
                    hintText: "Search place...",
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),

                Container(
                  color: Colors.white,
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: places.length,
                    itemBuilder: (context, index) {
                      final place = places[index];

                      return ListTile(
                        title: Text(place.name),
                        onTap: () => selectplace(place),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
