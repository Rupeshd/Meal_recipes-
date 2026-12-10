# Recipe Explorer

A Flutter app for browsing recipes by category, searching meals, reading full recipes and saving favorites on the device. Recipe data comes from [TheMealDB](https://www.themealdb.com/api.php) (free test key `1`).

**Author:** Dahal Rupesh
**Student ID:** 2024591016
**Course:** Mobile App Design 2026-2 Semester, Final Project, Kyungsung University

## Features

- **Home:** search bar, quick-action buttons, your favorites row and all meal categories in a grid
- **Meal list:** meals of the selected category, with thumbnail and name
- **Meal detail:** image, name, category, area, ingredients with measures and cooking instructions
- **Search:** find meals by name, with a clear message when nothing is found
- **Favorites:** heart icon on the detail screen; favorites are saved with `shared_preferences` and are still there after the app is closed and reopened
- **Bottom navigation bar** with three tabs: Home, Search, Favorites
- **Loading and error states:** a loading indicator while data loads, and a readable error message with a Retry button if the request fails
- **About dialog** with my name, student ID and photo
- **Personalization:** own app name, teal color theme built with `ThemeData` and `ColorScheme.fromSeed`

### Bonus features

- Random meal button ("Surprise")
- Dark mode switch
- Pull-to-refresh on the Home and Meal list screens

## How to run

```
flutter pub get
flutter run
```

An internet connection is required. The app was tested on the Android emulator.

## Project structure

```
lib/
  main.dart                 app, theme and bottom navigation
  app_config.dart           app name, seed color, dark mode switch
  models/
    category.dart           Category model (fromJson)
    meal.dart               Meal model (fromJson, toJson)
  services/
    meal_api.dart           all API calls to TheMealDB
    favorites_storage.dart  saves and loads favorites (shared_preferences)
  screens/
    home_screen.dart
    meal_list_screen.dart
    meal_detail_screen.dart
    search_screen.dart
    favorites_screen.dart
  widgets/
    meal_card.dart          recipe row used by three screens
    safe_image.dart         image with a fallback icon
    state_views.dart        error view with Retry, empty-state message
    about_dialog.dart       About dialog
```

## How it works

- API calls are only in `MealApi`. Screens never use `http` or raw JSON.
- `Category.fromJson` and `Meal.fromJson` convert JSON into objects. `Meal.fromJson` collects the 20 separate `strIngredientN` / `strMeasureN` fields into one list.
- Empty search results come back as `{"meals": null}`, which is turned into an empty list.
- Every screen uses `setState` with three states: loading, error and data.
- Favorites store the meal id, name and image. The full recipe is loaded again from the API when you open it.

## Packages

- `http` for API calls
- `shared_preferences` for saving favorites

## Some Screenshot of the app 
## Home page
  ![Home Page](Screenshots/home.png)

## meal list
  ![meal list ](Screenshots/list.png)

## meal recipe
  ![meal recipe](Screenshots/meal.png)

## favourite
  ![favourite](Screenshots/favourite.png)

