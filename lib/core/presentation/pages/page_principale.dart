import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../features/boutique/presentation/pages/page_boutique.dart';
import '../../../features/profil/presentation/pages/page_profil.dart';
import '../providers/onglet_provider.dart';

class PagePrincipale extends ConsumerWidget {
  const PagePrincipale({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int onglet = ref.watch(ongletProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        title: Text(onglet == 0 ? 'GameStore' : 'Mon profil'),
      ),
      body: SafeArea(
        child: onglet == 0 ? const PageBoutique() : const PageProfil(),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: onglet,
        selectedItemColor: Colors.deepPurple,
        onTap: (int index) {
          ref.read(ongletProvider.notifier).state = index;
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.storefront),
            label: 'Boutique',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
