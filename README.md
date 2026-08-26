# 🍳 HomeChef — AI-Powered Meal Planner & Recipe App

**HomeChef** is a Flutter-based Android application that combines **recipe discovery, personalized nutrition, weekly meal planning, meal reminders, and AI-powered assistance** in a single platform.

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

These challenges often require users to rely on multiple applications or manually manage their meals and nutrition information.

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

### 👤 User Management

- Secure login and registration using Firebase Authentication
- Personalized user profiles
- Stores personal and nutrition data in Cloud Firestore
- Profile image upload, cropping, compression, and Base64 storage

### 🍲 Recipe System

- Browse recipes stored in Cloud Firestore
- Search recipes by name
- Filter by cuisine, diet, and difficulty
- Find recipes using available ingredients
- View detailed recipe information
- Ingredients and step-by-step cooking instructions
- Recipe images, calories, cooking time, and difficulty
- Adjustable serving count in the recipe view

### 🔊 Voice Cooking Instructions

- Text-to-Speech support using `flutter_tts`
- Reads recipe instructions aloud
- Hands-free cooking experience
- Start and stop voice instructions

### 📅 Smart Meal Planner

- Plan Breakfast, Lunch, and Dinner
- Weekly planning from Monday to Sunday
- Stores meal plans in Firestore
- Select recipes for individual meal slots
- Displays selected day's planned meal calories against the user's daily calorie goal
- Custom meal times
- Scheduled daily meal reminders

### 🥗 Personalized Nutrition

- Calculates daily calorie goals using the Mifflin-St Jeor BMR formula
- Considers age, weight, height, gender, and activity level
- Calculates Protein, Carbohydrate, Fat, and Water goals
- Displays nutrition progress visually
- Macro breakdown using `fl_chart`

### 💡 Health Tips

- Auto-scrolling health tips carousel
- Displays multiple health tips using `PageView` and `Timer`
- Animated page indicators

### ❤️ Favourite Recipes

- Add and remove recipes from favourites
- Stores favourites in Firestore
- Real-time favourite list using `StreamBuilder`
- Recently added favourites displayed first

### 🤖 AI Cooking & Nutrition Assistant

- AI chatbot available throughout the application
- Uses Google Gemini 2.5 Flash REST API
- Supports cooking and nutrition-related questions
- Typing indicator while waiting for responses
- Error handling with fallback responses

### 🔔 Notifications

- Firebase Cloud Messaging (FCM) for push notifications
- Stores device FCM token in Firestore
- Background notification handling
- Local notifications for scheduled meal reminders
- Timezone-aware notification scheduling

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
                              ┌──────────────────────────┐
                              │        HomeChef          │
                              │   Flutter + Dart App     │
                              └────────────┬─────────────┘
                                           │
                    ┌──────────────────────┼──────────────────────┐
                    │                      │                      │
                    ▼                      ▼                      ▼
          ┌─────────────────┐    ┌──────────────────┐    ┌─────────────────┐
          │ User Interface  │    │ Application      │    │ External        │
          │                 │    │ Logic & Services │    │ Services        │
          │                 │    │                  │    │                 │
          │ • Authentication│    │ • Nutrition      │    │ • Gemini AI API │
          │ • Home Dashboard│    │   Calculation    │    │ • Text-to-Speech│
          │ • Recipe Search │    │ • Meal Planning  │    │ • Local         │
          │ • Recipe Details│    │ • Recipe Search  │    │   Notifications │
          │ • Favourites    │    │ • Image Handling │    │                 │
          │ • Meal Planner  │    │ • Reminder       │    └─────────────────┘
          │ • Profile       │    │   Scheduling     │
          │ • AI Chatbot    │    └────────┬─────────┘
          └────────┬────────┘             │
                   │                      │
                   └──────────┬───────────┘
                              │
                              ▼
                   ┌──────────────────────┐
                   │       Firebase       │
                   │ Backend as a Service │
                   └──────────┬───────────┘
                              │
          ┌───────────────────┼────────────────────┬───────────────────┐
          │                   │                    │                   │
          ▼                   ▼                    ▼                   ▼
 ┌─────────────────┐ ┌─────────────────┐ ┌─────────────────┐ ┌─────────────────┐
 │ Firebase Auth   │ │ Cloud Firestore │ │ Firebase Storage│ │ Firebase Cloud  │
 │                 │ │                 │ │                 │ │ Messaging       │
 │ Login/Register  │ │ • User Data     │ │ Profile Images  │ │ Push            │
 │ User Session    │ │ • Recipes       │ │                 │ │ Notifications   │
 └─────────────────┘ │ • Favourites    │ └─────────────────┘ │ FCM Token       │
                     │ • Meal Plans    │                     └─────────────────┘
                     │ • Nutrition Data│
                     └─────────────────┘

                              │
                              ▼
                     ┌─────────────────┐
                     │ Firebase        │
                     │ Analytics       │
                     │                 │
                     │ User Activity & │
                     │ Usage Analysis  │
                     └─────────────────┘



