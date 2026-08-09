import 'dart:convert';

/// Represents a node (file or directory) in our virtual client-side filesystem.
class FSNode {
  final String name;
  final bool isDirectory;
  final String owner;
  final String group;
  int size;
  DateTime lastModified;
  String permissions; // e.g., "rwxr-xr-x" or "rw-r--r--"
  String content; // File text contents
  final Map<String, FSNode> children; // Children mapping for directories

  FSNode? parent; // Transient parent pointer, excluded from JSON serialization

  FSNode({
    required this.name,
    required this.isDirectory,
    this.owner = 'student',
    this.group = 'student',
    this.size = 0,
    required this.lastModified,
    this.permissions = 'rw-r--r--',
    this.content = '',
    Map<String, FSNode>? children,
    this.parent,
  }) : children = children ?? {};

  /// Serializes the node structure to JSON (excluding parent pointer to avoid loops)
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'isDirectory': isDirectory,
      'owner': owner,
      'group': group,
      'size': size,
      'lastModified': lastModified.toIso8601String(),
      'permissions': permissions,
      'content': content,
      'children': children.map((key, value) => MapEntry(key, value.toJson())),
    };
  }

  /// Deserializes a node tree from JSON and rebuilds parent pointers recursively
  factory FSNode.fromJson(Map<String, dynamic> json, [FSNode? parentNode]) {
    final node = FSNode(
      name: json['name'] ?? '',
      isDirectory: json['isDirectory'] ?? false,
      owner: json['owner'] ?? 'student',
      group: json['group'] ?? 'student',
      size: json['size'] ?? 0,
      lastModified: DateTime.parse(json['lastModified'] ?? DateTime.now().toIso8601String()),
      permissions: json['permissions'] ?? 'rw-r--r--',
      content: json['content'] ?? '',
      parent: parentNode,
    );

    if (json['children'] != null) {
      final childrenMap = json['children'] as Map<String, dynamic>;
      childrenMap.forEach((key, val) {
        final child = FSNode.fromJson(val, node);
        node.children[key] = child;
      });
    }

    return node;
  }

  /// Helper to check if a specific permission char is set
  bool hasPermission(String target, String type) {
    // Basic permissions verification dummy
    return permissions.contains(type);
  }
}

class VirtualFilesystem {
  late FSNode root;

  VirtualFilesystem() {
    resetToDefault();
  }

