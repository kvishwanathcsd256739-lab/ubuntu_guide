import '../../services/terminal/virtual_filesystem.dart';

class LinuxLab {
  final String id;
  final String title;
  final String scenario;
  final String objective;
  final String hint;
  final int xpReward;

  LinuxLab({
    required this.id,
    required this.title,
    required this.scenario,
    required this.objective,
    required this.hint,
    this.xpReward = 50,
  });
}

class LabVerifier {
  /// Verifies whether the filesystem matches the success assertions of the Lab ID
  static String? verify(String labId, VirtualFilesystem vfs) {
    switch (labId) {
      case 'lab_01':
        // Assert: /home/student/setup.sh exists and permissions are rwxr-x--- (750)
        final studentNode = vfs.root.children['home']?.children['student'];
        if (studentNode == null) return "VFS home folder missing.";
        
        final setupNode = studentNode.children['setup.sh'];
        if (setupNode == null) {
          return "The file 'setup.sh' was not found in /home/student.";
        }
        
        if (setupNode.permissions != 'rwxr-x---') {
          return "Permissions incorrect! Current: ${setupNode.permissions}. Expected: rwxr-x--- (Owner rwx, Group r-x, Others ---).";
        }
        return null;

      case 'lab_02':
        // Assert: /home/student/projects/python/main.py exists
        final studentNode = vfs.root.children['home']?.children['student'];
        if (studentNode == null) return "VFS home folder missing.";

        final projects = studentNode.children['projects'];
        if (projects == null || !projects.isDirectory) {
          return "Directory '/home/student/projects' does not exist.";
        }

        final python = projects.children['python'];
        if (python == null || !python.isDirectory) {
          return "Directory '/home/student/projects/python' does not exist.";
        }

        final mainPy = python.children['main.py'];
        if (mainPy == null || mainPy.isDirectory) {
          return "The file 'main.py' was not found inside /home/student/projects/python/.";
        }
        return null;

      case 'lab_03':
        // Assert: /home/student/Downloads/old_report.txt does NOT exist
        final studentNode = vfs.root.children['home']?.children['student'];
        if (studentNode == null) return "VFS home folder missing.";

        final downloads = studentNode.children['Downloads'];
        if (downloads == null || !downloads.isDirectory) {
          return "Directory '/home/student/Downloads' does not exist.";
        }

        final oldReport = downloads.children['old_report.txt'];
        if (oldReport != null) {
          return "The file 'old_report.txt' is still present in /home/student/Downloads.";
        }
        return null;

      default:
        return "Unknown Lab ID.";
    }
  }

  /// Initialise custom filesystem state for specific labs before the student starts
  static void initializeLabState(String labId, VirtualFilesystem vfs) {
    final studentNode = vfs.root.children['home']?.children['student'];
    if (studentNode == null) return;

    if (labId == 'lab_01') {
      // Pre-create setup.sh with standard rw permissions
      studentNode.children['setup.sh'] = FSNode(
        name: 'setup.sh',
        isDirectory: false,
        permissions: 'rw-r--r--',
        owner: 'student',
        group: 'student',
        lastModified: DateTime.now(),
        content: '#!/bin/bash\necho "Initializing system setup..."\n',
        parent: studentNode,
      );
    } else if (labId == 'lab_03') {
      // Pre-create old_report.txt to be deleted
      final downloads = studentNode.children['Downloads'];
      if (downloads != null) {
        downloads.children['old_report.txt'] = FSNode(
          name: 'old_report.txt',
          isDirectory: false,
          permissions: 'rw-r--r--',
          owner: 'student',
          group: 'student',
          lastModified: DateTime.now(),
          content: 'Temporary report log contents.\n',
          parent: downloads,
        );
      }
    }
  }
}
