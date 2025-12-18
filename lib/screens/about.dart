import 'package:flutter/material.dart';

class AboutGame extends StatelessWidget {
  const AboutGame({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        backgroundColor: Colors.redAccent,
        title: const Text('About Tuklasanon'),
        centerTitle: true,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Game Title
              Center(
                child: Text(
                  'TUKLASANON: Panaw sa Kahibalo',
                  style: TextStyle(
                    fontSize: screenWidth < 360 ? 20 : 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.amberAccent,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 16),

              // Game Description in Bisaya
              Card(
                color: Colors.grey[850],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'Ang "Tuklasanon" usa ka 2D adventure-learning game diin ikaw mo-adventure ug makakat-on sa Java programming language. '
                    'Sa matag level, naa kay kalaban ug kinahanglan nimo sulbaron ang mga quizzes nga ihatag sa kalaban. '
                    'Ang imong goal: makompleto ang tanan nga challenges, masabtan ang programming concepts, ug mahimong mas maalamon sa coding.',
                    style: TextStyle(
                      fontSize: screenWidth < 360 ? 14 : 16,
                      color: Colors.white70,
                      height: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // User Flow Section
              Text(
                'Unsaon pag-dula ag tuklasanon:',
                style: TextStyle(
                  fontSize: screenWidth < 360 ? 18 : 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.amberAccent,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                color: Colors.grey[850],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.play_arrow, color: Colors.redAccent),
                        title: const Text('1. Sugdi ang Duwa', style: TextStyle(color: Colors.white70)),
                        subtitle: const Text('e tap ang button nnga sugdi ang duwa para masugdan ang imong journey of knowledge.', style: TextStyle(color: Colors.white54)),
                      ),
                      ListTile(
                        leading: const Icon(Icons.school, color: Colors.redAccent),
                        title: const Text('2. Mag Solve ug Quizzes', style: TextStyle(color: Colors.white70)),
                        subtitle: const Text('Pilia ang tama nga answer sa quizzes para maka continue ka sa sunod nga level.', style: TextStyle(color: Colors.white54)),
                      ),
                      ListTile(
                        leading: const Icon(Icons.favorite, color: Colors.redAccent),
                        title: const Text('3. Bantayi ang Health', style: TextStyle(color: Colors.white70)),
                        subtitle: const Text('Kung mahurot ang imong health, mapildi ka ug mubalik sa previous level.', style: TextStyle(color: Colors.white54)),
                      ),
                      ListTile(
                        leading: const Icon(Icons.lightbulb, color: Colors.redAccent),
                        title: const Text('4. Gamita ang imong Knowledge', style: TextStyle(color: Colors.white70)),
                        subtitle: const Text('Gamita ang imong knowledge sa Java para mas dali nimo ma solve ang mga challenges.', style: TextStyle(color: Colors.white54)),
                      ),
                      ListTile(
                        leading: const Icon(Icons.emoji_emotions, color: Colors.redAccent),
                        title: const Text('5. Enjoy!', style: TextStyle(color: Colors.white70)),
                        subtitle: const Text('Lingawa ang immersive 2D environment samtang naa makabalo ka sa java programming language.', style: TextStyle(color: Colors.white54)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Closing Message
              Center(
                child: Text(
                  'Sugdi na ang imong panaw ug tuklasa ang kahibalo!',
                  style: TextStyle(
                    fontSize: screenWidth < 360 ? 18 : 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.redAccent,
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
