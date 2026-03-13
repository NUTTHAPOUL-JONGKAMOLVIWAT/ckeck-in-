# Smart Class Check-in & Learning Reflection App

## 1. Problem Statement

In many university classes, instructors need a reliable way to confirm that students are physically present in class and actively participating in the learning session. Traditional attendance methods such as manual roll calls or sign-in sheets are time-consuming and prone to inaccuracies.

This application provides a simple mobile solution for students to check in to class using GPS location and QR code scanning. The system also allows students to submit short reflections about their learning experience.

The goal is to verify attendance and encourage student engagement during class sessions.

---

## 2. Target Users

Primary Users:
- University students attending classes.

Secondary Users (future extension):
- Instructors who want to monitor attendance and student feedback.

---

## 3. Goals of the System

The system aims to:

- Verify that students are physically present in the classroom.
- Record attendance using GPS location and QR code scanning.
- Encourage students to reflect on what they learned.
- Provide a simple and easy-to-use mobile application.

---

## 4. Core Features

### 4.1 Class Check-in (Before Class)

Students can check in before the class starts.

Steps:

1. Student presses the **Check-in** button.
2. The system records:
   - GPS location
   - Timestamp
3. The student scans the **class QR code**.
4. The student fills in the following information:
   - Topic covered in the previous class
   - Topic they expect to learn today
   - Mood before class

Mood Scale:

| Score | Mood |
|------|------|
| 1 | Very Negative |
| 2 | Negative |
| 3 | Neutral |
| 4 | Positive |
| 5 | Very Positive |

---

### 4.2 Finish Class (After Class)

After the class session ends, students complete a reflection.

Steps:

1. Student presses **Finish Class**.
2. The student scans the **QR code again**.
3. The system records the **GPS location**.
4. The student fills in:
   - What they learned today
   - Feedback about the class or instructor.

---

## 5. User Flow

1. User opens the mobile application.
2. The **Home Screen** appears.
3. User selects **Check-in**.
4. System retrieves **GPS location**.
5. User scans the **class QR code**.
6. User fills in the **check-in form**.
7. Data is saved locally.

After class:

8. User presses **Finish Class**.
9. System scans the **QR code again**.
10. GPS location is recorded.
11. User fills in the **learning reflection form**.
12. Data is saved locally.

---

## 6. Screens

The MVP application will include the following screens:

### Home Screen
- Button: Check-in
- Button: Finish Class

### Check-in Screen
- QR code scanner
- Input: Previous class topic
- Input: Expected topic today
- Mood selection (1–5)
- Submit button

### Finish Class Screen
- QR code scanner
- Input: What did you learn today
- Input: Feedback
- Submit button

---

## 7. Data Fields

### Check-in Data

- timestamp
- gps_latitude
- gps_longitude
- previous_class_topic
- expected_today_topic
- mood_score
- qr_code_value

### Finish Class Data

- timestamp
- gps_latitude
- gps_longitude
- learned_today
- class_feedback
- qr_code_value

---

## 8. Data Storage

For the MVP version, data will be stored locally using:

- SQLite  
or  
- Local storage

This allows the application to function without requiring a backend server.

---

## 9. Tech Stack

Mobile Framework:
- Flutter

Libraries:
- GPS location package
- QR code scanner package
- SQLite / local storage

Deployment:
- Firebase Hosting (for demo web version or landing page)

---

## 10. Future Improvements

Possible future improvements include:

- Cloud database integration (Firebase Firestore)
- Instructor dashboard
- Attendance analytics
- Student login system
- Real-time attendance tracking