//
//  LocationManager.swift
//  CWRUPlaces
//
//  Created by Gus on 4/15/26.
//

import Foundation
import CoreLocation

class LocationManager : NSObject, CLLocationManagerDelegate {
    private let locationManager = CLLocationManager()
    
    static let shared = LocationManager()
    
    public var lastLocation:CLLocation?
    
    private override init() {
        super.init()
        locationManager.delegate = self
    }
    
    func requestPermission() {
        locationManager.requestWhenInUseAuthorization()
    }
    
    func getLocation() async throws -> CLLocation? {
        requestPermission()
        
        for try await update in CLLocationUpdate.liveUpdates(.default) {
            if let lastLocation = update.location {
                self.lastLocation = lastLocation
                return lastLocation
            }
            // NEW!!! - Check if we are not authorized, if so, throw an error of CLError
            else if update.authorizationDenied {
                throw CLError(.denied)
            }
        }
        return nil
    }
    
    // MARK: Delegate Methods
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        print("New authorization status: \(manager.authorizationStatus)")
        switch manager.authorizationStatus {
            case .authorizedWhenInUse:
                print("Authorized when in use")
                break
            case .denied:
                print("User denied")
                break
            case .notDetermined:
                print("Could not determine")
                break
            case .authorizedAlways:
                print("Always authorized")
                break
            default:
                print("Default")
        }
    }
}
