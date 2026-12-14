import 'dart:async';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:provider/provider.dart';
import 'package:wm_ui/wm_ui.dart';
import 'app/app_state.dart';
import 'core/models.dart';
import 'core/tokens.dart';
import 'core/validators.dart';
import 'features/identity/domain/liveness_sequence.dart';
import 'features/identity/data/encrypted_document_vault.dart';
import 'features/identity/presentation/document_camera_screen.dart';
import 'features/identity/presentation/liveness_camera_preview.dart';
import 'features/wallet/domain/wallet_attempt_policy.dart';

export 'app/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(ChangeNotifierProvider(
      create: (_) => AppState()..init(), child: const WiremitApp()));
}

class WiremitApp extends StatelessWidget {
  const WiremitApp({super.key});
  @override
  Widget build(BuildContext context) => Consumer<AppState>(
      builder: (context, s, _) => MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Wiremit',
          theme: WmTokens.theme(Brightness.light),
          darkTheme: WmTokens.theme(Brightness.dark),
          themeMode: s.useSystemTheme
              ? ThemeMode.system
              : (s.darkOverride ? ThemeMode.dark : ThemeMode.light),
          home: const HomeShell()));
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(
          onOpenCard: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const CardDetailsScreen())),
          onVerify: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const DocumentScreen()))),
      const ActivityScreen(),
      const SettingsScreen()
    ];
    return Scaffold(
        body: SafeArea(child: IndexedStack(index: tab, children: pages)),
        bottomNavigationBar: NavigationBar(
            selectedIndex: tab,
            onDestinationSelected: (v) => setState(() => tab = v),
            destinations: const [
              NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Home'),
              NavigationDestination(
                  icon: Icon(Icons.receipt_long_outlined),
                  selectedIcon: Icon(Icons.receipt_long),
                  label: 'Activity'),
              NavigationDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings),
                  label: 'Settings')
            ]));
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen(
      {super.key, required this.onOpenCard, required this.onVerify});
  final VoidCallback onOpenCard, onVerify;
  @override
  Widget build(BuildContext context) => Consumer<AppState>(
      builder: (context, s, _) => RefreshIndicator(
          onRefresh: s.refresh,
          child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
              children: [
                Row(children: [
                  CircleAvatar(
                      backgroundColor:
                          Theme.of(context).colorScheme.primaryContainer,
                      child: const Text('RM')),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text('Good day,',
                            style: Theme.of(context).textTheme.bodyMedium),
                        Text(s.data?.name ?? 'Rudo',
                            style: Theme.of(context).textTheme.titleLarge)
                      ])),
                  IconButton(
                      tooltip: 'Settings',
                      onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const SettingsScreen())),
                      icon: const Icon(Icons.tune))
                ]),
                const SizedBox(height: 24),
                if (s.loading) ...[
                  const _Skeleton(height: 150),
                  const SizedBox(height: 16),
                  const _Skeleton(height: 100),
                  const SizedBox(height: 16),
                  const _Skeleton(height: 170)
                ] else if (s.error != null) ...[
                  _ErrorPanel(message: s.error!, retry: s.refresh)
                ] else if (s.data != null) ...[
                  Card(
                      child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [
                                  const Expanded(
                                      child: Text('Available balance')),
                                  IconButton(
                                      tooltip: s.hideBalance
                                          ? 'Show balance'
                                          : 'Hide balance',
                                      onPressed: () =>
                                          s.setHide(!s.hideBalance),
                                      icon: Icon(s.hideBalance
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined))
                                ]),
                                WmAmount(WmValidators.money(s.data!.balance),
                                    obscured: s.hideBalance),
                                const SizedBox(height: 8),
                                Text('Your money, ready when you need it',
                                    style:
                                        Theme.of(context).textTheme.bodySmall)
                              ]))),
                  const SizedBox(height: 16),
                  if (s.data!.identityStatus != 'Verified')
                    Card(
                        child: ListTile(
                            leading: const CircleAvatar(
                                child: Icon(Icons.verified_user_outlined)),
                            title: const Text('Verify your identity'),
                            subtitle: Text('Status: ${s.data!.identityStatus}'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: onVerify)),
                  const SizedBox(height: 16),
                  Row(children: [
                    Expanded(
                        child: Text('Your card',
                            style: Theme.of(context).textTheme.titleMedium)),
                    TextButton(
                        onPressed: onOpenCard, child: const Text('Manage'))
                  ]),
                  Card(
                      child: ListTile(
                          leading: Container(
                              width: 48,
                              height: 34,
                              decoration: BoxDecoration(
                                  color: const Color(0xFF202622),
                                  borderRadius: BorderRadius.circular(6)),
                              child: const Icon(Icons.credit_card,
                                  color: Colors.white)),
                          title: const Text('Wiremit Visa'),
                          subtitle: Text(
                              '••••  ${s.data!.last4}  ·  ${s.data!.expiry}'),
                          trailing: WmStatusChip(s.data!.walletStatus),
                          onTap: onOpenCard)),
                  const SizedBox(height: 22),
                  Row(children: [
                    Expanded(
                        child: Text('Recent activity',
                            style: Theme.of(context).textTheme.titleMedium)),
                    TextButton(
                        onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const ActivityScreen())),
                        child: const Text('See all'))
                  ]),
                  ...s.data!.activity.take(5).map((a) => ActivityRow(item: a))
                ]
              ])));
}

