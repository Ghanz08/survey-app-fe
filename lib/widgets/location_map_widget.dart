import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class LocationMapWidget extends StatefulWidget {
  final double latitude;
  final double longitude;
  final bool isInteractive;
  final Function(LatLng)? onLocationChanged;
  final double height;

  const LocationMapWidget({
    super.key,
    required this.latitude,
    required this.longitude,
    this.isInteractive = false,
    this.onLocationChanged,
    this.height = 300,
  });

  @override
  State<LocationMapWidget> createState() => _LocationMapWidgetState();
}

class _LocationMapWidgetState extends State<LocationMapWidget> {
  GoogleMapController? _controller;
  LatLng? _currentPosition;
  Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _currentPosition = LatLng(widget.latitude, widget.longitude);
    _updateMarker(_currentPosition!);
  }

  @override
  void didUpdateWidget(LocationMapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.latitude != widget.latitude ||
        oldWidget.longitude != widget.longitude) {
      _currentPosition = LatLng(widget.latitude, widget.longitude);
      _updateMarker(_currentPosition!);
      _controller?.animateCamera(CameraUpdate.newLatLng(_currentPosition!));
    }
  }

  void _updateMarker(LatLng position) {
    setState(() {
      _markers = {
        Marker(
          markerId: const MarkerId('selected-location'),
          position: position,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          infoWindow: InfoWindow(
            title: 'Lokasi Survey',
            snippet:
                '${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}',
          ),
        ),
      };
    });
  }

  void _onMapTap(LatLng position) {
    if (widget.isInteractive) {
      setState(() {
        _currentPosition = position;
        _updateMarker(position);
      });
      widget.onLocationChanged?.call(position);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _currentPosition!,
                zoom: 16,
              ),
              markers: _markers,
              myLocationEnabled: true,
              myLocationButtonEnabled: widget.isInteractive,
              zoomControlsEnabled: widget.isInteractive,
              scrollGesturesEnabled: widget.isInteractive,
              zoomGesturesEnabled: widget.isInteractive,
              tiltGesturesEnabled: false,
              rotateGesturesEnabled: false,
              mapType: MapType.normal,
              onMapCreated: (controller) {
                _controller = controller;
              },
              onTap: _onMapTap,
            ),
            if (!widget.isInteractive)
              Positioned.fill(child: Container(color: Colors.transparent)),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }
}
