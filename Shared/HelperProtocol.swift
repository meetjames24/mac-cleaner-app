import Foundation

@objc protocol HelperProtocol {
    func getVersion(completion: @escaping (String) -> Void)
    func deleteFile(at path: String, completion: @escaping (Bool, String?) -> Void)
    func cleanSystemCaches(completion: @escaping (Bool, String?) -> Void)
}
