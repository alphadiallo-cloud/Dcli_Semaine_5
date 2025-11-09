import 'package:flutter/material.dart';
import 'Modele/Redacteur.dart';
import 'Modele/DatabaseManager.dart';

class RedacteursInterface extends StatefulWidget {
  const RedacteursInterface({super.key});

  @override
  State<RedacteursInterface> createState() => _RedacteursInterfaceState();
}

class _RedacteursInterfaceState extends State<RedacteursInterface> {
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final DatabaseManager _dbManager = DatabaseManager();
  List<Redacteur> _redacteurs = [];
  Redacteur? _editingRedacteur;

  @override
  void initState() {
    super.initState();
    _loadRedacteurs();
  }

  Future<void> _loadRedacteurs() async {
    List<Redacteur> redacteurs = await _dbManager.getAllRedacteurs();
    setState(() {
      _redacteurs = redacteurs;
    });
  }

  Future<void> _addRedacteur() async {
    if (_nomController.text.isNotEmpty &&
        _prenomController.text.isNotEmpty &&
        _emailController.text.isNotEmpty) {
      Redacteur redacteur = Redacteur.sansId(
        nom: _nomController.text,
        prenom: _prenomController.text,
        email: _emailController.text,
      );
      await _dbManager.insertRedacteur(redacteur);
      _clearFields();
      _loadRedacteurs();
    }
  }

  Future<void> _updateRedacteur() async {
    if (_editingRedacteur != null &&
        _nomController.text.isNotEmpty &&
        _prenomController.text.isNotEmpty &&
        _emailController.text.isNotEmpty) {
      Redacteur updatedRedacteur = Redacteur(
        id: _editingRedacteur!.id,
        nom: _nomController.text,
        prenom: _prenomController.text,
        email: _emailController.text,
      );
      await _dbManager.updateRedacteur(updatedRedacteur);
      _clearFields();
      setState(() {
        _editingRedacteur = null;
      });
      _loadRedacteurs();
    }
  }

  Future<void> _deleteRedacteur(int id) async {
    await _dbManager.deleteRedacteur(id);
    _loadRedacteurs();
  }

  void _showDeleteConfirmationDialog(int id) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirmer la suppression'),
          content: const Text('Êtes-vous sûr de vouloir supprimer ce rédacteur ?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () async {
                await _deleteRedacteur(id);
                Navigator.of(context).pop();
              },
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );
  }

  void _editRedacteur(Redacteur redacteur) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Modifier le Rédacteur'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nomController,
                decoration: const InputDecoration(labelText: 'Nom'),
              ),
              TextField(
                controller: _prenomController,
                decoration: const InputDecoration(labelText: 'Prénom'),
              ),
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _clearFields();
                setState(() {
                  _editingRedacteur = null;
                });
              },
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (_nomController.text.isNotEmpty &&
                    _prenomController.text.isNotEmpty &&
                    _emailController.text.isNotEmpty) {
                  Redacteur updatedRedacteur = Redacteur(
                    id: redacteur.id,
                    nom: _nomController.text,
                    prenom: _prenomController.text,
                    email: _emailController.text,
                  );
                  await _dbManager.updateRedacteur(updatedRedacteur);
                  Navigator.of(context).pop();
                  _clearFields();
                  setState(() {
                    _editingRedacteur = null;
                  });
                  _loadRedacteurs();
                }
              },
              child: const Text('Mettre à jour'),
            ),
          ],
        );
      },
    );
    setState(() {
      _editingRedacteur = redacteur;
      _nomController.text = redacteur.nom;
      _prenomController.text = redacteur.prenom;
      _emailController.text = redacteur.email;
    });
  }

  void _clearFields() {
    _nomController.clear();
    _prenomController.clear();
    _emailController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          TextField(
            controller: _nomController,
            decoration: const InputDecoration(labelText: 'Nom'),
          ),
          TextField(
            controller: _prenomController,
            decoration: const InputDecoration(labelText: 'Prénom'),
          ),
          TextField(
            controller: _emailController,
            decoration: const InputDecoration(labelText: 'Email'),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _editingRedacteur == null ? _addRedacteur : _updateRedacteur,
            icon: const Icon(Icons.add),
            label: Text(_editingRedacteur == null ? 'Ajouter un Rédacteur' : 'Mettre à jour'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.pink,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
          if (_editingRedacteur != null)
            TextButton(
              onPressed: () {
                _clearFields();
                setState(() {
                  _editingRedacteur = null;
                });
              },
              child: const Text('Annuler la modification'),
            ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: _redacteurs.length,
              itemBuilder: (context, index) {
                Redacteur redacteur = _redacteurs[index];
                return ListTile(
                  title: Text('${redacteur.nom} ${redacteur.prenom}'),
                  subtitle: Text(redacteur.email),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _editRedacteur(redacteur),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => _showDeleteConfirmationDialog(redacteur.id!),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
