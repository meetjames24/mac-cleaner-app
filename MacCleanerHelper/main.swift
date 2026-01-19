import Foundation
import SwiftUI
import Combine

class HelperTool: NSObject, HelperProtocol {
    func getVersion(completion: @escaping (String) -> Void) {
        completion(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0.0")
    }
    
    func deleteFile(at path: String, completion: @escaping (Bool, String?) -> Void) {
        let url = URL(fileURLWithPath: path)
        do {
            try FileManager.default.removeItem(at: url)
            completion(true, nil)
        } catch {
            completion(false, error.localizedDescription)
        }
    }
    
    func cleanSystemCaches(completion: @escaping (Bool, String?) -> Void) {
        let systemCachePath = "/Library/Caches"
        let url = URL(fileURLWithPath: systemCachePath)
        do {
            let contents = try FileManager.default.contentsOfDirectory(at: url, includingPropertiesForKeys: nil)
            for item in contents {
                try? FileManager.default.removeItem(at: item)
            }
            completion(true, nil)
        } catch {
            completion(false, error.localizedDescription)
        }
    }
}

class ServiceDelegate: NSObject, NSXPCListenerDelegate {
    func listener(_ listener: NSXPCListener, shouldAcceptNewConnection newConnection: NSXPCConnection) -> Bool {
        newConnection.exportedInterface = NSXPCInterface(with: HelperProtocol.self)
        newConnection.exportedObject = HelperTool()
        newConnection.resume()
        return true
    }
}

let delegate = ServiceDelegate()
let listener = NSXPCListener(machServiceName: "com.meetjames.MacCleanerHelper")
listener.delegate = delegate
listener.resume()
RunLoop.main.run()
