class Gig {
  final String id;
  final String title;
  final String venue;
  final String date;
  final String imageUrl;
  final String description;
  final String support;
  final String ticketPrice;
  final String ticketUrl;

  Gig({
    required this.id,
    required this.title,
    required this.venue,
    required this.date,
    required this.imageUrl,
    required this.description,
    this.support = '',
    this.ticketPrice = '',
    this.ticketUrl = 'https://www.ticketmaster.ie',
  });

  // Factory constructor to create a Gig from a map (for future API integration)
  factory Gig.fromMap(Map<String, dynamic> map) {
    return Gig(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      venue: map['venue'] ?? '',
      date: map['date'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      description: map['description'] ?? '',
      support: map['support'] ?? '',
      ticketPrice: map['ticketPrice'] ?? '',
      ticketUrl: map['ticketUrl'] ?? 'https://www.ticketmaster.ie',
    );
  }

  // Convert a Gig to a map (for future API integration)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'venue': venue,
      'date': date,
      'imageUrl': imageUrl,
      'description': description,
      'support': support,
      'ticketPrice': ticketPrice,
      'ticketUrl': ticketUrl,
    };
  }
}