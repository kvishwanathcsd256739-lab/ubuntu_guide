import 'dart:math';
import 'virtual_filesystem.dart';

class TerminalSession {
  final VirtualFilesystem filesystem = VirtualFilesystem();
  late FSNode currentNode;
  FSNode? previousNode;

  final List<String> outputLines = [];
  final List<String> commandHistory = [];

  TerminalSession() {
    // Initialise at student home folder (~ /home/student)
    final studentNode = filesystem.root.children['home']?.children['student'];
    currentNode = studentNode ?? filesystem.root;
    previousNode = currentNode;

    // Welcome banner
    outputLines.add("Ubuntu 22.04 LTS (GNU/Linux vmlinuz-amd64)");
    outputLines.add("Welcome to the interactive Ubuntu Tutor Terminal Simulation.");
    outputLines.add("Type 'help' to view available commands.");
    outputLines.add("");
  }

  String get promptPrefix {
    final path = filesystem.getAbsolutePath(currentNode);
    final homePath = '/home/student';
    String displayPath = path;
    if (path.startsWith(homePath)) {
      displayPath = path.replaceFirst(homePath, '~');
    }
    return "student@ubuntu:$displayPath\$ ";
  }

  void clear() {
    outputLines.clear();
  }

  void execute(String inputLine) {
    final trimmedInput = inputLine.trim();
    if (trimmedInput.isEmpty) return;

    commandHistory.add(trimmedInput);
    outputLines.add(promptPrefix + trimmedInput);

    // Basic shell parser
    final parts = _parseCommandLine(trimmedInput);
    if (parts.isEmpty) return;

    final command = parts[0];
    final flags = <String>[];
    final args = <String>[];

    for (var i = 1; i < parts.length; i++) {
      final part = parts[i];
      if (part.startsWith('-') && part != '-') {
        // Break up grouped flags like -la into -l and -a
        final chars = part.substring(1).split('');
        for (var char in chars) {
          flags.add('-$char');
        }
      } else {
        args.add(part);
      }
    }

    switch (command) {
      case 'help':
        _cmdHelp();
        break;
      case 'clear':
        clear();
        break;
      case 'pwd':
        _cmdPwd();
        break;
      case 'ls':
        _cmdLs(flags, args);
        break;
      case 'cd':
        _cmdCd(args);
        break;
      case 'mkdir':
        _cmdMkdir(flags, args);
        break;
      case 'touch':
        _cmdTouch(args);
        break;
      case 'rm':
        _cmdRm(flags, args);
        break;
      case 'cat':
        _cmdCat(args);
        break;
      case 'chmod':
        _cmdChmod(args);
        break;
      default:
        outputLines.add("bash: $command: command not found");
    }
  }

  List<String> _parseCommandLine(String input) {
    final parts = <String>[];
    final buffer = StringBuffer();
    bool insideQuotes = false;
    String quoteChar = '';

    for (var i = 0; i < input.length; i++) {
      final char = input[i];

      if ((char == '"' || char == "'")) {
        if (!insideQuotes) {
          insideQuotes = true;
          quoteChar = char;
        } else if (char == quoteChar) {
          insideQuotes = false;
        } else {
          buffer.write(char);
        }
      } else if (char == ' ' && !insideQuotes) {
        if (buffer.isNotEmpty) {
          parts.add(buffer.toString());
          buffer.clear();
        }
      } else {
        buffer.write(char);
      }
    }

    if (buffer.isNotEmpty) {
      parts.add(buffer.toString());
    }

    return parts;
  }

  // --- COMMAND IMPLEMENTATIONS ---

