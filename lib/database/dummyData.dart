import '../models/package.dart';
import '../models/review.dart';

class DummyData {
  static List<Package> dummyPackages = [
    Package(
      id: "p1",
      mainImageUrl:
          "https://whitedeserttour.com/wp-content/uploads/2021/12/IMG_20211201_144023.jpg",
      price: 1899.99,
      destination: "Bali",
      country: "Indonesia",
      days: 7,
      nights: 6,
      description:
          "'The trip is 7 days/6 nights, the stay will be in one of the following hotels according to your choice, the trip is every sunday at 1 am from soter infront of classic patesirie\nHotels:...",
      provider: "Tropical Escapes",
      rating: 4.8,
      weather: "Sunny, 32°C",
      isFavorite: true,
      imagesUrl: [
        "https://images.unsplash.com/photo-1579613832397-8d4a5d79a5e0",
        "https://images.unsplash.com/photo-1579613832451-6b0eb43f6e44",
        "https://images.unsplash.com/photo-1579613832397-8d4a5d79a5e0",
        "https://images.unsplash.com/photo-1579613832451-6b0eb43f6e44",
        "https://images.unsplash.com/photo-1579613832397-8d4a5d79a5e0",
        "https://images.unsplash.com/photo-1579613832451-6b0eb43f6e44",
      ],
      amenities: ["Pool", "Spa", "Free WiFi"],
      inclusions: ["Flights", "Accommodation", "Breakfast"],
      itinerary: [
        "Day 1: Arrival",
        "Day 2: Beach activities",
        "Day 3: Cultural tour",
      ],
      reviews: [
        Review(
          id: 'rev1',
          userId: 'user1',
          userName: 'Alice Smith',
          rating: 4,
          userAvatar: 'https://picsum.photos/200?random=1',
          comment:
              'Amazing biodiversity here! Saw several rare species during my visit.',
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
          images: [
            'https://picsum.photos/300/200?random=1',
            'https://picsum.photos/300/200?random=2',
            'https://picsum.photos/300/200?random=3',
          ],
        ),
        Review(
          id: 'rev2',
          userId: 'user2',
          userName: 'Bob Wilson',
          rating: 2,
          userAvatar: 'https://picsum.photos/200?random=2',
          comment:
              'Fantastic research facilities. The guides were very knowledgeable!',
          createdAt: DateTime.now().subtract(const Duration(days: 3)),
          images: [
            'https://picsum.photos/300/200?random=4',
            'https://picsum.photos/300/200?random=5',
          ],
        ),
        Review(
          id: 'rev3',
          userId: 'user3',
          rating: 5,
          userName: 'Charlie Brown',
          userAvatar: 'https://picsum.photos/200?random=3',
          comment:
              'Perfect spot for nature photography. Will definitely return!',
          createdAt: DateTime.now().subtract(const Duration(hours: 5)),
          images: [],
        ),
      ],
    ),
    Package(
      id: "p2",
      mainImageUrl:
          "https://ma.visamiddleeast.com/dam/VCOM/regional/cemea/generic-cemea/travel-with-visa/destinations/paris/marquee-travel-paris-800x450.jpg",
      price: 2999.50,
      destination: "Paris",
      country: "France",
      days: 8,
      nights: 7,
      description: "Traditional cultural experience...",
      provider: "Sakura Tours",
      rating: 4.9,
      weather: "Mild, 22°C",
      reviews: [
        Review(
          id: 'rev4',
          userId: 'user4',
          userName: 'Diana Prince',
          rating: 4,
          userAvatar: 'https://picsum.photos/200?random=4',
          comment:
              'Educational experience for kids. The interactive exhibits were great.',
          createdAt: DateTime.now().subtract(const Duration(days: 7)),
          images: ['https://picsum.photos/300/200?random=6'],
        ),
        Review(
          id: 'rev5',
          userId: 'user5',
          userName: 'Evan Wright',
          rating: 3,
          userAvatar: 'https://picsum.photos/200?random=5',
          comment:
              'Well-maintained trails and clear signage. Highly recommended!',
          createdAt: DateTime.now().subtract(const Duration(minutes: 45)),
          images: [
            'https://picsum.photos/300/200?random=7',
            'https://picsum.photos/300/200?random=8',
            'https://picsum.photos/300/200?random=9',
            'https://picsum.photos/300/200?random=10',
          ],
        ),
      ],
      imagesUrl: [
        "https://images.unsplash.com/photo-1551645151-6e0b2b7b0e5a",
        "https://images.unsplash.com/photo-1551645152-6e0b2b7b0e5b",
      ],
      inclusions: ["Rail Pass", "Guided Tours", "All Meals"],
      itinerary: [
        "Day 1: Arrival in Osaka",
        "Day 2: Osaka Castle Tour",
        "Day 3: Kyoto Transfer",
      ],
    ),
  ];
}
