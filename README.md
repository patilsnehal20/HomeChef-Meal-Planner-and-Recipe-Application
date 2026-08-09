# 🍳 HomeChef — AI-Powered Meal Planner & Recipe App

**HomeChef** is a Flutter-based Android application that combines **recipe discovery, personalized nutrition, weekly meal planning, reminders, and AI assistance** in one platform.

It helps users decide what to cook, find recipes using available ingredients, understand their daily nutrition goals, plan meals for the week, and get AI-powered cooking and nutrition assistance.

---

## 📌 Problem Statement

People often struggle with:

* Deciding what to cook every day
* Planning weekly meals
* Understanding their calorie and nutrition requirements
* Finding recipes using ingredients available at home
* Remembering meal times
* Following cooking instructions while preparing food
* Getting quick cooking and nutrition advice

Most recipe apps focus mainly on recipe discovery without combining these features into one personalized platform.

---

## 💡 Solution

HomeChef provides an integrated solution where users can:

* Create a personalized nutrition profile
* Calculate daily calorie and macronutrient goals
* Search and filter recipes
* Find recipes using available ingredients
* Save favourite recipes
* Plan breakfast, lunch, and dinner for the entire week
* Set meal-time reminders
* Listen to recipe instructions using Text-to-Speech
* Track nutrition progress visually
* Ask an AI chatbot cooking and nutrition questions

---

# ✨ Key Features

### 🔐 Authentication & Profile

* Firebase email/password authentication
* Personalized onboarding
* Profile image upload, crop and compression
* Personal and nutrition information

### 🥗 Personalized Nutrition

Calculates daily goals using the **Mifflin-St Jeor BMR formula** based on:

* Age, weight and height
* Gender
* Activity level
* Diet preference

Tracks:

**Calories • Protein • Carbs • Fat • Water**

### 🍲 Recipe Discovery

* Recommended recipes
* Real-time recipe search
* Cuisine, diet and difficulty filters
* Ingredient-based recipe finder
* Detailed ingredients and cooking steps
* Adjustable serving count

### ❤️ Favourites

* Add/remove favourite recipes
* Real-time Firestore synchronization

### 📅 Weekly Meal Planner

* Plan Breakfast, Lunch and Dinner
* Monday–Sunday weekly planning
* Daily calorie progress
* Custom meal times
* Automatic daily meal reminders

### 🔊 Text-to-Speech

Reads recipe instructions aloud using `flutter_tts`, allowing users to cook hands-free.

### 🤖 AI Cooking Assistant

Integrated **Google Gemini 2.5 Flash** chatbot for cooking and nutrition-related questions with error handling and fallback responses.

### 🔔 Notifications

* Firebase Cloud Messaging for push notifications
* Local notifications for scheduled meal reminders
* Timezone-aware scheduling

### 📊 Analytics

Firebase Analytics tracks:

* `app_open`
* `recipe_view`
* Screen navigation using `FirebaseAnalyticsObserver`

---

# 🛠️ Tech Stack

| Technology                      | Purpose                         |
| ------------------------------- | ------------------------------- |
| **Flutter & Dart**              | Android application development |
| **Firebase Authentication**     | User authentication             |
| **Cloud Firestore**             | NoSQL database                  |
| **Firebase Cloud Messaging**    | Push notifications              |
| **Firebase Analytics**          | Usage and engagement tracking   |
| **Google Gemini 2.5 Flash**     | AI chatbot                      |
| **flutter_tts**                 | Text-to-Speech                  |
| **flutter_local_notifications** | Meal reminders                  |
| **timezone**                    | Notification scheduling         |
| **fl_chart**                    | Nutrition visualization         |
| **image_picker**                | Profile image selection         |
| **image_cropper**               | Image cropping                  |

---

# 🏗️ Architecture

HomeChef follows a **Flutter + Firebase architecture** with external AI API integration.