  void _cmdHelp() {
    outputLines.add("Simulated core Linux command list:");
    outputLines.add("  pwd          Print current working directory path");
    outputLines.add("  ls           List files and directory contents (-la for details)");
    outputLines.add("  cd [path]    Change terminal working directories (supports ~, .., -)");
    outputLines.add("  mkdir [dir]  Create empty directories (-p for recursive nested directories)");
    outputLines.add("  touch [file] Create empty file nodes or update stamps");
    outputLines.add("  rm [file]    Delete files (-rf recursively deletes directories)");
    outputLines.add("  cat [file]   Print contents of text files");
    outputLines.add("  chmod [mode] Change read, write, execute permissions");
    outputLines.add("  clear        Clear screen contents");
    outputLines.add("  help         Show this information help pane");
  }

  void _cmdPwd() {
    outputLines.add(filesystem.getAbsolutePath(currentNode));
  }

  void _cmdLs(List<String> flags, List<String> args) {
    final showAll = flags.contains('-a');
    final longFormat = flags.contains('-l');

    FSNode? targetNode = currentNode;
    if (args.isNotEmpty) {
      targetNode = filesystem.findNode(args[0], currentNode);
      if (targetNode == null) {
        outputLines.add("ls: cannot access '${args[0]}': No such file or directory");
        return;
      }
    }

    if (!targetNode.isDirectory) {
      // Just print the single file
      if (longFormat) {
        outputLines.add("${targetNode.permissions} 1 ${targetNode.owner} ${targetNode.group} ${targetNode.size} ${_formatDate(targetNode.lastModified)} ${targetNode.name}");
      } else {
        outputLines.add(targetNode.name);
      }
      return;
    }

    final entries = <String>[];
    if (showAll) {
      entries.add('.');
      entries.add('..');
    }

    // Sort entries alphabetically
    final sortedKeys = targetNode.children.keys.toList()..sort();
    for (var key in sortedKeys) {
      final child = targetNode.children[key]!;
      if (!showAll && child.name.startsWith('.')) continue;
      entries.add(child.name);
    }

    if (longFormat) {
      // Show total size mock
      outputLines.add("total ${targetNode.children.length * 4}");
      
      if (showAll) {
        outputLines.add("${targetNode.permissions} 2 ${targetNode.owner} ${targetNode.group} 4096 ${_formatDate(targetNode.lastModified)} .");
        final parentNode = targetNode.parent ?? targetNode;
        outputLines.add("${parentNode.permissions} 2 ${parentNode.owner} ${parentNode.group} 4096 ${_formatDate(parentNode.lastModified)} ..");
      }

      for (var key in sortedKeys) {
        final child = targetNode.children[key]!;
        if (!showAll && child.name.startsWith('.')) continue;
        final typeChar = child.isDirectory ? 'd' : '-';
        outputLines.add("$typeChar${child.permissions} 1 ${child.owner} ${child.group} ${child.size} ${_formatDate(child.lastModified)} ${child.name}");
      }
    } else {
      if (entries.isNotEmpty) {
        outputLines.add(entries.join("  "));
      }
    }
  }

  void _cmdCd(List<String> args) {
    if (args.isEmpty) {
      // Default cd with no args returns to student home (~)
      final homeNode = filesystem.root.children['home']?.children['student'];
      if (homeNode != null) {
        previousNode = currentNode;
        currentNode = homeNode;
      }
      return;
    }

    final path = args[0];
    if (path == '-') {
      // Toggle previous node
      final temp = currentNode;
      currentNode = previousNode ?? currentNode;
      previousNode = temp;
      outputLines.add(filesystem.getAbsolutePath(currentNode));
      return;
    }

    final targetNode = filesystem.findNode(path, currentNode);
    if (targetNode == null) {
      outputLines.add("bash: cd: $path: No such file or directory");
      return;
    }

    if (!targetNode.isDirectory) {
      outputLines.add("bash: cd: $path: Not a directory");
      return;
    }

    previousNode = currentNode;
    currentNode = targetNode;
  }