  /// Resets filesystem back to clean Ubuntu layout
  void resetToDefault() {
    final now = DateTime.now();
    root = FSNode(
      name: '/',
      isDirectory: true,
      permissions: 'rwxr-xr-x',
      owner: 'root',
      group: 'root',
      lastModified: now,
    );

    // /bin folder
    final bin = FSNode(
      name: 'bin',
      isDirectory: true,
      permissions: 'rwxr-xr-x',
      owner: 'root',
      group: 'root',
      lastModified: now,
      parent: root,
    );
    bin.children['ls'] = FSNode(name: 'ls', isDirectory: false, permissions: 'rwxr-xr-x', owner: 'root', group: 'root', lastModified: now, parent: bin);
    bin.children['pwd'] = FSNode(name: 'pwd', isDirectory: false, permissions: 'rwxr-xr-x', owner: 'root', group: 'root', lastModified: now, parent: bin);
    bin.children['cd'] = FSNode(name: 'cd', isDirectory: false, permissions: 'rwxr-xr-x', owner: 'root', group: 'root', lastModified: now, parent: bin);
    bin.children['cat'] = FSNode(name: 'cat', isDirectory: false, permissions: 'rwxr-xr-x', owner: 'root', group: 'root', lastModified: now, parent: bin);
    root.children['bin'] = bin;

    // /etc folder
    final etc = FSNode(
      name: 'etc',
      isDirectory: true,
      permissions: 'rwxr-xr-x',
      owner: 'root',
      group: 'root',
      lastModified: now,
      parent: root,
    );
    etc.children['hostname'] = FSNode(
      name: 'hostname',
      isDirectory: false,
      permissions: 'rw-r--r--',
      owner: 'root',
      group: 'root',
      lastModified: now,
      content: 'ubuntu-smart-tutor\n',
      parent: etc,
    );
    etc.children['hosts'] = FSNode(
      name: 'hosts',
      isDirectory: false,
      permissions: 'rw-r--r--',
      owner: 'root',
      group: 'root',
      lastModified: now,
      content: '127.0.0.1   localhost\n127.0.1.1   ubuntu-smart-tutor\n',
      parent: etc,
    );
    root.children['etc'] = etc;

    // /home/student folder
    final home = FSNode(
      name: 'home',
      isDirectory: true,
      permissions: 'rwxr-xr-x',
      owner: 'root',
      group: 'root',
      lastModified: now,
      parent: root,
    );
    
    final student = FSNode(
      name: 'student',
      isDirectory: true,
      permissions: 'rwxr-xr-x',
      owner: 'student',
      group: 'student',
      lastModified: now,
      parent: home,
    );

    student.children['welcome.txt'] = FSNode(
      name: 'welcome.txt',
      isDirectory: false,
      permissions: 'rw-r--r--',
      owner: 'student',
      group: 'student',
      lastModified: now,
      content: 'Welcome to Ubuntu Smart Tutor terminal simulator!\nType "help" to list available commands.\n',
      parent: student,
    );

    // Empty folders in student home
    student.children['Desktop'] = FSNode(name: 'Desktop', isDirectory: true, permissions: 'rwxr-xr-x', owner: 'student', group: 'student', lastModified: now, parent: student);
    student.children['Documents'] = FSNode(name: 'Documents', isDirectory: true, permissions: 'rwxr-xr-x', owner: 'student', group: 'student', lastModified: now, parent: student);
    student.children['Downloads'] = FSNode(name: 'Downloads', isDirectory: true, permissions: 'rwxr-xr-x', owner: 'student', group: 'student', lastModified: now, parent: student);

    home.children['student'] = student;
    root.children['home'] = home;

    // /var/log folder
    final varDir = FSNode(
      name: 'var',
      isDirectory: true,
      permissions: 'rwxr-xr-x',
      owner: 'root',
      group: 'root',
      lastModified: now,
      parent: root,
    );
    final log = FSNode(
      name: 'log',
      isDirectory: true,
      permissions: 'rwxr-xr-x',
      owner: 'root',
      group: 'root',
      lastModified: now,
      parent: varDir,
    );
    log.children['syslog'] = FSNode(
      name: 'syslog',
      isDirectory: false,
      permissions: 'rw-r-----',
      owner: 'root',
      group: 'adm',
      lastModified: now,
      content: 'Aug 10 01:36:42 ubuntu systemd[1]: Started Ubuntu Smart Tutor Learning Engine.\nAug 10 01:36:43 ubuntu systemd[1]: Mounted Virtual Sandbox VFS.\n',
      parent: log,
    );
    varDir.children['log'] = log;
    root.children['var'] = varDir;
  }

  /// Traverses path and returns the target node. Returns null if not found.
  /// Supports relative path calculations.
  FSNode? findNode(String path, FSNode currentNode) {
    if (path.isEmpty) return currentNode;

    // Handle home shortcut
    if (path.startsWith('~')) {
      final homeNode = root.children['home']?.children['student'];
      if (homeNode == null) return null;
      if (path == '~') return homeNode;
      path = path.replaceFirst('~/', '');
      return _resolveRelativePath(path, homeNode);
    }

    // Handle absolute path
    if (path.startsWith('/')) {
      if (path == '/') return root;
      return _resolveRelativePath(path.substring(1), root);
    }

    // Handle relative path
    return _resolveRelativePath(path, currentNode);
  }

  FSNode? _resolveRelativePath(String path, FSNode startNode) {
    final parts = path.split('/').where((p) => p.isNotEmpty && p != '.');
    FSNode current = startNode;

    for (var part in parts) {
      if (part == '..') {
        current = current.parent ?? current; // stay at root if no parent
      } else {
        final child = current.children[part];
        if (child == null) return null;
        current = child;
      }
    }
    return current;
  }

  /// Returns the absolute path string for a node
  String getAbsolutePath(FSNode node) {
    if (node == root) return '/';
    final parts = <String>[];
    FSNode? current = node;
    while (current != null && current != root) {
      parts.add(current.name);
      current = current.parent;
    }
    return '/' + parts.reversed.join('/');
  }
}
