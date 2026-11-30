# myportofolio_mobile
A new Flutter project.

### Tugas 9

1. @JsonSerializable(fieldRename: FieldRename.snake) itu hanya merubah nama fiel dart berubah menjadi snake_case agar sesuai dengan JSON Djang0. Sedangkan, includeToJson: false bisa untuk mencegah suatu field tertentu dikirm saat POST.

2. Future seharusnya diinisalisai di initState() sehingga request API tidak dipanggil secara berulang setiap build() dijalankan. ApiClient sebaiknya melempar ApiException daripada mengembalikan null, agar error pada HTTP bisa ditangani dan ditampilkan dengan jelas, tidak hanya dianggap sebagai data kosong.

3. SessionAuthentication:Menggunakan session serta cookie yang disimpan di browser, umumnya cocok untuk web Django.
Sedangkan TokenAuthentication: Menggunakan token pada header HTTP buat mengidentifikasi user/pengguna, cocok untuk aplikasi mobile. myportofolio_mobile menggunaakn TokenAutehtication karena flutter membutuhkan autentikasi melalui API tanpa bergantu pada session browser. SessionAuthentication tetap aktif pada Django unutk bisa mengakses melalui browser dan Django Rest Framework untuk tetap bisa menggunakan session.

4. build: Menjalankan pemeriksaan otomatis seperti formatting, static analysis, testing, dan converage dengan  melalui very_good_workflows, build_apk: menghasilkan APK release serta mengunggahnya sebagai artifact sehingga bisa diunduh.




## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
