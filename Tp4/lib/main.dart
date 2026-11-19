import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'native/canaux.dart';

const _navy = Color(0xFF101827);
const _panel = Color(0xFF192437);
const _cyan = Color(0xFF56D8E8);
const _mint = Color(0xFF72E0B3);
const _muted = Color(0xFF9AA8BC);

void main() => runApp(const PulseGuardApp());

class PulseGuardApp extends StatelessWidget {
  const PulseGuardApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: _navy,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _cyan,
        brightness: Brightness.dark,
        surface: _panel,
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: _cyan,
        inactiveTrackColor: Color(0xFF314158),
        thumbColor: _cyan,
      ),
    ),
    home: const PageAlertes(),
  );
}

class PageAlertes extends StatefulWidget {
  const PageAlertes({super.key});
  @override
  State<PageAlertes> createState() => _PageAlertesState();
}

class _PageAlertesState extends State<PageAlertes> with WidgetsBindingObserver {
  String _derniereAction = 'Aucune interaction enregistrée';
  double _seuilBatterie = 20;
  double _seuilTemp = 40;
  bool _surveillance = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _synchroniserSurveillance();
    CanauxNatifs.ecouterActions(_traiterAction);
    CanauxNatifs.actionInitiale().then((a) {
      if (a != null) _traiterAction(a);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _synchroniserSurveillance();
  }

  Future<void> _synchroniserSurveillance() async {
    final actif = await CanauxNatifs.surveillanceActive();
    if (mounted) setState(() => _surveillance = actif);
  }

  Future<void> _basculerSurveillance(bool actif) async {
    if (actif) {
      await CanauxNatifs.demarrerSurveillance(_seuilTemp);
    } else {
      await CanauxNatifs.arreterSurveillance();
    }
    setState(() => _surveillance = actif);
  }

  void _traiterAction(Map<String, dynamic> a) => setState(
    () => _derniereAction = '${a['action']} · ${a['titre']} (id ${a['id']})',
  );
  void _message(String texte) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(texte),
      behavior: SnackBarBehavior.floating,
      backgroundColor: _panel,
    ),
  );
  Future<void> _autoriser() async {
    final ok = await CanauxNatifs.demanderPermissionNotif();
    _message(ok ? 'Notifications autorisées' : 'Notifications refusées');
  }

  Future<void> _envoyerAlerte() async {
    try {
      final id = await CanauxNatifs.notifier(
        'Patient critique',
        'Fréquence cardiaque : 142 bpm',
      );
      _message('Alerte envoyée (id $id)');
    } on PlatformException catch (e) {
      _message('Erreur ${e.code} : ${e.message}');
    }
  }

  Widget _section({
    required String eyebrow,
    required String title,
    required IconData icon,
    required Widget child,
  }) => Container(
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: _panel,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: Colors.white.withAlpha(12)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: _cyan, size: 20),
            const SizedBox(width: 10),
            Text(
              eyebrow.toUpperCase(),
              style: const TextStyle(
                color: _cyan,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Text(
          title,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 14),
        child,
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PULSEGUARD',
                    style: const TextStyle(
                      color: _cyan,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Centre de contrôle',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _panel,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.shield_outlined, color: _mint),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1C5366), Color(0xFF1A2D4A)],
              ),
              borderRadius: BorderRadius.circular(26),
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: _mint.withAlpha(24),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.favorite, color: _mint),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Système opérationnel',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _surveillance
                            ? 'Surveillance active en continu'
                            : 'En attente de surveillance',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          _section(
            eyebrow: 'Alertes',
            title: 'Notification instantanée',
            icon: Icons.notifications_none_rounded,
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                OutlinedButton.icon(
                  onPressed: _autoriser,
                  icon: const Icon(Icons.lock_open, size: 17),
                  label: const Text('Autoriser'),
                ),
                FilledButton.icon(
                  onPressed: _envoyerAlerte,
                  icon: const Icon(Icons.bolt, size: 17),
                  label: const Text('Envoyer une alerte'),
                ),
              ],
            ),
          ),
          _section(
            eyebrow: 'Activité récente',
            title: 'Dernière action reçue',
            icon: Icons.history_rounded,
            child: Text(
              _derniereAction,
              style: const TextStyle(color: _muted, height: 1.4),
            ),
          ),
          _section(
            eyebrow: 'Planification',
            title: 'Seuil de batterie',
            icon: Icons.battery_5_bar_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Alerter sous ${_seuilBatterie.round()} %',
                  style: const TextStyle(color: _muted),
                ),
                Slider(
                  value: _seuilBatterie,
                  min: 5,
                  max: 100,
                  divisions: 19,
                  label: '${_seuilBatterie.round()} %',
                  onChanged: (v) => setState(() => _seuilBatterie = v),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    FilledButton(
                      onPressed: () async {
                        await CanauxNatifs.planifier(_seuilBatterie.round());
                        _message('Vérification planifiée toutes les 15 min');
                      },
                      child: const Text('Planifier'),
                    ),
                    TextButton(
                      onPressed: () async {
                        await CanauxNatifs.annulerPlanification();
                        _message('Planification annulée');
                      },
                      child: const Text('Annuler'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          _section(
            eyebrow: 'Protection continue',
            title: 'Surveillance thermique',
            icon: Icons.thermostat_rounded,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Alerter à ${_seuilTemp.round()} °C',
                      style: const TextStyle(color: _muted),
                    ),
                    Switch(
                      value: _surveillance,
                      onChanged: _basculerSurveillance,
                    ),
                  ],
                ),
                Slider(
                  value: _seuilTemp,
                  min: 20,
                  max: 50,
                  divisions: 30,
                  label: '${_seuilTemp.round()} °C',
                  onChanged: (v) => setState(() => _seuilTemp = v),
                  onChangeEnd: (v) {
                    if (_surveillance) CanauxNatifs.demarrerSurveillance(v);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
