class Jeu {
  final String _id;
  final String _nom;
  final String _description;
  final List<String> _plateformes;
  final bool _multijoueur;
  final double _prix;
  final double _note;
  final String _genre;
  final String _imageUrl;

  Jeu({
    required String id,
    required String nom,
    required String description,
    required List<String> plateformes,
    required bool multijoueur,
    required double prix,
    required double note,
    required String genre,
    required String imageUrl,
  }) : _id = id,
       _nom = nom,
       _description = description,
       _plateformes = plateformes,
       _multijoueur = multijoueur,
       _prix = prix,
       _note = note,
       _genre = genre,
       _imageUrl = imageUrl;

  String get id => _id;
  String get nom => _nom;
  String get description => _description;
  List<String> get plateformes => _plateformes;
  bool get multijoueur => _multijoueur;
  double get prix => _prix;
  double get note => _note;
  String get genre => _genre;
  String get imageUrl => _imageUrl;

  bool get estGratuit => _prix == 0;

  Map<String, dynamic> versDonnees() {
    return {
      'nom': _nom,
      'description': _description,
      'plateformes': _plateformes,
      'multijoueur': _multijoueur,
      'prix': _prix,
      'note': _note,
      'genre': _genre,
      'image_url': _imageUrl,
    };
  }
}
