import Flutter
import Network
import PhotosUI
import Speech
import UIKit

/// Canale dei servizi vocali dell'app (`lib/voice/voice_platform.dart`):
/// dice che cosa sa fare il telefono prima che il motore di dettatura
/// ascolti, e apre le impostazioni dell'app quando manca un permesso.
private let voiceChannelName = "app.totum.totum_flutter/voice"

/// Canale del nome del telefono (`lib/pairing/controller_name.dart`): è con
/// questo nome che il telefono si presenta al pairing e compare nell'elenco
/// dei computer.
private let deviceChannelName = "app.totum.totum_flutter/device"

/// Canale della rete del telefono (`lib/state/network_changes.dart`): dice
/// all'app quando cambia, così cerca subito il computer.
private let networkChannelName = "app.totum.totum_flutter/network"

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var networkMonitor: NWPathMonitor?

  /// Chi aspetta l'indirizzo per gli avvisi con l'app chiusa.
  private var alertAddressResults: [FlutterResult] = []

  /// Chi aspetta l'immagine scelta per un agente.
  private var pictureResult: FlutterResult?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let channel = FlutterMethodChannel(
      name: voiceChannelName,
      binaryMessenger: engineBridge.applicationRegistrar.messenger())
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "speechSupport":
        let arguments = call.arguments as? [String: Any]
        let localeId = arguments?["localeId"] as? String
        result(Self.speechSupport(localeId: localeId))
      case "openAppSettings":
        Self.openAppSettings(result: result)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    let networkChannel = FlutterMethodChannel(
      name: networkChannelName,
      binaryMessenger: engineBridge.applicationRegistrar.messenger())
    networkChannel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "watch":
        self?.watchNetwork(networkChannel)
        result(nil)
      case "privateFolder":
        result(Self.privateFolder())
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    let deviceChannel = FlutterMethodChannel(
      name: deviceChannelName,
      binaryMessenger: engineBridge.applicationRegistrar.messenger())
    deviceChannel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "deviceName":
        result(Self.deviceName())
      case "openPage":
        // La pagina sulla privacy (`lib/state/privacy_page.dart`).
        guard let address = call.arguments as? String,
          let url = URL(string: address), url.scheme == "https"
        else {
          result(false)
          return
        }
        UIApplication.shared.open(url, options: [:]) { opened in
          DispatchQueue.main.async { result(opened) }
        }
      case "pickPicture":
        // L'immagine di un agente (`lib/state/agent_pictures.dart`).
        self?.pickPicture(result)
      case "alertAddress":
        // `lib/state/phone_alerts.dart`. Non chiede nulla alla persona.
        self?.alertAddressResults.append(result)
        UIApplication.shared.registerForRemoteNotifications()
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  override func application(
    _ application: UIApplication,
    didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
  ) {
    super.application(
      application, didRegisterForRemoteNotificationsWithDeviceToken: deviceToken)
    tellAlertAddress([
      "token": deviceToken.map { String(format: "%02x", $0) }.joined(),
      "development": Self.isDevelopmentCopy(),
    ])
  }

  override func application(
    _ application: UIApplication,
    didFailToRegisterForRemoteNotificationsWithError error: Error
  ) {
    super.application(
      application, didFailToRegisterForRemoteNotificationsWithError: error)
    tellAlertAddress(nil)
  }

  private func tellAlertAddress(_ address: [String: Any]?) {
    let waiting = alertAddressResults
    alertAddressResults = []
    waiting.forEach { $0(address) }
  }

  /// Vero se gli avvisi di questa copia passano dal servizio di prova di Apple:
  /// quelle installate da Xcode portano con sé il profilo che lo dice, quelle di
  /// TestFlight e dell'App Store no.
  private static func isDevelopmentCopy() -> Bool {
    #if targetEnvironment(simulator)
      return true
    #else
      guard
        let url = Bundle.main.url(forResource: "embedded", withExtension: "mobileprovision"),
        let data = try? Data(contentsOf: url),
        let start = data.range(of: Data("<?xml".utf8)),
        let end = data.range(of: Data("</plist>".utf8)),
        start.lowerBound < end.upperBound,
        let profile = try? PropertyListSerialization.propertyList(
          from: data.subdata(in: start.lowerBound..<end.upperBound), format: nil)
          as? [String: Any],
        let rights = profile["Entitlements"] as? [String: Any]
      else { return false }
      return rights["aps-environment"] as? String == "development"
    #endif
  }

  /// La finestra del telefono per scegliere un'immagine: l'app riceve solo
  /// quella e non chiede l'accesso alle foto.
  private func pickPicture(_ result: @escaping FlutterResult) {
    let scene = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .first { $0.activationState == .foregroundActive }
    guard var top = scene?.windows.first(where: \.isKeyWindow)?.rootViewController else {
      result(FlutterError(code: "unavailable", message: nil, details: nil))
      return
    }
    while let next = top.presentedViewController { top = next }
    pictureResult?(nil)
    pictureResult = result
    var settings = PHPickerConfiguration()
    settings.filter = .images
    let picker = PHPickerViewController(configuration: settings)
    picker.delegate = self
    // Si chiude solo con una scelta o con Annulla: così la risposta arriva.
    picker.isModalInPresentation = true
    top.present(picker, animated: true)
  }

  /// Dove sta il socket del componente per il fuori casa
  /// (`lib/state/away.dart`). Un socket Unix ha al più 103 byte di percorso:
  /// la cartella temporanea dell'app è la più corta che solo lei legge. Quella
  /// del simulatore è già troppo lunga, e lì si passa da `/tmp`.
  private static func privateFolder() -> String? {
    #if targetEnvironment(simulator)
      let folder = "/tmp/totum-\(ProcessInfo.processInfo.processIdentifier)"
    #else
      let folder = NSTemporaryDirectory() + "away"
    #endif
    do {
      try FileManager.default.createDirectory(
        atPath: folder, withIntermediateDirectories: true,
        attributes: [.posixPermissions: 0o700])
      return folder
    } catch {
      return nil
    }
  }

  /// Manda un segno della rete da confrontare con il precedente, vuoto senza
  /// rete.
  private func watchNetwork(_ channel: FlutterMethodChannel) {
    networkMonitor?.cancel()
    let monitor = NWPathMonitor()
    monitor.pathUpdateHandler = { path in
      let interfaces = path.availableInterfaces.map(\.name).joined(separator: " ")
      let gateways = path.gateways.map { "\($0)" }.joined(separator: " ")
      let network = path.status == .satisfied ? "\(interfaces) \(gateways)" : ""
      channel.invokeMethod("changed", arguments: network)
    }
    monitor.start(queue: .main)
    networkMonitor = monitor
  }

  /// Il nome del dispositivo (`UIDevice.current.name`): è quello scelto dalla
  /// persona solo con il diritto «user-assigned device name», che si chiede
  /// al programma per sviluppatori; senza, iOS risponde col modello
  /// («iPhone»). Null solo se il nome è vuoto.
  private static func deviceName() -> String? {
    let name = UIDevice.current.name.trimmingCharacters(in: .whitespacesAndNewlines)
    return name.isEmpty ? nil : name
  }

  /// Dice se il telefono ha un servizio di riconoscimento vocale e se, per la
  /// lingua data (quelle predefinita con `nil`), riconosce la voce sul
  /// dispositivo senza rete. Non chiede alcun permesso: si può chiedere prima
  /// che la persona conceda il microfono, così l'app sa se può promettere che
  /// l'audio non parte.
  private static func speechSupport(localeId: String?) -> [String: Bool] {
    let recognizer: SFSpeechRecognizer?
    if let localeId = localeId {
      recognizer = SFSpeechRecognizer(locale: Locale(identifier: localeId))
    } else {
      recognizer = SFSpeechRecognizer()
    }
    var onDevice = false
    if let recognizer = recognizer, #available(iOS 13.0, *) {
      onDevice = recognizer.supportsOnDeviceRecognition
    }
    return ["available": recognizer != nil, "onDevice": onDevice]
  }

  private static func openAppSettings(result: @escaping FlutterResult) {
    guard let url = URL(string: UIApplication.openSettingsURLString) else {
      result(false)
      return
    }
    UIApplication.shared.open(url, options: [:]) { opened in
      DispatchQueue.main.async { result(opened) }
    }
  }
}

extension AppDelegate: PHPickerViewControllerDelegate {
  func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
    picker.dismiss(animated: true)
    guard let result = pictureResult else { return }
    pictureResult = nil
    guard let chosen = results.first?.itemProvider else {
      result(nil)
      return
    }
    chosen.loadDataRepresentation(forTypeIdentifier: "public.image") { data, _ in
      DispatchQueue.main.async {
        if let data = data, data.count <= 40 * 1024 * 1024 {
          result(FlutterStandardTypedData(bytes: data))
        } else {
          result(FlutterError(code: "unreadable", message: nil, details: nil))
        }
      }
    }
  }
}
