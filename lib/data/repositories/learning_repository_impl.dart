import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/models/learning_models.dart';
import '../../domain/repositories/learning_repository.dart';

class LearningRepositoryImpl implements LearningRepository {
  static const String _progressKey = 'ubuntu_smart_tutor_progress';
  SharedPreferences? _prefs;

  Future<void> _initPrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // Curriculum Data Definition (Levels 01 to 05)
  final List<LinuxLevel> _levels = [
    LinuxLevel(
      id: 'level_01',
      title: 'Level 01 — Linux Fundamentals',
      description: 'What is Linux? Compare it to other operating systems and discover its role in cloud computing.',
      order: 1,
      moduleIds: ['mod_01_1', 'mod_01_2'],
    ),
    LinuxLevel(
      id: 'level_02',
      title: 'Level 02 — Terminal Fundamentals',
      description: 'Step into the command-line interface. Demystify prompt variables and standard command syntax.',
      order: 2,
      moduleIds: ['mod_02_1'],
    ),
    LinuxLevel(
      id: 'level_03',
      title: 'Level 03 — Linux Filesystem',
      description: 'Learn FHS (Filesystem Hierarchy Standard). Discover where system files and configurations hide.',
      order: 3,
      moduleIds: ['mod_03_1'],
    ),
    LinuxLevel(
      id: 'level_04',
      title: 'Level 04 — Files & Directories',
      description: 'Master folder CRUD operations and file viewing tools (cat, less, head, tail).',
      order: 4,
      moduleIds: ['mod_04_1', 'mod_04_2'],
    ),
    LinuxLevel(
      id: 'level_05',
      title: 'Level 05 — Permissions',
      description: 'Decipher read-write-execute (rwx) flags, user categories, and octal codes (755, 644).',
      order: 5,
      moduleIds: ['mod_05_1'],
    ),
  ];

