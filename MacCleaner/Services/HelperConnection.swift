import Foundation
import ServiceManagement
import SwiftUI
import Combine
import Security

class HelperConnection: ObservableObject {
    @Published var isInstalled = false
    @Published var errorMessage: String?
    @Published var isInstalling = false
    private var connection: NSXPCConnection?
    
    static let shared = HelperConnection()
    
    private init() {
        checkIfInstalled()
    }
    
    func checkIfInstalled() {
        let helperURL = URL(fileURLWithPath: "/Library/PrivilegedHelperTools/com.meetjames.MacCleanerHelper")
        isInstalled = FileManager.default.fileExists(atPath: helperURL.path)
    }
    
    func connect() -> HelperProtocol? {
        if connection == nil {
            connection = NSXPCConnection(machServiceName: "com.meetjames.MacCleanerHelper", options: .privileged)
            connection?.remoteObjectInterface = NSXPCInterface(with: HelperProtocol.self)
            
            connection?.interruptionHandler = { [weak self] in
                self?.connection = nil
            }
            
            connection?.invalidationHandler = { [weak self] in
                self?.connection = nil
            }
            
            connection?.resume()
        }
        return connection?.remoteObjectProxy as? HelperProtocol
    }
    
    func install() {
        isInstalling = true
        errorMessage = nil
        
        var authRef: AuthorizationRef?
        var status = AuthorizationCreate(nil, nil, [], &authRef)
        
        guard status == errAuthorizationSuccess else {
            errorMessage = "Failed to create authorization reference (\(status))"
            isInstalling = false
            return
        }
        
        // Use withCString to ensure the pointer outlives the call
        let authFlags: AuthorizationFlags = [.interactionAllowed, .extendRights, .preAuthorize]
        
        status = kSMRightBlessPrivilegedHelper.withCString { cString in
            var item = AuthorizationItem(name: cString, valueLength: 0, value: nil, flags: 0)
            return withUnsafeMutablePointer(to: &item) { itemPtr in
                var rights = AuthorizationRights(count: 1, items: itemPtr)
                return AuthorizationCopyRights(authRef!, &rights, nil, authFlags, nil)
            }
        }
        
        guard status == errAuthorizationSuccess else {
            errorMessage = "Failed to get authorization rights (\(status))"
            isInstalling = false
            return
        }
        
        var error: Unmanaged<CFError>?
        if SMJobBless(kSMDomainSystemLaunchd, "com.meetjames.MacCleanerHelper" as CFString, authRef, &error) {
            print("Successfully installed privileged helper")
            DispatchQueue.main.async {
                self.isInstalled = true
                self.isInstalling = false
            }
        } else {
            let errorDesc = error?.takeRetainedValue().localizedDescription ?? "Unknown error"
            errorMessage = "Installation failed: \(errorDesc)"
            isInstalling = false
        }
        
        if let authRef = authRef {
            AuthorizationFree(authRef, [])
        }
    }
}
