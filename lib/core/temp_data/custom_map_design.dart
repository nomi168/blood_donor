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


/// The app's own map: blush land, white streets, and only the hospitals stand
/// out. Shops, schools and bus stops are left away.
const String bloodMapStyle = '''
[
  {"elementType":"geometry","stylers":[{"color":"#fdf5f6"}]},
  {"elementType":"labels.icon","stylers":[{"visibility":"off"}]},
  {"elementType":"labels.text.fill","stylers":[{"color":"#705c60"}]},
  {"elementType":"labels.text.stroke","stylers":[{"color":"#ffffff"},{"weight":3}]},
  {"featureType":"administrative","elementType":"geometry.stroke","stylers":[{"color":"#e8cfd3"}]},
  {"featureType":"administrative.land_parcel","stylers":[{"visibility":"off"}]},
  {"featureType":"administrative.locality","elementType":"labels.text.fill","stylers":[{"color":"#241417"}]},
  {"featureType":"administrative.neighborhood","elementType":"labels.text.fill","stylers":[{"color":"#8a7478"}]},
  {"featureType":"landscape.man_made","elementType":"geometry.fill","stylers":[{"color":"#faeef0"}]},
  {"featureType":"landscape.man_made","elementType":"geometry.stroke","stylers":[{"color":"#f2dfe2"}]},
  {"featureType":"poi","elementType":"geometry","stylers":[{"color":"#f9ebed"}]},
  {"featureType":"poi","elementType":"labels","stylers":[{"visibility":"off"}]},
  {"featureType":"poi.park","elementType":"geometry","stylers":[{"color":"#f5e3e6"}]},
  {"featureType":"poi.medical","elementType":"geometry","stylers":[{"color":"#fbd3d8"}]},
  {"featureType":"poi.medical","elementType":"labels.text","stylers":[{"visibility":"on"}]},
  {"featureType":"poi.medical","elementType":"labels.text.fill","stylers":[{"color":"#b00717"}]},
  {"featureType":"road","elementType":"geometry.fill","stylers":[{"color":"#ffffff"}]},
  {"featureType":"road","elementType":"geometry.stroke","stylers":[{"color":"#f0dde0"}]},
  {"featureType":"road.arterial","elementType":"geometry.stroke","stylers":[{"color":"#eacfd3"}]},
  {"featureType":"road.highway","elementType":"geometry.fill","stylers":[{"color":"#f7d9dd"}]},
  {"featureType":"road.highway","elementType":"geometry.stroke","stylers":[{"color":"#ecbfc5"}]},
  {"featureType":"road.local","elementType":"labels.text.fill","stylers":[{"color":"#a08c90"}]},
  {"featureType":"transit","stylers":[{"visibility":"off"}]},
  {"featureType":"water","elementType":"geometry","stylers":[{"color":"#e7d6da"}]},
  {"featureType":"water","elementType":"labels.text.fill","stylers":[{"color":"#8a7478"}]}
]
''';
