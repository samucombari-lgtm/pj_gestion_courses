
import 'package:material_ui/material_ui.dart';

import '../models/famille.dart';
import 'familles_screen.dart';
import 'listes_screen.dart';
import 'magasins_screen.dart';
import 'produits_screen.dart';
import 'historique_screen.dart';

// Écran d'accueil de l'application
class AccueilScreen extends StatelessWidget {
  final List<Famille> familles;

  const AccueilScreen({
    super.key,
    required this.familles,
  });

  // Afficher un message temporaire
  void afficherMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Ouvrir l'écran des familles
  void ouvrirFamilles(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FamillesScreen(familles: familles),
      ),
    );
  }

  // Ouvrir l'écran des produits
  void ouvrirProduits(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ProduitsScreen(),
      ),
    );
  }

  // Ouvrir l'écran des listes
  void ouvrirListes(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ListesScreen(),
      ),
    );
  }

  // Ouvrir l'écran des magasins
  void ouvrirMagasins(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const MagasinsScreen(),
      ),
    );
  }
  // Ouvrir l'écran de l'historique
void ouvrirHistorique(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const HistoriqueScreen(),
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Barre supérieure
      appBar: AppBar(
        title: const Text(
          'Mes Courses',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.green,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.shopping_cart,
              color: Colors.white,
            ),
            onPressed: () => ouvrirListes(context),
          ),
        ],
      ),

      // Contenu principal
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Bonjour !',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 5),

            const Text(
              'Gérez facilement vos courses.',
              style: TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 20),

            // Carte de la prochaine liste
            Card(
              color: Colors.green.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.star, color: Colors.orange),
                        SizedBox(width: 8),
                        Text(
                          'Ma prochaine liste',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Aucune liste sélectionnée',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => ouvrirListes(context),
                        icon: const Icon(Icons.arrow_forward),
                        label: const Text('Voir ma liste'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Accès rapide',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            // Première ligne : listes et familles
            Row(
              children: [
                Expanded(
                  child: Card(
                    child: InkWell(
                      onTap: () => ouvrirListes(context),
                      child: const Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Icon(
                              Icons.add_circle,
                              color: Colors.green,
                              size: 35,
                            ),
                            SizedBox(height: 8),
                            Text('Nouvelle liste'),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                Expanded(
                  child: Card(
                    child: InkWell(
                      onTap: () => ouvrirFamilles(context),
                      child: const Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Icon(
                              Icons.category,
                              color: Colors.green,
                              size: 35,
                            ),
                            SizedBox(height: 8),
                            Text('Mes familles'),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Deuxième ligne : produits
            Card(
              child: InkWell(
                onTap: () => ouvrirProduits(context),
                child: const Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        Icons.shopping_basket,
                        color: Colors.green,
                        size: 35,
                      ),
                      SizedBox(width: 12),
                      Text('Mes produits'),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // Troisième ligne : magasins
            Card(
              child: InkWell(
                onTap: () => ouvrirMagasins(context),
                child: const Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        Icons.store,
                        color: Colors.green,
                        size: 35,
                      ),
                      SizedBox(width: 12),
                      Text('Mes magasins'),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),

      // Navigation inférieure
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          if (index == 1) {
            ouvrirListes(context);
          } else if (index == 2) {
            ouvrirMagasins(context);
          } else if (index == 3) {
            ouvrirHistorique(context);
              }
            },
         items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Accueil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list),
            label: 'Listes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.store),
            label: 'Magasins',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'Historique',
          ),
        ],
      ),
    );
  }
}