```text
                    ┌───────────────────┐
                    │    HomeChef App   │
                    │   Flutter + Dart  │
                    └─────────┬─────────┘
                              │
          ┌───────────────────┼───────────────────┐
          ▼                   ▼                   ▼
 ┌────────────────┐  ┌────────────────┐  ┌─────────────────┐
 │ Firebase Auth  │  │ Cloud Firestore│  │ Firebase FCM   │
 │                │  │                │  │                │
 │ Login/Register │  │ Users          │  │ Push Alerts    │
 │ Session        │  │ Recipes        │  │ Notifications  │
 └────────────────┘  │ Favourites    │  └─────────────────┘
                     │ Meal Planner  │
                     └───────┬────────┘
                             │
                    ┌────────┴────────┐
                    ▼                 ▼
             ┌─────────────┐   ┌────────────────┐
             │ Gemini API  │   │ Local Services │
             │ AI Chatbot  │   │ TTS + Alerts   │
             └─────────────┘   └────────────────┘
```

---

# 🗄️ Database

### `users`

```text
users/{uid}
```

Stores:

```text
age, weight, height, gender
activity, diet
calories, protein, carbs, fat, water
profileImageBase64
fcmToken
mealPlanner
```

### `favourites`

```text
users/{uid}/favourites/{recipeId}
```

Stores favourite recipe information and timestamp.

### `recipes`

```text
recipes/{recipeId}
```

Stores:

```text
name
image
cuisine
diet
difficulty
cookingTime
calories
ingredients[]
steps[]
```

---

# 📁 Project Structure

```text
homechef/
│
├── android/
├── assets/
│
├── lib/
│   ├── main.dart
│   ├── screens/
│   │   ├── login/
│   │   ├── register/
│   │   ├── onboarding/
│   │   ├── home/
│   │   ├── ingredient_finder/
│   │   ├── all_recipes/
│   │   ├── recipe_detail/
│   │   ├── meal_planner/
│   │   ├── profile/
│   │   └── favourites/
│   │
│   ├── services/
│   ├── models/
│   ├── widgets/
│   └── utils/
│
├── pubspec.yaml
├── firebase.json
├── firestore.rules
└── README.md
```

---

# 🚀 Setup

### 1. Clone the repository

```bash
git clone https://github.com/<your-username>/homechef.git
cd homechef
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Configure Firebase

Enable the following Firebase services:

* Authentication
* Cloud Firestore
* Cloud Messaging
* Analytics

Then configure Firebase:

```bash
flutterfire configure
```

### 4. Configure Gemini API

Add your **Gemini API key** using a secure configuration method.

> ⚠️ Never commit API keys or other sensitive credentials to GitHub.

### 5. Run the application

```bash
flutter doctor
flutter run
```

---

# ⭐ Key Highlights

* 📱 Complete Flutter Android application
* 🔥 Firebase-based authentication and cloud database
* 🤖 Gemini 2.5 Flash AI integration
* 🥗 Personalized calorie and macronutrient calculation
* 🥕 Ingredient-based recipe discovery
* 📅 Full weekly meal planning
* 🔔 Push and scheduled local notifications
* 🔊 Text-to-Speech cooking instructions
* 📊 Nutrition visualization using charts
* ❤️ Real-time favourite synchronization
* 📈 Firebase Analytics integration
* ☁️ Cloud-based user and recipe management

---

# 🔮 Future Enhancements

* 🤖 AI-generated personalized meal plans
* 📷 AI-based ingredient recognition using camera
* 🛒 Automatic grocery list generation
* 📊 Advanced nutrition and health reports
* 🎙️ Voice-based AI cooking assistant
* 🌐 Multi-language recipes and instructions
* 🧠 Personalized recipe recommendations
* 🏃 Fitness/health platform integration
* 📴 Offline recipe access
* 👥 Recipe and meal-plan sharing

---

# 🎯 Project Impact

HomeChef brings together:

Recipe Discovery
       +
Personalized Nutrition
       +
Ingredient-Based Search
       +
Weekly Meal Planning
       +
Smart Reminders
       +
Text-to-Speech
       +
AI Assistance

into a single application, demonstrating practical skills in **Flutter development, Firebase, NoSQL database design, REST API integration, AI integration, notifications, data visualization, and personalized application logic.**

---

