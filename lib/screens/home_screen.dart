// File: lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../services/api_service.dart'; // Mundur satu folder, masuk services
import '../models/amiibo_model.dart';  // Mundur satu folder, masuk models
import 'detail_screen.dart';           // Satu folder (screens), langsung panggil

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Amiibo>> _amiiboList;
  final Box _favoriteBox = Hive.box('favorites');

  @override
  void initState() {
    super.initState();
    _amiiboList = ApiService().getAmiibo();
  }

  void _toggleFavorite(Amiibo amiibo) {
    final String key = amiibo.head + amiibo.tail;
    
    if (_favoriteBox.containsKey(key)) {
      _favoriteBox.delete(key);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${amiibo.name} dihapus dari favorite')));
    } else {
      _favoriteBox.put(key, amiibo.toMap());
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${amiibo.name} ditambahkan ke favorite')));
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nintendo Amiibo List')),
      body: FutureBuilder<List<Amiibo>>(
        future: _amiiboList,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Tidak ada data"));
          }

          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final amiibo = snapshot.data![index];
              final String key = amiibo.head + amiibo.tail;
              final bool isFavorite = _favoriteBox.containsKey(key);

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  leading: Image.network(amiibo.image, width: 50, errorBuilder: (_,__,___) => const Icon(Icons.error)),
                  title: Text(amiibo.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${amiibo.gameSeries}'),
                  trailing: IconButton(
                    icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border, color: Colors.red),
                    onPressed: () => _toggleFavorite(amiibo),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => DetailScreen(amiibo: amiibo)),
                    ).then((_) => setState((){}));
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}