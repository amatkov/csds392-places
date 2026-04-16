//
//  ContentView.swift
//  CWRUPlaces
//
//  Created by Gus on 4/15/26.
//

import SwiftUI
import MapKit
import Foundation

struct LocationResponse: Codable {
    let locations: [PointOfInterest]
}

struct PointOfInterest : Codable, Identifiable {
    var id = UUID()
    var user:String
    var label:String
    private var lat:Double
    private var lng:Double
    var coordinate:CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: lat, longitude: lng)
    }
    enum CodingKeys: String, CodingKey {
        case user, label, lat, lng
    }
}

struct LocationPost : Encodable {
    let user = Bundle.main.object(forInfoDictionaryKey:"NETWORK_ID") as? String ?? "abc123"
    let pass = Bundle.main.object(forInfoDictionaryKey:"STUDENT_ID")
        as? String ?? "1234567"
    var lat:Double
    var lng:Double
    var label:String
}

struct CASLabLocation {
    func getLocations() async -> [PointOfInterest]? {
        let urlString = "https://caslab.case.edu/392/map.php"
        let session = URLSession.shared
        if let url = URL(string: urlString) {
            
            let request = URLRequest(url: url)
            do {
                let (data, _) = try await session.data(for: request)
                let decoder = JSONDecoder()
                let wrapper = try decoder.decode(LocationResponse.self, from: data)
                return wrapper.locations
            } catch {print(error)}
        }
        return nil
    }
    
    func sendLocation(label:String) async -> Void {
        let locationManager = LocationManager.shared
        do {
            if let location = try await locationManager.getLocation() {
                let post = LocationPost(lat: location.coordinate.latitude, lng: location.coordinate.longitude, label: label)
                let urlString = "https://caslab.case.edu/392/map.php"
                let session = URLSession.shared
                if let url = URL(string: urlString) {
                    var request = URLRequest(url: url)
                    let encoder = JSONEncoder()
                    let data = try encoder.encode(post)
                    request.httpMethod = "POST"
                    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
                    request.httpBody = data
                    let task = session.dataTask(with: request) { (data, response, error) in
                        
                    }
                    task.resume()
                }
            }
        } catch {print(error)}
    }
}

struct ContentView: View {
    @State private var input: String = ""
    private let locationManager = LocationManager.shared
    let lab = CASLabLocation()
    @State var locations:[PointOfInterest] = []
    
    func loadLocations() {
        Task {
            if let response = await lab.getLocations() {
                self.locations = response
            }
        }
    }
    
    func sendLocation() {
        Task {
            await lab.sendLocation(label: self.input)
        }
    }
    
    var body: some View {
        VStack(spacing:0) {
            Map {
                ForEach(locations) { location in
                    Annotation(location.id.uuidString, coordinate: location.coordinate){
                        Image(systemName: "person.crop.circle")
                        Text(location.user)
                        Text(location.label)
                    }
                    .annotationTitles(.hidden)
                }
            }
            HStack {
                TextField("Type Location Label Here...", text: $input)
                    .padding()
                Button(action: {sendLocation()}) {
                    Image(systemName: "plus")
                        .padding()
                }
            }
        }
        .onAppear() {
            locationManager.requestPermission()
            self.loadLocations()
            let timer = Timer.scheduledTimer(withTimeInterval: 30.0, repeats: true) { timer in
                self.loadLocations()
            }
        }
    }
}

#Preview {
    ContentView()
}
