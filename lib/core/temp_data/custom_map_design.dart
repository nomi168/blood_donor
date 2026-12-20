// ignore_for_file: file_names

String darkMapStyle = '''
[
  {
    "elementType": "geometry",
    "stylers": [
      {"color": "#242f3e"}
    ]
  },z
  {
    "elementType": "labels.text.fill",
    "stylers": [
      {"color": "#746855"}
    ]
  },
  {
    "elementType": "labels.text.stroke",
    "stylers": [
      {"color": "#242f3e"}
    ]
  },
  {
    "featureType": "administrative.locality",
    "elementType": "labels.text.fill",
    "stylers": [
      {"color": "#d59563"}
    ]
  },
  // ... (add more styles if needed)
]
''';


// AIzaSyBCP8lAN_jVEdyBmuy6ef6aS9eMtu9IwdQ

/// White land, blush water and parks, soft ink labels.
const String bloodMapStyle = '''
[
  {"elementType":"geometry","stylers":[{"color":"#fbf4f5"}]},
  {"elementType":"labels.icon","stylers":[{"saturation":-100},{"lightness":25}]},
  {"elementType":"labels.text.fill","stylers":[{"color":"#705c60"}]},
  {"elementType":"labels.text.stroke","stylers":[{"color":"#ffffff"}]},
  {"featureType":"administrative","elementType":"geometry.stroke","stylers":[{"color":"#e8d5d8"}]},
  {"featureType":"landscape.man_made","elementType":"geometry","stylers":[{"color":"#f7ecee"}]},
  {"featureType":"poi","elementType":"geometry","stylers":[{"color":"#f5e6e8"}]},
  {"featureType":"poi.medical","elementType":"geometry","stylers":[{"color":"#fbdde0"}]},
  {"featureType":"road","elementType":"geometry","stylers":[{"color":"#ffffff"}]},
  {"featureType":"road","elementType":"geometry.stroke","stylers":[{"color":"#eedfe1"}]},
  {"featureType":"road.highway","elementType":"geometry","stylers":[{"color":"#f3d3d7"}]},
  {"featureType":"transit","elementType":"geometry","stylers":[{"color":"#f0e4e6"}]},
  {"featureType":"water","elementType":"geometry","stylers":[{"color":"#ecdfe2"}]}
]
''';