class _Skeleton extends StatelessWidget {
  const _Skeleton({required this.height});
  final double height;
  @override
  Widget build(BuildContext context) => Container(
      height: height,
      decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12)));
}

class _ErrorPanel extends StatelessWidget {
  const _ErrorPanel({required this.message, required this.retry});
  final String message;
  final VoidCallback retry;
  @override
  Widget build(BuildContext context) => Card(
      child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            const Icon(Icons.cloud_off_outlined, size: 40),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            WmPrimaryButton(label: 'Try again', onPressed: retry)
          ])));
}

class ActivityRow extends StatelessWidget {
  const ActivityRow({super.key, required this.item});
  final ActivityItem item;
  @override
  Widget build(BuildContext context) => ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
          child: Icon(item.description.contains('School')
              ? Icons.school_outlined
              : Icons.swap_horiz)),
      title: Text(item.description),
      subtitle: Text('${item.name} · ${item.date}'),
      trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('-${WmValidators.money(item.amount)}',
                style: const TextStyle(fontWeight: FontWeight.w600)),
            WmStatusChip(item.status)
          ]));
}

class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});
  @override
  Widget build(BuildContext context) => Consumer<AppState>(
      builder: (context, s, _) => Scaffold(
          appBar: AppBar(title: const Text('Activity')),
          body: s.loading
              ? const Center(child: CircularProgressIndicator())
              : s.data == null
                  ? Center(child: Text(s.error ?? 'No activity'))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: s.data!.activity.length,
                      itemBuilder: (c, i) =>
                          ActivityRow(item: s.data!.activity[i]))));
}

class CardDetailsScreen extends StatefulWidget {
  const CardDetailsScreen({super.key});
  @override
  State<CardDetailsScreen> createState() => _CardDetailsScreenState();
}

