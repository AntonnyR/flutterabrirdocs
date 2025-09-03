import Cocoa
import FlutterMacOS

@main
class AppDelegate: FlutterAppDelegate {
  private var methodChannel: FlutterMethodChannel?
  private var pendingFilePath: String?
  
  override func applicationDidFinishLaunching(_ notification: Notification) {
    super.applicationDidFinishLaunching(notification)
    
    print("[AppDelegate] applicationDidFinishLaunching called")
    
    // Configurar o MethodChannel
    if let controller = mainFlutterWindow?.contentViewController as? FlutterViewController {
      methodChannel = FlutterMethodChannel(
        name: "com.pdfuploader.file_handler",
        binaryMessenger: controller.engine.binaryMessenger
      )
      
      print("[AppDelegate] MethodChannel configured successfully")
      
      // Se há um arquivo pendente, enviar para o Flutter
      if let filePath = pendingFilePath {
        print("[AppDelegate] Sending pending file to Flutter: \(filePath)")
        sendFileToFlutter(filePath: filePath)
        pendingFilePath = nil
      }
    } else {
      print("[AppDelegate] Failed to get FlutterViewController")
    }
  }
  
  override func application(_ sender: NSApplication, openFile filename: String) -> Bool {
    print("[AppDelegate] openFile called with: \(filename)")
    
    // Verificar se é um arquivo PDF
    if filename.lowercased().hasSuffix(".pdf") {
      print("[AppDelegate] File is a PDF, processing...")
      
      if methodChannel != nil {
        print("[AppDelegate] MethodChannel available, sending file to Flutter")
        sendFileToFlutter(filePath: filename)
      } else {
        print("[AppDelegate] MethodChannel not ready, storing as pending file")
        // Se o Flutter ainda não está pronto, armazenar o caminho
        pendingFilePath = filename
      }
      return true
    } else {
      print("[AppDelegate] File is not a PDF, ignoring: \(filename)")
    }
    return false
  }
  
  override func application(_ sender: NSApplication, openFiles filenames: [String]) {
    print("[AppDelegate] openFiles called with \(filenames.count) files")
    
    // Processar apenas o primeiro arquivo PDF
    for filename in filenames {
      print("[AppDelegate] Checking file: \(filename)")
      
      if filename.lowercased().hasSuffix(".pdf") {
        print("[AppDelegate] Found PDF file, processing: \(filename)")
        
        if methodChannel != nil {
          print("[AppDelegate] MethodChannel available, sending file to Flutter")
          sendFileToFlutter(filePath: filename)
        } else {
          print("[AppDelegate] MethodChannel not ready, storing as pending file")
          pendingFilePath = filename
        }
        break
      }
    }
  }
  
  private func sendFileToFlutter(filePath: String) {
    print("[AppDelegate] Sending file to Flutter via MethodChannel: \(filePath)")
    
    methodChannel?.invokeMethod("openFile", arguments: filePath) { result in
      if let error = result as? FlutterError {
        print("[AppDelegate] Error sending file to Flutter: \(error.message ?? "Unknown error")")
      } else {
        print("[AppDelegate] File sent to Flutter successfully")
      }
    }
  }
  
  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    return true
  }

  override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
    return true
  }
}
