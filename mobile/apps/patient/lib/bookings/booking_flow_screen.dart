import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:nc_account/nc_account.dart';
import 'package:nc_core/nc_core.dart';
import 'package:nc_design_system/nc_design_system.dart';
import 'package:nc_l10n/nc_l10n.dart';

import '../catalogue/catalogue_providers.dart';
import '../patients/patient_texts.dart';
import '../patients/patients_providers.dart';
import 'bookings_providers.dart';
import 'price_breakdown.dart';

enum _Step { patient, address, slot, summary, done }

/// Réservation d'un soin en quatre écrans, un seul choix par écran (cahier des charges §11) :
/// le patient, l'adresse, le créneau, puis la vérification et l'envoi. Le soin a déjà été choisi.
/// Un écran qui n'a qu'une réponse possible est passé d'office ; elle se modifie au récapitulatif.
class BookingFlowScreen extends ConsumerStatefulWidget {
  const BookingFlowScreen({required this.serviceSlug, super.key});

  final String serviceSlug;

  @override
  ConsumerState<BookingFlowScreen> createState() => _BookingFlowScreenState();
}

class _BookingFlowScreenState extends ConsumerState<BookingFlowScreen> {
  static const String _asap = 'asap';

  final TextEditingController _note = TextEditingController();

  _Step _step = _Step.patient;

  /// Premier écran montré : le retour y quitte la réservation.
  _Step _entry = _Step.patient;

  /// Écran où revenir après une modification demandée depuis celui-ci.
  _Step? _returnTo;

  /// Remet les choix d'avant une modification abandonnée.
  VoidCallback? _undoEdit;

  /// La personne est revenue en arrière : plus aucun écran n'est passé d'office.
  bool _keepSteps = false;
  String? _profileId;
  String? _addressId;
  DateTime _day = DateTime.now();
  bool _dayPicked = false;

  /// `'asap'`, ou le début du créneau choisi.
  String? _slotChoice;
  BookingSlot? _slot;

  String? _prescriptionFileId;
  bool _uploading = false;
  bool _sending = false;
  String? _error;
  Booking? _created;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _go(_Step step) => setState(() {
        _step = step;
        _error = null;
      });

  /// Choix fait : écran suivant, ou retour à celui d'où venait la modification.
  void _advance(_Step next) {
    final target = _returnTo ?? next;
    _returnTo = null;
    _go(target);
  }

  void _edit(_Step step) {
    final (profile, address, day, picked, choice, slot) = (_profileId, _addressId, _day, _dayPicked, _slotChoice, _slot);
    _undoEdit = () {
      _profileId = profile;
      _addressId = address;
      _day = day;
      _dayPicked = picked;
      _slotChoice = choice;
      _slot = slot;
    };
    _returnTo = _step;
    _keepSteps = true;
    _go(step);
  }

  static PatientProfile? _onlyProfile(List<PatientProfile> list) => list.length == 1 ? list.first : null;

  static PatientAddress? _onlyCovered(List<PatientAddress> list) {
    final covered = list.where((address) => address.isCovered).toList();
    return covered.length == 1 ? covered.first : null;
  }

  /// Passe les écrans dont la réponse est déjà connue (un seul patient, une seule adresse desservie).
  void _skipKnownSteps() {
    if (_keepSteps) {
      return;
    }
    void skip(_Step next) {
      if (_entry == _step) {
        _entry = next;
      }
      _step = next;
    }

    if (_step == _Step.patient) {
      final only = _onlyProfile(ref.watch(profilesControllerProvider).value ?? const <PatientProfile>[]);
      if (only != null) {
        _profileId = only.id;
        skip(_Step.address);
      }
    }
    if (_step == _Step.address) {
      final only = _onlyCovered(ref.watch(addressesControllerProvider).value ?? const <PatientAddress>[]);
      if (only != null) {
        _addressId = only.id;
        skip(_Step.slot);
      }
    }
  }

  /// Affiche une erreur et l'amène à l'écran : le bouton est en bas, le message en haut.
  void _fail(String message) {
    setState(() => _error = message);
    ncRevealFirstError(context);
  }

  /// La personne tout juste ajoutée est celle du soin : on passe à l'adresse.
  Future<void> _addProfile() async {
    final id = await context.push<String>(routeProfileNew);
    if (id != null && mounted) {
      _profileId = id;
      _advance(_Step.address);
    }
  }

