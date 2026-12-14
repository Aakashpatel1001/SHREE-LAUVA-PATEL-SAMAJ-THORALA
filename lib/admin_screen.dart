import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'app_state.dart';
import 'community_data.dart';
import 'ui_components.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key, this.firebaseIssue});

  final String? firebaseIssue;

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final _phoneController = TextEditingController();
  final _codeController = TextEditingController();
  String? _verificationId;
  String? _error;
  bool _busy = false;
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    if (communityRepository.isConfigured) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) _checkExistingAdmin(user);
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _checkExistingAdmin(User user) async {
    try {
      await communityRepository.verifyAdmin(user.uid);
      if (mounted) setState(() => _isAdmin = true);
    } on AdminAccessException {
      await FirebaseAuth.instance.signOut();
      if (mounted) {
        setState(() => _error = tr(
              'આ મોબાઇલ નંબરને સમિતિ પ્રવેશની પરવાનગી નથી.',
              'This mobile number is not authorized for committee access.',
            ));
      }
    } on FirebaseException catch (error) {
      if (mounted) setState(() => _error = error.message ?? error.code);
    } on StateError catch (error) {
      if (mounted) setState(() => _error = error.message);
    }
  }

  Future<void> _sendCode() async {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty || !phone.startsWith('+')) {
      setState(() {
        _error = tr(
          'દેશના કોડ સાથે મોબાઇલ નંબર લખો. ઉદાહરણ: +91XXXXXXXXXX',
          'Enter the phone number with country code, e.g. +91XXXXXXXXXX.',
        );
      });
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phone,
        verificationCompleted: _completeSignIn,
        verificationFailed: (error) {
          if (mounted) {
            setState(() {
              _busy = false;
              _error = error.message ?? error.code;
            });
          }
        },
        codeSent: (verificationId, _) {
          if (mounted) {
            setState(() {
              _verificationId = verificationId;
              _busy = false;
            });
          }
        },
        codeAutoRetrievalTimeout: (verificationId) {
          _verificationId = verificationId;
        },
      );
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = error.message ?? error.code;
        });
      }
    }
  }

  Future<void> _submitCode() async {
    final verificationId = _verificationId;
    if (verificationId == null || _codeController.text.trim().isEmpty) {
      setState(() {
        _error = tr('SMS કોડ દાખલ કરો.', 'Enter the SMS verification code.');
      });
      return;
    }

    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: _codeController.text.trim(),
    );
    await _completeSignIn(credential);
  }

  Future<void> _completeSignIn(PhoneAuthCredential credential) async {
    if (mounted) {
      setState(() {
        _busy = true;
        _error = null;
      });
    }

    try {
      final result =
          await FirebaseAuth.instance.signInWithCredential(credential);
      final user = result.user;
      if (user == null) {
        throw FirebaseAuthException(
          code: 'missing-user',
          message: tr(
            'પ્રવેશ પૂર્ણ થઈ શક્યો નથી.',
            'Sign-in did not return a user.',
          ),
        );
      }
      await communityRepository.verifyAdmin(user.uid);
      if (mounted) setState(() => _isAdmin = true);
    } on AdminAccessException {
      await FirebaseAuth.instance.signOut();
      if (mounted) {
        setState(() {
          _busy = false;
          _error = tr(
            'OTP સાચો છે, પરંતુ આ નંબર સમિતિ એડમિન નથી. Firebase માં પરવાનગી ઉમેરાવો.',
            'OTP verified, but this number is not an admin. Ask a Firebase owner to grant access.',
          );
        });
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = error.message ?? error.code;
        });
      }
    } on FirebaseException catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = error.message ?? error.code;
        });
      }
    } on StateError catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = error.message;
        });
      }
    }
  }

  Future<void> _signOut() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) setState(() => _isAdmin = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('સમિતિ એડમિન', 'Committee admin')),
        actions: <Widget>[
          if (_isAdmin)
            IconButton(
              tooltip: tr('લૉગ આઉટ', 'Sign out'),
              onPressed: _signOut,
              icon: const Icon(Icons.logout),
            ),
          const LanguageButton(),
        ],
      ),
      body: !communityRepository.isConfigured
          ? ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                FirebaseNotice(issue: widget.firebaseIssue),
                const SizedBox(height: 12),
                Text(
                  tr(
                    'સમિતિના એડમિન માટે Firebase Phone Authentication અને Firestore સેટઅપ જરૂરી છે.',
                    'Firebase Phone Authentication and Firestore must be configured before committee admins can sign in.',
                  ),
                  style: const TextStyle(fontSize: 17),
                ),
              ],
            )
          : _isAdmin
              ? AdminEditor(onSignOut: _signOut)
              : _loginForm(),
    );
  }

  Widget _loginForm() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: <Widget>[
        const Icon(
          Icons.verified_user_outlined,
          size: 54,
          color: Color(0xFF217347),
        ),
        const SizedBox(height: 12),
        Text(
          tr('સમિતિ સભ્ય પ્રવેશ', 'Committee member sign-in'),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          tr(
            'માત્ર મંજૂર કરેલા સમિતિ મોબાઇલ નંબરથી જ એડમિન સુવિધાઓ ખૂલશે.',
            'Admin tools are available only to committee phone numbers approved by the Samaj.',
          ),
          style: const TextStyle(fontSize: 16),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            labelText: tr('મોબાઇલ નંબર', 'Mobile number'),
            hintText: '+91XXXXXXXXXX',
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        if (_verificationId != null)
          TextField(
            controller: _codeController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: tr('SMS OTP કોડ', 'SMS OTP code'),
              border: const OutlineInputBorder(),
            ),
          ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _busy
              ? null
              : _verificationId == null
                  ? _sendCode
                  : _submitCode,
          icon: _busy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.sms_outlined),
          label: Text(
            _verificationId == null
                ? tr('OTP મોકલો', 'Send OTP')
                : tr('પ્રવેશ કરો', 'Verify and sign in'),
          ),
        ),
        if (_error != null) ...<Widget>[
          const SizedBox(height: 12),
          Text(
            _error!,
            style: const TextStyle(color: Color(0xFFB34331), fontSize: 15),
          ),
        ],
      ],
    );
  }
}

