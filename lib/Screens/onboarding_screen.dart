import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'home_screen.dart'; // Asegúrate de tener este archivo creado

class OnboardingScreen extends StatefulWidget {
  final String uid;
  const OnboardingScreen({Key? key, required this.uid}) : super(key: key);

  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  int currentStep = 0;
  String? name;
  List<String> goals = [];
  bool notificationsEnabled = false;
  TimeOfDay notificationTime = const TimeOfDay(hour: 8, minute: 0);
  final TextEditingController _nameController = TextEditingController();

  void nextStep() async {
    final userDoc = _firestore.collection('users').doc(widget.uid);

    if (currentStep == 1) {
      name = _nameController.text.trim();
      await userDoc.update({'name': name});
    } else if (currentStep == 2) {
      await userDoc.update({'goals': goals});
    } else if (currentStep == 3) {
      await userDoc.update({
        'notifications': {
          'enabled': notificationsEnabled,
          'time': notificationTime.format(context)
        }
      });
    } else if (currentStep == 4) {
      await userDoc.update({'onboardingCompleted': true});
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => HomeScreen(userUid: widget.uid)));
      return;
    }

    setState(() {
      currentStep++;
    });
  }

  Widget stepContent() {
    switch (currentStep) {
      case 0:
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              '¡Bienvenido/a a MindCare Bot!\nVamos a personalizar tu espacio seguro.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),
            ElevatedButton(onPressed: nextStep, child: const Text('Comenzar'))
          ],
        );
      case 1:
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              '¿Cómo te gustaría que te llamemos?',
              style: TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Escribe tu nombre',
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: nextStep, child: const Text('Siguiente'))
          ],
        );
      case 2:
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              '¿Qué te trae por aquí?',
              style: TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 10,
              children: ['Estrés', 'Diario', 'Relajación', 'Meditación']
                  .map((g) => ChoiceChip(
                        label: Text(g),
                        selected: goals.contains(g),
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              goals.add(g);
                            } else {
                              goals.remove(g);
                            }
                          });
                        },
                      ))
                  .toList(),
            ),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: nextStep, child: const Text('Siguiente'))
          ],
        );
      case 3:
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              '¿Creamos una rutina juntos?',
              style: TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 20),
            SwitchListTile(
              title: const Text('Activar notificaciones'),
              value: notificationsEnabled,
              onChanged: (val) {
                setState(() {
                  notificationsEnabled = val;
                });
              },
            ),
            const SizedBox(height: 10),
            ElevatedButton(
                onPressed: notificationsEnabled
                    ? () async {
                        TimeOfDay? picked = await showTimePicker(
                            context: context, initialTime: notificationTime);
                        if (picked != null) {
                          setState(() {
                            notificationTime = picked;
                          });
                        }
                        nextStep();
                      }
                    : nextStep,
                child: const Text('Siguiente'))
          ],
        );
      case 4:
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '¡Todo listo, $name!\nEste es tu espacio confidencial.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
                onPressed: nextStep, child: const Text('Empezar ahora'))
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: stepContent()),
    );
  }
}
