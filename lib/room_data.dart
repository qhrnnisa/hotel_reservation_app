import 'package:flutter/material.dart';

/// Hotel banner image used on the dashboard.
const String kHotelBanner =
    'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=1200&q=80';

/// Facilities that can be filtered with checkboxes.
const Map<String, IconData> kFacilities = {
  'Wi-Fi': Icons.wifi,
  'Breakfast': Icons.free_breakfast,
  'Parking': Icons.local_parking,
  'Swimming Pool': Icons.pool,
};

/// Room types used by the radio buttons.
const List<String> kRoomTypes = ['All', 'Single', 'Double', 'Deluxe', 'Suite'];

/// Simple room model (dummy data – no database needed for this lab).
class Room {
  final String id;
  final String name;
  final String type;
  final int price;
  final double rating;
  final String image;
  final String shortDesc;
  final String description;
  final List<String> facilities;
  final String size;
  final String beds;
  final int maxGuests;

  const Room({
    required this.id,
    required this.name,
    required this.type,
    required this.price,
    required this.rating,
    required this.image,
    required this.shortDesc,
    required this.description,
    required this.facilities,
    required this.size,
    required this.beds,
    required this.maxGuests,
  });
}

const List<Room> kRooms = [
  Room(
    id: 'r1',
    name: 'Rose Petal Single',
    type: 'Single',
    price: 180,
    rating: 4.6,
    image: 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800&q=80',
    shortDesc: 'A cosy blush-toned room for the solo traveller.',
    description:
        'Soft pink walls, a plush single bed with rose-scented linen and a '
        'reading nook by the window. Perfect for a short, peaceful stay.',
    facilities: ['Wi-Fi', 'Breakfast'],
    size: '22 m²',
    beds: '1 Single',
    maxGuests: 1,
  ),
  Room(
    id: 'r2',
    name: 'Lavender Dream Double',
    type: 'Double',
    price: 260,
    rating: 4.7,
    image: 'https://images.unsplash.com/photo-1611892440504-42a792e24d32?w=800&q=80',
    shortDesc: 'Calming lavender décor with a queen-size bed.',
    description:
        'Unwind with lavender aromatherapy, blackout curtains and a rain '
        'shower. Includes a vanity corner and complimentary pastries.',
    facilities: ['Wi-Fi', 'Breakfast', 'Parking'],
    size: '30 m²',
    beds: '1 Queen',
    maxGuests: 2,
  ),
  Room(
    id: 'r3',
    name: 'Cotton Candy Twin',
    type: 'Double',
    price: 240,
    rating: 4.5,
    image: 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800&q=80',
    shortDesc: 'Two dreamy twin beds – ideal for besties.',
    description:
        'A playful pastel room with twin beds, fairy lights and a mini '
        'snack bar. Direct access to the pool deck.',
    facilities: ['Wi-Fi', 'Swimming Pool'],
    size: '28 m²',
    beds: '2 Twin',
    maxGuests: 2,
  ),
  Room(
    id: 'r4',
    name: 'Blossom Deluxe',
    type: 'Deluxe',
    price: 380,
    rating: 4.8,
    image: 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800&q=80',
    shortDesc: 'Spacious deluxe room with a garden balcony.',
    description:
        'A king-size bed, private balcony overlooking the cherry-blossom '
        'garden, bathtub with bath salts and a Nespresso machine.',
    facilities: ['Wi-Fi', 'Breakfast', 'Parking', 'Swimming Pool'],
    size: '40 m²',
    beds: '1 King',
    maxGuests: 3,
  ),
  Room(
    id: 'r5',
    name: 'Orchid Garden Deluxe',
    type: 'Deluxe',
    price: 420,
    rating: 4.8,
    image: 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800&q=80',
    shortDesc: 'Elegant orchid-themed room with city views.',
    description:
        'Floor-to-ceiling windows, orchid arrangements, a lounge sofa and '
        'a marble bathroom with double vanity.',
    facilities: ['Wi-Fi', 'Breakfast', 'Swimming Pool'],
    size: '42 m²',
    beds: '1 King',
    maxGuests: 3,
  ),
  Room(
    id: 'r6',
    name: 'Royal Amethyst Suite',
    type: 'Suite',
    price: 680,
    rating: 5.0,
    image: 'https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=800&q=80',
    shortDesc: 'Our most luxurious suite with a private jacuzzi.',
    description:
        'A separate living room, amethyst-crystal chandelier, private '
        'jacuzzi, butler service and free spa session for two.',
    facilities: ['Wi-Fi', 'Breakfast', 'Parking', 'Swimming Pool'],
    size: '75 m²',
    beds: '1 King + Sofa Bed',
    maxGuests: 4,
  ),
];
