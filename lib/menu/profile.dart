import 'package:flutter/material.dart';

class Profile extends StatelessWidget {
  Profile({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Profile'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Foto Profil
            CircleAvatar(
              radius: 50,
              backgroundImage: NetworkImage(
                  'https://www.thesprucepets.com/thmb/yCHyMw9ePY7Kak-1PWjQRMcV46Y=/2119x0/filters:no_upscale():strip_icc():focal(1058x0:1060x2)/BritishShorthair-5445e571780143dd80ec7d858d9ce1f6.jpg'
              ),
            ),
            SizedBox(height: 16),

            // Card Identitas Lengkap
            Card(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // Nama Lengkap
                    ListTile(
                      leading: Icon(Icons.badge),
                      title: Text('Nama Lengkap'),
                      subtitle: Text('Anisa Mutiara Tunggadewi'),
                    ),
                    Divider(),

                    // Kelas / No. Absen
                    ListTile(
                      leading: Icon(Icons.school),
                      title: Text('Kelas / No. Absen'),
                      subtitle: Text('XI PPLG 1 / 05'),
                    ),
                    Divider(),

                    // Bio Singkat
                    ListTile(
                      leading: Icon(Icons.info_outline),
                      title: Text('Bio'),
                      subtitle: Text(
                        'Siswi SMK RUS jurusan PPLG yang hobi menggambar dan sedang belajar pengembangan aplikasi mobile.',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}