  void _cmdMkdir(List<String> flags, List<String> args) {
    if (args.isEmpty) {
      outputLines.add("mkdir: missing operand");
      return;
    }

    final recursive = flags.contains('-p');
    final targetPath = args[0];

    if (!recursive) {
      // Create single folder in active path
      final parentPath = targetPath.contains('/')
          ? targetPath.substring(0, targetPath.lastIndexOf('/'))
          : '';
      final newDirName = targetPath.contains('/')
          ? targetPath.substring(targetPath.lastIndexOf('/') + 1)
          : targetPath;

      final parentNode = parentPath.isEmpty
          ? currentNode
          : filesystem.findNode(parentPath, currentNode);

      if (parentNode == null) {
        outputLines.add("mkdir: cannot create directory '$targetPath': No such file or directory");
        return;
      }

      if (!parentNode.isDirectory) {
        outputLines.add("mkdir: cannot create directory '$targetPath': Not a directory");
        return;
      }

      if (parentNode.children.containsKey(newDirName)) {
        outputLines.add("mkdir: cannot create directory '$targetPath': File exists");
        return;
      }

      parentNode.children[newDirName] = FSNode(
        name: newDirName,
        isDirectory: true,
        permissions: 'rwxr-xr-x',
        owner: 'student',
        group: 'student',
        lastModified: DateTime.now(),
        parent: parentNode,
      );
    } else {
      // Recursive path mkdir -p
      final parts = targetPath.split('/').where((p) => p.isNotEmpty);
      FSNode current = targetPath.startsWith('/') ? filesystem.root : currentNode;

      for (var part in parts) {
        if (part == '.') continue;
        if (part == '..') {
          current = current.parent ?? current;
          continue;
        }

        var next = current.children[part];
        if (next == null) {
          next = FSNode(
            name: part,
            isDirectory: true,
            permissions: 'rwxr-xr-x',
            owner: 'student',
            group: 'student',
            lastModified: DateTime.now(),
            parent: current,
          );
          current.children[part] = next;
        } else if (!next.isDirectory) {
          outputLines.add("mkdir: cannot create directory '$targetPath': File exists");
          return;
        }
        current = next;
      }
    }
  }

  void _cmdTouch(List<String> args) {
    if (args.isEmpty) {
      outputLines.add("touch: missing file operand");
      return;
    }

    final targetPath = args[0];
    final parentPath = targetPath.contains('/')
        ? targetPath.substring(0, targetPath.lastIndexOf('/'))
        : '';
    final fileName = targetPath.contains('/')
        ? targetPath.substring(targetPath.lastIndexOf('/') + 1)
        : targetPath;

    final parentNode = parentPath.isEmpty
        ? currentNode
        : filesystem.findNode(parentPath, currentNode);

    if (parentNode == null) {
      outputLines.add("touch: cannot touch '$targetPath': No such file or directory");
      return;
    }

    if (!parentNode.isDirectory) {
      outputLines.add("touch: cannot touch '$targetPath': Not a directory");
      return;
    }

    final existingNode = parentNode.children[fileName];
    if (existingNode != null) {
      existingNode.lastModified = DateTime.now(); // update time
    } else {
      parentNode.children[fileName] = FSNode(
        name: fileName,
        isDirectory: false,
        permissions: 'rw-r--r--',
        owner: 'student',
        group: 'student',
        lastModified: DateTime.now(),
        parent: parentNode,
      );
    }
  }

  void _cmdRm(List<String> flags, List<String> args) {
    if (args.isEmpty) {
      outputLines.add("rm: missing operand");
      return;
    }

    final recursive = flags.contains('-r') || flags.contains('-f');
    final targetPath = args[0];

    final targetNode = filesystem.findNode(targetPath, currentNode);
    if (targetNode == null) {
      if (!flags.contains('-f')) {
        outputLines.add("rm: cannot remove '$targetPath': No such file or directory");
      }
      return;
    }

    if (targetNode == filesystem.root) {
      outputLines.add("rm: it is dangerous to operate recursively on '/'");
      return;
    }

    if (targetNode.isDirectory && !recursive) {
      outputLines.add("rm: cannot remove '$targetPath': Is a directory");
      return;
    }

    final parent = targetNode.parent;
    if (parent != null) {
      parent.children.remove(targetNode.name);
    }
  }