class _CardDetailsScreenState extends State<CardDetailsScreen>
    with WidgetsBindingObserver {
  bool reveal = false;
  bool contactless = true, online = true;
  Timer? timer;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && reveal) {
      timer?.cancel();
      setState(() => reveal = false);
    }
  }

  Future<void> revealCard() async {
    try {
      final auth = LocalAuthentication();
      final ok = await auth.authenticate(
          localizedReason: 'Authenticate to view your card details',
          options: const AuthenticationOptions(biometricOnly: false));
      if (ok) {
        setState(() => reveal = true);
        timer?.cancel();
        timer = Timer(const Duration(seconds: 30), () {
          if (mounted) setState(() => reveal = false);
        });
      }
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Device authentication is unavailable.')));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Consumer<AppState>(
        builder: (context, s, _) => Scaffold(
          appBar: AppBar(title: const Text('Your card')),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                height: 205,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: const Color(0xFF18221C),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('wiremit',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18)),
                    const Spacer(),
                    Text('••••  ••••  ••••  ${s.data?.last4 ?? '4417'}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            letterSpacing: 1.5)),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        const Expanded(
                            child: Text('RUDO MOYO',
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 12))),
                        Text('VALID THRU  ${s.data?.expiry ?? '08/29'}',
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed:
                    reveal ? () => setState(() => reveal = false) : revealCard,
                icon: Icon(reveal ? Icons.visibility_off : Icons.visibility),
                label: Text(
                    reveal ? 'Hide details' : 'Show details (authenticate)'),
              ),
              if (reveal)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                      'Only the sample card details supplied for this practical are available. A full card number was not provided, so none is fabricated.'),
                ),
              const SizedBox(height: 22),
              Text('Card controls',
                  style: Theme.of(context).textTheme.titleMedium),
              SwitchListTile(
                value: contactless,
                onChanged: (v) => setState(() => contactless = v),
                title: const Text('Contactless payments'),
              ),
              SwitchListTile(
                value: online,
                onChanged: (v) => setState(() => online = v),
                title: const Text('Online payments'),
              ),
              const SizedBox(height: 18),
              if (s.data?.walletStatus != 'In wallet')
                WmWalletButton(
                  label: Theme.of(context).platform == TargetPlatform.iOS
                      ? 'Add to Apple Wallet'
                      : 'Add to Google Wallet',
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const WalletScreen())),
                )
              else
                WmStatusChip(s.data!.walletStatus),
            ],
          ),
        ),
      );
}

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});
  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  final code = TextEditingController();
  bool accepted = false, busy = false;
  final WalletAttemptPolicy attemptPolicy = WalletAttemptPolicy();
  int seconds = 30;
  Timer? timer;
  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (seconds > 0)
        setState(() => seconds--);
      else
        t.cancel();
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    code.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (context.read<AppState>().failCardEligibility) {
      Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (_) => const WalletFailedScreen(
                  reason:
                      'This card is not eligible for digital wallet provisioning. Contact your card issuer for assistance.')));
      return;
    }
    if (!accepted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please accept the digital wallet terms.')));
      return;
    }
    if (!attemptPolicy.verify(code.text)) {
      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(code.text == '000000'
                ? 'That code is invalid.'
                : 'Enter a valid six-digit code.')));
        if (attemptPolicy.isLocked)
          Navigator.pushReplacement(context,
              MaterialPageRoute(builder: (_) => const WalletFailedScreen()));
      }
      return;
    }
    setState(() => busy = true);
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    context.read<AppState>().walletAdded();
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const WalletAddedScreen()));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Add to wallet')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('Confirm it’s you',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text('We sent a one-time code to your registered contact.'),
            const SizedBox(height: 20),
            const Card(
              child: ListTile(
                leading: Icon(Icons.credit_card),
                title: Text('Wiremit Visa •••• 4417'),
                subtitle: Text('Rudo Moyo · Expires 08/29'),
              ),
            ),
            const SizedBox(height: 22),
            const Text('6-digit verification code'),
            const SizedBox(height: 8),
            TextField(
              controller: code,
              keyboardType: TextInputType.number,
              maxLength: 6,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              decoration:
                  const InputDecoration(hintText: '000000', counterText: ''),
            ),
            TextButton(
              onPressed: seconds == 0
                  ? () {
                      setState(() => seconds = 30);
                      timer?.cancel();
                      timer = Timer.periodic(const Duration(seconds: 1), (t) {
                        if (!mounted) {
                          t.cancel();
                          return;
                        }
                        if (seconds > 0) {
                          setState(() => seconds--);
                        } else {
                          t.cancel();
                        }
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('A new demo code is ready.')),
                      );
                    }
                  : null,
              child: Text(
                  seconds == 0 ? 'Resend code' : 'Resend code in ${seconds}s'),
            ),
            CheckboxListTile(
              value: accepted,
              onChanged: (v) => setState(() => accepted = v ?? false),
              contentPadding: EdgeInsets.zero,
              title: const Text(
                  'I agree to the digital wallet terms and conditions.'),
            ),
            const SizedBox(height: 20),
            WmPrimaryButton(
                label: busy ? 'Adding card…' : 'Verify and add card',
                onPressed: busy ? null : submit),
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel')),
          ],
        ),
      );
}

