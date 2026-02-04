# ScholarConnect

A comprehensive Flutter mobile application for scholarship management with admin authentication, user browsing, and application submission capabilities.

## Features

### For Users (No Login Required)
- Browse all available scholarships
- Search and filter scholarships
- View detailed scholarship information
- Submit applications with documents
- View announcements

### For Admins
- Secure authentication with role-based access
- Post and manage scholarships
- Review and manage applications
- Post announcements
- View statistics and analytics

## Tech Stack

- **Framework**: Flutter 3.10+
- **State Management**: Riverpod
- **Backend**: Supabase (Auth, Database, Storage)
- **Routing**: GoRouter
- **UI**: Material Design 3 with Google Fonts
- **Animations**: Flutter Animate

## Prerequisites

- Flutter SDK (3.10 or higher)
- Dart SDK (3.10 or higher)
- A Supabase account and project

## Setup Instructions

### 1. Clone the Repository

```bash
git clone <repository-url>
cd scholarship_jona
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Set Up Supabase

#### Create a Supabase Project
1. Go to [supabase.com](https://supabase.com)
2. Create a new project
3. Note your project URL and anon key

#### Run the Database Schema
1. Open the Supabase SQL Editor
2. Copy the contents of `supabase/schema.sql`
3. Execute the SQL script

This will create:
- Tables: `profiles`, `scholarships`, `applications`, `announcements`
- Storage buckets: `scholarship-images`, `application-files`
- Row Level Security (RLS) policies
- Triggers for automatic profile creation

### 4. Configure Environment Variables

Edit `lib/core/constants/env.dart` and add your Supabase credentials:

```dart
class Env {
  static const String supabaseUrl = 'YOUR_SUPABASE_URL';
  static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
}
```

### 5. Run the Application

```bash
flutter run
```

## Creating the First Admin

1. Run the application
2. Navigate to Admin Login
3. Sign up with an email and password
4. Go to your Supabase dashboard → Table Editor → `profiles`
5. Find your user and change the `role` column from `user` to `admin`
6. Log out and log back in

## Project Structure

```
lib/
├── core/
│   ├── constants/      # App colors, environment variables
│   ├── theme/          # App theme configuration
│   ├── router/         # GoRouter configuration
│   ├── services/       # Storage service
│   ├── providers/      # Theme and storage providers
│   └── widgets/        # Reusable widgets
├── features/
│   ├── scholarship/
│   │   ├── data/
│   │   │   ├── models/         # Scholarship model
│   │   │   └── repositories/   # Scholarship repository
│   │   ├── providers/          # Scholarship providers
│   │   └── presentation/
│   │       ├── screens/        # Home, Detail screens
│   │       └── widgets/        # Scholarship card
│   ├── application/
│   │   ├── data/
│   │   │   ├── models/         # Application model
│   │   │   └── repositories/   # Application repository
│   │   ├── providers/          # Application providers
│   │   └── presentation/
│   │       ├── screens/        # Application form screen
│   │       └── widgets/        # File upload widget
│   ├── announcement/
│   │   ├── data/
│   │   │   ├── models/         # Announcement model
│   │   │   └── repositories/   # Announcement repository
│   │   └── providers/          # Announcement providers
│   ├── auth/
│   │   ├── data/
│   │   │   ├── models/         # Profile model
│   │   │   └── repositories/   # Auth repository
│   │   ├── providers/          # Auth providers
│   │   └── presentation/
│   │       └── screens/        # Login screen
│   └── admin/
│       └── presentation/
│           └── screens/        # Admin dashboard, Manage screens
└── main.dart
```

## Database Schema

### Tables

#### profiles
- `id` (UUID, Primary Key)
- `email` (TEXT)
- `role` (TEXT) - 'admin' or 'user'
- `created_at` (TIMESTAMP)

#### scholarships
- `id` (UUID, Primary Key)
- `title` (TEXT)
- `description` (TEXT)
- `eligibility` (TEXT)
- `deadline` (TIMESTAMP)
- `benefits` (TEXT)
- `image_url` (TEXT, nullable)
- `created_at` (TIMESTAMP)
- `updated_at` (TIMESTAMP)

#### applications
- `id` (UUID, Primary Key)
- `scholarship_id` (UUID, Foreign Key)
- `applicant_name` (TEXT)
- `email` (TEXT)
- `phone` (TEXT)
- `address` (TEXT)
- `academic_info` (TEXT)
- `motivation` (TEXT)
- `file_urls` (TEXT[])
- `status` (TEXT) - 'under_review', 'accepted', 'rejected'
- `submitted_at` (TIMESTAMP)

#### announcements
- `id` (UUID, Primary Key)
- `title` (TEXT)
- `content` (TEXT)
- `created_at` (TIMESTAMP)

## Features in Detail

### User Flow
1. **Browse Scholarships**: Users can view all active scholarships in a grid layout
2. **Search**: Real-time search functionality
3. **View Details**: Expandable sections for description, eligibility, and benefits
4. **Apply**: Multi-step application form with file uploads
5. **Confirmation**: Success screen after submission

### Admin Flow
1. **Login**: Secure authentication with role verification
2. **Dashboard**: Overview of scholarships, applications, and announcements
3. **Post Scholarship**: Form with image upload
4. **Manage Applications**: View and update application status
5. **Post Announcements**: Quick announcement creation

## Security

- Row Level Security (RLS) enabled on all tables
- Admin-only access for scholarship management
- Public read access for scholarships and announcements
- Secure file storage with bucket policies

## Customization

### Theme
Edit `lib/core/constants/app_colors.dart` to change the color scheme.

### Fonts
Edit `lib/core/theme/app_theme.dart` to change the font family (currently using Outfit from Google Fonts).

## Troubleshooting

### Dependencies Not Found
Run `flutter pub get` and restart your IDE.

### Supabase Connection Issues
- Verify your URL and anon key in `env.dart`
- Check your internet connection
- Ensure RLS policies are correctly set up

### File Upload Failures
- Check Supabase storage bucket permissions
- Verify bucket names match in code and Supabase dashboard

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## License

This project is licensed under the MIT License.

## Support

For issues and questions, please open an issue on GitHub.
