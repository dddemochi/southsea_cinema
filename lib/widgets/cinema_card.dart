import 'package:flutter/material.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/views/movie_listing.dart';
import 'package:southsea_cinema/widgets/reusable_button.dart';

class Cinemacard extends StatelessWidget {
  final Movie cinema;

  const Cinemacard({super.key, required this.cinema});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).scaffoldBackgroundColor,
      margin: const EdgeInsets.symmetric(vertical: 0, horizontal: 4.0),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool isCompact = constraints.maxWidth < 600;
            final double posterWidth = isCompact ? 120 : 240;
            final double posterHeight = isCompact ? 180 : 360;
            final double nameFontSize = isCompact ? 18 : 22;
            final double descriptionFontSize = isCompact ? 14 : 16;
            final double ageFontSize = isCompact ? 16 : 18;
            final double timeFontSize = isCompact ? 12 : 14;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Image.asset(
                      cinema.imagepath,
                      width: posterWidth,
                      height: posterHeight,
                      fit: BoxFit.cover,
                      errorBuilder: (
                        BuildContext context,
                        Object error,
                        StackTrace? stackTrace,
                      ) {
                        return SizedBox(
                          width: posterWidth,
                          height: posterHeight,
                          child: const Center(
                            child: Text(
                              'Image unavailable',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            cinema.name,
                            style: TextStyle(
                              fontSize: nameFontSize,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            cinema.description,
                            style: TextStyle(fontSize: descriptionFontSize),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            cinema.agerating,
                            style: TextStyle(
                              fontSize: ageFontSize,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            cinema.time,
                            style: TextStyle(fontSize: timeFontSize),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '£${cinema.price.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: isCompact ? 14 : 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    ReusableButton(
                      text: 'Book',
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) {
                            return MovieListing(cinema: cinema);
                          }),
                        );
                      },
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
