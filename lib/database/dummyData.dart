// import '../models/package.dart';
// import '../models/review.dart';
// import '../models/hotel.dart';
// import '../models/RentalProperty.dart';
// import 'package:intl/intl.dart';

// class DummyData {
//   static List<Package> dummyPackages = [
//     // hya dy
//     Package(
//       id: 'p1',
//       mainImage:
//           "https://whitedeserttour.com/wp-content/uploads/2021/12/IMG_20211201_144023.jpg",
//       name: 'Bali Beach Resort',
//       provider: 'Tropical Escapes',
//       weather: 'Sunny, 32°C',
//       price: 1899.99,
//       description:
//           """The trip is 3 days /2 nights  the stay will be in one of the following hotels according to your choice  the trip is every sunday at 1 am from soter infront of classic patesirie 
//           \n Hotels: 1- Al-Barni hotel  including breakfast for 1550 LE  2- Adrar and Azwar hotel including breakfast for 1950 LE
//           \n3-siwa shaly hotel  including breakfast for 2250 LE 
//           \nProgram:
//           First day  the arrival to the hotel and accomodation then we will visit  Alexander`s temple  the watching the  sun set at Fatnas island  the having the dinner in one of the Siwi restaurants (optional with extra charge)
//           Second day:
//           having breakfast then going to the salt lakes with the ability to swim in it then going to  Cleopatra spring then  going to safari with sand skating and drinking bedouin tea (optional for 500 LE)
//           going to the camp for having dinner(optional)
//           Third day:
//           having breakfast  then visiting chali castle """,
//       city: 'Bali',
//       country: 'Indonesia',
//       mobileNumber: '+33123456789',
//       days: 7,
//       nights: 6,
//       placesToVisit: [
//         'Eiffel Tower',
//         'Louvre Museum',
//         'Notre-Dame Cathedral',
//         'Montmartre',
//         'Seine River Cruise',
//       ],
//       hotelOptions: ['Hôtel Plaza Athénée', 'Le Meurice', 'Hôtel de Crillon'],
//       startDate: DateFormat('dd/MM/yyyy').parse('15/06/2023'),
//       endDate: DateFormat('dd/MM/yyyy').parse('20/06/2023'),
//       imagesUrl: [
//         'https://example.com/images/paris1.jpg',
//         'https://example.com/images/paris2.jpg',
//         'https://example.com/images/paris3.jpg',
//       ],
//       amenities: [
//         'Free WiFi',
//         'Breakfast included',
//         'Airport transfer',
//         'City tour',
//       ],
//       reviews: [
//         Review(
//           reviewID: 'rev1',
//           entityID: 'p1',
//           userID: 'user1',
//           rating: 5,
//           reviewText:
//               'Absolutely amazing experience! The hotel was luxurious and the tours were well-organized.',
//           date: DateTime(2023, 5, 10),
//         ),
//         Review(
//           reviewID: 'rev2',
//           entityID: 'p1',
//           userID: 'user1',
//           rating: 4,
//           reviewText:
//               'Great package overall, though the weather could have been better.',
//           date: DateTime(2023, 4, 22),
//         ),
//       ],
//     ),
//     Package(
//       id: 'p2',
//       mainImage:
//           "https://ma.visamiddleeast.com/dam/VCOM/regional/cemea/generic-cemea/travel-with-visa/destinations/paris/marquee-travel-paris-800x450.jpg",
//       name: 'Paris Tour',
//       provider: 'Asian Explorers',
//       weather: 'Warm, 25°C',
//       price: 3199.99,
//       description:
//           'Discover the vibrant culture of Tokyo with this action-packed itinerary covering both modern and traditional sites.',
//       city: 'Paris',
//       country: 'France',
//       mobileNumber: '+81123456789',
//       days: 7,
//       nights: 6,
//       placesToVisit: [
//         'Shibuya Crossing',
//         'Senso-ji Temple',
//         'Tsukiji Fish Market',
//         'Akihabara',
//         'Meiji Shrine',
//         'Tokyo Skytree',
//       ],
//       hotelOptions: [
//         'Park Hotel Tokyo',
//         'The Ritz-Carlton Tokyo',
//         'Shinjuku Granbell Hotel',
//       ],
//       startDate: DateFormat('dd/MM/yyyy').parse('01/07/2023'),
//       endDate: DateFormat('dd/MM/yyyy').parse('08/07/2023'),
//       imagesUrl: [
//         'https://example.com/images/tokyo1.jpg',
//         'https://example.com/images/tokyo2.jpg',
//         'https://example.com/images/tokyo3.jpg',
//       ],
//       amenities: [
//         'Free WiFi',
//         'Breakfast included',
//         'JR Pass for 3 days',
//         'Guided tours',
//       ],
//       reviews: [
//         Review(
//           reviewID: 'rev3',
//           entityID: 'p1',
//           userID: 'user1',
//           rating: 5,
//           reviewText:
//               'Incredible experience! The cultural immersion was beyond expectations.',
//           date: DateTime(2023, 3, 15),
//         ),
//       ],
//     ),
//     Package(
//       id: 'p3',
//       mainImage:
//           "https://www.agoda.com/wp-content/uploads/2024/12/Bali-featured.jpg",
//       name: 'Tabanan Hotel',
//       provider: 'Tropical Vacations',
//       weather: 'Hot, 30°C',
//       price: 1899.99,
//       description:
//           'Unwind in the tropical paradise of Bali with this relaxing package featuring luxury resorts and spa treatments.',
//       city: 'Bali',
//       country: 'Indonesia',
//       mobileNumber: '+62123456789',
//       days: 8,
//       nights: 7,
//       placesToVisit: [
//         'Ubud Monkey Forest',
//         'Tegallalang Rice Terrace',
//         'Uluwatu Temple',
//         'Tanah Lot',
//         'Mount Batur',
//       ],
//       hotelOptions: [
//         'Four Seasons Resort Bali at Sayan',
//         'The Mulia, Nusa Dua',
//         'Kamandalu Ubud',
//       ],
//       startDate: DateFormat('dd/MM/yyyy').parse('10/08/2023'),
//       endDate: DateFormat('dd/MM/yyyy').parse('18/08/2023'),
//       imagesUrl: [
//         'https://example.com/images/bali1.jpg',
//         'https://example.com/images/bali2.jpg',
//         'https://example.com/images/bali3.jpg',
//       ],
//       amenities: [
//         'Free WiFi',
//         'All meals included',
//         'Airport transfer',
//         'Daily spa credit',
//         'Yoga sessions',
//       ],
//       reviews: [
//         Review(
//           reviewID: 'rev4',
//           entityID: 'p1',
//           userID: 'user1',
//           rating: 5,
//           reviewText:
//               'Pure bliss! The resorts were heavenly and the service impeccable.',
//           date: DateTime(2023, 2, 28),
//         ),
//         Review(
//           reviewID: 'rev5',
//           entityID: 'p1',
//           userID: 'user1',
//           rating: 4,
//           reviewText: 'Beautiful location, though some excursions felt rushed.',
//           date: DateTime(2023, 1, 15),
//         ),
//       ],
//     ),
//     Package(
//       id: 'p4',
//       mainImage: 'https://example.com/images/newyork.jpg',
//       name: 'New York City Explorer',
//       provider: 'Urban Adventures',
//       weather: 'Mild, 20°C',
//       price: 2799.99,
//       description:
//           'Experience the energy of the Big Apple with this comprehensive tour package covering all major attractions.',
//       city: 'New York',
//       country: 'USA',
//       mobileNumber: '+12123456789',
//       days: 6,
//       nights: 5,
//       placesToVisit: [
//         'Statue of Liberty',
//         'Times Square',
//         'Central Park',
//         'Empire State Building',
//         'Metropolitan Museum of Art',
//         'Broadway Show',
//       ],
//       hotelOptions: [
//         'The Plaza Hotel',
//         'The Peninsula New York',
//         'The Standard, High Line',
//       ],
//       startDate: DateFormat('dd/MM/yyyy').parse('05/09/2024'),
//       endDate: DateFormat('dd/MM/yyyy').parse('11/09/2024'),
//       imagesUrl: [
//         'https://example.com/images/ny1.jpg',
//         'https://example.com/images/ny2.jpg',
//         'https://example.com/images/ny3.jpg',
//       ],
//       amenities: [
//         'Free WiFi',
//         'Breakfast included',
//         'Subway pass',
//         'Hop-on-hop-off bus tour',
//       ],
//       reviews: [
//         Review(
//           reviewID: 'rev6',
//           entityID: 'p1',
//           userID: 'user1',
//           rating: 4,
//           reviewText:
//               'Fantastic way to see NYC! The hotel location was perfect.',
//           date: DateTime(2023, 4, 5),
//         ),
//       ],
//     ),
//     Package(
//       id: 'p5',
//       mainImage: 'https://example.com/images/rome.jpg',
//       name: 'Classic Italy Tour',
//       provider: 'European Journeys',
//       weather: 'Pleasant, 22°C',
//       price: 3499.99,
//       description:
//           'Immerse yourself in Italian culture with this tour covering Rome, Florence, and Venice with luxury accommodations.',
//       city: 'Rome',
//       country: 'Italy',
//       mobileNumber: '+39123456789',
//       days: 10,
//       nights: 9,
//       placesToVisit: [
//         'Colosseum',
//         'Vatican City',
//         'Trevi Fountain',
//         'Florence Duomo',
//         'Venetian Canals',
//         'Pisa Tower',
//       ],
//       hotelOptions: [
//         'Hotel de Russie, Rome',
//         'Four Seasons Florence',
//         'The Gritti Palace, Venice',
//       ],
//       startDate: DateFormat('dd/MM/yyyy').parse('20/09/2025'),
//       endDate: DateFormat('dd/MM/yyyy').parse('30/09/2025'),
//       imagesUrl: [
//         'https://example.com/images/rome1.jpg',
//         'https://example.com/images/rome2.jpg',
//         'https://example.com/images/rome3.jpg',
//       ],
//       amenities: [
//         'Free WiFi',
//         'Breakfast included',
//         'First-class train tickets',
//         'Private guided tours',
//       ],
//       reviews: [
//         Review(
//           reviewID: 'rev7',
//           entityID: 'p1',
//           userID: 'user1',
//           rating: 5,
//           reviewText:
//               'The perfect Italian experience! Every detail was thoughtfully arranged.',
//           date: DateTime(2023, 3, 20),
//         ),
//         Review(
//           reviewID: 'rev8',
//           entityID: 'p1',
//           userID: 'user1',
//           rating: 4,
//           reviewText:
//               'Wonderful trip, though some days were quite packed with activities.',
//           date: DateTime(2023, 2, 10),
//         ),
//       ],
//     ),
//   ];

