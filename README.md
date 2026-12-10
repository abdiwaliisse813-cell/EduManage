# EduManage

EduManage is a responsive Flutter student administration demo for Android and
Web. It includes an administrator sign-in, a dashboard, student and teacher
profile management, attendance tracking, student results, and an about page.

## Run the application

Install Flutter with Android and Web support, then run these commands from the
project directory:

```shell
flutter pub get
flutter run -d chrome
```

For Android, start an emulator or connect a device and run:

```shell
flutter run
```

The demo administrator credentials are:

- Email: `admin@edumanage.edu`
- Password: `admin123`

## Data and project structure

Records are saved locally with `shared_preferences` and remain available after
the app is restarted on the same browser or device. The first launch seeds a
small set of sample students, teachers, attendance and results.

- `lib/models/records.dart` contains the student, teacher, attendance and result
  models.
- `lib/services/edu_repository.dart` owns local persistence and record
  operations.
- `lib/screens/login_screen.dart` contains administrator sign-in.
- `lib/screens/dashboard_screen.dart` contains the responsive navigation shell,
  dashboard and project information page.
- `lib/screens/management_screen.dart` contains validated CRUD forms and lists
  for the academic records.
- `lib/widgets/common_widgets.dart` contains shared presentation widgets.

## Verify

```shell
flutter analyze
flutter test
```
