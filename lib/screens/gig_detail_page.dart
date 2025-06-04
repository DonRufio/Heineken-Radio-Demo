import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/gigs_service.dart';
import '../models/gig.dart';

class GigDetailPage extends StatelessWidget {
  final String gigId;

  const GigDetailPage({Key? key, required this.gigId}) : super(key: key);

  // Format the date string to a more readable format
  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('EEEE, MMMM d, yyyy').format(date);
    } catch (e) {
      return dateString; // Return original if parsing fails
    }
  }

  // Launch the ticket URL
  Future<void> _launchTicketUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GigsService>(
      builder: (context, gigsService, child) {
        final gig = gigsService.getGigById(gigId);

        if (gig == null) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Gig Details'),
              centerTitle: true,
            ),
            body: const Center(
              child: Text('Gig not found'),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(gig.title),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Poster image - portrait aspect
                AspectRatio(
                  aspectRatio: 2/3, // Portrait aspect ratio
                  child: CachedNetworkImage(
                    imageUrl: gig.imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: Colors.grey[900],
                      child: const Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: Colors.grey[900],
                      child: const Center(
                        child: Icon(
                          Icons.music_note,
                          size: 80,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  ),
                ),
                
                // Gig details
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        gig.title,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      
                      // Venue and date
                      Row(
                        children: [
                          const Icon(Icons.location_on, size: 16, color: Color(0xFFEB0100)),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              gig.venue,
                              style: TextStyle(color: Colors.grey[300]),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 16, color: Colors.red),
                          const SizedBox(width: 4),
                          Text(
                            _formatDate(gig.date),
                            style: TextStyle(color: Colors.grey[300]),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      
                      // Description
                      Text(
                        'Description',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        gig.description,
                        style: TextStyle(color: Colors.grey[300]),
                      ),
                      const SizedBox(height: 16),
                      
                      // Support
                      if (gig.support.isNotEmpty) ...[  
                        Text(
                          'Support',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          gig.support,
                          style: TextStyle(color: Colors.grey[300]),
                        ),
                        const SizedBox(height: 16),
                      ],
                      
                      // Ticket price
                      if (gig.ticketPrice.isNotEmpty) ...[  
                        Text(
                          'Ticket Price',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          gig.ticketPrice,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                      
                      // Ticket button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _launchTicketUrl(gig.ticketUrl),
                          icon: const Icon(Icons.confirmation_number),
                          label: const Text('BUY TICKETS'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red[700],
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            textStyle: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}