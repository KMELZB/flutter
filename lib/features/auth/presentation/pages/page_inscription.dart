import 'package:flutter/material.dart';

import '../../data/auth_service.dart';

class PageInscription extends StatefulWidget {
  const PageInscription({super.key});

  @override
  State<PageInscription> createState() => _PageInscriptionState();
}

class _PageInscriptionState extends State<PageInscription> {
  final AuthService _authService = AuthService();
  final TextEditingController _controleurEmail = TextEditingController();
  final TextEditingController _controleurMotDePasse = TextEditingController();
  final TextEditingController _controleurConfirmation =
      TextEditingController();
  bool _enCours = false;

  @override
  void dispose() {
    _controleurEmail.dispose();
    _controleurMotDePasse.dispose();
    _controleurConfirmation.dispose();
    super.dispose();
  }

  void _afficherMessage(String message, Color couleur) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: couleur),
    );
  }

  Future<void> _creerLeCompte() async {
    final String email = _controleurEmail.text.trim();
    final String motDePasse = _controleurMotDePasse.text;
    final String confirmation = _controleurConfirmation.text;

    if (email.isEmpty || motDePasse.isEmpty) {
      _afficherMessage(
        'Renseigne un email et un mot de passe.',
        Colors.orange,
      );
      return;
    }

    if (!email.contains('@')) {
      _afficherMessage('L\'adresse email n\'est pas valide.', Colors.orange);
      return;
    }

    if (motDePasse.length < 6) {
      _afficherMessage(
        'Le mot de passe doit contenir au moins 6 caractères.',
        Colors.orange,
      );
      return;
    }

    if (motDePasse != confirmation) {
      _afficherMessage(
        'Les deux mots de passe ne sont pas identiques.',
        Colors.orange,
      );
      return;
    }

    setState(() => _enCours = true);

    final String? erreur = await _authService.inscription(
      email: email,
      motDePasse: motDePasse,
    );

    if (!mounted) {
      return;
    }

    setState(() => _enCours = false);

    if (erreur != null) {
      _afficherMessage(erreur, Colors.red);
      return;
    }

    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.deepPurple.shade50,
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        title: const Text('Créer un compte'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Rejoins GameStore',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Ton compte te suivra sur tous tes appareils.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                ),
                const SizedBox(height: 28),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 8),
                    ],
                  ),
                  child: Column(
                    children: [
                      TextField(
                        controller: _controleurEmail,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          hintText: 'joueur@exemple.com',
                          prefixIcon: Icon(Icons.mail),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _controleurMotDePasse,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Mot de passe',
                          helperText: '6 caractères minimum',
                          prefixIcon: Icon(Icons.lock),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _controleurConfirmation,
                        obscureText: true,
                        textInputAction: TextInputAction.go,
                        onSubmitted: (_) => _creerLeCompte(),
                        decoration: const InputDecoration(
                          labelText: 'Confirmer le mot de passe',
                          prefixIcon: Icon(Icons.lock_outline),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _enCours ? null : _creerLeCompte,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          icon: _enCours
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.person_add),
                          label: Text(
                            _enCours ? 'Création...' : 'Créer mon compte',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                TextButton(
                  onPressed: _enCours ? null : () => Navigator.pop(context),
                  child: const Text('J\'ai déjà un compte'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
