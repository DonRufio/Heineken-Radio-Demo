import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/gigs_service.dart';
import '../models/gig.dart';
import 'gig_detail_page.dart';

class GigsPage extends StatefulWidget {
  const GigsPage({Key? key}) : super(key: key);

  @override
  State<GigsPage> createState() => _GigsPageState();
}

class _GigsPageState extends State<GigsPage> {
  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('EEE, MMM d, yyyy').format(date);
    } catch (e) {
      return dateString;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text(
          'GIGS',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 2.0,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              final gigsService =
                  Provider.of<GigsService>(context, listen: false);
              gigsService.refreshGigs();
            },
          ),
        ],
      ),
      body: Container(
        color: Colors.black.withValues(alpha: 0.60),
        child: Consumer<GigsService>(
          builder: (context, gigsService, child) {
            if (gigsService.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (gigsService.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 48, color: Color(0xFFEB0100)),
                      const SizedBox(height: 16),
                      Text(
                        'Error loading gigs',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        gigsService.error,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.6)),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () => gigsService.refreshGigs(),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Try Again'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF27824D),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (gigsService.gigs.isEmpty) {
              return Center(
                child: Text(
                  'No upcoming gigs available',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
                ),
              );
            }

            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24.0, vertical: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 16),

                    // ── Header card ──────────────────────────────────────
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          vertical: 28, horizontal: 24),
                      decoration: BoxDecoration(
                        color:
                            const Color(0xFF27824D).withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFF27824D)
                              .withValues(alpha: 0.45),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.event,
                            color: Color(0xFF27824D),
                            size: 52,
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'UPCOMING GIGS',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 3.5,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Live music events brought to you\nby Heineken Radio',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.65),
                              fontSize: 14,
                              height: 1.6,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 36),

                    // ── Section label ────────────────────────────────────
                    _sectionLabel("WHAT'S ON"),
                    const SizedBox(height: 12),

                    // ── Gig cards ────────────────────────────────────────
                    ...gigsService.gigs
                        .map((gig) => Padding(
                              padding: const EdgeInsets.only(bottom: 12.0),
                              child: _buildGigCard(context, gig),
                            ))
                        .toList(),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  Widget _sectionLabel(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.45),
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 2.5,
        ),
      ),
    );
  }

  Widget _buildGigCard(BuildContext context, Gig gig) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => GigDetailPage(gigId: gig.id),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.40),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.06),
                width: 1,
              ),
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  // Green left accent strip
                  Container(width: 4, color: const Color(0xFF27824D)),

                  // Gig poster thumbnail
                  SizedBox(
                    width: 90,
                    child: CachedNetworkImage(
                      imageUrl: gig.imageUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: Colors.grey[850],
                        child: const Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child:
                                CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: Colors.grey[850],
                        child: const Center(
                          child: Icon(Icons.music_note,
                              size: 32, color: Colors.white38),
                        ),
                      ),
                    ),
                  ),

                  // Gig info
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            gig.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.location_on,
                                  size: 12,
                                  color: Color(0xFF27824D)),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  gig.venue,
                                  style: TextStyle(
                                    color: Colors.white
                                        .withValues(alpha: 0.55),
                                    fontSize: 13,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.calendar_today,
                                  size: 12,
                                  color: Color(0xFF27824D)),
                              const SizedBox(width: 4),
                              Text(
                                _formatDate(gig.date),
                                style: TextStyle(
                                  color:
                                      Colors.white.withValues(alpha: 0.55),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Arrow
                  Padding(
                    padding: const EdgeInsets.only(right: 14),
                    child: Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: Colors.white.withValues(alpha: 0.35),
                      size: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