//   static List<Hotel> dummyHotels = [
//     Hotel(
//       id: 'h1',
//       mainImage:
//           'https://dynamic-media-cdn.tripadvisor.com/media/photo-o/0e/17/94/ce/the-london-west-hollywood.jpg?w=900&h=-1&s=1',
//       name: 'The London West Hollywood at Beverly',
//       locationLink: 'West Hollywood, California',
//       price: 299.99,
//       description: 'Luxury 5-star hotel with rooftop views.',
//       provider: 'Luxury Hotels Inc.',
//       weather: 'Sunny, 28°C',
//       mobileNumber: '+11234567890',
//       city: 'West Hollywood',
//       country: 'California',
//       starsNum: 5,
//       imagesUrl: [
//         'https://example.com/images/hotel1-1.jpg',
//         'https://example.com/images/hotel1-2.jpg',
//         'https://example.com/images/hotel1-3.jpg',
//       ],
//       amenities: [
//         'Free WiFi',
//         'Swimming pool',
//         'Spa',
//         'Fitness center',
//         '24/7 room service',
//         'Business center',
//       ],
//       reviews: [
//         Review(
//           reviewID: 'rev-h1',
//           entityID: 'p1',
//           userID: 'user1',
//           rating: 5,
//           reviewText:
//               'Absolutely stunning hotel with exceptional service. The rooftop bar has amazing views!',
//           date: DateTime(2023, 5, 15),
//         ),
//         Review(
//           reviewID: 'rev-h2',
//           entityID: 'p1',
//           userID: 'user1',
//           rating: 4,
//           reviewText:
//               'Beautiful rooms and great location, though the breakfast could have more variety.',
//           date: DateTime(2023, 4, 22),
//         ),
//       ],
//     ),
//     Hotel(
//       id: 'h2',
//       mainImage:
//           'https://dynamic-media-cdn.tripadvisor.com/media/photo-o/2d/17/bb/85/exterior.jpg?w=900&h=500&s=1',
//       name: 'Seaside Resort',
//       locationLink: 'https://maps.example.com/seasideresort',
//       price: 199.99,
//       description:
//           'Beachfront property with direct access to private beach and multiple dining options.',
//       provider: 'Coastal Retreats',
//       weather: 'Warm, 26°C',
//       mobileNumber: '+44123456789',
//       city: 'Barcelona',
//       country: 'Spain',
//       starsNum: 4,
//       imagesUrl: [
//         'https://example.com/images/hotel2-1.jpg',
//         'https://example.com/images/hotel2-2.jpg',
//         'https://example.com/images/hotel2-3.jpg',
//       ],
//       amenities: [
//         'Free WiFi',
//         'Private beach',
//         '3 restaurants',
//         'Swimming pool',
//         'Kids club',
//         'Water sports',
//       ],
//       reviews: [
//         Review(
//           reviewID: 'rev-h3',
//           entityID: 'p1',
//           userID: 'user1',
//           rating: 4,
//           reviewText:
//               'Great location right on the beach. Rooms were clean and comfortable.',
//           date: DateTime(2023, 6, 10),
//         ),
//       ],
//     ),
//     Hotel(
//       id: 'h3',
//       mainImage:
//           'https://imgcy.trivago.com/c_fill,d_dummy.jpeg,e_sharpen:60,f_auto,h_534,q_40,w_800/partner-images/ae/f6/328fb134eb0b6d1f5cdab0988c1fb4b97af9cb25e9a6dffbcb642a8f9da6.jpeg',
//       name: 'Mountain View Lodge',
//       locationLink: 'https://maps.example.com/mountainview',
//       price: 159.99,
//       description:
//           'Cozy lodge nestled in the mountains with breathtaking views and outdoor activities.',
//       provider: 'Nature Escapes',
//       weather: 'Cool, 18°C',
//       mobileNumber: '+33123456789',
//       city: 'Chamonix',
//       country: 'France',
//       starsNum: 4,
//       imagesUrl: [
//         'https://example.com/images/hotel3-1.jpg',
//         'https://example.com/images/hotel3-2.jpg',
//         'https://example.com/images/hotel3-3.jpg',
//       ],
//       amenities: [
//         'Free WiFi',
//         'Ski storage',
//         'Hot tub',
//         'Hiking trails',
//         'Restaurant',
//         'Fireplace lounge',
//       ],
//       reviews: [
//         Review(
//           reviewID: 'rev-h4',
//           entityID: 'p1',
//           userID: 'user1',
//           rating: 5,
//           reviewText:
//               'Perfect getaway! The views were incredible and the staff was very friendly.',
//           date: DateTime(2023, 2, 15),
//         ),
//         Review(
//           reviewID: 'rev-h5',
//           entityID: 'p1',
//           userID: 'user1',
//           rating: 4,
//           reviewText:
//               'Great for nature lovers. The restaurant had delicious local cuisine.',
//           date: DateTime(2023, 1, 30),
//         ),
//       ],
//     ),
//     Hotel(
//       id: 'h4',
//       mainImage: 'https://example.com/images/hotel4.jpg',
//       name: 'Urban Boutique Hotel',
//       locationLink: 'https://maps.example.com/urbanboutique',
//       price: 179.99,
//       description:
//           'Stylish boutique hotel in the city center with modern design and personalized service.',
//       provider: 'City Stays',
//       weather: 'Mild, 22°C',
//       mobileNumber: '+49123456789',
//       city: 'Berlin',
//       country: 'Germany',
//       starsNum: 3,
//       imagesUrl: [
//         'https://example.com/images/hotel4-1.jpg',
//         'https://example.com/images/hotel4-2.jpg',
//         'https://example.com/images/hotel4-3.jpg',
//       ],
//       amenities: [
//         'Free WiFi',
//         'Bar/lounge',
//         'Bicycle rental',
//         'Concierge',
//         '24-hour front desk',
//       ],
//       reviews: [
//         Review(
//           reviewID: 'rev-h6',
//           entityID: 'p1',
//           userID: 'user1',
//           rating: 4,
//           reviewText:
//               'Loved the design aesthetic and the central location. Perfect for exploring the city.',
//           date: DateTime(2023, 3, 12),
//         ),
//       ],
//     ),
//     Hotel(
//       id: 'h5',
//       mainImage: 'https://example.com/images/hotel5.jpg',
//       name: 'Royal Palace Resort',
//       locationLink: 'https://maps.example.com/royalpalace',
//       price: 499.99,
//       description:
//           'Opulent resort offering royal treatment with butler service, private pools, and gourmet dining.',
//       provider: 'Luxury Hotels Inc.',
//       weather: 'Hot, 32°C',
//       mobileNumber: '+971123456789',
//       city: 'Dubai',
//       country: 'UAE',
//       starsNum: 5,
//       imagesUrl: [
//         'https://example.com/images/hotel5-1.jpg',
//         'https://example.com/images/hotel5-2.jpg',
//         'https://example.com/images/hotel5-3.jpg',
//       ],
//       amenities: [
//         'Free WiFi',
//         'Private butler',
//         'Infinity pools',
//         'Gourmet restaurants',
//         'Luxury spa',
//         'Helipad',
//         'Beach access',
//       ],
//       reviews: [
//         Review(
//           reviewID: 'rev-h7',
//           entityID: 'p1',
//           userID: 'user1',
//           rating: 5,
//           reviewText:
//               'The most luxurious experience of my life! Every detail was perfection.',
//           date: DateTime(2023, 4, 5),
//         ),
//         Review(
//           reviewID: 'rev-h8',
//           entityID: 'p1',
//           userID: 'user1',
//           rating: 5,
//           reviewText: 'Worth every penny. The service was beyond expectations.',
//           date: DateTime(2023, 3, 18),
//         ),
//       ],
//     ),
//   ];

