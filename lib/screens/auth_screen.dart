import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_button.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;
  bool _busy = false;
  bool _hidden = true;
  String? _error;
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _username.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    final user = context.read<UserProvider>();
    final error = _isLogin
        ? await user.login(_email.text, _password.text)
        : await user.register(_username.text, _email.text, _password.text);
    if (mounted) {
      setState(() {
        _busy = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.read<UserProvider>();
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppTheme.darkBg, Color(0xFF001A10)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteractionIfError,
                  child: Column(
                    children: [
                      const Icon(Icons.code, size: 62, color: AppTheme.primary),
                      const Text(
                        'CodeLibrary',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _isLogin
                            ? 'Votre bibliothèque de code'
                            : 'Créer un compte sur cet appareil',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 32),
                      if (user.canSignIn) ...[
                        if (!_isLogin) ...[
                          TextFormField(
                            key: const ValueKey('username'),
                            controller: _username,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Nom d’utilisateur',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            validator: (v) => v == null || v.trim().isEmpty
                                ? 'Indiquez votre nom'
                                : null,
                          ),
                          const SizedBox(height: 14),
                        ],
                        TextFormField(
                          key: const ValueKey('email'),
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autocorrect: false,
                          decoration: const InputDecoration(
                            labelText: 'Adresse e-mail',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                          validator: (v) => UserProvider.validEmail(v ?? '')
                              ? null
                              : 'Adresse e-mail invalide',
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          key: const ValueKey('password'),
                          controller: _password,
                          obscureText: _hidden,
                          autocorrect: false,
                          enableSuggestions: false,
                          onFieldSubmitted: (_) => _submit(),
                          decoration: InputDecoration(
                            labelText: 'Mot de passe',
                            helperText: _isLogin
                                ? null
                                : '8 caractères minimum',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              tooltip: _hidden
                                  ? 'Afficher le mot de passe'
                                  : 'Masquer le mot de passe',
                              icon: Icon(
                                _hidden
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () =>
                                  setState(() => _hidden = !_hidden),
                            ),
                          ),
                          validator: (v) => (v ?? '').trim().length < 8
                              ? 'Utilisez au moins 8 caractères'
                              : null,
                        ),
                        if (_error != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Text(
                              _error!,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ),
                        const SizedBox(height: 20),
                        if (_busy)
                          const CircularProgressIndicator()
                        else
                          GradientButton(
                            label: _isLogin
                                ? 'Se connecter'
                                : 'Créer mon compte',
                            icon: _isLogin ? Icons.login : Icons.person_add,
                            onPressed: _submit,
                          ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: _busy
                              ? null
                              : () {
                                  _formKey.currentState!.reset();
                                  _password.clear();
                                  setState(() {
                                    _isLogin = !_isLogin;
                                    _error = null;
                                    _hidden = true;
                                  });
                                },
                          child: Text(
                            _isLogin
                                ? 'Créer un compte local'
                                : 'Déjà inscrit ? Se connecter',
                          ),
                        ),
                      ] else
                        const Text(
                          'Le stockage local est indisponible. Vous pouvez essayer la bibliothèque en mode invité.',
                        ),
                      const Divider(height: 30),
                      OutlinedButton.icon(
                        onPressed: _busy ? null : user.startGuest,
                        icon: const Icon(Icons.person_outline),
                        label: const Text('Continuer en invité'),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'En mode invité, les modifications sont temporaires.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
