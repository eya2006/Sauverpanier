import 'dart:async';
import 'package:flutter/material.dart';

// Compte à rebours jusqu'à la fin du créneau de retrait
// [EXIGENCE StatefulWidget] L'heure affichée change chaque seconde : c'est un état.
class CountdownBadge extends StatefulWidget {
  final DateTime debut;
  final DateTime fin;
  const CountdownBadge({super.key, required this.debut, required this.fin});

  @override
  State<CountdownBadge> createState() => _CountdownBadgeState();
}

class _CountdownBadgeState extends State<CountdownBadge> {
  Timer? _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    // Inutile de lancer le minuteur si le retrait est déjà terminé
    if (_now.isBefore(widget.fin)) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    }
  }

  void _tick() {
    if (!mounted) return;
    final maintenant = DateTime.now();
    setState(() => _now = maintenant);
    // Le créneau est fini : on arrête le minuteur pour ne plus reconstruire
    if (!maintenant.isBefore(widget.fin)) {
      _timer?.cancel();
      _timer = null;
    }
  }

  @override
  // dispose : on arrête le minuteur quand le widget disparaît (évite une fuite mémoire).
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _format(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    late final String texte;
    late final Color couleur;
    late final IconData icone;
    if (_now.isBefore(widget.debut)) {
      texte = 'Retrait possible dans ${_format(widget.debut.difference(_now))}';
      couleur = Colors.blue;
      icone = Icons.schedule;
    } else if (_now.isBefore(widget.fin)) {
      texte = 'Fin du retrait dans ${_format(widget.fin.difference(_now))}';
      couleur = Colors.red;
      icone = Icons.hourglass_bottom;
    } else {
      texte = 'Retrait terminé';
      couleur = Colors.grey;
      icone = Icons.block;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: couleur.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icone, color: couleur, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(texte,
                style: TextStyle(color: couleur, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
