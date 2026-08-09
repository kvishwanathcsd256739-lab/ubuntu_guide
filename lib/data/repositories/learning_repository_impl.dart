import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/models/learning_models.dart';
import '../../domain/repositories/learning_repository.dart';

class LearningRepositoryImpl implements LearningRepository {
  static const String _progressKey = 'ubuntu_smart_tutor_progress';
  SharedPreferences? _prefs;

  // Initialize SharedPreferences
  Future<void> _initPrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // Hardcoded Curriculum Data (Levels 01 to 05)
  final List<LinuxLevel> _levels = [
    LinuxLevel(
      id: 'level_01',
      title: 'Level 01 — Linux Fundamentals',
      description: 'Understand what Linux is, how distributions work, and why it powers modern cloud servers.',
      order: 1,
      moduleIds: ['mod_01_1', 'mod_01_2'],
    ),
    LinuxLevel(
      id: 'level_02',
      title: 'Level 02 — Terminal Fundamentals',
      description: 'Get comfortable with the command-line structure and basic prompt variables.',
      order: 2,
      moduleIds: ['mod_02_1'],
    ),
    LinuxLevel(
      id: 'level_03',
      title: 'Level 03 — Linux Filesystem',
      description: 'Explore the FHS (Filesystem Hierarchy Standard) and know where directories live.',
      order: 3,
      moduleIds: ['mod_03_1'],
    ),
    LinuxLevel(
      id: 'level_04',
      title: 'Level 04 — Files & Directories',
      description: 'Learn the commands to create, read, copy, move, and remove files.',
      order: 4,
      moduleIds: ['mod_04_1', 'mod_04_2'],
    ),
    LinuxLevel(
      id: 'level_05',
      title: 'Level 05 — Permissions',
      description: 'Master ownership, permission flags (rwx), and octal calculations (755, 644).',
      order: 5,
      moduleIds: ['mod_05_1'],
    ),
  ];

  final List<LinuxModule> _modules = [
    // Level 1 Modules
    LinuxModule(
      id: 'mod_01_1',
      levelId: 'level_01',
      title: 'Linux Basics',
      description: 'The structural origin, kernel, and open-source philosophies.',
      lessonIds: ['less_01_1_1', 'less_01_1_2', 'less_01_1_3'],
    ),
    LinuxModule(
      id: 'mod_01_2',
      levelId: 'level_01',
      title: 'Linux & The Cloud',
      description: 'Why servers use Ubuntu and how local machines connect to remote hosts.',
      lessonIds: ['less_01_2_1', 'less_01_2_2'],
    ),
    // Level 2 Modules
    LinuxModule(
      id: 'mod_02_1',
      levelId: 'level_02',
      title: 'First Terminal Commands',
      description: 'Working with your very first command line prompt.',
      lessonIds: ['less_02_1_1', 'less_02_1_2', 'less_02_1_3'],
    ),
    // Level 3 Modules
    LinuxModule(
      id: 'mod_03_1',
      levelId: 'level_03',
      title: 'The Filesystem Tree',
      description: 'Navigating the unified filesystem hierarchy.',
      lessonIds: ['less_03_1_1', 'less_03_1_2'],
    ),
    // Level 4 Modules
    LinuxModule(
      id: 'mod_04_1',
      levelId: 'level_04',
      title: 'CRUD Operations',
      description: 'Creating, copying, renaming, moving, and removing files.',
      lessonIds: ['less_04_1_1', 'less_04_1_2'],
    ),
    LinuxModule(
      id: 'mod_04_2',
      levelId: 'level_04',
      title: 'File Reading Utilities',
      description: 'Commands to read and view file content in the terminal.',
      lessonIds: ['less_04_2_1'],
    ),
    // Level 5 Modules
    LinuxModule(
      id: 'mod_05_1',
      levelId: 'level_05',
      title: 'Read, Write & Execute',
      description: 'Understanding permissions flags and octal mapping.',
      lessonIds: ['less_05_1_1', 'less_05_1_2', 'less_05_1_3'],
    ),
  ];

