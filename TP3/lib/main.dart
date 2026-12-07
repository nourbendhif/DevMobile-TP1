import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'native/canaux.dart';

const _ink = Color(0xFF173B35);
const _paper = Color(0xFFF3F2EC);
const _lime = Color(0xFFD8F46A);
const _muted = Color(0xFF68736D);

void main() => runApp(const AtelierApp());

class AtelierApp extends StatelessWidget {
  const AtelierApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: _paper,
        colorScheme: ColorScheme.fromSeed(seedColor: _ink),
        fontFamily: 'sans-serif',
        snackBarTheme: const SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          backgroundColor: _ink,
        ),
      ),
      home: const PageCanaux(),
    );
  }
}

class PageCanaux extends StatefulWidget {
  const PageCanaux({super.key});

  @override
  State<PageCanaux> createState() => _PageCanauxState();
}

class _PageCanauxState extends State<PageCanaux> {
  String _infos = 'Appareil non lu';
  double? _lux;
  double? _db;
  bool? _proche;
  bool _torche = false;
  bool _demandeMicro = false;
  bool _torcheEnCours = false;
  StreamSubscription<double>? _abonnementLumiere;
  StreamSubscription<double>? _abonnementAudio;
  StreamSubscription<bool>? _abonnementProximite;

  bool get _mesureActive =>
      _abonnementLumiere != null ||
      _abonnementAudio != null ||
      _abonnementProximite != null;

