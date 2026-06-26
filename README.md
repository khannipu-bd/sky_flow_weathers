# 🌤️ SkyFlow Weather

A production-ready, intermediate-level Weather Application built with **Flutter** using **Clean Architecture** principles. This project demonstrates dynamic REST API integration, advanced asynchronous programming, and clean code best practices without relying on volatile API keys.


## Features

* **Dynamic REST API Integration:** Fetches real-time weather data dynamically using the open-source **Open-Meteo API**.
* **Chained API Requests (Geocoding):** Implements advanced logic to convert human-readable city names into geographic coordinates (Latitude/Longitude) before fetching weather details.
* **Clean Architecture:** Strictly adheres to the separation of concerns by dividing the project into **Data**, **Domain**, and **Presentation** layers.
* **Real-time Formatting:** Utilizes the `intl` package to display localized current date and time dynamically for each search.
* **Robust Error Handling:** Gracefully catches network anomalies, invalid city exceptions, and HTTP client issues to ensure zero app crashes.

## Architecture & Folder Structure

The project follows a modular **Clean Architecture** pattern to maximize maintainability and scalability:

lib/
│
├── data/                  # Data Layer (Network, Models, Repo Impl)
│   ├── models/            # JSON Parsing & Data Objects
│   └── repositories/      # Real REST API Implementation
│
├── domain/                # Domain Layer (Business Logic Contracts)
│   └── repositories/      # Abstract Repository Interfaces
│
└── presentation/          # Presentation Layer (UI & State)
    └── screens/           # Clean, split UI Components