  final List<Lesson> _lessons = [
    // --- LEVEL 1 LESSONS ---
    Lesson(
      id: 'less_01_1_1',
      moduleId: 'mod_01_1',
      title: 'What is Linux?',
      concepts: ['Linux OS', 'Open Source', 'Distributions'],
      xpReward: 15,
      sections: [
        LessonSection(
          heading: 'Introduction',
          body: 'Linux is a family of open-source Unix-like operating systems based on the Linux kernel. First released by Linus Torvalds in 1991, it has grown to become the most widely used operating system in the world, powering everything from smart televisions to supercomputers and cloud infrastructure.',
        ),
        LessonSection(
          heading: 'Why It Matters',
          body: 'Unlike commercial operating systems like Windows or macOS, Linux is developed collaboratively. No single company owns it. This open-source nature means anyone can inspect, modify, and distribute its source code, fostering massive security, performance, and customizability benefits.',
          tip: 'Over 96% of the world\'s top 1 million web servers run on Linux. If you want to deploy apps, manage databases, or work in cloud computing, Linux is an essential skill.',
        ),
        LessonSection(
          heading: 'What is a "Distribution"?',
          body: 'Because Linux is open-source, different groups bundle the Linux kernel with utility tools, package managers, and desktop environments to create complete operating systems. These packages are called "distributions" or "distros". Common examples include Ubuntu, Debian, Fedora, and Arch Linux.',
        ),
      ],
    ),
    Lesson(
      id: 'less_01_1_2',
      moduleId: 'mod_01_1',
      title: 'The Linux Kernel',
      concepts: ['Kernel', 'Hardware Management', 'Operating System'],
      xpReward: 20,
      sections: [
        LessonSection(
          heading: 'What is a Kernel?',
          body: 'The kernel is the core software of an operating system. It sits directly between the computer\'s hardware (CPU, memory, storage) and the software applications running on top. When a program needs to write to the disk or display something on the screen, it asks the kernel to perform the task.',
        ),
        LessonSection(
          heading: 'Kernel Responsibilities',
          body: 'The kernel is responsible for managing system memory, process scheduling (determining which program gets CPU time), device drivers, and security controls.',
          warning: 'If the kernel fails, the system crashes immediately. This crash is known as a "Kernel Panic" in Linux, which is equivalent to the Blue Screen of Death in Windows.',
        ),
        LessonSection(
          heading: 'User Space vs Kernel Space',
          body: 'To protect the system, memory is divided into two areas:\n\n1. **Kernel Space**: Reserved exclusively for running the kernel, kernel extensions, and device drivers.\n2. **User Space**: The restricted area where user applications (like your browser, text editor, or shell terminal) run.',
        ),
      ],
    ),
    Lesson(
      id: 'less_01_1_3',
      moduleId: 'mod_01_1',
      title: 'GNU/Linux Collaboration',
      concepts: ['GNU', 'FSF', 'GPL'],
      xpReward: 15,
      sections: [
        LessonSection(
          heading: 'The GNU Project',
          body: 'In 1983, Richard Stallman launched the GNU Project to create a completely free Unix-like operating system. By 1991, they had built almost all the essential utilities (compiler, text editors, shell), except the kernel. When Linus Torvalds created the Linux kernel in 1991, combining it with GNU tools formed a complete operating system. That is why it is technically called "GNU/Linux".',
        ),
      ],
    ),
    Lesson(
      id: 'less_01_2_1',
      moduleId: 'mod_01_2',
      title: 'Ubuntu Desktop vs Server',
      concepts: ['Ubuntu Server', 'GUI', 'CLI'],
      xpReward: 15,
      sections: [
        LessonSection(
          heading: 'Ubuntu Desktop vs. Server',
          body: 'Ubuntu is released in two primary editions:\n\n1. **Ubuntu Desktop**: Designed for personal computers. It includes a Graphical User Interface (GUI) like GNOME and office tools.\n2. **Ubuntu Server**: Designed for host machines and clouds. It has **no GUI** out of the box. You interact with it entirely via a Command Line Interface (CLI).',
          tip: 'Ubuntu Server uses fewer hardware resources because it does not need to run a graphical desktop environment. This leaves more RAM and CPU for web applications.',
        ),
      ],
    ),
    Lesson(
      id: 'less_01_2_2',
      moduleId: 'mod_01_2',
      title: 'Why Linux Dominates Servers',
      concepts: ['Server', 'Hosting', 'Cloud'],
      xpReward: 15,
      sections: [
        LessonSection(
          heading: 'Key Advantages',
          body: 'Linux dominates server infrastructure due to three pillars:\n\n1. **Stability**: Linux systems can run for years without requiring a reboot.\n2. **Security**: Multi-user permissions and isolated environments make it robust.\n3. **Licensing**: Being free means scaling out hundreds of servers incurs no operating system licensing costs.',
        ),
      ],
    ),

    // --- LEVEL 2 LESSONS ---
    Lesson(
      id: 'less_02_1_1',
      moduleId: 'mod_02_1',
      title: 'Opening the Terminal',
      concepts: ['Terminal', 'Shell', 'Command Line'],
      xpReward: 15,
      sections: [
        LessonSection(
          heading: 'The Command Prompt',
          body: 'When you open a terminal in Ubuntu, you are greeted with a prompt that typically looks like: `student@ubuntu:~\$ `.\n\nThis prompt displays:\n- `student`: The current username.\n- `ubuntu`: The hostname of the computer.\n- `~`: The current working directory (which stands for home).\n- `\$`: The shell privilege level (represents standard user; root is `#`).',
        ),
      ],
    ),
    Lesson(
      id: 'less_02_1_2',
      moduleId: 'mod_02_1',
      title: 'Command Structure',
      concepts: ['Command Syntax', 'Arguments', 'Flags'],
      xpReward: 20,
      sections: [
        LessonSection(
          heading: 'Linux Command Anatomy',
          body: 'Almost all Linux commands follow a standard syntax pattern:\n\n`command [options] [arguments]`\n\n- **Command**: The executable program (e.g. `ls`).\n- **Options/Flags**: Alter the behavior of the command. They usually start with a single hyphen (`-`) or double hyphens (`--`). E.g. `-l` or `--all`.\n- **Arguments**: The target of the command, such as a file or folder path.',
          codeSnippet: 'ls -la /var/log',
        ),
      ],
    ),
    Lesson(
      id: 'less_02_1_3',
      moduleId: 'mod_02_1',
      title: 'Navigation: pwd, ls, cd',
      concepts: ['pwd', 'ls', 'cd'],
      xpReward: 25,
      sections: [
        LessonSection(
          heading: 'Finding Yourself: pwd',
          body: 'The terminal doesn\'t have visual folders. To know exactly where you are, use the `pwd` (Print Working Directory) command.',
          codeSnippet: 'pwd',
        ),
        LessonSection(
          heading: 'Listing Contents: ls',
          body: 'To see the files and directories inside your current folder, run the `ls` command. You can add the `-l` flag to view it as a detailed list, or `-a` to include hidden files (files starting with a dot, like `.bashrc`).',
          codeSnippet: 'ls -la',
        ),
        LessonSection(
          heading: 'Changing Folders: cd',
          body: 'To move into another directory, use `cd` followed by the directory path. To return to your home directory, run `cd` with no arguments, or `cd ~`.',
          codeSnippet: 'cd /var/log',
        ),
      ],
    ),

    // --- LEVEL 3 LESSONS ---
    Lesson(
      id: 'less_03_1_1',
      moduleId: 'mod_03_1',
      title: 'Filesystem Hierarchy',
      concepts: ['Root /', 'FHS', 'Directory Tree'],
      xpReward: 15,
      sections: [
        LessonSection(
          heading: 'The Root Directory',
          body: 'Unlike Windows, which uses letters for drives (like `C:\\` or `D:\\`), the Linux filesystem is a unified directory tree. Everything starts at the root directory, represented by a single forward slash (`/`). Under the root reside system folders, devices, and user files.',
        ),
      ],
    ),
    Lesson(
      id: 'less_03_1_2',
      moduleId: 'mod_03_1',
      title: 'Crucial Folders: /etc, /bin, /home',
      concepts: ['/etc', '/bin', '/home', '/var'],
      xpReward: 25,
      sections: [
        LessonSection(
          heading: 'System Configuration: /etc',
          body: 'The `/etc` directory is the nerve center of your server. It contains configuration files for all system-wide services (like Nginx, SSH daemon, and network setups). All files in `/etc` are flat text files.',
          tip: 'Configuration files inside /etc can usually only be modified by the root administrator using sudo.',
        ),
        LessonSection(
          heading: 'Executables: /bin and /sbin',
          body: 'The `/bin` folder holds essential user binary executables (commands like `ls`, `cat`, and `cp`). The `/sbin` directory holds system binaries intended for administrators (like `reboot` or `fdisk`).',
        ),
        LessonSection(
          heading: 'User Data: /home',
          body: 'The `/home` directory contains personal workspace directories for each user on the system (e.g. `/home/student`). This is where you have full permissions to write and modify files.',
        ),
      ],
    ),

    // --- LEVEL 4 LESSONS ---
    Lesson(
      id: 'less_04_1_1',
      moduleId: 'mod_04_1',
      title: 'Creating Files & Folders: touch, mkdir',
      concepts: ['touch', 'mkdir'],
      xpReward: 20,
      sections: [
        LessonSection(
          heading: 'Creating Empty Files: touch',
          body: 'To create a new, empty file instantly, use the `touch` command followed by the filename.',
          codeSnippet: 'touch index.html',
        ),
        LessonSection(
          heading: 'Creating Directories: mkdir',
          body: 'To create a new folder, use the `mkdir` command. You can create nested directories using the `-p` parent flag.',
          codeSnippet: 'mkdir -p project/assets/css',
        ),
      ],
    ),
    Lesson(
      id: 'less_04_1_2',
      moduleId: 'mod_04_1',
      title: 'Managing Files: cp, mv, rm',
      concepts: ['cp', 'mv', 'rm'],
      xpReward: 25,
      sections: [
        LessonSection(
          heading: 'Copying: cp',
          body: 'Use `cp [source] [destination]` to copy files. To copy entire directories along with their contents, you must add the recursive `-r` flag.',
          codeSnippet: 'cp -r project project_backup',
        ),
        LessonSection(
          heading: 'Moving / Renaming: mv',
          body: 'The `mv` command is used for both moving files to a different directory and renaming files in place.',
          codeSnippet: 'mv style.css assets/css/style.css',
        ),
        LessonSection(
          heading: 'Removing: rm',
          body: 'Use `rm` to delete files. To delete directories, use `rm -r` (recursive). Be extremely careful: Linux does not have a Recycle Bin! Once removed, files are permanently deleted.',
          warning: 'Never run `rm -rf /` as the root user. This will recursively delete your entire filesystem without warning!',
          codeSnippet: 'rm notes.txt',
        ),
      ],
    ),
    Lesson(
      id: 'less_04_2_1',
      moduleId: 'mod_04_2',
      title: 'Viewing Files: cat, less, head, tail',
      concepts: ['cat', 'less', 'head', 'tail'],
      xpReward: 25,
      sections: [
        LessonSection(
          heading: 'Dumping Content: cat',
          body: 'The `cat` command concatenates and displays the entire contents of a file to your screen. It\'s great for small files.',
          codeSnippet: 'cat /etc/hostname',
        ),
        LessonSection(
          heading: 'Scrollable Reading: less',
          body: 'For large configuration files or text, use `less`. It opens an interactive viewer. Use arrow keys to scroll, and type `q` to exit.',
          codeSnippet: 'less /var/log/syslog',
        ),
        LessonSection(
          heading: 'Reading Ends: head and tail',
          body: '`head` displays the first 10 lines of a file, and `tail` displays the final 10 lines. The `tail` command is crucial for troubleshooting system logs in real-time, especially when combined with the follow `-f` flag.',
          codeSnippet: 'tail -f /var/log/nginx/error.log',
        ),
      ],
    ),

    // --- LEVEL 5 LESSONS ---
    Lesson(
      id: 'less_05_1_1',
      moduleId: 'mod_05_1',
      title: 'Understanding rwx Flags',
      concepts: ['Permissions', 'rwx', 'User Group Others'],
      xpReward: 20,
      sections: [
        LessonSection(
          heading: 'Permission Triplets',
          body: 'In Linux, every file and directory has permissions mapped to three scopes:\n\n1. **User (u)**: The owner of the file.\n2. **Group (g)**: Users in the assigned group.\n3. **Others (o)**: Everyone else.\n\nThe permission flags are:\n- **r (read)**: View file content / List directory files.\n- **w (write)**: Modify file content / Add, rename, or delete files inside a directory.\n- **x (execute)**: Run the file as a script/program / Enter a directory using `cd`.',
        ),
      ],
    ),
    Lesson(
      id: 'less_05_1_2',
      moduleId: 'mod_05_1',
      title: 'Changing Permissions: chmod',
      concepts: ['chmod', 'Symbolic Permissions'],
      xpReward: 20,
      sections: [
        LessonSection(
          heading: 'The chmod command',
          body: 'To change permissions on a file, use the `chmod` (Change Mode) command.\n\nIn symbolic mode, you use letters to add (`+`), remove (`-`), or set (`=`) permissions:\n- `chmod u+x script.sh` (Add execute permission for user)\n- `chmod g-w config.json` (Remove write permission for group)\n- `chmod o=r index.html` (Set others to read-only)',
          codeSnippet: 'chmod u+x script.sh',
        ),
      ],
    ),
    Lesson(
      id: 'less_05_1_3',
      moduleId: 'mod_05_1',
      title: 'Numeric Permissions: 755, 644',
      concepts: ['Octal permissions', 'Numeric calculations'],
      xpReward: 25,
      sections: [
        LessonSection(
          heading: 'The Octal Calculation',
          body: 'Permissions are commonly written as three numbers (e.g. `755`). Each number represents the sum of the permissions for u, g, and o:\n\n- **4**: Read (r)\n- **2**: Write (w)\n- **1**: Execute (x)\n- **0**: No permission (-)\n\nSums:\n- `7` = 4 + 2 + 1 (rwx)\n- `6` = 4 + 2 + 0 (rw-)\n- `5` = 4 + 0 + 1 (r-x)\n- `4` = 4 + 0 + 0 (r--)\n\nTherefore, `chmod 755 script.sh` sets user to `rwx`, group to `r-x`, and others to `r-x`. `chmod 644 file.txt` sets user to `rw-`, group to `r--`, and others to `r--`.',
          codeSnippet: 'chmod 755 run.sh',
        ),
      ],
    ),
  ];