### Main Application Flow

User → Flutter UI → Application Logic & Services → Firebase / External Services → Response / Data → Flutter UI

#### Key Functional Flows

- **Login & Registration:** Flutter UI → Firebase Authentication → User Session → Home Dashboard

- **Recipe Discovery:** Flutter UI → Cloud Firestore → Recipe Data → Recipe Details

- **Favourites:** Flutter UI → Cloud Firestore → Real-time Updates → Favourite Recipes

- **Meal Planning:** Flutter UI → Meal Planning & Nutrition Logic → Cloud Firestore → Meal Plan & Calorie Progress

- **Profile Image:** Flutter UI → Image Picker & Cropper → Firebase Storage → Profile Image

- **AI Assistant:** Chatbot UI → Gemini 2.5 Flash API → AI Response → Chatbot UI

- **Meal Reminders:** Meal Planner → Notification Scheduling → Local Notifications

- **Push Notifications:** Firebase Cloud Messaging → Device Notification Handling

- **Analytics:** Application Usage → Firebase Analytics → Firebase Console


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
users/{uid}/favorites/{recipeId}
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
lib/
│
├── main.dart
├── home_page.dart
├── login.dart
├── register.dart
├── profile.dart
├── onboarding.dart
├── meal_planner_screen.dart
├── recipe_screen.dart
├── recipe_detail_screen.dart
├── firebase_service.dart
├── user_model.dart
├── calculator.dart
├── storage_service.dart
├── favourite_screen.dart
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

* Complete Flutter Android application
* Firebase-based authentication and cloud database
* Gemini 2.5 Flash AI integration
* Personalized calorie and macronutrient calculation
* Ingredient-based recipe discovery
* Full weekly meal planning
* Push and scheduled local notifications
* Text-to-Speech cooking instructions
* Nutrition visualization using charts
* Real-time favourite synchronization
* Firebase Analytics integration
* Cloud-based user and recipe management

---

# 🎬 App Demo & Screenshots