class WalletAddedScreen extends StatelessWidget {
  const WalletAddedScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircleAvatar(
                  radius: 38,
                  backgroundColor: Color(0x2216834A),
                  child:
                      Icon(Icons.check_circle, color: WmTokens.green, size: 48),
                ),
                const SizedBox(height: 24),
                Text('Card added',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                const Text(
                    'Your Wiremit Visa is ready to use in your digital wallet.',
                    textAlign: TextAlign.center),
                const SizedBox(height: 28),
                WmPrimaryButton(
                  label: 'Back to dashboard',
                  onPressed: () =>
                      Navigator.popUntil(context, (r) => r.isFirst),
                ),
              ],
            ),
          ),
        ),
      );
}

class WalletFailedScreen extends StatelessWidget {
  const WalletFailedScreen({
    super.key,
    this.reason =
        'We could not verify that code. For your security, this attempt has been stopped.',
  });
  final String reason;
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline,
                    size: 52, color: WmTokens.error),
                const SizedBox(height: 20),
                Text('Couldn’t add your card',
                    style: Theme.of(context).textTheme.titleLarge),
                Text(reason, textAlign: TextAlign.center),
                const SizedBox(height: 24),
                WmPrimaryButton(
                    label: 'Try again',
                    onPressed: () => Navigator.pop(context)),
                TextButton(
                  onPressed: () =>
                      Navigator.popUntil(context, (r) => r.isFirst),
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ),
        ),
      );
}

class DocumentScreen extends StatefulWidget {
  const DocumentScreen({super.key});
  @override
  State<DocumentScreen> createState() => _DocumentScreenState();
}

class _DocumentScreenState extends State<DocumentScreen> {
  final EncryptedDocumentVault vault = const EncryptedDocumentVault();
  String type = 'Passport';
  String? filename;
  int? bytes;
  String? encryptedPath;
  bool saving = false;

