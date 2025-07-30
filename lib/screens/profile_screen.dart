// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';

// class ProfileScreen extends StatelessWidget {
//   const ProfileScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final user = FirebaseAuth.instance.currentUser;

//     return CupertinoPageScaffold(
//       CupertinoNavigationBar: CupertinoNavigationBar(
//         title: const Text('Profilo'),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(24),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               'Le mie informazioni',
//               style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 20),
//             if (user != null) ...[
//               Text('Nome: ${user.displayName ?? 'N/A'}'),
//               const SizedBox(height: 10),
//               Text('Email: ${user.email ?? 'N/A'}'),
//             ] else
//               const Text('Nessun utente loggato.'),
//             const Spacer(),
//             Center(
//               child: CupertinoButton.icon(
//                 onPressed: () async {
//                   await FirebaseAuth.instance.signOut();
//                   if (context.mounted) {
//                     Navigator.of(context).popUntil((route) => route.isFirst);
//                   }
//                 },
//                 icon: const Icon(Icons.logout),
//                 label: const Text('Logout'),
//                 style: CupertinoButton.styleFrom(
//                   backgroundColor: Colors.red,
//                   foregroundColor: Colors.white,
//                 ),
//               ),
//             )
//           ],
//         ),
//       ),
//     );
//   }
// }