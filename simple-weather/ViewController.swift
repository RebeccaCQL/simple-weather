//
//  ViewController.swift
//  simple-weather
//
//  Created by Chase Choi on 2025/8/2.
//

import UIKit

class ViewController: UIViewController {

    struct Weather: Codable {
        struct Location: Codable {
            let city: String
            let country: String
        }
        
        struct Condition: Codable {
            let description: String
            let temperature: Double
            
            enum CodingKeys: String, CodingKey {
                case description = "condition"
                case temperature = "temperature_c"
            }
        }
        let location: Location
        let condition: Condition
    }
    
    private let temperatureLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "--"
        label.textAlignment = .center
        label.font = UIFont.systemFont(ofSize: 100)
        return label
    }()

    private let refreshButton: UIButton = {
       let button = UIButton(type: .system)
        button.setTitle("Refresh", for: .normal)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button 
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        setupUI()
        configureButton()
    }

    @objc private func refreshButtonTapped() {
        // Handle the button tap
        print("Refresh button tapped")
        
        requestWeather()
    }

    private func setupUI() {
        view.backgroundColor = UIColor.systemBackground
        view.addSubview(refreshButton)
        view.addSubview(temperatureLabel)

        NSLayoutConstraint.activate([
            refreshButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            refreshButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),

            temperatureLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            temperatureLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    private func configureButton() {
        refreshButton.addTarget(self, action: #selector(refreshButtonTapped), for: .touchUpInside)   
    }
    
    private func requestWeather() {
        guard let url = URL(string: "https://688e0ab9a459d5566b13e3a2.mockapi.io/api/v1/weather") else {
            print("Invalid URL")
            return
        }
        
        let task = URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let self else { return }
            if let error = error {
                print("Request error:", error)
                return
            }
            
            guard let data = data else {
                print("No data received")
                return
            }
            let responseText = String(data: data, encoding: .utf8)
            print("Response: \(String(describing: responseText))")
            do {
                let weatherList = try JSONDecoder().decode([Weather].self, from: data)
                for weather in weatherList {
                    print("Location: \(weather.location), Condition: \(weather.condition)")
                    DispatchQueue.main.async {
                        self.updateWeatherUI(weather: weather)
                    }
                }
            } catch {
                print("Decoding error:", error)
            }
        }
        
        task.resume()
    }
    
    private func updateWeatherUI(weather: Weather) {
        temperatureLabel.text = "\(weather.condition.temperature)" + "°C"
    }
}

