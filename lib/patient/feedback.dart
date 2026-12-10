import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:herhealth/utils/shared_prefs_helper.dart';
import 'package:herhealth/colors.dart';

class feedback extends StatefulWidget {
  const feedback({super.key});

  @override
  State<feedback> createState() => feedbackState();
}

class feedbackState extends State<feedback> {
  double rating = 0;
  final TextEditingController feedbackController = TextEditingController();
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();
  bool _isSubmitting = false;

  Future<void> submitFeedback() async {
    if (rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a rating')),
      );
      return;
    } 
    
    if (feedbackController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your feedback')),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      // Get user info from local session (SharedPreferences)
      final String? uid = await SharedPrefsHelper.getUid();
      final String? userName = await SharedPrefsHelper.getFullName();
      final String? email = await SharedPrefsHelper.getEmail();

      // Save to Firebase Realtime Database
      final newFeedbackRef = _dbRef.child('feedbacks').push();
      await newFeedbackRef.set({
        'uid': uid ?? 'unknown_uid',
        'userName': userName ?? 'Anonymous User',
        'email': email ?? '',
        'rating': rating,
        'description': feedbackController.text.trim(),
        'timestamp': ServerValue.timestamp,
        'status': 'UNREAD', // Admin can mark it as read later
      });

      if (!mounted) return;
      
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green),
                SizedBox(width: 10),
                Text('Thank You!'),
              ],
            ),
            content: const Text('Your feedback has been submitted to the admin successfully.'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  if (mounted) {
                    setState(() {
                      rating = 0;
                      feedbackController.clear();
                    });
                  }
                },
                child: const Text('OK', style: TextStyle(color: colors.pink500, fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      );
    } catch (e) {
      debugPrint('Error submitting feedback: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to submit feedback: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  void dispose() {
    feedbackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(leading: Icon(Icons.feedback,size: 30,),
        automaticallyImplyLeading: false,
        backgroundColor: colors.pink400,
        title: Text("feedback",style: TextStyle(fontSize: 30),),),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Text(
                'Rate Your Experience',
                style: TextStyle(
                  color: Colors.pinkAccent,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Center(
              child: Text(
                'How was your experience with DocHealth?',
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return IconButton(
                  onPressed: () {
                    setState(() {
                      rating = index + 1.0;
                    });
                  },
                  icon: Icon(
                    index < rating
                        ? Icons.star
                        : Icons.star_border,
                    color: Colors.pinkAccent,
                    size: 35,
                  ),
                );
              }),
            ),
            Center(
              child: Text('$rating / 5 Stars'),
            ),
            const SizedBox(height: 30),
            const Text(
              'Write Your Feedback',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.pinkAccent
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: feedbackController,
              maxLines: 6,
              maxLength: 500,
              decoration: InputDecoration(
                hintText: 'Share your experience...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: Colors.black,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : submitFeedback,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.pink400,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                      )
                    : const Text(
                        'Submit Feedback',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}