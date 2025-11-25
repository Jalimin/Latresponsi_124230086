// File: lib/screens/favorite_screen.dart
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/amiibo_model.dart';
import 'detail_screen.dart';

class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: Hive.box('favorites').listenable(),
      builder: (context, Box box, widget) {
        if (box.isEmpty) {
          return const Center(child: Text('Belum ada favorite.'));
        }

        return Scaffold(
          appBar: AppBar(title: const Text("Favorites")),
          body: ListView.builder(
            itemCount: box.length,
            itemBuilder: (context, index) {
              final key = box.keyAt(index);
              final Map<dynamic, dynamic> data = box.getAt(index);
              final amiibo = Amiibo.fromJson(Map<String, dynamic>.from(data));

              return Dismissible(
                key: Key(key.toString()),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (direction) {
                  box.delete(key);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${amiibo.name} removed from favorites')),
                  );
                },
                child: Card(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: ListTile(
                    leading: Image.network(amiibo.image, width: 50),
                    title: Text(amiibo.name),
                    subtitle: Text(amiibo.gameSeries),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => DetailScreen(amiibo: amiibo)),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}