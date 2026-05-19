import Foundation

final class ServiceLocator {
    private var factories: [ObjectIdentifier: () throws -> Any] = [:]
    private var services: [ObjectIdentifier: Any] = [:]

    func register<Service>(_ type: Service.Type, factory: @escaping () throws -> Service) {
        factories[ObjectIdentifier(type)] = factory
    }

    func resolve<Service>(_ type: Service.Type) throws -> Service {
        let key = ObjectIdentifier(type)
        if let service = services[key] as? Service {
            return service
        }
        guard let factory = factories[key] else {
            throw GameError.serviceMissing(String(describing: type))
        }
        guard let service = try factory() as? Service else {
            throw GameError.serviceMissing(String(describing: type))
        }
        services[key] = service
        return service
    }
}
