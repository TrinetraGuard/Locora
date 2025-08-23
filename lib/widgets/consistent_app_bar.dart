import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ConsistentAppBar extends StatefulWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final bool showProfileAvatar;

  const ConsistentAppBar({
    super.key,
    this.title = "Locora",
    this.actions,
    this.showProfileAvatar = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  State<ConsistentAppBar> createState() => _ConsistentAppBarState();
}

class _ConsistentAppBarState extends State<ConsistentAppBar> {
  String? _displayName;
  String? _photoUrl;

  @override
  void initState() {
    super.initState();
    _hydrateUser();
  }

  Future<void> _hydrateUser() async {
    try {
      final current = FirebaseAuth.instance.currentUser;

      if (current != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(current.uid)
            .get();

        if (doc.data()?['name'] != null) {
          _displayName = doc['name'] as String?;
        }
        if (doc.data()?['profilePic'] != null) {
          _photoUrl = doc['profilePic'] as String?;
        }
      }

      if (_displayName == null && current?.displayName != null) {
        _displayName = current!.displayName!;
      }
      if (_photoUrl == null && current?.photoURL != null) {
        _photoUrl = current!.photoURL!;
      }

      if (!mounted) return;
      setState(() {
        _displayName = _displayName?.trim();
        _photoUrl = _photoUrl?.trim();
      });
    } catch (_) {
      final current = FirebaseAuth.instance.currentUser;
      if (!mounted) return;
      setState(() {
        _displayName = current?.displayName;
        _photoUrl = current?.photoURL;
      });
    }
  }

  String _nameOrBuddy() => (_displayName?.isNotEmpty == true)
      ? _displayName!
      : "Buddy";

  String _initialsFrom(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return (parts.first.characters.first + parts.last.characters.first).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final resolvedName = _nameOrBuddy();
    final List<Widget> allActions = [];

    // Add custom actions if provided
    if (widget.actions != null) {
      allActions.addAll(widget.actions!);
    }

    // Add profile avatar if enabled
    if (widget.showProfileAvatar) {
      allActions.add(
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: _photoUrl != null && _photoUrl!.isNotEmpty
              ? CircleAvatar(radius: 20, backgroundImage: NetworkImage(_photoUrl!))
              : CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.indigo.shade100,
                  child: Text(
                    _initialsFrom(resolvedName),
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.indigo),
                  ),
                ),
        ),
      );
    }

    return AppBar(
      elevation: 2,
      backgroundColor: Colors.white,
      automaticallyImplyLeading: false,
      title: Text(
        widget.title,
        style: const TextStyle(
            color: Colors.indigo,
            fontWeight: FontWeight.w800,
            fontSize: 22,
            letterSpacing: 0.3),
      ),
      centerTitle: false,
      actions: allActions,
    );
  }
}
