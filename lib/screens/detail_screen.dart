// File: lib/screens/detail_screen.dart
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/amiibo_model.dart'; // Import model

class DetailScreen extends StatefulWidget {
  final Amiibo amiibo;
  const DetailScreen({super.key, required this.amiibo});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final Box _favoriteBox = Hive.box('favorites');
  late bool isFavorite;

  @override
  void initState() {
    super.initState();
    final String key = widget.amiibo.head + widget.amiibo.tail;
    isFavorite = _favoriteBox.containsKey(key);
  }

  void _toggleFavorite() {
    final String key = widget.amiibo.head + widget.amiibo.tail;
    setState(() {
      if (isFavorite) {
        _favoriteBox.delete(key);
        isFavorite = false;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Removed from favorites')));
      } else {
        _favoriteBox.put(key, widget.amiibo.toMap());
        isFavorite = true;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to favorites')));
      }
    });
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String releaseAu = widget.amiibo.release?['au'] ?? '-';
    String releaseEu = widget.amiibo.release?['eu'] ?? '-';
    String releaseJp = widget.amiibo.release?['jp'] ?? '-';
    String releaseNa = widget.amiibo.release?['na'] ?? '-';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Amiibo Details'),
        actions: [
          IconButton(
            icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border, color: Colors.red),
            onPressed: _toggleFavorite,
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.network(widget.amiibo.image, height: 250),
            const SizedBox(height: 20),
            Text(widget.amiibo.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            _buildDetailRow('Amiibo Series', widget.amiibo.amiiboSeries),
            _buildDetailRow('Character', widget.amiibo.character),
            _buildDetailRow('Game Series', widget.amiibo.gameSeries),
            _buildDetailRow('Type', widget.amiibo.type),
            _buildDetailRow('Head', widget.amiibo.head),
            _buildDetailRow('Tail', widget.amiibo.tail),
            const Divider(height: 30),
            const Text("Release Dates", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue)),
            const SizedBox(height: 10),
            _buildDetailRow('Australia', releaseAu),
            _buildDetailRow('Europe', releaseEu),
            _buildDetailRow('Japan', releaseJp),
            _buildDetailRow('North America', releaseNa),
          ],
        ),
      ),
    );
  }
}