class AdminEditor extends StatefulWidget {
  const AdminEditor({required this.onSignOut, super.key});

  final VoidCallback onSignOut;

  @override
  State<AdminEditor> createState() => _AdminEditorState();
}

class _AdminEditorState extends State<AdminEditor> {
  static const Map<String, (String, String)> _collections =
      <String, (String, String)>{
    'notices': ('જાહેરાત', 'Notices'),
    'events': ('કાર્યક્રમ', 'Events'),
    'donations': ('દાન', 'Donations'),
    'expenses': ('ખર્ચ', 'Expenses'),
    'about': ('સમાજ વિશે', 'About the Samaj'),
    'vadi': ('વાડી', 'Vadi'),
    'committee': ('સમિતિ', 'Committee'),
    'gallery': ('ફોટો ગેલેરી', 'Photo gallery'),
  };

  final _titleGu = TextEditingController();
  final _titleEn = TextEditingController();
  final _bodyGu = TextEditingController();
  final _bodyEn = TextEditingController();
  final _donorName = TextEditingController();
  final _amount = TextEditingController();
  final _imageUrl = TextEditingController();
  final _phone = TextEditingController();
  final _roleGu = TextEditingController();
  final _roleEn = TextEditingController();
  final _term = TextEditingController();
  final _mapsUrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String _collection = 'notices';
  String? _documentId;
  DateTime _date = DateTime.now();
  bool _saving = false;
  String? _message;

  bool get _isDonation => _collection == 'donations';
  bool get _needsAmount => _isDonation || _collection == 'expenses';
  bool get _needsImage =>
      <String>{'events', 'vadi', 'committee', 'gallery'}.contains(_collection);

  @override
  void dispose() {
    _titleGu.dispose();
    _titleEn.dispose();
    _bodyGu.dispose();
    _bodyEn.dispose();
    _donorName.dispose();
    _amount.dispose();
    _imageUrl.dispose();
    _phone.dispose();
    _roleGu.dispose();
    _roleEn.dispose();
    _term.dispose();
    _mapsUrl.dispose();
    super.dispose();
  }