  final List<Question> _questions = [
    // --- LEVEL 1 QUESTIONS ---
    Question(
      id: 'q_01',
      lessonId: 'less_01_1_1',
      concept: 'Linux OS',
      type: QuestionType.multipleChoice,
      questionText: 'Who released the first version of the Linux kernel in 1991?',
      options: ['Richard Stallman', 'Linus Torvalds', 'Steve Jobs', 'Bill Gates'],
      correctAnswers: ['Linus Torvalds'],
      hint: 'The creator has the first name "Linus".',
      explanation: 'Linus Torvalds released the first Linux kernel in 1991 as a personal hobby project.',
    ),
    Question(
      id: 'q_02',
      lessonId: 'less_01_1_1',
      concept: 'Distributions',
      type: QuestionType.trueFalse,
      questionText: 'Ubuntu is a Linux distribution based on Debian.',
      options: ['True', 'False'],
      correctAnswers: ['True'],
      hint: 'Debian is one of the oldest and most stable Linux distros from which Ubuntu is derived.',
      explanation: 'True! Ubuntu is built on top of the Debian software foundation and packages.',
    ),
    Question(
      id: 'q_03',
      lessonId: 'less_01_1_2',
      concept: 'Kernel',
      type: QuestionType.multipleChoice,
      questionText: 'What is the primary role of the operating system kernel?',
      options: [
        'To display the graphical desktop environment',
        'To connect the hardware components with running software applications',
        'To run web applications like Nginx or Docker',
        'To browse the internet'
      ],
      correctAnswers: ['To connect the hardware components with running software applications'],
      hint: 'The kernel is the bridge between hardware and software.',
      explanation: 'The kernel manages hardware resources (CPU, RAM, disk space) and exposes system calls for software applications to access them.',
    ),

    // --- LEVEL 2 QUESTIONS ---
    Question(
      id: 'q_04',
      lessonId: 'less_02_1_1',
      concept: 'Terminal',
      type: QuestionType.multipleChoice,
      questionText: 'What does the tilde (~) symbol represent in the terminal command prompt?',
      options: [
        'The root directory of the whole system',
        'The current user\'s home directory',
        'The temporary system directory',
        'An error code indicator'
      ],
      correctAnswers: ['The current user\'s home directory'],
      hint: 'It is a shortcut to `/home/username`.',
      explanation: 'The tilde (~) character stands for the home directory of the currently logged-in user.',
    ),
    Question(
      id: 'q_05',
      lessonId: 'less_02_1_2',
      concept: 'Flags',
      type: QuestionType.multipleChoice,
      questionText: 'In the command `ls -la /var/log`, which part represents the flag/option?',
      options: ['ls', '-la', '/var/log', 'none of the above'],
      correctAnswers: ['-la'],
      hint: 'Flags are prefixed by a hyphen.',
      explanation: '`-la` represents the flags (specifically combines list mode `-l` and all files `-a`).',
    ),
    Question(
      id: 'q_06',
      lessonId: 'less_02_1_3',
      concept: 'pwd',
      type: QuestionType.multipleChoice,
      questionText: 'Which command stands for "Print Working Directory"?',
      options: ['cd', 'ls', 'pwd', 'whoami'],
      correctAnswers: ['pwd'],
      hint: 'It outputs the full path of the folder you are currently inside.',
      explanation: '`pwd` stands for Print Working Directory and prints your exact location in the filesystem tree.',
    ),

    // --- LEVEL 3 QUESTIONS ---
    Question(
      id: 'q_07',
      lessonId: 'less_03_1_1',
      concept: 'Root /',
      type: QuestionType.multipleChoice,
      questionText: 'Which symbol represents the unified root directory in a Linux filesystem?',
      options: ['\\', '/', '~', '#'],
      correctAnswers: ['/'],
      hint: 'It is a single forward slash.',
      explanation: 'In Linux, everything is structured under the root directory `/`. Drive letters like `C:` are not used.',
    ),
    Question(
      id: 'q_08',
      lessonId: 'less_03_1_2',
      concept: '/etc',
      type: QuestionType.multipleChoice,
      questionText: 'Which directory is primarily used to store system-wide configuration files?',
      options: ['/bin', '/home', '/etc', '/var'],
      correctAnswers: ['/etc'],
      hint: 'It holds flat-text configurations for services like SSH and network settings.',
      explanation: 'The `/etc` folder stands for "et cetera" and contains configuration files for the system.',
    ),

    // --- LEVEL 4 QUESTIONS ---
    Question(
      id: 'q_09',
      lessonId: 'less_04_1_1',
      concept: 'mkdir',
      type: QuestionType.multipleChoice,
      questionText: 'Which flag should be added to `mkdir` to create nested parent directories automatically?',
      options: ['-r', '-p', '-f', '-d'],
      correctAnswers: ['-p'],
      hint: 'Think "parents".',
      explanation: 'The `-p` flag stands for "parents" and builds intermediate directories if they do not exist.',
    ),
    Question(
      id: 'q_10',
      lessonId: 'less_04_1_2',
      concept: 'rm',
      type: QuestionType.trueFalse,
      questionText: 'The `rm` command deletes files permanently and does not put them in a Recycle Bin.',
      options: ['True', 'False'],
      correctAnswers: ['True'],
      hint: 'Linux CLI deletes sectors directly.',
      explanation: 'True! Be very careful with `rm` as there is no built-in graphical trash bin to retrieve deleted files.',
    ),
    Question(
      id: 'q_11',
      lessonId: 'less_04_2_1',
      concept: 'tail',
      type: QuestionType.multipleChoice,
      questionText: 'Which command is best suited for viewing the final 10 lines of a log file in real-time?',
      options: ['cat', 'less', 'head', 'tail -f'],
      correctAnswers: ['tail -f'],
      hint: 'To monitor a file dynamically, use follow.',
      explanation: '`tail -f` outputs the last lines and keeps the file open to print any new lines added to it.',
    ),

    // --- LEVEL 5 QUESTIONS ---
    Question(
      id: 'q_12',
      lessonId: 'less_05_1_1',
      concept: 'Permissions',
      type: QuestionType.multipleChoice,
      questionText: 'What do the permissions scopes "u", "g", and "o" stand for?',
      options: [
        'utility, gateway, official',
        'user, group, others',
        'unlimited, general, restricted',
        'user, general, others'
      ],
      correctAnswers: ['user, group, others'],
      hint: 'The three tiers of security access control.',
      explanation: 'Permissions are mapped respectively to u (user/owner), g (assigned group), and o (others/all other users).',
    ),
    Question(
      id: 'q_13',
      lessonId: 'less_05_1_2',
      concept: 'chmod',
      type: QuestionType.multipleChoice,
      questionText: 'Which command adds execute permissions to a script file for the file owner?',
      options: ['chmod o+x script.sh', 'chmod u+x script.sh', 'chmod g-w script.sh', 'chown owner script.sh'],
      correctAnswers: ['chmod u+x script.sh'],
      hint: 'owner stands for user "u".',
      explanation: '`chmod u+x` tells the system to add (+) execute (x) access for the user owner (u) of the script.',
    ),
    Question(
      id: 'q_14',
      lessonId: 'less_05_1_3',
      concept: 'Numeric permissions',
      type: QuestionType.multipleChoice,
      questionText: 'What permissions set is represented by the numeric sum "644"?',
      options: [
        'user: rwx, group: r-x, others: r-x',
        'user: rw-, group: r--, others: r--',
        'user: r-x, group: r-x, others: r--',
        'user: rw-, group: rw-, others: rw-'
      ],
      correctAnswers: ['user: rw-, group: r--, others: r--'],
      hint: 'Calculate: 6 = 4+2 (rw), 4 = 4 (r), 4 = 4 (r).',
      explanation: '6 (Read+Write = 4+2), 4 (Read = 4), 4 (Read = 4) translates user: rw-, group: r--, others: r--.',
    ),
  ];