<img width="343" height="745" alt="588054551-fe72445c-72ea-46f7-898b-ab540d267f35" src="https://github.com/user-attachments/assets/bf95e33c-15f4-4de1-ba59-4dde54372689" />
<img width="356" height="747" alt="588054549-2720b745-93f9-498f-947e-d80fbb264bb4" src="https://github.com/user-attachments/assets/81e7871c-0487-4fce-bae7-35fbd296a145" />
<img width="351" height="749" alt="588054542-62b5a2ec-d4d5-4002-874f-01451d277f1e" src="https://github.com/user-attachments/assets/15cc9fa6-2284-49b0-816a-3d8b68f378d9" />
<img width="349" height="750" alt="588054538-ecfc7e56-ac99-4fc1-b2e9-e1877086d090" src="https://github.com/user-attachments/assets/b43ae565-d1ce-4165-838c-371758148255" />
<img width="347" height="748" alt="588054533-be7b2a99-79e4-431a-a596-e0ebcb6c7009" src="https://github.com/user-attachments/assets/2303343d-6ea2-4e1a-90d5-be0a51918dee" />
<img width="354" height="754" alt="588054529-43fe006b-b51c-48a5-94de-bb071442f822" src="https://github.com/user-attachments/assets/c3f25278-e8af-4955-831e-847a2734d90f" />
<img width="343" height="740" alt="588054527-d709fc02-1cee-466a-a125-8f80ac247c04" src="https://github.com/user-attachments/assets/38c9038d-a21a-400e-81fa-064ef35ad22f" />
<img width="352" height="740" alt="588054524-4f6ef428-9f64-4565-b00a-06f22ce6ae7b" src="https://github.com/user-attachments/assets/6a4517e4-6c15-4e0b-a0ad-c82b3b93220e" />
<img width="346" height="742" alt="588054519-8242be02-e871-4254-96c3-6f9137415180" src="https://github.com/user-attachments/assets/f30f266c-8be3-48ac-975f-3fccddaf6534" />
<img width="345" height="745" alt="588054510-06184506-dfc0-46da-8052-fd9623759f2d" src="https://github.com/user-attachments/assets/1706a096-ed5e-4a81-b4a8-9a4f39a8ea7a" />
<img width="349" height="739" alt="588054504-056737cc-419f-4600-b6de-cde7fde848e3" src="https://github.com/user-attachments/assets/643630ce-8118-4e30-822f-e3370458f641" />
<img width="354" height="738" alt="588054500-fe36d962-6ff4-48df-aae7-8a22d28ca1b6" src="https://github.com/user-attachments/assets/df2c6e43-9372-4612-ac0e-509a48bed74a" />
<img width="349" height="746" alt="588054496-8369ad20-4c34-41c5-a79f-a793b664e142" src="https://github.com/user-attachments/assets/c2cd17d7-2ae5-4e04-af61-7c71a8f5e05e" />
<img width="344" height="738" alt="588054494-9b8f6eb8-f4a9-43f9-a83b-03b64579b2b4" src="https://github.com/user-attachments/assets/65172681-d597-454c-804e-0c0bdfdba87b" />
<img width="353" height="745" alt="588054485-c83b1ef2-2c0f-499a-8994-1ce4b1b14fcb" src="https://github.com/user-attachments/assets/7417ea03-4859-4504-9490-4b86cf8daf48" />
<img width="353" height="736" alt="588054480-e8923c4f-c463-42c2-82bb-c949165e9320" src="https://github.com/user-attachments/assets/719d8ecf-618e-4320-bbf2-b0ff0baebe52" />
<img width="343" height="752" alt="588054472-4ddfda6f-ec87-43d1-8be2-4b0b0fda3784" src="https://github.com/user-attachments/assets/64765958-cba8-4ccf-96df-60cb6567fb97" />
<img width="347" height="740" alt="588054463-5f6dbbb4-c941-495f-96ee-4d0b3ff8da54" src="https://github.com/user-attachments/assets/1e989432-ae04-4155-8861-e1334134ac63" />
<img width="351" height="747" alt="588054446-5e52f8cc-adc0-4c10-89cf-d4b7d2a0eb81" src="https://github.com/user-attachments/assets/ffd8eb4f-d719-4ceb-8107-eef52e94dc62" />



Demo Video Link - https://drive.google.com/file/d/1VAsA7flyukgGtjm_FwjRs17BcAAvZURb/view?usp=sharing

---

# 🔮 Future Enhancements

* AI-generated personalized meal plans
* AI-based ingredient recognition using camera
* Automatic grocery list generation
* Advanced nutrition and health reports
* Voice-based AI cooking assistant
* Multi-language recipes and instructions
* Personalized recipe recommendations
* Fitness/health platform integration
* Offline recipe access
* Recipe and meal-plan sharing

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

