import '../models/package.dart';
import '../models/review.dart';
import '../models/hotel.dart';
import '../models/RentalProperty.dart';

class DummyData {
  static List<Package> dummyPackages = [
    Package(
      id: "p1",
      mainImageUrl:
          "https://whitedeserttour.com/wp-content/uploads/2021/12/IMG_20211201_144023.jpg",
      price: 1899.99,
      title: "Bali Beach Resort",
      city: "Bali",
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
      title: "Paris Tour",
      city: "Paris",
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
    Package(
      id: "p3",
      mainImageUrl:
          "https://www.agoda.com/wp-content/uploads/2024/12/Bali-featured.jpg",
      price: 2999.50,
      title: 'Tabanan Hotel',
      city: "Seminyak, Bali",
      country: "Indonesia",
      feature: '1.2 miles from city center',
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

  static List<Hotel> dummyHotels = [
    Hotel(
      id: "h1",
      name: "The London West Hollywood at Beverly",
      location: "West Hollywood, California",
      mainImageUrl:
          "https://dynamic-media-cdn.tripadvisor.com/media/photo-o/0e/17/94/ce/the-london-west-hollywood.jpg?w=900&h=-1&s=1",
      rating: 4.7,
      price: 299.99,
      amenities: ["Pool", "Spa", "Restaurant", "Free WiFi"],
      description: "Luxury 5-star hotel with rooftop views",
    ),
    Hotel(
      id: "h2",
      name: "Travelodge London City",
      location: "London, England",
      mainImageUrl:
          "https://dynamic-media-cdn.tripadvisor.com/media/photo-o/2d/17/bb/85/exterior.jpg?w=900&h=500&s=1",
      rating: 4.2,
      price: 149.50,
      amenities: ["Breakfast", "24/7 Front Desk", "Pet Friendly"],
      description: "Budget-friendly accommodation in central London",
    ),
    Hotel(
      id: "h3",
      name: "Crowne plaza istanbule-Florya,An lhg Hotel",
      location: "Istanbule,Turkiye",
      mainImageUrl:
          "https://imgcy.trivago.com/c_fill,d_dummy.jpeg,e_sharpen:60,f_auto,h_534,q_40,w_800/partner-images/ae/f6/328fb134eb0b6d1f5cdab0988c1fb4b97af9cb25e9a6dffbcb642a8f9da6.jpeg",
      rating: 4.2,
      price: 166.6,
      amenities: ["Breakfast", "24/7 Front Desk", "Pet Friendly"],
      description: "Budget-friendly accommodation in central London",
    ),
    Hotel(
      id: "h4",
      name: "Grand Hotel Seeschlösschen Sea Retreat & SPA",
      location: "Schleswig-Holstein, Germany",
      mainImageUrl: "https://example.com/travelodge.jpg",
      rating: 4.2,
      price: 166.6,
      amenities: ["Breakfast", "24/7 Front Desk", "Pet Friendly"],
      description: "Budget-friendly accommodation in central London",
    ),

    Hotel(
      id: "h5",
      name: "Hotel Clover Asoke",
      location: "Bangkok 10110, Thailand",
      mainImageUrl: "https://example.com/travelodge.jpg",
      rating: 5,
      price: 1800,
      amenities: ["Breakfast", "24/7 Front Desk", "Pet Friendly"],
      description: "Budget-friendly accommodation in central London",
    ),

    // Add other hotels...
  ];

  static final List<Property> dummyProperties = [
    Property(
      id: "1",
      title: "Private Room in apartment Luxury, Clean...",
      bedrooms: 1,
      sleeps: 2,
      bathrooms: 1,
      price: 300.00,
      mainImageUrl:
          "https://cf.bstatic.com/xdata/images/hotel/max1024x768/197661960.jpg?k=d3bfc41559cec51cebde94f8f81d35e691b6eb487743bce63d74c564c50e5cb0&o=&hp=1",
      rating: 4.5,
      location: "DreamPark",
      //location: "123 Luxury Street, City",
    ),
    Property(
      id: "2",
      title: "Waterfront Penthouse Apt. with a Stunning View...",
      bedrooms: 4,
      sleeps: 10,
      bathrooms: 2,
      price: 500.13,
      mainImageUrl: "https://example.com/penthouse.jpg",
      rating: 4.8,
      location: "456 Ocean Avenue, City",
    ),
    Property(
      id: "3",
      title: "Stunning! 5- 4 BR-Oceanfront-Apartment...",
      bedrooms: 4,
      sleeps: 10,
      bathrooms: 2,
      price: 300.60,
      mainImageUrl:
          "https://media.vrbo.com/lodging/39000000/38750000/38743700/38743669/d414c0fe.jpg?impolicy=resizecrop&rw=575&rh=575&ra=fill",
      rating: 4.2,
      location: "456 Ocean Avenue, City",
    ),
  ];
}
