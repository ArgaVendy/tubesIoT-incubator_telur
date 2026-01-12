import 'package:flutter/material.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'About Telor Pemecah',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16),
          Text(
            'Aplikasi monitoring dan controlling inkubator telur '
            'berbasis client-admin.',
          ),
          SizedBox(height: 16),
          Text(
            'Public API Used:',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(
            'BMKG Digital Forecast\n'
            'https://data.bmkg.go.id',
          ),
        ],
      ),
    );
  }
}
