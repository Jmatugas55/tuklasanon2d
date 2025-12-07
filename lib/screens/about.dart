import 'package:flutter/material.dart';

class AboutGame extends StatelessWidget {
  const AboutGame({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        backgroundColor: Colors.red,
        title: const Text('About Tuklasanon'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Game Title
              Text(
                'TUKLASANON: Panaw sa Kahibalo',
                style: TextStyle(
                  fontSize: screenWidth < 360 ? 20 : 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),

              // Game Description in Bisaya
              Text(
                'Ang "Tuklasanon" isa ka 2D adventure-learning game nga ikaw mo adventure ug makabalo sa Java programming language. '
                'each level, naa kay kalaban mag-solve ka ug mga quizzes nga e hatag sa kalaban. '
                'Ang imong goal is ang makompleto ang tanan nga challenges, masabtan ang programming concepts, ug mahimong mas maalamon sa coding.',
                style: TextStyle(
                  fontSize: screenWidth < 360 ? 14 : 16,
                  color: Colors.white70,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),

              // Gameplay Tips
              Text(
                'Gameplay Tips:',
                style: TextStyle(
                  fontSize: screenWidth < 360 ? 16 : 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '• Pilia ang tama nga answer sa quizzes aron maka procceed sa sunod lebel.\n'
                '• Bantayi ang imong health kay kung ma hurot, mapildi ka sa kalaban, ug mo balik ka sa una nga lebel.\n'
                '• Gamita ang imong knowledge sa Java aron mas dali nimo masulbad ang mga challenges.\n'
                '• Enjoy ang immersive 2D environment while nagkat-on ka.',
                style: TextStyle(
                  fontSize: screenWidth < 360 ? 14 : 16,
                  color: Colors.white70,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),

              // Closing
              Center(
                child: Text(
                  'Sugdi na ang imong panaw ug tuklasa ang kahibalo!',
                  style: TextStyle(
                    fontSize: screenWidth < 360 ? 16 : 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.amberAccent,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
