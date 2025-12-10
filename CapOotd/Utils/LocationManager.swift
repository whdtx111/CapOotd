import Foundation
import CoreLocation
import Combine

// MARK: - Location Manager
class LocationManager: NSObject, ObservableObject {
    @Published var location: CLLocation?
    @Published var locationName: String = "Loading..."
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let locationManager = CLLocationManager()
    private let geocoder = CLGeocoder()
    
    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyKilometer
        locationManager.distanceFilter = 1000 // Update every 1km
    }
    
    // MARK: - Request Permission
    func requestPermission() {
        locationManager.requestWhenInUseAuthorization()
    }
    
    // MARK: - Start/Stop Updates
    func startUpdating() {
        isLoading = true
        errorMessage = nil
        
        switch authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            locationManager.startUpdatingLocation()
        case .notDetermined:
            requestPermission()
        case .denied, .restricted:
            errorMessage = "Location access denied. Please enable in Settings."
            isLoading = false
        @unknown default:
            break
        }
    }
    
    func stopUpdating() {
        locationManager.stopUpdatingLocation()
        isLoading = false
    }
    
    // MARK: - Request Single Location
    func requestLocation() {
        isLoading = true
        errorMessage = nil
        
        switch authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            locationManager.requestLocation()
        case .notDetermined:
            requestPermission()
        case .denied, .restricted:
            errorMessage = "Location access denied"
            isLoading = false
        @unknown default:
            break
        }
    }
    
    // MARK: - Reverse Geocoding
    private func reverseGeocode(_ location: CLLocation) {
        geocoder.reverseGeocodeLocation(location) { [weak self] placemarks, error in
            DispatchQueue.main.async {
                if let error = error {
                    self?.locationName = "Unknown Location"
                    print("Geocoding error: \(error.localizedDescription)")
                    return
                }
                
                if let placemark = placemarks?.first {
                    let components = [
                        placemark.locality,
                        placemark.administrativeArea
                    ].compactMap { $0 }
                    
                    self?.locationName = components.isEmpty ? "Unknown Location" : components.joined(separator: ", ")
                }
            }
        }
    }
    
    // MARK: - Distance Calculation
    func distance(to coordinate: CLLocationCoordinate2D) -> CLLocationDistance? {
        guard let currentLocation = location else { return nil }
        let targetLocation = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        return currentLocation.distance(from: targetLocation)
    }
    
    // MARK: - Check Permission
    var hasPermission: Bool {
        authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways
    }
    
    var needsPermission: Bool {
        authorizationStatus == .notDetermined
    }
    
    var isDenied: Bool {
        authorizationStatus == .denied || authorizationStatus == .restricted
    }
}

// MARK: - CLLocationManagerDelegate
extension LocationManager: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let newLocation = locations.last else { return }
        
        // Filter out inaccurate readings
        guard newLocation.horizontalAccuracy >= 0 && newLocation.horizontalAccuracy < 5000 else {
            return
        }
        
        // Filter out old readings
        let locationAge = -newLocation.timestamp.timeIntervalSinceNow
        guard locationAge < 60 else { return }
        
        DispatchQueue.main.async { [weak self] in
            self?.location = newLocation
            self?.isLoading = false
            self?.reverseGeocode(newLocation)
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        DispatchQueue.main.async { [weak self] in
            self?.isLoading = false
            
            if let clError = error as? CLError {
                switch clError.code {
                case .denied:
                    self?.errorMessage = "Location access denied"
                case .locationUnknown:
                    self?.errorMessage = "Unable to determine location"
                case .network:
                    self?.errorMessage = "Network error"
                default:
                    self?.errorMessage = "Location error: \(clError.localizedDescription)"
                }
            } else {
                self?.errorMessage = error.localizedDescription
            }
        }
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        DispatchQueue.main.async { [weak self] in
            self?.authorizationStatus = manager.authorizationStatus
            
            switch manager.authorizationStatus {
            case .authorizedWhenInUse, .authorizedAlways:
                self?.requestLocation()
            case .denied, .restricted:
                self?.errorMessage = "Location access denied"
                self?.isLoading = false
            case .notDetermined:
                break
            @unknown default:
                break
            }
        }
    }
}

// MARK: - Mock Location (for Previews)
extension LocationManager {
    static var preview: LocationManager {
        let manager = LocationManager()
        manager.location = CLLocation(latitude: 1.3521, longitude: 103.8198) // Singapore
        manager.locationName = "Singapore"
        manager.authorizationStatus = .authorizedWhenInUse
        return manager
    }
}