  Future<void> _saveDocument(Uint8List data, String name) async {
    if (!WmValidators.supportedDocument(name, data.length)) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Choose a JPG, PNG or PDF up to 5 MB.')));
      return;
    }
    setState(() => saving = true);
    try {
      final path = await vault.store(data);
      if (!mounted) return;
      // Remove the previous encrypted copy only after the replacement succeeds.
      final previous = encryptedPath;
      encryptedPath = path;
      if (previous != null && previous != path) await vault.delete(previous);
      setState(() {
        filename = name;
        bytes = data.length;
      });
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text(
                'Could not protect this document on the device. Please try again.')));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> pick() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'pdf'],
      withData: true,
    );
    if (result == null) return;
    final file = result.files.single;
    final data = file.bytes;
    if (data == null) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text(
                'The selected file could not be read. Please choose it again.')));
      return;
    }
    await _saveDocument(data, file.name);
  }

  Future<void> capture() async {
    final data = await Navigator.push<Uint8List>(context,
        MaterialPageRoute(builder: (_) => const DocumentCameraScreen()));
    if (data != null) await _saveDocument(data, 'camera_capture.jpg');
  }

  @override
  void dispose() {
    // The encrypted file is removed on submission or explicit abandonment.
    // The OS app-support directory is private to this application sandbox.
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => WillPopScope(
      onWillPop: () async {
        await vault.delete(encryptedPath);
        return true;
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Verify identity')),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          const WmStepIndicator(current: 1, total: 3),
          const SizedBox(height: 20),
          Text('Verify your identity',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 6),
          const Text('Step 1 of 3 · Document'),
          const SizedBox(height: 22),
          const Text('Choose document type'),
          const SizedBox(height: 8),
          Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ['Passport', 'National ID', 'Licence']
                  .map((value) => ChoiceChip(
                        label: Text(value),
                        selected: type == value,
                        onSelected: (_) => setState(() => type = value),
                      ))
                  .toList()),
          const SizedBox(height: 20),
          WmCameraFrame(
              label: 'Document capture preview',
              child: SizedBox(
                  height: 170,
                  child: Center(
                      child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                          filename == null
                              ? Icons.document_scanner_outlined
                              : Icons.lock_outline,
                          size: 42),
                      const SizedBox(height: 8),
                      Text(filename ??
                          'Your document is protected on this device'),
                      if (filename != null)
                        const Text('Encrypted at rest · local demo only'),
                    ],
                  )))),
          const SizedBox(height: 12),
          const Text(
              'Capture tips: use even lighting, keep all four corners visible, avoid glare and place the document on a flat surface.'),
          const SizedBox(height: 12),
          OutlinedButton.icon(
              onPressed: saving ? null : capture,
              icon: const Icon(Icons.camera_alt_outlined),
              label: const Text('Capture with camera')),
          OutlinedButton.icon(
              onPressed: saving ? null : pick,
              icon: const Icon(Icons.upload_file),
              label: Text(filename == null
                  ? 'Upload JPG, PNG or PDF'
                  : 'Choose another document')),
          if (saving) const LinearProgressIndicator(),
          if (filename != null)
            ListTile(
                leading: const Icon(Icons.lock, color: WmTokens.success),
                title: Text(filename!),
                subtitle: Text(
                    '${((bytes ?? 0) / 1024).toStringAsFixed(0)} KB · encrypted')),
          const SizedBox(height: 16),
          WmPrimaryButton(
              label: 'Continue to selfie check',
              onPressed: filename == null || saving
                  ? null
                  : () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => LivenessScreen(
                              vault: vault,
                              encryptedPath: encryptedPath,
                              documentType: type,
                              documentName: filename!)))),
          TextButton(
              onPressed: () async {
                await vault.delete(encryptedPath);
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Cancel verification and delete document')),
        ]),
      ));
}

class LivenessScreen extends StatefulWidget {
  const LivenessScreen(
      {super.key,
      this.vault = const EncryptedDocumentVault(),
      this.encryptedPath,
      this.documentType = 'Passport',
      this.documentName = 'Selected document'});
  final EncryptedDocumentVault vault;
  final String? encryptedPath;
  final String documentType;
  final String documentName;
  @override
  State<LivenessScreen> createState() => _LivenessScreenState();
}

class _LivenessScreenState extends State<LivenessScreen> {
  late LivenessSequence sequence;
  bool running = false;
  Timer? timer;
  int remaining = 90;

