import 'package:flutter/material.dart';

import '../../models/diffusion.dart';
import '../../models/emission.dart';
import '../theme/app_theme.dart';

/// VUE — Barre de lecture audio simulée (mini-lecteur).
class MiniLecteur extends StatelessWidget {
  const MiniLecteur({
    super.key,
    required this.emission,
    required this.diffusion,
    required this.onStop,
    this.onTap,
  });

  final Emission emission;
  final Diffusion diffusion;
  final VoidCallback onStop;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.violet,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              const Icon(Icons.graphic_eq, color: AppTheme.ambre),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'En lecture : ${emission.nom} — ${diffusion.titre}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.stop_circle_outlined,
                  color: Colors.white,
                ),
                tooltip: 'Arrêter la lecture',
                onPressed: onStop,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