  void _message(String texte) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texte)));
  }

  void _erreur(String fonction, Object erreur) {
    final detail = erreur is PlatformException
        ? '${erreur.code} : ${erreur.message ?? 'opération impossible'}'
        : erreur.toString();
    _message('$fonction : $detail');
  }

  Future<void> _lireInfos() async {
    try {
      final infos = await CanauxNatifs.lireInfos();
      if (!mounted) return;
      setState(() {
        _infos = [
          '${infos['marque'] ?? 'Android'} ${infos['modele'] ?? ''}'.trim(),
          'Android ${infos['version'] ?? '?'} · API ${infos['sdk'] ?? '?'}',
        ].join('\n');
      });
    } catch (erreur) {
      _erreur('Lecture appareil', erreur);
    }
  }

  Future<void> _vibrer(String motif) async {
    try {
      await CanauxNatifs.vibrer(motif);
      _message('Motif « $motif » envoyé');
    } catch (erreur) {
      _erreur('Vibration', erreur);
    }
  }

  Future<void> _basculerLumiere() async {
    final actif = _abonnementLumiere;
    if (actif != null) {
      setState(() => _abonnementLumiere = null);
      await actif.cancel();
      return;
    }

    try {
      final abonnement = CanauxNatifs.lumiere().listen(
        (lux) {
          if (mounted) setState(() => _lux = lux);
        },
        onError: (Object erreur) {
          unawaited(_abonnementLumiere?.cancel());
          if (mounted) setState(() => _abonnementLumiere = null);
          _erreur('Capteur de lumière', erreur);
        },
        onDone: () {
          if (mounted) setState(() => _abonnementLumiere = null);
        },
      );
      if (!mounted) {
        await abonnement.cancel();
        return;
      }
      setState(() => _abonnementLumiere = abonnement);
    } catch (erreur) {
      _erreur('Capteur de lumière', erreur);
    }
  }

  Future<void> _basculerMicro() async {
    final actif = _abonnementAudio;
    if (actif != null) {
      setState(() => _abonnementAudio = null);
      await actif.cancel();
      return;
    }
    if (_demandeMicro) return;

    setState(() => _demandeMicro = true);
    try {
      final accordee = await CanauxNatifs.demanderMicro();
      if (!mounted) return;
      if (!accordee) {
        _message('Accès au micro refusé');
        return;
      }
      final abonnement = CanauxNatifs.niveauSonore().listen(
        (db) {
          if (mounted) setState(() => _db = db);
        },
        onError: (Object erreur) {
          unawaited(_abonnementAudio?.cancel());
          if (mounted) setState(() => _abonnementAudio = null);
          _erreur('Micro', erreur);
        },
        onDone: () {
          if (mounted) setState(() => _abonnementAudio = null);
        },
      );
      setState(() => _abonnementAudio = abonnement);
    } catch (erreur) {
      _erreur('Micro', erreur);
    } finally {
      if (mounted) setState(() => _demandeMicro = false);
    }
  }

  Future<void> _basculerProximite() async {
    final actif = _abonnementProximite;
    if (actif != null) {
      setState(() => _abonnementProximite = null);
      await actif.cancel();
      return;
    }

    try {
      final abonnement = CanauxNatifs.proximite().listen(
        (proche) {
          if (mounted) setState(() => _proche = proche);
        },
        onError: (Object erreur) {
          unawaited(_abonnementProximite?.cancel());
          if (mounted) setState(() => _abonnementProximite = null);
          _erreur('Capteur de proximité', erreur);
        },
        onDone: () {
          if (mounted) setState(() => _abonnementProximite = null);
        },
      );
      if (!mounted) {
        await abonnement.cancel();
        return;
      }
      setState(() => _abonnementProximite = abonnement);
    } catch (erreur) {
      _erreur('Capteur de proximité', erreur);
    }
  }

  Future<void> _changerTorche(bool etat) async {
    if (_torcheEnCours) return;
    setState(() => _torcheEnCours = true);
    try {
      await CanauxNatifs.allumerTorche(etat);
      if (mounted) setState(() => _torche = etat);
    } catch (erreur) {
      _erreur('Lampe torche', erreur);
    } finally {
      if (mounted) setState(() => _torcheEnCours = false);
    }
  }

  @override
  void dispose() {
    unawaited(_abonnementLumiere?.cancel());
    unawaited(_abonnementAudio?.cancel());
    unawaited(_abonnementProximite?.cancel());
    super.dispose();
  }

  Widget _eyebrow(String text, {Color color = _muted}) => Text(
        text.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.1,
        ),
      );

  Widget _sectionTitle(String number, String title) => Row(
        children: [
          Text(
            number,
            style: const TextStyle(
              color: Color(0xFF89918A),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              color: _ink,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      );

  Widget _actionButton({
    required String label,
    required bool active,
    required VoidCallback onPressed,
    bool loading = false,
    bool inverted = false,
  }) {
    final foreground = inverted ? _ink : (active ? _ink : Colors.white);
    final background = inverted ? _lime : (active ? _lime : _ink);
    return SizedBox(
      height: 46,
      child: FilledButton.icon(
        onPressed: loading ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          disabledBackgroundColor: background.withValues(alpha: 0.65),
          disabledForegroundColor: foreground,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
        icon: loading
            ? SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: foreground,
                ),
              )
            : Icon(active ? Icons.stop_rounded : Icons.play_arrow_rounded),
        label: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _buildDevicePanel() => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _ink,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(Icons.phone_android_rounded, color: _lime),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _eyebrow('Appareil connecté', color: _lime),
                  const SizedBox(height: 5),
                  Text(
                    _infos,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      height: 1.4,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Lire les informations appareil',
              onPressed: _lireInfos,
              icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            ),
          ],
        ),
      );

  Widget _buildLightPanel() {
    final active = _abonnementLumiere != null;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _ink,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _eyebrow('Ambiance · lumière', color: _lime),
              const Spacer(),
              _LiveMark(active: active, light: true),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _lux?.toStringAsFixed(0) ?? '--',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 54,
                  height: 0.95,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'serif',
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(left: 9, bottom: 5),
                child: Text(
                  'LUX',
                  style: TextStyle(
                    color: Color(0xFFB4C7BC),
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Spacer(),
              const Icon(Icons.wb_sunny_outlined, color: _lime, size: 32),
            ],
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              minHeight: 5,
              value: ((_lux ?? 0) / 1000).clamp(0.0, 1.0),
              backgroundColor: Colors.white.withValues(alpha: 0.16),
              valueColor: const AlwaysStoppedAnimation<Color>(_lime),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  active ? 'Lecture en temps réel' : 'Capteur en veille',
                  style:
                      const TextStyle(color: Color(0xFFB4C7BC), fontSize: 12),
                ),
              ),
              _actionButton(
                label: active ? 'Arrêter' : 'Mesurer',
                active: active,
                inverted: true,
                onPressed: _basculerLumiere,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSoundPanel() {
    final active = _abonnementAudio != null;
    final progress = (((_db ?? -90) + 90) / 90).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE2E3DB)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.graphic_eq_rounded, color: Color(0xFFDB7255)),
              const SizedBox(width: 9),
              Expanded(child: _sectionTitle('02', 'Niveau sonore')),
              _LiveMark(active: active),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _db?.toStringAsFixed(1) ?? '--.-',
                style: const TextStyle(
                  color: _ink,
                  fontSize: 32,
                  height: 1,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'serif',
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(left: 7, bottom: 4),
                child:
                    Text('dBFS', style: TextStyle(color: _muted, fontSize: 12)),
              ),
              const Spacer(),
              _actionButton(
                label: active
                    ? 'Arrêter'
                    : (_demandeMicro ? 'Autorisation' : 'Écouter'),
                active: active,
                loading: _demandeMicro,
                onPressed: _basculerMicro,
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              minHeight: 5,
              value: progress,
              backgroundColor: const Color(0xFFE7E9E2),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(Color(0xFFDB7255)),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Le micro reste actif uniquement pendant la mesure.',
            style: TextStyle(color: _muted, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildProximityPanel() {
    final active = _abonnementProximite != null;
    final proche = _proche;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE4E9DD),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color:
                  proche == true ? _lime : Colors.white.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              proche == true ? Icons.near_me_rounded : Icons.radar_rounded,
              color: _ink,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionTitle('03', 'Proximité'),
                const SizedBox(height: 4),
                Text(
                  proche == null
                      ? 'En attente du capteur'
                      : (proche ? 'Objet détecté' : 'Zone dégagée'),
                  style: const TextStyle(color: _muted, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _actionButton(
            label: active ? 'Arrêter' : 'Scanner',
            active: active,
            onPressed: _basculerProximite,
          ),
        ],
      ),
    );
  }

  Widget _buildVibrationPanel() => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFE2E3DB)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.vibration_rounded, color: Color(0xFF5376C8)),
                const SizedBox(width: 9),
                _sectionTitle('04', 'Retour haptique'),
              ],
            ),
            const SizedBox(height: 7),
            const Text(
              'Choisissez un motif à envoyer au téléphone.',
              style: TextStyle(color: _muted, fontSize: 12),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final motif in ['court', 'long', 'sos', 'disco'])
                  OutlinedButton(
                    onPressed: () => _vibrer(motif),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _ink,
                      side: const BorderSide(color: Color(0xFFD9DDD4)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 15, vertical: 11),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6)),
                    ),
                    child: Text(motif.toUpperCase(),
                        style: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w800)),
                  ),
              ],
            ),
          ],
        ),
      );

  Widget _buildTorchPanel() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: _torche ? const Color(0xFFFFE6A3) : const Color(0xFFFAE9DD),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(
              _torche
                  ? Icons.flashlight_on_rounded
                  : Icons.flashlight_off_rounded,
              color: const Color(0xFFB85D3D),
              size: 25,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle('05', 'Lampe torche'),
                  Text(
                    _torche ? 'Flash allumé' : 'Flash éteint',
                    style: const TextStyle(color: _muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            if (_torcheEnCours)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              Switch.adaptive(
                value: _torche,
                onChanged: _changerTorche,
                activeTrackColor: _ink,
              ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: _lime,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child:
                      const Icon(Icons.sensors_rounded, color: _ink, size: 21),
                ),
                const SizedBox(width: 10),
                _eyebrow('Field notes / 03', color: _ink),
                const Spacer(),
                _LiveMark(active: _mesureActive),
              ],
            ),
            const SizedBox(height: 25),
            const Text(
              'Atelier de\ncapteurs.',
              style: TextStyle(
                color: _ink,
                fontSize: 38,
                height: 0.98,
                fontWeight: FontWeight.w600,
                fontFamily: 'serif',
              ),
            ),
            const SizedBox(height: 9),
            const Text(
              'Les signaux de votre téléphone, en direct.',
              style: TextStyle(color: _muted, fontSize: 13),
            ),
            const SizedBox(height: 22),
            _buildDevicePanel(),
            const SizedBox(height: 25),
            _sectionTitle('01', 'Lumière ambiante'),
            const SizedBox(height: 10),
            _buildLightPanel(),
            const SizedBox(height: 23),
            _buildSoundPanel(),
            const SizedBox(height: 12),
            _buildProximityPanel(),
            const SizedBox(height: 23),
            _buildVibrationPanel(),
            const SizedBox(height: 12),
            _buildTorchPanel(),
            const SizedBox(height: 20),
            Center(
              child: _eyebrow('Canaux natifs · Flutter × Android'),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveMark extends StatelessWidget {
  const _LiveMark({required this.active, this.light = false});

  final bool active;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final color = active ? const Color(0xFF38A675) : const Color(0xFF9AA39B);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: active ? (light ? _lime : color) : color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          active ? 'ACTIF' : 'VEILLE',
          style: TextStyle(
            color: light ? const Color(0xFFB4C7BC) : _muted,
            fontSize: 9,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