  @override
  void initState() {
    super.initState();
    sequence = LivenessSequence();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void start() {
    setState(() => running = true);
    timer = Timer.periodic(const Duration(seconds: 1), (value) {
      if (!mounted) return value.cancel();
      if (remaining <= 1) {
        value.cancel();
        setState(() {
          remaining = 0;
          sequence.timeout();
        });
      } else {
        setState(() => remaining--);
      }
    });
  }

  void completeStep() {
    sequence.completeCurrent(
        forceFailure: context.read<AppState>().failLiveness);
    if (sequence.failed) {
      timer?.cancel();
      setState(() {});
      return;
    }
    HapticFeedback.mediumImpact();
    if (sequence.isComplete) {
      timer?.cancel();
      Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => ReviewScreen(
                  vault: widget.vault,
                  encryptedPath: widget.encryptedPath,
                  documentType: widget.documentType,
                  documentName: widget.documentName)));
    } else {
      setState(() {});
    }
  }

  void retry() {
    timer?.cancel();
    setState(() {
      sequence.retry();
      remaining = 90;
      running = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final failed = sequence.failed || sequence.timedOut;
    return Scaffold(
      appBar: AppBar(title: const Text('Selfie check')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const WmStepIndicator(current: 2, total: 3),
            const SizedBox(height: 24),
            Text(failed ? 'Liveness check failed' : 'Let’s make sure it’s you',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              failed
                  ? (sequence.timedOut
                      ? 'The check timed out. Try again in steady lighting.'
                      : 'We could not complete this check. Try again in brighter, even lighting.')
                  : 'Follow each prompt at your own pace. ${running ? '$remaining seconds remaining' : ''}',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Center(
                child: const LivenessCameraPreview(),
              ),
            ),
            if (!running && !failed)
              WmPrimaryButton(label: 'Start face check', onPressed: start),
            if (running && !failed) ...[
              Text(
                  'Check ${sequence.completed + 1} of ${sequence.orderedPrompts.length}',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Semantics(
                liveRegion: true,
                label: sequence.currentPrompt,
                child: Text(sequence.currentPrompt ?? '',
                    style: Theme.of(context).textTheme.titleLarge),
              ),
              const SizedBox(height: 16),
              WmPrimaryButton(
                  label: 'I’ve completed this', onPressed: completeStep),
            ],
            if (failed) ...[
              WmPrimaryButton(label: 'Try again', onPressed: retry),
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Back')),
            ],
          ],
        ),
      ),
    );
  }
}

class ReviewScreen extends StatelessWidget {
  const ReviewScreen(
      {super.key,
      this.vault = const EncryptedDocumentVault(),
      this.encryptedPath,
      this.documentType = 'Passport',
      this.documentName = 'Selected document'});
  final EncryptedDocumentVault vault;
  final String? encryptedPath;
  final String documentType;
  final String documentName;

  Future<void> _submit(BuildContext context) async {
    context.read<AppState>().identitySubmitted();
    await vault.delete(encryptedPath);
    if (context.mounted)
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const SubmittedScreen()));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Review and submit')),
        body: Padding(
            padding: const EdgeInsets.all(20),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const WmStepIndicator(current: 3, total: 3),
              const SizedBox(height: 24),
              Text('Check your details',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 18),
              Card(
                  child: ListTile(
                      leading: const Icon(Icons.description_outlined),
                      title: Text(documentType),
                      subtitle: Text(documentName),
                      trailing: const WmStatusChip('Ready'))),
              const Card(
                  child: ListTile(
                      leading: Icon(Icons.face_outlined),
                      title: Text('Liveness check'),
                      subtitle: Text('Guided mock checks completed'),
                      trailing: WmStatusChip('Ready'))),
              const Spacer(),
              const Text(
                  'This practical uses local mock verification. The document is encrypted on this device and deleted when submitted. No identity data is sent to a server.'),
              const SizedBox(height: 14),
              WmPrimaryButton(
                  label: 'Submit for review',
                  onPressed: () => _submit(context)),
              TextButton(
                  onPressed: () async {
                    await vault.delete(encryptedPath);
                    if (context.mounted)
                      Navigator.popUntil(context, (route) => route.isFirst);
                  },
                  child: const Text('Abandon and delete document')),
            ])),
      );
}