//   static List<Property> dummyProperties = [
//     Property(
//       id: 'rental1',
//       mainImage:
//           "https://cf.bstatic.com/xdata/images/hotel/max1024x768/197661960.jpg?k=d3bfc41559cec51cebde94f8f81d35e691b6eb487743bce63d74c564c50e5cb0&o=&hp=1",
//       name:
//           'Private Room in apartment Luxury,Clean,Full Furniture,Sea& Hilton View,downtown.',
//       price: 350.00,
//       locationLink: 'https://maps.example.com/beachvilla',
//       description:
//           'Stunning beachfront property with direct beach access, private pool, and panoramic ocean views. Perfect for family vacations.',
//       provider: 'Luxury Rentals Inc.',
//       weather: 'Sunny, 28°C',
//       mobileNumber: '+11234567890',
//       city: 'Malibu',
//       country: 'USA',
//       bedrooms: 4,
//       sleeps: 8,
//       bathrooms: 3,
//       securityDeposit: 1000.00,
//       imagesUrl: [
//         'https://example.com/images/rental1-1.jpg',
//         'https://example.com/images/rental1-2.jpg',
//         'https://example.com/images/rental1-3.jpg',
//         'https://example.com/images/rental1-4.jpg',
//       ],
//       amenities: [
//         'Private pool',
//         'Beach access',
//         'Fully equipped kitchen',
//         'Air conditioning',
//         'Washing machine',
//         'Free WiFi',
//         'Parking',
//         'Outdoor dining',
//       ],
//       reviews: [
//         Review(
//           reviewID: 'rev-r1',
//           entityID: 'p1',
//           userID: 'user1',
//           rating: 5,
//           reviewText:
//               'Absolutely perfect! The views were breathtaking and the house had everything we needed.',
//           date: DateTime(2023, 6, 15),
//         ),
//         Review(
//           reviewID: 'rev-r2',
//           entityID: 'p1',
//           userID: 'user1',
//           rating: 4,
//           reviewText:
//               'Great location and beautiful property. The pool was fantastic for the kids.',
//           date: DateTime(2023, 5, 22),
//         ),
//       ],
//     ),
//     Property(
//       id: 'rental2',
//       mainImage: 'https://example.com/images/rental2.jpg',
//       name: 'Waterfront Penthouse Apt. with a Stunning View',
//       price: 220.00,
//       locationLink: 'https://maps.example.com/downtownloft',
//       description:
//           'Modern loft in the heart of the city with floor-to-ceiling windows and designer furnishings.',
//       provider: 'Urban Stays',
//       weather: 'Mild, 22°C',
//       mobileNumber: '+44123456789',
//       city: 'London',
//       country: 'UK',
//       bedrooms: 2,
//       sleeps: 4,
//       bathrooms: 2,
//       securityDeposit: 800.00,
//       imagesUrl: [
//         'https://example.com/images/rental2-1.jpg',
//         'https://example.com/images/rental2-2.jpg',
//         'https://example.com/images/rental2-3.jpg',
//       ],
//       amenities: [
//         'Central location',
//         'Smart home system',
//         'Gym access',
//         'High-speed WiFi',
//         'Netflix/Apple TV',
//         'Concierge service',
//       ],
//       reviews: [
//         Review(
//           reviewID: 'rev-r3',
//           entityID: 'p1',
//           userID: 'user1',
//           rating: 4,
//           reviewText:
//               'Fantastic location and very stylish apartment. Would definitely stay again.',
//           date: DateTime(2023, 4, 10),
//         ),
//       ],
//     ),
//     Property(
//       id: 'rental3',
//       mainImage: 'https://example.com/images/rental3.jpg',
//       name:
//           'Stunning! 5- 4 BR-Oceanfront-Apartment-Private Beach- Ocean Views*',
//       price: 180.00,
//       locationLink: 'https://maps.example.com/mountaincabin',
//       description:
//           'Cozy log cabin nestled in the mountains with hot tub and stunning forest views. Perfect for nature lovers.',
//       provider: 'Nature Getaways',
//       weather: 'Cool, 16°C',
//       mobileNumber: '+33123456789',
//       city: 'Aspen',
//       country: 'USA',
//       bedrooms: 3,
//       sleeps: 6,
//       bathrooms: 2,
//       securityDeposit: 600.00,
//       imagesUrl: [
//         'https://example.com/images/rental3-1.jpg',
//         'https://example.com/images/rental3-2.jpg',
//         'https://example.com/images/rental3-3.jpg',
//       ],
//       amenities: [
//         'Hot tub',
//         'Fireplace',
//         'Hiking trails',
//         'Fully equipped kitchen',
//         'Board games',
//         'Pet friendly',
//       ],
//       reviews: [
//         Review(
//           reviewID: 'rev-r4',
//           entityID: 'p1',
//           userID: 'user1',
//           rating: 5,
//           reviewText:
//               'The perfect winter getaway! The cabin was so cozy and the hot tub was amazing after skiing.',
//           date: DateTime(2023, 2, 15),
//         ),
//         Review(
//           reviewID: 'rev-r5',
//           entityID: 'p1',
//           userID: 'user1',
//           rating: 4,
//           reviewText:
//               'Beautiful location and very peaceful. The cabin had everything we needed.',
//           date: DateTime(2023, 1, 30),
//         ),
//       ],
//     ),
//     Property(
//       id: 'rental4',
//       mainImage: 'https://example.com/images/rental4.jpg',
//       name:
//           'Unique and Spacious Studio Apartment in Silicon Gates 1- Silicon Oasis',
//       price: 150.00,
//       locationLink: 'https://maps.example.com/historicapartment',
//       description:
//           'Charming apartment in a historic building with original features and modern comforts.',
//       provider: 'Heritage Stays',
//       weather: 'Mild, 20°C',
//       mobileNumber: '+49123456789',
//       city: 'Rome',
//       country: 'Italy',
//       bedrooms: 1,
//       sleeps: 2,
//       bathrooms: 1,
//       securityDeposit: 500.00,
//       imagesUrl: [
//         'https://example.com/images/rental4-1.jpg',
//         'https://example.com/images/rental4-2.jpg',
//         'https://example.com/images/rental4-3.jpg',
//       ],
//       amenities: [
//         'Historic building',
//         'Balcony',
//         'Air conditioning',
//         'Well-equipped kitchen',
//         'Walking distance to attractions',
//       ],
//       reviews: [
//         Review(
//           reviewID: 'rev-r6',
//           entityID: 'p1',
//           userID: 'user1',
//           rating: 4,
//           reviewText:
//               'Loved the character of this apartment! Perfect location for exploring Rome.',
//           date: DateTime(2023, 3, 12),
//         ),
//       ],
//     ),
//     Property(
//       id: 'rental5',
//       mainImage: 'https://example.com/images/rental5.jpg',
//       name: 'Luxury Penthouse with Rooftop Terrace',
//       price: 500.00,
//       locationLink: 'https://maps.example.com/luxurypenthouse',
//       description:
//           'Stunning penthouse with panoramic city views, rooftop terrace, and premium amenities.',
//       provider: 'Elite Residences',
//       weather: 'Warm, 25°C',
//       mobileNumber: '+971123456789',
//       city: 'Dubai',
//       country: 'UAE',
//       bedrooms: 3,
//       sleeps: 6,
//       bathrooms: 3,
//       securityDeposit: 1500.00,
//       imagesUrl: [
//         'https://example.com/images/rental5-1.jpg',
//         'https://example.com/images/rental5-2.jpg',
//         'https://example.com/images/rental5-3.jpg',
//       ],
//       amenities: [
//         'Rooftop terrace',
//         'Infinity pool',
//         'Smart home system',
//         'Concierge service',
//         'Gym access',
//         'Private elevator',
//       ],
//       reviews: [
//         Review(
//           reviewID: 'rev-r7',
//           entityID: 'p1',
//           userID: 'user1',
//           rating: 5,
//           reviewText:
//               'Absolutely spectacular! The views were incredible and the service was impeccable.',
//           date: DateTime(2023, 4, 5),
//         ),
//         Review(
//           reviewID: 'rev-r8',
//           entityID: 'p1',
//           userID: 'user1',
//           rating: 5,
//           reviewText:
//               'The best rental experience we\'ve ever had. Worth every penny.',
//           date: DateTime(2023, 3, 18),
//         ),
//       ],
//     ),
//   ];
// }