  /// L'adresse tout juste ajoutée est celle du soin : on passe au créneau, si elle est desservie.
  Future<void> _addAddress() async {
    final id = await context.push<String>(routeAddressNew);
    if (id == null || !mounted) {
      return;
    }
    final addresses = ref.read(addressesControllerProvider).value ?? const <PatientAddress>[];
    _addressId = id;
    if (addresses.any((address) => address.id == id && address.isCovered)) {
      _advance(_Step.slot);
    } else {
      _keepSteps = true;
      _go(_Step.address);
    }
  }

  void _back() {
    if (_returnTo != null) {
      _undoEdit?.call();
      _advance(_step);
      return;
    }
    if (_step == _entry) {
      context.pop();
      return;
    }
    _keepSteps = true;
    switch (_step) {
      case _Step.patient || _Step.done:
        context.pop();
      case _Step.address:
        _go(_Step.patient);
      case _Step.slot:
        _go(_Step.address);
      case _Step.summary:
        _go(_Step.slot);
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = ref.watch(careServiceProvider(widget.serviceSlug));
    _skipKnownSteps();

    return PopScope(
      canPop: (_step == _entry && _returnTo == null) || _step == _Step.done,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _back();
        }
      },
      child: switch (service) {
        AsyncData<CareService>(:final value) => switch (_step) {
            _Step.patient => _patientStep(context),
            _Step.address => _addressStep(context),
            _Step.slot => _slotStep(context, value),
            _Step.summary => _summaryStep(context, value),
            _Step.done => _doneStep(context),
          },
        AsyncError<CareService>(:final error) => NcPage(
            appBar: AppBar(),
            title: context.l10n.bookService,
            actions: <Widget>[
              NcPrimaryButton(
                label: context.l10n.retry,
                onPressed: () => ref.invalidate(careServiceProvider(widget.serviceSlug)),
              ),
            ],
            children: <Widget>[NcNotice(message: failureMessage(context, error), kind: NcNoticeKind.error)],
          ),
        _ => NcPage(
            appBar: AppBar(),
            title: context.l10n.bookService,
            children: const <Widget>[Center(child: CircularProgressIndicator())],
          ),
      },
    );
  }

  PreferredSizeWidget _appBar() => AppBar(leading: BackButton(onPressed: _back));

  /// Les quatre écrans du parcours annoncent où l'on en est.
  Widget _progress(int current) =>
      NcStepIndicator(label: context.l10n.stepProgress(current, 4), current: current, total: 4);

  List<Widget> _errorNotice() => <Widget>[
        if (_error != null) ...<Widget>[
          NcNotice(message: _error!, kind: NcNoticeKind.error),
          const SizedBox(height: NcSpacing.md),
        ],
      ];

  // --- 1. Patient ---

  Widget _patientStep(BuildContext context) {
    final l10n = context.l10n;
    final profiles = ref.watch(profilesControllerProvider);
    final list = profiles.value ?? const <PatientProfile>[];
    // Un seul patient enregistré : il est déjà choisi, il ne reste qu'à continuer.
    final chosenProfile = _profileId ?? _onlyProfile(list)?.id;

    return NcPage(
      appBar: _appBar(),
      title: l10n.bookingStepPatientTitle,
      actions: <Widget>[
        if (list.isNotEmpty)
          NcPrimaryButton(
            label: l10n.continueButton,
            onPressed: () {
              if (chosenProfile == null) {
                _fail(l10n.bookingChoosePatient);
              } else {
                _profileId = chosenProfile;
                _advance(_Step.address);
              }
            },
          ),
        if (list.isEmpty)
          NcPrimaryButton(
            label: l10n.profileAdd,
            icon: Icons.person_add_alt,
            onPressed: _addProfile,
          )
        else
          NcSecondaryButton(
            label: l10n.profileAdd,
            icon: Icons.person_add_alt,
            onPressed: _addProfile,
          ),
      ],
      children: <Widget>[
        _progress(1),
        ..._errorNotice(),
        if (profiles.isLoading && list.isEmpty)
          const Center(child: CircularProgressIndicator())
        else if (profiles.hasError && list.isEmpty)
          NcNotice(message: failureMessage(context, profiles.error!), kind: NcNoticeKind.error)
        else if (list.isEmpty)
          NcEmptyState(message: l10n.bookingNoProfile, icon: Icons.person_outline)
        else
          NcChoiceList<String>(
            keyPrefix: 'booking-profile',
            selected: chosenProfile,
            onSelected: (id) => setState(() {
              _profileId = id;
              _error = null;
            }),
            choices: <NcChoice<String>>[
              for (final profile in list)
                NcChoice<String>(
                  value: profile.id,
                  label: profile.fullName,
                  subtitle: relationshipLabel(l10n, profile.relationship),
                  icon: Icons.person_outline,
                ),
            ],
          ),
      ],
    );
  }

  // --- 2. Adresse ---

  Widget _addressStep(BuildContext context) {
    final l10n = context.l10n;
    final addresses = ref.watch(addressesControllerProvider);
    final list = addresses.value ?? const <PatientAddress>[];
    // Une seule adresse dans une zone desservie : elle est déjà choisie.
    final chosenAddress = _addressId ?? _onlyCovered(list)?.id;

    return NcPage(
      appBar: _appBar(),
      title: l10n.bookingStepAddressTitle,
      actions: <Widget>[
        if (list.isNotEmpty)
          NcPrimaryButton(
            label: l10n.continueButton,
            onPressed: () {
              final chosen = list.where((address) => address.id == chosenAddress).firstOrNull;
              if (chosen == null) {
                _fail(l10n.bookingChooseAddress);
              } else if (!chosen.isCovered) {
                _fail(l10n.bookingAddressNotCovered);
              } else {
                _addressId = chosen.id;
                _advance(_Step.slot);
              }
            },
          ),
        if (list.isEmpty)
          NcPrimaryButton(
            label: l10n.addressAdd,
            icon: Icons.add_location_alt_outlined,
            onPressed: _addAddress,
          )
        else
          NcSecondaryButton(
            label: l10n.addressAdd,
            icon: Icons.add_location_alt_outlined,
            onPressed: _addAddress,
          ),
      ],
      children: <Widget>[
        _progress(2),
        ..._errorNotice(),
        if (addresses.isLoading && list.isEmpty)
          const Center(child: CircularProgressIndicator())
        else if (addresses.hasError && list.isEmpty)
          NcNotice(message: failureMessage(context, addresses.error!), kind: NcNoticeKind.error)
        else if (list.isEmpty)
          NcEmptyState(message: l10n.bookingNoAddress, icon: Icons.home_outlined)
        else
          NcChoiceList<String>(
            keyPrefix: 'booking-address',
            selected: chosenAddress,
            onSelected: (id) => setState(() {
              _addressId = id;
              _error = null;
            }),
            choices: <NcChoice<String>>[
              for (final address in list)
                NcChoice<String>(
                  value: address.id,
                  label: address.label,
                  subtitle: address.line,
                  warning: address.isCovered ? null : l10n.addressNotCovered,
                  icon: Icons.home_outlined,
                ),
            ],
          ),
      ],
    );
  }

  // --- 3. Créneau ---

  Future<void> _pickDay() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: now,
      lastDate: now.add(const Duration(days: 30)),
    );
    if (picked != null && mounted) {
      _setDay(picked);
    }
  }

  void _setDay(DateTime day) {
    setState(() {
      _day = day;
      _dayPicked = true;
      _slotChoice = null;
      _slot = null;
      _error = null;
    });
  }

  /// Majoration d'un créneau du soir, lue dans le devis de l'un d'eux : « + 50 DH le soir ».
  /// Rien tant que le devis n'est pas arrivé, ni s'il n'y a pas de majoration.
  String? _eveningNote(CareService service, BookingDay day) {
    final evening = day.slots.where((slot) => _dayPart(slot.time) == 2).firstOrNull;
    if (evening == null) {
      return null;
    }
    final QuoteQuery query = (serviceId: service.id, slot: evening);
    final quote = ref.watch(bookingQuoteProvider(query)).value;
    final extra = quote == null ? 0 : quote.total - quote.base;
    if (extra <= 0) {
      return null;
    }
    final l10n = context.l10n;
    final language = Localizations.localeOf(context).languageCode;
    return l10n.slotEveningSurcharge(l10n.priceDirhams(formatDirhams(extra, language)));
  }

  /// Jours proposés en bande : aujourd'hui et les six suivants ; les autres par le calendrier.
  static const int _stripDays = 7;

  /// Moment de la journée d'un créneau, comme sur le site : le soir commence à 19 h,
  /// heure de la majoration.
  static int _dayPart(String time) {
    final hour = int.tryParse(time.split(':').first) ?? 12;
    if (hour >= 19 || hour < 8) {
      return 2;
    }
    return hour < 12 ? 0 : 1;
  }

  Widget _slotGroups(BuildContext context, BookingDay loaded, bool asap, String? chosen, String? eveningNote) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final parts = <(String, IconData)>[
      (l10n.slotMorning, Icons.wb_sunny_outlined),
      (l10n.slotAfternoon, Icons.wb_twilight_outlined),
      (l10n.slotEvening, Icons.nightlight_outlined),
    ];

    void select(String choice) => setState(() {
      _slotChoice = choice;
      _slot = loaded.slots.where((slot) => slot.startsAt == choice).firstOrNull;
      _error = null;
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // « Dès que possible » d'abord, mis à part : ce n'est pas une heure.
        if (asap) ...<Widget>[
          NcChoiceList<String>(
            keyPrefix: 'booking-slot',
            selected: chosen,
            onSelected: select,
            choices: <NcChoice<String>>[
              NcChoice<String>(value: _asap, label: l10n.slotAsap, icon: Icons.bolt),
            ],
          ),
          const SizedBox(height: NcSpacing.sm),
        ],
        for (final (index, part) in parts.indexed)
          if (loaded.slots.any((slot) => _dayPart(slot.time) == index)) ...<Widget>[
            Padding(
              padding: const EdgeInsets.only(bottom: NcSpacing.sm),
              child: Row(
                children: <Widget>[
                  Icon(part.$2, size: 20, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  const SizedBox(width: NcSpacing.sm),
                  Text(
                    part.$1,
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (index == 2 && eveningNote != null) ...<Widget>[
                    const SizedBox(width: NcSpacing.sm),
                    Text(
                      eveningNote,
                      key: const ValueKey<String>('evening-surcharge'),
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).colorScheme.tertiary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            NcChipGrid<String>(
              keyPrefix: 'booking-slot',
              selected: chosen,
              onSelected: select,
              chips: <NcChip<String>>[
                for (final slot in loaded.slots)
                  if (_dayPart(slot.time) == index) NcChip<String>(value: slot.startsAt, label: slot.time),
              ],
            ),
          ],
      ],
    );
  }

  /// Le patient et l'adresse retenus, modifiables sur place.
  List<Widget> _whoAndWhere(NcLocalizations l10n) {
    final profile = (ref.watch(profilesControllerProvider).value ?? const <PatientProfile>[])
        .where((item) => item.id == _profileId)
        .firstOrNull;
    final address = (ref.watch(addressesControllerProvider).value ?? const <PatientAddress>[])
        .where((item) => item.id == _addressId)
        .firstOrNull;

    return <Widget>[
      _editable(
        _Step.patient,
        SummaryRow(icon: Icons.person_outline, label: l10n.summaryPatient, value: profile?.fullName ?? ''),
      ),
      _editable(
        _Step.address,
        SummaryRow(
          icon: Icons.place_outlined,
          label: l10n.summaryAddress,
          value: address == null ? '' : '${address.label}\n${address.line}',
        ),
      ),
    ];
  }

  Widget _editable(_Step step, SummaryRow row) => Row(
        children: <Widget>[
          Expanded(child: row),
          IconButton(
            key: ValueKey<String>('booking-edit-${step.name}'),
            tooltip: '${context.l10n.change} : ${row.label}',
            onPressed: () => _edit(step),
            icon: const Icon(Icons.edit_outlined, size: 20, color: NcColors.primaryStrong),
          ),
        ],
      );

  Widget _slotStep(BuildContext context, CareService service) {
    final l10n = context.l10n;
    final language = Localizations.localeOf(context).languageCode;
    final DayQuery query = (serviceId: service.id, date: apiDate(_day));
    final day = ref.watch(bookingDayProvider(query));
    final loaded = day.value;
    final isToday = apiDate(_day) == apiDate(DateTime.now());
    final today = DateTime.now();
    final asap = isToday && (loaded?.immediateAvailable ?? false);
    // « Dès que possible » est déjà choisi quand le soin le permet : le plus pressé n'a qu'à continuer.
    final chosen = _slotChoice ?? (asap && !_dayPicked ? _asap : null);
    // Le soir, il ne reste rien aujourd'hui : on ouvre sur demain, sauf si le jour a été choisi.
    if (isToday && !_dayPicked && loaded != null && loaded.slots.isEmpty && !loaded.immediateAvailable) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_dayPicked) {
          _setDay(DateTime(today.year, today.month, today.day + 1));
        }
      });
    }
    final strip = <DateTime>[
      for (var offset = 0; offset < _stripDays; offset++) DateTime(today.year, today.month, today.day + offset),
    ];

    return NcPage(
      appBar: _appBar(),
      title: l10n.bookingStepSlotTitle,
      subtitle: l10n.slotNadorTime,
      actions: <Widget>[
        NcPrimaryButton(
          label: l10n.continueButton,
          onPressed: () {
            if (chosen == null) {
              _fail(l10n.slotChoose);
            } else {
              _slotChoice = chosen;
              _advance(_Step.summary);
            }
          },
        ),
      ],
      children: <Widget>[
        _progress(3),
        ..._errorNotice(),
        // Les deux premiers écrans ont pu être passés : on dit pour qui et où, d'un coup d'œil.
        if (_returnTo == null)
          NcSurface(
            margin: const EdgeInsets.only(bottom: NcSpacing.md),
            padding: const EdgeInsets.symmetric(horizontal: NcSpacing.md, vertical: NcSpacing.xs),
            child: Column(children: _whoAndWhere(l10n)),
          ),
        NcDayStrip(
          days: <NcDay>[
            for (final day in strip)
              NcDay(
                top: DateFormat.E(language).format(day),
                bottom: '${day.day}',
                key: 'booking-day-${apiDate(day)}',
                semanticLabel: longDate(day, language),
              ),
          ],
          selected: strip.indexWhere((day) => apiDate(day) == apiDate(_day)),
          onSelected: (index) => _setDay(strip[index]),
        ),
        const SizedBox(height: NcSpacing.sm),
        // Un jour plus lointain se choisit dans le calendrier ; une fois choisi, il s'affiche ici.
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            key: const ValueKey<String>('booking-day-button'),
            onPressed: _pickDay,
            icon: const Icon(Icons.calendar_month_outlined),
            label: Text(
              strip.any((day) => apiDate(day) == apiDate(_day)) ? l10n.slotOtherDay : longDate(_day, language),
            ),
          ),
        ),
        const SizedBox(height: NcSpacing.sm),
        if (day.hasError)
          ...<Widget>[
            NcNotice(message: failureMessage(context, day.error!), kind: NcNoticeKind.error),
            const SizedBox(height: NcSpacing.md),
            NcSecondaryButton(label: l10n.retry, onPressed: () => ref.invalidate(bookingDayProvider(query))),
          ]
        else if (loaded == null)
          const Center(child: CircularProgressIndicator())
        else if (loaded.slots.isEmpty && !asap)
          NcEmptyState(message: l10n.slotNone, icon: Icons.event_busy_outlined)
        else
          _slotGroups(context, loaded, asap, chosen, _eveningNote(service, loaded)),
      ],
    );
  }

  // --- 4. Vérification et envoi ---

  Future<void> _addPrescription({required bool fromCamera}) async {
    setState(() {
      _uploading = true;
      _error = null;
    });

    try {
      final picked = await ref.read(prescriptionPickerProvider).pick(fromCamera: fromCamera);
      if (picked == null) {
        return;
      }
      final id = await ref.read(bookingsApiProvider).uploadPrescription(bytes: picked.bytes, filename: picked.filename);
      if (mounted) {
        setState(() => _prescriptionFileId = id);
      }
    } on ApiFailure catch (failure) {
      if (mounted) {
        _fail(failure.firstErrorFor('file') ?? failureMessage(context, failure));
      }
    } finally {
      if (mounted) {
        setState(() => _uploading = false);
      }
    }
  }

  Future<void> _send(CareService service) async {
    final l10n = context.l10n;

    if (service.requiresPrescription && _prescriptionFileId == null) {
      _fail(l10n.prescriptionMissing);
      return;
    }

    setState(() {
      _sending = true;
      _error = null;
    });

    try {
      final booking = await ref.read(bookingsApiProvider).create(
            BookingDraft(
              serviceId: service.id,
              patientProfileId: _profileId!,
              addressId: _addressId!,
              slot: _slot,
              patientNote: _note.text.trim(),
              prescriptionFileId: _prescriptionFileId,
              // Personne n'est sur place pour encaisser une téléconsultation : elle se règle par carte.
              paymentMethod: service.isRemote ? 'card' : 'cash',
            ),
          );
      ref.invalidate(bookingsListProvider);
      if (mounted) {
        setState(() {
          _created = booking;
          _step = _Step.done;
        });
      }
    } on ApiFailure catch (failure) {
      if (mounted) {
        _fail(failureMessage(context, failure));
      }
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }

  Widget _summaryStep(BuildContext context, CareService service) {
    final l10n = context.l10n;
    final language = Localizations.localeOf(context).languageCode;

    final QuoteQuery quoteQuery = (serviceId: service.id, slot: _slot);
    final quote = ref.watch(bookingQuoteProvider(quoteQuery));
    final slot = _slot;

    return NcPage(
      appBar: _appBar(),
      title: l10n.bookingStepSummaryTitle,
      actions: <Widget>[
        if (service.requiresPrescription && _prescriptionFileId == null)
          Text(
            l10n.prescriptionToSend,
            key: const ValueKey<String>('prescription-to-send'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        NcPrimaryButton(
          label: l10n.bookingConfirm,
          isLoading: _sending,
          onPressed: _uploading ? null : () => _send(service),
        ),
      ],
      children: <Widget>[
        _progress(4),
        ..._errorNotice(),
        NcSurface(
          margin: const EdgeInsets.only(bottom: NcSpacing.md),
          padding: const EdgeInsets.symmetric(horizontal: NcSpacing.md, vertical: NcSpacing.sm),
          child: Column(
            children: <Widget>[
              SummaryRow(icon: Icons.medical_services_outlined, label: l10n.summaryService, value: service.name),
              ..._whoAndWhere(l10n),
              _editable(
                _Step.slot,
                SummaryRow(
                  icon: Icons.event_outlined,
                  label: l10n.summarySlot,
                  value: slot == null ? l10n.slotAsap : l10n.dateAtTime(longDate(_day, language), slot.time),
                ),
              ),
              SummaryRow(
                icon: Icons.payments_outlined,
                label: l10n.summaryPayment,
                value: service.isRemote ? l10n.paymentCard : l10n.paymentCash,
              ),
            ],
          ),
        ),
        switch (quote) {
          AsyncData<PriceQuote>(:final value) => NcSurface(child: PriceBreakdown(price: value)),
          AsyncError<PriceQuote>(:final error) => NcNotice(
              message: failureMessage(context, error),
              kind: NcNoticeKind.error,
            ),
          _ => const Center(child: CircularProgressIndicator()),
        },
        const SizedBox(height: NcSpacing.lg),
        if (service.requiresPrescription) ...<Widget>[
          NcSectionTitle(l10n.servicePrescriptionRequired),
          if (_prescriptionFileId != null)
            NcNotice(key: const ValueKey<String>('prescription-added'), message: l10n.prescriptionAdded)
          else if (_uploading)
            const Center(child: CircularProgressIndicator())
          else ...<Widget>[
            NcSecondaryButton(
              key: const ValueKey<String>('prescription-camera'),
              label: l10n.prescriptionCamera,
              icon: Icons.photo_camera_outlined,
              onPressed: () => _addPrescription(fromCamera: true),
            ),
            const SizedBox(height: NcSpacing.sm),
            NcSecondaryButton(
              key: const ValueKey<String>('prescription-gallery'),
              label: l10n.prescriptionGallery,
              icon: Icons.photo_library_outlined,
              onPressed: () => _addPrescription(fromCamera: false),
            ),
          ],
          const SizedBox(height: NcSpacing.lg),
        ],
        NcSectionTitle(l10n.noteLabel),
        TextField(
          key: const ValueKey<String>('booking-note'),
          controller: _note,
          minLines: 2,
          maxLines: 4,
          maxLength: 1000,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(hintText: l10n.noteHint),
        ),
      ],
    );
  }

  // --- Confirmation ---

  Widget _doneStep(BuildContext context) {
    final l10n = context.l10n;
    final booking = _created!;

    return NcPage(
      title: l10n.bookingSentTitle,
      header: NcSuccessPanel(
        title: l10n.bookingSentTitle,
        // Le numéro reste lisible de gauche à droite dans une phrase en arabe.
        body: l10n.bookingSentBody(isolateLtr(booking.reference)),
      ),
      actions: <Widget>[
        NcPrimaryButton(label: l10n.bookingSeeMine, onPressed: () => context.go(routeBookings)),
      ],
      children: <Widget>[
        NcNotice(message: l10n.statusPending),
        const SizedBox(height: NcSpacing.md),
        const EmergencyNotice(),
      ],
    );
  }
}
