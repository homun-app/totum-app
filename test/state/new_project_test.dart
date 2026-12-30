// «Progetto nuovo» (AD-093): il telefono manda un nome, il computer crea la
// cartella, e l'avvio parte solo se il progetto è nato.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/identity/device_unlock.dart';
import 'package:totum_flutter/logic/start_session.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';

import '../support/language_harness.dart';
import 'support/scripted_channel.dart';

const _made = 'prj.1111111111111111';
const _new = NewProjects(approved: true, agents: <String>['claude-code', 'zcode']);

typedef _Answer = ProjectCreatedMessage? Function(Map<String, Object?> doc);

ProjectCreatedMessage _created(Map<String, Object?> doc) => ProjectCreatedMessage(
  envelope: hubEnvelope('projectCreated', correlationId: doc['id'] as String),
  projectId: _made,
);

Future<(ScriptedChannel, ProviderContainer, List<String>)> _open({
  _Answer answer = _created,
  NewProjects? newProjects = _new,
  List<ProjectSummary> projects = const <ProjectSummary>[],
  bool finger = true,
}) async {
  final channel = ScriptedChannel();
  final unlocks = <String>[];
  channel.onClient = (doc) {
    switch (doc['type']) {
      case 'listProjects':
        channel.push(
          ProjectListMessage(
            envelope: hubEnvelope(
              'projectList',
              correlationId: doc['id'] as String,
            ),
            projects: projects,
            truncated: false,
            newProjects: newProjects,
          ),
        );
      case 'createProject':
        final reply = answer(doc);
        if (reply != null) channel.push(reply);
    }
  };
  final container = ProviderContainer(
    overrides: [
      totumTransportProvider.overrideWithValue(channel),
      deviceUnlockProvider.overrideWithValue(
        DeviceUnlock(
          authenticate:
              ({required localizedReason, required biometricOnly}) async {
                unlocks.add('${channel.ofType('createProject').length}');
                return finger;
              },
        ),
      ),
      projectsRequestTimeoutProvider.overrideWithValue(
        const Duration(milliseconds: 150),
      ),
      ...italianLanguage(),
    ],
  );
  addTearDown(container.dispose);
  container.read(totumProvider);
  await _until(
    container,
    (st) => st.connectionState == ConnectionLifecycleState.streaming,
  );
  container.read(totumProvider.notifier).setSheet(const NewTaskSheet());
  await _until(
    container,
    (st) => st.projects.status == ProjectCatalogStatus.ready,
  );
  return (channel, container, unlocks);
}

Future<void> _until(
  ProviderContainer container,
  bool Function(TotumState) test,
) async {
  for (var i = 0; i < 300; i++) {
    if (test(container.read(totumProvider))) return;
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  fail('condizione non raggiunta');
}

Future<void> _start(ProviderContainer container, String name) => container
    .read(totumProvider.notifier)
    .startInNewProject(
      productId: 'claude-code',
      name: name,
      prompt: 'Fammi una lista della spesa',
    );

void main() {
  test('l\'elenco vuoto dice lo stesso chi si può avviare', () async {
    final (_, container, _) = await _open();
    final catalog = container.read(totumProvider).projects;
    expect(catalog.newProjects, _new);
    expect(startableAgents(catalog), ['claude-code', 'zcode']);
  });

  test('un\'impronta sola, prima di creare; poi l\'avvio nel progetto nato', () async {
    final (channel, container, unlocks) = await _open();
    await _start(container, '  Lista della spesa ');
    final create = channel.ofType('createProject').single;
    expect(create['name'], 'Lista della spesa');
    expect(create['confirmed'], isTrue);
    expect(create.keys, isNot(contains('path')));
    expect(unlocks, ['0'], reason: 'una sola, quando non è ancora nato nulla');
    final start = channel.ofType('startSession').single;
    expect(start['projectId'], _made);
    expect(start['prompt'], 'Fammi una lista della spesa');
    final state = container.read(totumProvider);
    expect(state.startDraft.projectId, _made);
    expect(state.startDraft.newName, isNull);
    final listed = state.projects.projects.single;
    expect(listed.displayName, 'Lista della spesa');
    expect(listed.agents, ['claude-code', 'zcode']);
  });

  test('senza impronta non nasce nulla', () async {
    final (channel, container, _) = await _open(finger: false);
    await _start(container, 'Prova');
    expect(channel.ofType('createProject'), isEmpty);
    expect(channel.ofType('startSession'), isEmpty);
    expect(container.read(totumProvider).startBusy, isFalse);
  });

  for (final refusal in NewProjectRefusal.values) {
    test('rifiutato (${refusal.name}): si dice perché e non si avvia', () async {
      final (channel, container, _) = await _open(
        answer: (doc) => ProjectCreatedMessage(
          envelope: hubEnvelope(
            'projectCreated',
            correlationId: doc['id'] as String,
          ),
          refusal: refusal,
        ),
      );
      container.read(totumProvider.notifier).setStartDraft(
        const StartDraft(prompt: 'Fammi una lista', newName: 'Prova'),
      );
      await _start(container, 'Prova');
      expect(channel.ofType('startSession'), isEmpty);
      final state = container.read(totumProvider);
      expect(state.startNotice!.isError, isTrue);
      expect(state.startNotice!.isSettled, isTrue);
      expect(state.startBusy, isFalse);
      expect(state.startDraft.newName, 'Prova', reason: 'ciò che si era scritto');
      expect(state.startDraft.prompt, 'Fammi una lista');
    });
  }

  test('nessuna risposta: non si avvia, si dice, e si rilegge l\'elenco', () async {
    final (channel, container, _) = await _open(answer: (_) => null);
    final waiting = _start(container, 'Prova');
    await _until(container, (st) => st.startBusy);
    // Un secondo tocco intanto non ne crea due.
    await _start(container, 'Prova');
    await waiting;
    expect(channel.ofType('createProject'), hasLength(1));
    expect(channel.ofType('startSession'), isEmpty);
    expect(channel.ofType('listProjects'), hasLength(2));
    final state = container.read(totumProvider);
    expect(state.startBusy, isFalse);
    expect(state.startNotice!.isUncertain, isTrue);
  });

  test('una risposta arrivata tardi non avvia nulla', () async {
    Map<String, Object?>? asked;
    final (channel, container, _) = await _open(
      answer: (doc) {
        asked = doc;
        return null;
      },
    );
    await _start(container, 'Prova');
    channel.push(_created(asked!));
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(channel.ofType('startSession'), isEmpty);
  });

  test('il collegamento cade mentre crea: non si avvia', () async {
    late ScriptedChannel wire;
    final (channel, container, _) = await _open(
      answer: (_) {
        wire.failPendingReceive();
        return null;
      },
    );
    wire = channel;
    await _start(container, 'Prova');
    expect(channel.ofType('startSession'), isEmpty);
    expect(container.read(totumProvider).startNotice!.isUncertain, isTrue);
  });
}
