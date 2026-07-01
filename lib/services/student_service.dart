import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/student.dart';

class StudentService {
  StudentService({FirebaseFirestore? firestore})
      : _students = (firestore ?? FirebaseFirestore.instance)
            .collection('students');

  final CollectionReference<Map<String, dynamic>> _students;

  Stream<Student?> watchStudent(String uid) {
    return _students.doc(uid).snapshots().map((snapshot) {
      if (!snapshot.exists || snapshot.data() == null) {
        return null;
      }
      return Student.fromMap(snapshot.data()!, uid);
    });
  }

  Future<Student?> getStudent(String uid) async {
    final snapshot = await _students.doc(uid).get();
    if (!snapshot.exists || snapshot.data() == null) {
      return null;
    }
    return Student.fromMap(snapshot.data()!, uid);
  }

  Future<void> saveStudent(Student student) async {
    final now = DateTime.now();
    final data = student.copyWith(
      createdAt: student.createdAt ?? now,
      updatedAt: now,
    );

    await _students.doc(student.uid).set(data.toMap(), SetOptions(merge: true));
  }
}
