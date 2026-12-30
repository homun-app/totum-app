import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Strumenti di sviluppo: simulatore di richieste, modalità forzata e
/// sblocco biometrico di prova.
///
/// Vero soltanto nelle build di debug. In release il valore è una costante
/// falsa, dunque il codice degli strumenti non viene nemmeno collegato e
/// nessuno di loro resta raggiungibile.
final devToolsProvider = Provider<bool>((ref) => kDebugMode);