  final List<LinuxModule> _modules = [
    LinuxModule(
      id: 'mod_01_1',
      levelId: 'level_01',
      title: 'Linux Basics',
      description: 'Origins of the kernel, open-source principles, and GNU systems.',
      lessonIds: ['less_01_1_1', 'less_01_1_2', 'less_01_1_3'],
    ),
    LinuxModule(
      id: 'mod_01_2',
      levelId: 'level_01',
      title: 'Linux & The Cloud',
      description: 'Why servers use Ubuntu and the differences between GUI and CLI.',
      lessonIds: ['less_01_2_1', 'less_01_2_2'],
    ),
    LinuxModule(
      id: 'mod_02_1',
      levelId: 'level_02',
      title: 'First Terminal Commands',
      description: 'Deconstructing the terminal prompt and standard directories.',
      lessonIds: ['less_02_1_1', 'less_02_1_2', 'less_02_1_3'],
    ),
    LinuxModule(
      id: 'mod_03_1',
      levelId: 'level_03',
      title: 'The Filesystem Tree',
      description: 'Navigating unified roots and standard Linux folders.',
      lessonIds: ['less_03_1_1', 'less_03_1_2'],
    ),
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
      description: 'Command line utilities to view file contents.',
      lessonIds: ['less_04_2_1'],
    ),
    LinuxModule(
      id: 'mod_05_1',
      levelId: 'level_05',
      title: 'Read, Write & Execute',
      description: 'Understanding permissions flags and numeric octal mapping.',
      lessonIds: ['less_05_1_1', 'less_05_1_2', 'less_05_1_3'],
    ),
  ];

  final List<Lesson> _lessons = [
    // ==========================================
    // LEVEL 1: LINUX FUNDAMENTALS
    // ==========================================
    Lesson(
      id: 'less_01_1_1',
      moduleId: 'mod_01_1',
      title: 'What is Linux?',
      concepts: ['Linux OS', 'Open Source', 'Distributions'],
      xpReward: 15,
      sections: [
        LessonSection(
          heading: 'The Lego House Analogy',
          body: 'Operating systems like Windows and macOS are like pre-built, locked houses. You can live in them and move the furniture, but you cannot move the walls, inspect the building blueprints, or modify the foundation. \n\nLinux is like a massive box of Lego blocks. The source code is completely open, meaning you can look at every single brick, change its color, modify its shape, or build an entirely custom room from scratch. Anyone is allowed to inspect, edit, and distribute its core files.',
        ),
        LessonSection(
          heading: 'What is an Operating System?',
          body: 'An operating system (OS) is the software that manages your computer\'s hardware and allows you to interact with it. Linux is a family of Unix-like operating systems. It was created in 1991 by Linus Torvalds, a Finnish college student who wanted a free operating system similar to Unix.',
        ),
        LessonSection(
          heading: 'What is a "Distribution" (Distro)?',
          body: 'Because Linux is open-source, no single company owns it. Instead, various groups package the Linux kernel with graphical desktop interfaces, software tools, and package installation managers to create a complete OS. These pre-packaged versions are called "distributions" or "distros".\n\n• Ubuntu: The most popular distro for beginners and servers, developed by Canonical.\n• Debian: An ultra-stable community distro that Ubuntu is built on top of.\n• Arch Linux: A minimalist distro where the user manually installs and configures every component.',
          tip: 'Even though Android runs on a modified Linux kernel, we do not call it a Linux distribution because it lacks standard Linux utilities and GNU applications.',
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
          heading: 'The Restaurant Analogy',
          body: 'Think of a computer as a busy restaurant. The hardware components (CPU, RAM, storage disk) are the chefs in the kitchen. The software programs (your web browser, music player, database) are the customers in the dining area. \n\nThe customers cannot walk into the kitchen and grab food themselves—that would cause chaos. Instead, they give their orders to the Restaurant Manager. \n\nThe Restaurant Manager is the Kernel. It sits between software and hardware, allocating system resources, managing data transfers, and ensuring that no program crashes the computer by hoarding RAM or CPU.',
        ),
        LessonSection(
          heading: 'User Space vs. Kernel Space',
          body: 'To prevent applications from accidentally overwriting crucial system files, memory is strictly partitioned:\n\n1. **User Space**: The restricted dining room. Standard applications (like your browser, text editor, or shell terminal) run here. If a program crashes in User Space, only that application dies.\n2. **Kernel Space**: The kitchen. Reserved exclusively for the kernel, device drivers, and system-level operations. If an error occurs in Kernel Space, the entire machine crashes instantly. This crash is called a **Kernel Panic**.',
          warning: 'A Kernel Panic is the Linux equivalent of the Windows Blue Screen of Death (BSOD). It usually indicates hardware failure or a buggy device driver.',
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
          heading: 'The Car Analogy',
          body: 'A functioning car needs an engine, but it also needs wheels, a chassis, steering, and seats. \n\nIn 1983, Richard Stallman started the GNU Project to build a completely free, Unix-like operating system. By 1991, they had built almost all the chassis and cabin components (compilers, shell prompts, file editors), but their engine (the kernel) was unfinished.\n\nIn 1991, Linus Torvalds created the Linux kernel (the engine) but had no chassis. By placing the Linux engine inside the GNU chassis, the world got a fully working car. That is why the operating system is technically called **GNU/Linux**.',
        ),
        LessonSection(
          heading: 'The GPL License',
          body: 'GNU software is distributed under the GPL (General Public License). This license guarantees the "Four Freedoms":\n1. The freedom to run the program for any purpose.\n2. The freedom to study how it works and modify it.\n3. The freedom to redistribute copies.\n4. The freedom to distribute copies of modified versions.',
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
          heading: 'The Race Car Analogy',
          body: 'Ubuntu Desktop is like a standard consumer car. It has air conditioning, leather seats, a dashboard screen, and heavy soundproofing. This is equivalent to the **GUI (Graphical User Interface)**—folders, icons, window taskbars, and mouse pointer menus.\n\nUbuntu Server is like a professional drag-race car. The passenger seats, radio, and interior panels are stripped away to minimize weight. This is the **CLI (Command Line Interface)**—no graphical windows, no mouse support. You interact with it entirely by typing commands into a black terminal window.',
          tip: 'Ubuntu Server uses significantly less RAM and CPU because it doesn\'t run desktop managers. This makes it faster and leaves more computing resources for your databases and applications.',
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
          heading: 'The Windows vs. Linux Cost Comparison',
          body: 'Imagine you want to start a web hosting company that scales up to 1,000 servers in the cloud:\n\n• **Windows Server**: Requires buying individual commercial licenses from Microsoft for every single server machine. At hundreds of dollars per license, your operating cost jumps by hundreds of thousands of dollars.\n• **Ubuntu Server**: Totally free. Scaling to 1,000 or 10,000 servers costs \$0 in operating system license fees.\n\nCombined with extreme stability (Linux servers can run for years without reboots) and modular security permissions, Linux has become the backbone of modern cloud providers like AWS, Google Cloud, and Azure.',
        ),
      ],
    ),

    // ==========================================
    // LEVEL 2: TERMINAL FUNDAMENTALS
    // ==========================================
    Lesson(
      id: 'less_02_1_1',
      moduleId: 'mod_02_1',
      title: 'Opening the Terminal',
      concepts: ['Terminal', 'Shell', 'Command Line'],
      xpReward: 15,
      sections: [
        LessonSection(
          heading: 'Deconstructing the Prompt',
          body: 'When you open a terminal in Ubuntu, you see a command prompt waiting for your input:\n\n`student@ubuntu:~\$ `\n\nLet\'s break this down piece by piece:\n\n1. **`student`**: The username of the account you are logged into.\n2. **`@`**: Indicates "at".\n3. **`ubuntu`**: The hostname (the computer\'s network name).\n4. **`:`**: Separator between the host and your location.\n5. **`~`**: Represents your current directory. A tilde `~` is a shortcut representing your **Home Directory** (like `C:\\Users\\username` in Windows).\n6. **`\$`**: The privilege indicator. A `\$` means you are a standard user. If this symbol changes to a hash `#`, it means you are the root administrator (super-user).',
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
          heading: 'The English Sentence Comparison',
          body: 'You can think of a Linux command as a grammatical sentence following a structured pattern:\n\n`Verb (Command) ➔ Adverb (Flags/Options) ➔ Noun (Arguments)`\n\n- **Command (Verb)**: The action program you want to execute (e.g., `ls` which lists files).\n- **Flags/Options (Adverb)**: Modifies how the action is performed. Typically prefixed by a hyphen `-` (e.g. `-l` for detailed list, or `--all`).\n- **Arguments (Noun)**: The target or file path you want the command to act upon (e.g. `/var/log`).',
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
          heading: 'The Windows File Explorer Comparison',
          body: 'In a graphical File Explorer, you navigate folders visually by clicking. In the terminal, you do this using three essential navigation commands:\n\n1. **`pwd` (Print Working Directory)**: Tells you where your cursor is currently standing in the filesystem tree.\n2. **`ls` (List)**: Opens the folder and lists all files inside. \n3. **`cd` (Change Directory)**: Moves your cursor into another folder, equivalent to double-clicking a directory icon.',
        ),
        LessonSection(
          heading: 'Print Working Directory: pwd',
          body: 'Run `pwd` to print the absolute path of your current folder. It will output a path starting from the root directory `/`.',
          codeSnippet: 'pwd',
        ),
        LessonSection(
          heading: 'List Directory: ls',
          body: 'By default, `ls` lists only visible files in a flat row. Add options for detail:\n- `ls -l`: Detailed long list (shows permissions, size, and date modified).\n- `ls -a`: Lists all files, including hidden files (files starting with a dot, e.g. `.bash_history`).\n- Combined: `ls -la` (shows a detailed list of all files).',
          codeSnippet: 'ls -la',
        ),
        LessonSection(
          heading: 'Change Directory: cd',
          body: 'Navigate by specifying a path. Run `cd` with no arguments, or `cd ~` to return back to your personal home folder instantly.',
          codeSnippet: 'cd /var/log',
        ),
      ],
    ),

    // ==========================================
    // LEVEL 3: LINUX FILESYSTEM
    // ==========================================
    Lesson(
      id: 'less_03_1_1',
      moduleId: 'mod_03_1',
      title: 'Filesystem Hierarchy',
      concepts: ['Root /', 'FHS', 'Directory Tree'],
      xpReward: 15,
      sections: [
        LessonSection(
          heading: 'The Unified Tree vs. Drive Letters',
          body: 'In Windows, each hard drive or flash drive gets its own letter, creating separate trees like `C:\\` and `D:\\`. \n\nIn Linux, there are **no drive letters**. The entire system is structured as one single, massive tree. The trunk of the tree starts at the root directory, represented by a single forward slash (`/`). \n\nWhen you connect a second hard drive or USB disk, it is "mounted" (attached) as a folder inside this single tree (e.g. `/media/usb`).',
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
          heading: 'The Office Building Analogy',
          body: 'Think of the Linux directory tree as a structured office building:\n\n• **`/home` (The Bedrooms/Offices)**: Personal spaces for standard users. Standard accounts have read/write access to their own workspace (e.g., `/home/student`), but cannot enter another user\'s private workspace.\n• **`/etc` (The Registry/Control Room)**: Contains flat text configuration files for the operating system and services. If you need to edit the SSH setup, configure Nginx, or adjust system hosts, the files will reside here.\n• **`/bin` and `/sbin` (The Toolbox)**: `/bin` holds basic system binary executables used by everyone (like `ls`, `cat`, and `cd`). `/sbin` holds system-administration binaries meant for the system administrator (super-user).',
          tip: 'Almost all configurations inside /etc require administrator privileges to edit. You must prefix your editing commands with `sudo` (SuperUser Do).',
        ),
      ],
    ),

    // ==========================================
    // LEVEL 4: FILES & DIRECTORIES
    // ==========================================
    Lesson(
      id: 'less_04_1_1',
      moduleId: 'mod_04_1',
      title: 'Creating Files & Folders: touch, mkdir',
      concepts: ['touch', 'mkdir'],
      xpReward: 20,
      sections: [
        LessonSection(
          heading: 'Creating Empty Files: touch',
          body: 'The `touch` command creates a new empty file at your current location. If the file already exists, `touch` updates its "last modified" timestamp to the current time without altering its contents.',
          codeSnippet: 'touch index.html',
        ),
        LessonSection(
          heading: 'Creating Folders: mkdir',
          body: 'The `mkdir` (Make Directory) command creates folders. If you want to build nested folders (e.g., a folder `css` inside a folder `assets` inside a folder `project`), add the `-p` parent flag. Without it, the command will fail if the parent folder does not exist.',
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
          heading: 'Copying (Xeroxing): cp',
          body: 'Use `cp [source] [destination]` to copy files. To copy a folder and all files inside it, add the recursive `-r` flag. Without `-r`, copying directories will fail.',
          codeSnippet: 'cp -r project project_backup',
        ),
        LessonSection(
          heading: 'Moving & Renaming: mv',
          body: 'The `mv` command moves a file to a new path. Since moving a file to the same folder with a different name effectively renames it, `mv` is used for renaming files too.',
          codeSnippet: 'mv style.css assets/css/main.css',
        ),
        LessonSection(
          heading: 'The Shredder: rm',
          body: 'The `rm` (Remove) command deletes files. To delete directories, add the recursive `-r` flag. \n\n**CRITICAL WARNING**: Linux has no graphical Recycle Bin or Trash can. Once you hit enter on `rm`, the sectors on the disk are overwritten. There is no undelete or restore option.',
          warning: 'Never run `rm -rf /`. The `-f` flag overrides safety prompts. Running this as root will completely wipe the server\'s operating system files without confirmation.',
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
          body: 'The `cat` (concatenate) command dumps the entire content of a file into the terminal display. This is useful for short config files, but makes it hard to read long logs.',
          codeSnippet: 'cat /etc/hostname',
        ),
        LessonSection(
          heading: 'Scrollable Reading: less',
          body: 'For large files, use `less`. It loads files page-by-page. Navigating is easy: use arrow keys, PageUp/PageDown, and type `q` to exit.',
          codeSnippet: 'less /var/log/syslog',
        ),
        LessonSection(
          heading: 'Reading the Ends: head and tail',
          body: '`head` reads the first 10 lines, and `tail` reads the final 10 lines. \n\nWhen diagnosing active errors in web servers (like Nginx), run `tail -f` (follow). This keeps the file open and streams new log lines to your screen as they occur.',
          codeSnippet: 'tail -f /var/log/nginx/error.log',
        ),
      ],
    ),

    // ==========================================
    // LEVEL 5: PERMISSIONS
    // ==========================================
    Lesson(
      id: 'less_05_1_1',
      moduleId: 'mod_05_1',
      title: 'Understanding rwx Flags',
      concepts: ['Permissions', 'rwx', 'User Group Others'],
      xpReward: 20,
      sections: [
        LessonSection(
          heading: 'The Security Badge Analogy',
          body: 'Imagine an office building with security access clearance cards. Access control is divided into three groups:\n\n1. **User (u)**: The owner/author of the document.\n2. **Group (g)**: Users in the assigned team department.\n3. **Others (o)**: Everyone else in the company.\n\nFor each scope, you can grant or deny three permission flags:\n- **r (read)**: View file text / list directory contents.\n- **w (write)**: Edit file content / add, rename, or delete files in directories.\n- **x (execute)**: Run the file (scripts/binaries) / enter a directory using `cd`.',
        ),
        LessonSection(
          heading: 'Reading Permission Lines',
          body: 'When you run `ls -l`, permissions display as a 10-character string (e.g. `-rwxr-xr-x`):\n\n• Character 1: File type (`-` for standard file, `d` for directory).\n• Characters 2-4: Owner permissions (`rwx`).\n• Characters 5-7: Group permissions (`r-x`).\n• Characters 8-10: Others permissions (`r-x`).',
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
          heading: 'Symbolic Mode (Letters)',
          body: 'The `chmod` (Change Mode) command updates file access. In symbolic mode, you combine scope letters (u, g, o, or a for all), arithmetic operators (+ to add, - to remove, = to set), and flags (r, w, x):\n\n• `chmod u+x script.sh` (Add execute permission for the file owner)\n• `chmod g-w config.json` (Remove write permission from the group)\n• `chmod o=r index.html` (Set others\' permission to exactly read-only)',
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
          heading: 'The Binary Octal Calculation',
          body: 'Permissions are most commonly written as three numbers (e.g. `755`). Each number represents a scope: User, Group, and Others.\n\nThe number is calculated by adding the values of the permissions granted:\n\n- **4**: Read (r)\n- **2**: Write (w)\n- **1**: Execute (x)\n- **0**: No permission (-)\n\nLet\'s calculate common sets:\n- **`7`** = 4 + 2 + 1 (read + write + execute ➔ `rwx`)\n- **`6`** = 4 + 2 + 0 (read + write ➔ `rw-`)\n- **`5`** = 4 + 0 + 1 (read + execute ➔ `r-x`)\n- **`4`** = 4 + 0 + 0 (read only ➔ `r--`)\n\nTherefore, running `chmod 755 setup.sh` sets owner to `rwx` (7), group to `r-x` (5), and others to `r-x` (5). \n\nSimilarly, `chmod 644 index.html` sets owner to `rw-` (6), group to `r--` (4), and others to `r--` (4).',
          codeSnippet: 'chmod 755 setup.sh',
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
      explanation: 'The `/etc` folder contains configuration files for the system.',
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
      explanation: '6 (Read+Write = 4+2), 4 (Read = 4), 4 (Read = 4) translates to user: rw-, group: r--, others: r--.',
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
        return StudentProgress.initial('Linux Student');
      }
    }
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