class SubmittedScreen extends StatelessWidget {
  const SubmittedScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.verified_outlined,
                    color: WmTokens.green, size: 58),
                const SizedBox(height: 20),
                Text('You’re all set',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                const Text(
                    'Your identity documents have been submitted for review.',
                    textAlign: TextAlign.center),
                const SizedBox(height: 24),
                WmPrimaryButton(
                  label: 'Back to dashboard',
                  onPressed: () =>
                      Navigator.popUntil(context, (r) => r.isFirst),
                ),
              ],
            ),
          ),
        ),
      );
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) => Consumer<AppState>(
        builder: (context, s, _) => Scaffold(
          appBar: AppBar(title: const Text('Settings')),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text('Appearance',
                  style: Theme.of(context).textTheme.titleMedium),
              SwitchListTile(
                title: const Text('Use device theme'),
                value: s.useSystemTheme,
                onChanged: (v) => s.setTheme(v, s.darkOverride),
              ),
              if (!s.useSystemTheme)
                SwitchListTile(
                  title: const Text('Dark mode'),
                  value: s.darkOverride,
                  onChanged: (v) => s.setTheme(false, v),
                ),
              const Divider(),
              Text('Developer options',
                  style: Theme.of(context).textTheme.titleMedium),
              SwitchListTile(
                title: const Text('Simulate dashboard failure'),
                subtitle: const Text('Shows the repository error state'),
                value: s.failDashboard,
                onChanged: (v) {
                  s.failDashboard = v;
                  s.refresh();
                },
              ),
              SwitchListTile(
                title: const Text('Simulate liveness failure'),
                subtitle: const Text('Fails the next guided face check'),
                value: s.failLiveness,
                onChanged: s.setLivenessFailure,
              ),
              SwitchListTile(
                title: const Text('Simulate card ineligible'),
                subtitle: const Text(
                    'Routes wallet provisioning to the ineligible failure state'),
                value: s.failCardEligibility,
                onChanged: s.setCardEligibilityFailure,
              ),
              ListTile(
                title: const Text('Component gallery'),
                leading: const Icon(Icons.widgets_outlined),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const GalleryScreen())),
              ),
              const Divider(),
              const ListTile(
                title: Text('Wiremit demo'),
                subtitle: Text(
                    'Mock experience · No live payments or backend connection'),
              ),
            ],
          ),
        ),
      );
}

class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Component gallery')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('Buttons', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            WmPrimaryButton(label: 'Primary action', onPressed: () {}),
            const SizedBox(height: 8),
            OutlinedButton(
                onPressed: () {}, child: const Text('Secondary action')),
            const SizedBox(height: 8),
            WmWalletButton(label: 'Add to Google Wallet', onPressed: () {}),
            const Divider(height: 32),
            Text('Amounts and status',
                style: Theme.of(context).textTheme.titleMedium),
            const WmAmount('USD 1,240.50'),
            const Wrap(spacing: 8, runSpacing: 8, children: [
              WmStatusChip('Paid'),
              WmStatusChip('Pending'),
              WmStatusChip('Failed'),
              WmStatusChip('Cancelled'),
            ]),
            const Divider(height: 32),
            Text('Cards and rows',
                style: Theme.of(context).textTheme.titleMedium),
            const WmCardTile(
                title: 'Wiremit Visa',
                subtitle: '•••• 4417 · 08/29',
                status: 'Active'),
            const WmListRow(
                title: 'School fees',
                subtitle: 'Rudo Moyo · 12 Dec 2026',
                trailing: Text('USD 45.00')),
            const Divider(height: 32),
            Text('Inputs and navigation',
                style: Theme.of(context).textTheme.titleMedium),
            WmSegmentedControl(
                values: const ['All', 'Sent', 'Received'],
                selected: 'All',
                onChanged: (_) {}),
            const SizedBox(height: 12),
            WmCodeInput(controller: TextEditingController(text: '123456')),
            const SizedBox(height: 12),
            const WmStepIndicator(current: 2, total: 3),
            const SizedBox(height: 20),
            const WmCameraFrame(label: 'Document camera frame example'),
          ],
        ),
      );
}