  void _cmdCat(List<String> args) {
    if (args.isEmpty) {
      outputLines.add("cat: missing operand");
      return;
    }

    final targetPath = args[0];
    final targetNode = filesystem.findNode(targetPath, currentNode);

    if (targetNode == null) {
      outputLines.add("cat: $targetPath: No such file or directory");
      return;
    }

    if (targetNode.isDirectory) {
      outputLines.add("cat: $targetPath: Is a directory");
      return;
    }

    // Print contents line by line
    final lines = targetNode.content.split('\n');
    for (var line in lines) {
      outputLines.add(line);
    }
  }

  void _cmdChmod(List<String> args) {
    if (args.length < 2) {
      outputLines.add("chmod: missing operand");
      return;
    }

    final mode = args[0];
    final targetPath = args[1];

    final targetNode = filesystem.findNode(targetPath, currentNode);
    if (targetNode == null) {
      outputLines.add("chmod: cannot access '$targetPath': No such file or directory");
      return;
    }

    // Parse chmod mode
    // 1. Numeric mode (e.g. 755, 644)
    final isNumeric = RegExp(r'^[0-7]{3}$').hasMatch(mode);
    if (isNumeric) {
      targetNode.permissions = _octalToPermissions(mode);
      return;
    }

    // 2. Symbolic mode (e.g. u+x, g-w, o=r)
    final match = RegExp(r'^([ugoa]*)([\+\-\=])([rwx]*)$').firstMatch(mode);
    if (match != null) {
      final scope = match.group(1) ?? '';
      final op = match.group(2) ?? '';
      final perm = match.group(3) ?? '';

      targetNode.permissions = _applySymbolicMode(targetNode.permissions, scope, op, perm);
      return;
    }

    outputLines.add("chmod: invalid mode: '$mode'");
  }

  String _octalToPermissions(String mode) {
    final parts = mode.split('').map(int.parse).toList();
    final buffer = StringBuffer();

    for (var digit in parts) {
      buffer.write((digit & 4) != 0 ? 'r' : '-');
      buffer.write((digit & 2) != 0 ? 'w' : '-');
      buffer.write((digit & 1) != 0 ? 'x' : '-');
    }

    return buffer.toString();
  }

  String _applySymbolicMode(String currentPerm, String scope, String op, String perm) {
    final scopes = scope.isEmpty ? ['u', 'g', 'o'] : scope.split('');
    final r = perm.contains('r');
    final w = perm.contains('w');
    final x = perm.contains('x');

    final permList = currentPerm.split('');
    // currentPerm is 9 chars: [0,1,2] for u, [3,4,5] for g, [6,7,8] for o

    void update(int startIdx, bool addR, bool addW, bool addX, String operation) {
      if (operation == '+') {
        if (addR) permList[startIdx] = 'r';
        if (addW) permList[startIdx + 1] = 'w';
        if (addX) permList[startIdx + 2] = 'x';
      } else if (operation == '-') {
        if (addR) permList[startIdx] = '-';
        if (addW) permList[startIdx + 1] = '-';
        if (addX) permList[startIdx + 2] = '-';
      } else if (operation == '=') {
        permList[startIdx] = addR ? 'r' : '-';
        permList[startIdx + 1] = addW ? 'w' : '-';
        permList[startIdx + 2] = addX ? 'x' : '-';
      }
    }

    for (var s in scopes) {
      if (s == 'u' || s == 'a') update(0, r, w, x, op);
      if (s == 'g' || s == 'a') update(3, r, w, x, op);
      if (s == 'o' || s == 'a') update(6, r, w, x, op);
    }

    return permList.join('');
  }

  String _formatDate(DateTime date) {
    final months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
    final month = months[date.month - 1];
    final day = date.day.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final min = date.minute.toString().padLeft(2, '0');
    return "$month $day $hour:$min";
  }
}