  @override
  Future<List<LinuxLevel>> getLevels() async {
    return _levels;
  }

  @override
  Future<List<LinuxModule>> getModules(String levelId) async {
    return _modules.where((m) => m.levelId == levelId).toList();
  }

  @override
  Future<List<Lesson>> getLessons(String moduleId) async {
    return _lessons.where((l) => l.moduleId == moduleId).toList();
  }

  @override
  Future<Lesson?> getLesson(String lessonId) async {
    try {
      return _lessons.firstWhere((l) => l.id == lessonId);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<Question>> getQuestionsForLesson(String lessonId) async {
    return _questions.where((q) => q.lessonId == lessonId).toList();
  }

  @override
  Future<StudentProgress> getStudentProgress() async {
    await _initPrefs();
    final jsonStr = _prefs?.getString(_progressKey);
    if (jsonStr != null) {
      try {
        final Map<String, dynamic> decoded = json.decode(jsonStr);
        return StudentProgress.fromJson(decoded);
      } catch (e) {
        // Handle decoding failure gracefully, fall back to initial progress
        return StudentProgress.initial('Linux Student');
      }
    }
    // Set up default initial progress if no data exists
    final initialProgress = StudentProgress.initial('Linux Student');
    await saveStudentProgress(initialProgress);
    return initialProgress;
  }

  @override
  Future<void> saveStudentProgress(StudentProgress progress) async {
    await _initPrefs();
    final jsonStr = json.encode(progress.toJson());
    await _prefs?.setString(_progressKey, jsonStr);
  }
}
