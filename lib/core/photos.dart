/// The bundled field photos (the same set as the backend's public/seed and
/// the web's public/photos). Screens fall back to these until an admin
/// uploads a photo for a banner, service or category.
abstract final class Photos {
  static const hero = 'assets/photos/hero.jpg'; // red tractor cultivating, from above (Əsas, every role)
  static const field = 'assets/photos/field-1.jpg'; // red tractor spraying green rows
  static const plough = 'assets/photos/tractor-1.jpg'; // tractor ploughing under the mountains
  static const cab = 'assets/photos/tractor-2.jpg'; // operator in a tractor cab
  static const harvest = 'assets/photos/harvester-1.jpg'; // combine in wheat
  static const aerial = 'assets/photos/drone-1.jpg'; // drone over the fields
  static const hands = 'assets/photos/service-1.jpg'; // hands planting a seedling
  static const farmer = 'assets/photos/service-2.jpg'; // farmer with a phone
  static const berries = 'assets/photos/produce-1.jpg'; // strawberry pickers
  static const drip = 'assets/photos/irrigation-1.jpg'; // drip irrigation
  static const cattle = 'assets/photos/livestock-1.jpg'; // cattle market
}

/// Which bundled photo stands for a tractor work, by its group (the parent
/// category's slug). An admin-uploaded `image_url` always wins (see
/// [Photos.serviceUrl]).
String servicePhotoAsset(String? parentSlug) => switch (parentSlug) {
  'plowing' => Photos.plough,
  'harrowing' => Photos.field,
  'planting' => Photos.hands,
  'spraying' => Photos.aerial,
  'soil-cultivation' => Photos.field,
  'harvesting' => Photos.harvest,
  _ => Photos.plough,
};

/// The bundled photo for a market shelf tile on Əsas ('rental' | 'service' |
/// 'goods'; anything else is the request tile).
String shelfPhotoAsset(String shelf) => switch (shelf) {
  'rental' => Photos.plough,
  'service' => Photos.hands,
  'goods' => Photos.berries,
  _ => Photos.farmer,
};