  void _clearForm() {
    _formKey.currentState?.reset();
    _titleGu.clear();
    _titleEn.clear();
    _bodyGu.clear();
    _bodyEn.clear();
    _donorName.clear();
    _amount.clear();
    _imageUrl.clear();
    _phone.clear();
    _roleGu.clear();
    _roleEn.clear();
    _term.clear();
    _mapsUrl.clear();
    setState(() {
      _documentId = null;
      _date = DateTime.now();
      _message = null;
    });
  }

  void _loadEntry(CommunityEntry entry) {
    _titleGu.text = entry.titleGu;
    _titleEn.text = entry.titleEn;
    _bodyGu.text = entry.bodyGu;
    _bodyEn.text = entry.bodyEn;
    _donorName.text = entry.donorName;
    _amount.text = entry.amount == 0 ? '' : entry.amount.toStringAsFixed(0);
    _imageUrl.text = entry.imageUrl;
    _phone.text = entry.phone;
    _roleGu.text = entry.roleGu;
    _roleEn.text = entry.roleEn;
    _term.text = entry.term;
    _mapsUrl.text = entry.mapsUrl;
    setState(() {
      _documentId = entry.id;
      _date = entry.date ?? DateTime.now();
      _message = null;
    });
  }

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selected != null && mounted) setState(() => _date = selected);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = _needsAmount ? double.parse(_amount.text.trim()) : 0.0;
    final data = <String, Object?>{
      'titleGu': _titleGu.text.trim(),
      'titleEn': _titleEn.text.trim(),
      'bodyGu': _bodyGu.text.trim(),
      'bodyEn': _bodyEn.text.trim(),
      'imageUrl': _imageUrl.text.trim(),
      'phone': _phone.text.trim(),
      'roleGu': _roleGu.text.trim(),
      'roleEn': _roleEn.text.trim(),
      'term': _term.text.trim(),
      'mapsUrl': _mapsUrl.text.trim(),
      'amount': amount,
      'date': Timestamp.fromDate(_date),
      if (_isDonation) 'donorName': _donorName.text.trim(),
    };

    setState(() {
      _saving = true;
      _message = null;
    });
    try {
      await communityRepository.save(_collection, _documentId, data);
      if (mounted) {
        setState(() {
          _saving = false;
          _message = tr('માહિતી સાચવાઈ ગઈ.', 'Information saved.');
        });
        _clearForm();
      }
    } on FirebaseException catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _message = error.message ?? error.code;
        });
      }
    } on StateError catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _message = error.message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Text(
          tr('માહિતી ઉમેરો અથવા સંપાદિત કરો', 'Add or edit content'),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: _collection,
          decoration: InputDecoration(
            labelText: tr('વિભાગ', 'Section'),
            border: const OutlineInputBorder(),
          ),
          items: _collections.entries
              .map(
                (entry) => DropdownMenuItem<String>(
                  value: entry.key,
                  child: Text(tr(entry.value.$1, entry.value.$2)),
                ),
              )
              .toList(),
          onChanged: _saving
              ? null
              : (value) {
                  if (value == null) return;
                  _clearForm();
                  setState(() => _collection = value);
                },
        ),
        const SizedBox(height: 12),
        Form(
          key: _formKey,
          child: Column(
            children: <Widget>[
              if (_isDonation)
                _field(
                  _donorName,
                  tr('દાતાનું નામ', 'Donor name'),
                  required: true,
                )
              else ...<Widget>[
                _field(
                  _titleGu,
                  tr('શીર્ષક (ગુજરાતી)', 'Title (Gujarati)'),
                  required: true,
                ),
                _field(_titleEn, tr('શીર્ષક (અંગ્રેજી)', 'Title (English)')),
              ],
              if (!_isDonation) ...<Widget>[
                _field(
                  _bodyGu,
                  tr('વિગત (ગુજરાતી)', 'Details (Gujarati)'),
                  maxLines: 3,
                ),
                _field(
                  _bodyEn,
                  tr('વિગત (અંગ્રેજી)', 'Details (English)'),
                  maxLines: 3,
                ),
              ] else
                _field(
                  _bodyGu,
                  tr('દાનનો હેતુ', 'Donation purpose'),
                  maxLines: 2,
                ),
              if (_needsAmount)
                _field(
                  _amount,
                  tr('રકમ (₹)', 'Amount (₹)'),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  required: true,
                  numeric: true,
                ),
              if (_needsImage)
                _field(
                  _imageUrl,
                  tr('ફોટો URL', 'Photo URL'),
                  keyboardType: TextInputType.url,
                ),
              if (_collection == 'committee') ...<Widget>[
                _field(_roleGu, tr('હોદ્દો (ગુજરાતી)', 'Role (Gujarati)')),
                _field(_roleEn, tr('હોદ્દો (અંગ્રેજી)', 'Role (English)')),
                _field(
                  _term,
                  tr('સમિતિનો સમયગાળો', 'Committee term'),
                ),
                _field(
                  _phone,
                  tr('ફોન નંબર', 'Phone number'),
                  keyboardType: TextInputType.phone,
                ),
              ],
              if (_collection == 'vadi')
                _field(
                  _mapsUrl,
                  tr('Google Maps URL', 'Google Maps URL'),
                  keyboardType: TextInputType.url,
                ),
              if (_collection != 'notices') ...<Widget>[
                const SizedBox(height: 4),
                OutlinedButton.icon(
                  onPressed: _saving ? null : _pickDate,
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text(
                    '${tr('તારીખ', 'Date')}: ${DateFormat.yMMMd(useEnglish.value ? 'en_IN' : 'gu_IN').format(_date)}',
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            Expanded(
              child: FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(
                  _documentId == null
                      ? tr('ઉમેરો', 'Add')
                      : tr('ફેરફાર સાચવો', 'Save changes'),
                ),
              ),
            ),
            const SizedBox(width: 8),
            if (_documentId != null)
              OutlinedButton(
                onPressed: _saving ? null : _clearForm,
                child: Text(tr('નવું', 'New')),
              ),
          ],
        ),
        if (_message != null) ...<Widget>[
          const SizedBox(height: 10),
          Text(
            _message!,
            style: TextStyle(
              color: _message == tr('માહિતી સાચવાઈ ગઈ.', 'Information saved.')
                  ? const Color(0xFF217347)
                  : const Color(0xFFB34331),
            ),
          ),
        ],
        const SizedBox(height: 22),
        Text(
          tr(
            'જૂની માહિતી બદલો',
            'Select an existing record to edit',
          ),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        StreamBuilder<List<CommunityEntry>>(
          stream: communityRepository.watch(_collection),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return DataMessage(
                icon: Icons.error_outline,
                message: snapshot.error.toString(),
              );
            }
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final entries = snapshot.data ?? const <CommunityEntry>[];
            if (entries.isEmpty) {
              return DataMessage(
                icon: Icons.inbox_outlined,
                message: tr('હજુ કોઈ રેકોર્ડ નથી.', 'No records yet.'),
              );
            }
            return Column(
              children: entries
                  .map(
                    (entry) => Card(
                      child: ListTile(
                        title: Text(
                          _isDonation
                              ? entry.donorName
                              : entry.title(useEnglish.value),
                        ),
                        subtitle: Text(
                          entry.body(useEnglish.value),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: const Icon(Icons.edit_outlined),
                        onTap: () => _loadEntry(entry),
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          onPressed: widget.onSignOut,
          icon: const Icon(Icons.logout),
          label: Text(tr('લૉગ આઉટ', 'Sign out')),
        ),
      ],
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
    TextInputType? keyboardType,
    bool required = false,
    bool numeric = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          final text = value?.trim() ?? '';
          if (required && text.isEmpty) {
            return tr('આ માહિતી જરૂરી છે.', 'This field is required.');
          }
          if (numeric && text.isNotEmpty && double.tryParse(text) == null) {
            return tr('માન્ય રકમ લખો.', 'Enter a valid amount.');
          }
          if (numeric && text.isNotEmpty && (double.tryParse(text) ?? 0) < 0) {
            return tr('રકમ ઋણ હોઈ શકતી નથી.', 'Amount cannot be negative.');
          }
          return null;
        },
      ),
    );
  }
}
