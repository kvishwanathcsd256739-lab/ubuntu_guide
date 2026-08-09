import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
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
      description: 'Establish the core mental models of Linux. Understand operating systems, kernels, and distributions.',
      order: 1,
      moduleIds: ['mod_01_1', 'mod_01_2'],
    ),
    LinuxLevel(
      id: 'level_02',
      title: 'Level 02 — Terminal Fundamentals',
      description: 'Enter the CLI. Learn how standard command prompt layouts work, run basic commands, and navigate directories.',
      order: 2,
      moduleIds: ['mod_02_1'],
    ),
    LinuxLevel(
      id: 'level_03',
      title: 'Level 03 — Linux Filesystem',
      description: 'Explore the root tree `/` and the Filesystem Hierarchy Standard (FHS).',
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
      title: 'Linux Core Models',
      description: 'System startup operations, kernels, and GNU collaboration.',
      lessonIds: ['less_01_1_1', 'less_01_1_2', 'less_01_1_3'],
    ),
    LinuxModule(
      id: 'mod_01_2',
      levelId: 'level_01',
      title: 'Operating Environments',
      description: 'Ubuntu interfaces (Server vs Desktop) and hosting platforms.',
      lessonIds: ['less_01_2_1', 'less_01_2_2'],
    ),
    LinuxModule(
      id: 'mod_02_1',
      levelId: 'level_02',
      title: 'The Terminal Interface',
      description: 'Working with your very first command line prompt.',
      lessonIds: ['less_02_1_1', 'less_02_1_2', 'less_02_1_3'],
    ),
    LinuxModule(
      id: 'mod_03_1',
      levelId: 'level_03',
      title: 'The Directory Tree',
      description: 'Unified root directories and standard paths.',
      lessonIds: ['less_03_1_1', 'less_03_1_2'],
    ),
    LinuxModule(
      id: 'mod_04_1',
      levelId: 'level_04',
      title: 'Managing Directories',
      description: 'File and folder CRUD commands.',
      lessonIds: ['less_04_1_1', 'less_04_1_2'],
    ),
    LinuxModule(
      id: 'mod_04_2',
      levelId: 'level_04',
      title: 'Reading Files',
      description: 'Viewing utilities for configurations and logs.',
      lessonIds: ['less_04_2_1'],
    ),
    LinuxModule(
      id: 'mod_05_1',
      levelId: 'level_05',
      title: 'Access Management',
      description: 'Permissions flags, ownership, and chmod controls.',
      lessonIds: ['less_05_1_1', 'less_05_1_2', 'less_05_1_3'],
    ),
  ];

  final List<Lesson> _lessons = [
    // ==========================================================
    // LEVEL 1: LINUX FUNDAMENTALS
    // ==========================================================
    Lesson(
      id: 'less_01_1_1',
      moduleId: 'mod_01_1',
      title: 'What Happens When You Boot a Linux PC?',
      concepts: ['Boot Process', 'BIOS/UEFI', 'GRUB', 'systemd'],
      xpReward: 20,
      sections: [
        LessonSection(
          heading: '1. The Problem',
          body: 'When you press the power button, the screen goes from black to displaying a login prompt. If a system gets stuck on a blank screen during boot, you cannot fix it without knowing exactly which stage is failing. Is it the motherboard? Is it the boot file? Or did a database service freeze?',
        ),
        LessonSection(
          heading: '2. The Analogy: Opening a Factory',
          body: 'Imagine opening a massive dark factory at 6 AM:\n'
              '• Stage 1: You flip the main breaker. Electricity flows to machines, but they are idle (Power On).\n'
              '• Stage 2: A safety inspector checks the floor structures using a hardcoded checklist (BIOS/UEFI).\n'
              '• Stage 3: The inspector tells the general manager to enter (Bootloader/GRUB).\n'
              '• Stage 4: The general manager walks in, loads the operational blueprints, and takes control of the machinery (Kernel Init).\n'
              '• Stage 5: The general manager hires a supervisor to run shifts (systemd/init).\n'
              '• Stage 6: The supervisor starts specialized departments like security guards (SSH service) and note-takers (Logs).',
        ),
        LessonSection(
          heading: '3. Technical Explanation',
          body: 'The real boot sequence consists of five strict phases:\n\n'
              '1. **Power-On & POST (Power-On Self-Test)**: UEFI firmware on the motherboard checks components (RAM, CPU) and searches disks for a bootloader.\n'
              '2. **Bootloader (GRUB)**: UEFI runs GRUB. GRUB copies the Linux Kernel (`vmlinuz`) and initial RAM disk (`initrd`) from storage into RAM.\n'
              '3. **Kernel Initialization**: The Kernel configures memory and loads drivers. It mounts the root directory `/` in read-only mode to check for errors, then starts `/sbin/init`.\n'
              '4. **systemd**: The first user process (PID 1). It spawns background system services concurrently.\n'
              '5. **Login Shell**: Spawns the login screen. Once verified, it executes your shell interpreter (Bash).',
        ),
        LessonSection(
          heading: '4. Hands-on Command',
          body: 'To see how long the server has been running since the boot sequence initialized, use the `uptime` command:',
          codeSnippet: 'uptime',
        ),
        LessonSection(
          heading: '5. Internal Explanation',
          body: 'When you run `uptime`, the program reads statistical metadata directly from the `/proc/uptime` virtual file. The CPU doesn\'t calculate the time from scratch; it reads the elapsed time counter that the Kernel started incrementing during Phase 3 of the boot process.',
        ),
        LessonSection(
          heading: '6. Common Mistakes',
          body: 'Mistaking the Bootloader (GRUB) for the operating system itself. If GRUB is corrupted, the system shows `grub rescue>`. This means the motherboard works, but the manager cannot locate the Kernel on disk. Reinstalling the entire operating system is unnecessary; you only need to repair the GRUB config.',
        ),
        LessonSection(
          heading: '7. Exercise',
          body: 'A server turns on, but displays the UEFI setup screen instead of booting Ubuntu. Explain which phase failed, and what you would inspect first (e.g. boot drive settings in UEFI vs GRUB files).',
        ),
      ],
    ),
    Lesson(
      id: 'less_01_1_2',
      moduleId: 'mod_01_1',
      title: 'The Linux Kernel',
      concepts: ['Kernel Space', 'User Space', 'Hardware Interface'],
      xpReward: 20,
      sections: [
        LessonSection(
          heading: '1. The Problem',
          body: 'If application programs could talk directly to hardware, a buggy browser script could overwrite database storage disks or hog 100% of physical memory, crashing the entire machine. We need a mediator to secure and manage physical hardware.',
        ),
        LessonSection(
          heading: '2. The Analogy: Restaurant Manager',
          body: 'Think of a computer as a restaurant:\n'
              '• Hardware (CPU, RAM, Disks) represents the chefs in the kitchen.\n'
              '• Applications (browser, text editor) are customers in the dining room.\n\n'
              'Customers cannot walk into the kitchen and cook food themselves. Instead, they give their orders to the Restaurant Manager (the Kernel). The manager registers the orders, allocates resources, and brings the food back. The customers never touch the hot stove directly.',
        ),
        LessonSection(
          heading: '3. Technical Explanation',
          body: 'To prevent user applications from causing system crashes, operating memory is divided into two spaces:\n\n'
              '1. **User Space**: The restricted area where user applications (browsers, shells) run. They must make a **System Call** (request) to the Kernel to read files or write to memory.\n'
              '2. **Kernel Space**: The privileged area where the Kernel, device drivers, and system extensions run with full hardware access.',
          warning: 'If a program in User Space crashes, only that app dies. If an error occurs in Kernel Space (like a bad driver), the entire computer crashes instantly (Kernel Panic).',
        ),
        LessonSection(
          heading: '4. Hands-on Command',
          body: 'To print the current Linux Kernel version, architecture, and build date, use the `uname -a` command:',
          codeSnippet: 'uname -a',
        ),
        LessonSection(
          heading: '5. Internal Explanation',
          body: 'When you run `uname`, the command makes a system call to the Kernel, requesting data from the internal structures. The Kernel retrieves this string from kernel memory and prints it to User Space output.',
        ),
        LessonSection(
          heading: '6. Common Mistakes',
          body: 'Assuming that User Space programs can access physical memory addresses directly. In modern Linux, all user addresses are virtualized by the Kernel\'s memory management unit.',
        ),
        LessonSection(
          heading: '7. Exercise',
          body: 'Explain what happens when your web browser crashes vs when a disk controller driver crashes. Which space was affected in each case?',
        ),
      ],
    ),
    Lesson(
      id: 'less_01_1_3',
      moduleId: 'mod_01_1',
      title: 'GNU/Linux Collaboration',
      concepts: ['GNU Utilities', 'Open Source', 'GPL'],
      xpReward: 15,
      sections: [
        LessonSection(
          heading: '1. The Problem',
          body: 'Having an operating system kernel is useless if you don\'t have a shell terminal to type commands, a compiler to build code, or file editor tools to modify settings. We need user utilities to make the kernel functional.',
        ),
        LessonSection(
          heading: '2. The Analogy: The Engine and the Chassis',
          body: 'A working car needs both an engine and a chassis (wheels, body, steering wheel, seats).\n\n'
              '• Linus Torvalds built the engine (the Linux Kernel) but had no car chassis.\n'
              '• Richard Stallman and the GNU project had built the chassis (shell prompts, compiler tools) but their engine (Hurd kernel) was unfinished.\n\n'
              'By putting the Linux engine inside the GNU chassis, they created a complete car (GNU/Linux).',
        ),
        LessonSection(
          heading: '3. Technical Explanation',
          body: 'What we commonly call "Linux" is actually the combination of the Linux Kernel and the GNU software suite. The GNU General Public License (GPL) guarantees that the code remains free and open source. If someone modifies GPL code and distributes it, they *must* release their modifications to the public.',
        ),
        LessonSection(
          heading: '4. Hands-on Command',
          body: 'To see the license and version of your command shell utility, you can run:',
          codeSnippet: 'bash --version',
        ),
        LessonSection(
          heading: '5. Common Mistakes',
          body: 'Believing that Linux is owned by a single commercial entity. Linux is developed collaboratively by thousands of developers funded by the Linux Foundation and major tech firms.',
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
          heading: '1. The Problem',
          body: 'Running graphical desktop interfaces (windows, animations, mouse interactions) consumes hundreds of megabytes of RAM and CPU cycles. In server hosting, hardware must be optimized to run apps and databases, not display graphical window frames.',
        ),
        LessonSection(
          heading: '2. The Analogy: Passenger Car vs Drag-Race Car',
          body: '• Ubuntu Desktop is like a consumer passenger car with air conditioning, leather seats, and screens (Graphical User Interface - GUI). It\'s comfortable but heavy.\n'
              '• Ubuntu Server is like a professional drag-race car. The passenger seats and dashboards are completely stripped out to minimize weight. You interact with it entirely by typing commands (Command Line Interface - CLI). It has no mouse pointer or window icons.',
        ),
        LessonSection(
          heading: '3. Technical Explanation',
          body: 'Ubuntu Desktop runs windowing systems like Xorg or Wayland along with GNOME desktop environments, consuming up to 1GB of idle RAM. Ubuntu Server boots directly into a command shell (tty), using less than 150MB of RAM at idle. It runs the exact same Linux kernel but strips out graphical display layers.',
        ),
        LessonSection(
          heading: '4. Hands-on Command',
          body: 'To see how much memory (RAM) is currently free and used on your machine in a human-readable format, run:',
          codeSnippet: 'free -h',
        ),
        LessonSection(
          heading: '5. Internal Explanation',
          body: 'The `free` command calls a system query requesting memory usage stats from `/proc/meminfo`. Running this on Server will show much lower usage compared to Desktop.',
        ),
      ],
    ),
    Lesson(
      id: 'less_01_2_2',
      moduleId: 'mod_01_2',
      title: 'Why Linux Dominates Servers',
      concepts: ['Licensing', 'Stability', 'Cloud Infrastructure'],
      xpReward: 15,
      sections: [
        LessonSection(
          heading: '1. The Problem',
          body: 'If scaling your application to 1,000 servers in AWS required paying a \$500 license fee to Microsoft or Apple for every virtual machine, scaling costs would kill startups. We need a secure, stable, and free system.',
        ),
        LessonSection(
          heading: '2. The Analogy: Licensing Tolls vs Open Highway',
          body: 'Using commercial operating systems on cloud instances is like driving on a highway with expensive toll booths every mile. Using Ubuntu Server is like driving on an open public highway with no tolls. You scale as wide as you want, paying only for the gas (cloud hardware compute charges), not the road access license.',
        ),
        LessonSection(
          heading: '3. Technical Explanation',
          body: 'Ubuntu Server is open source and licensed under GPL, meaning license costs are zero. Additionally, Linux supports modular services: you can update software configs, install packages, and scale disks without needing a system reboot. Most Windows servers require reboots after routine updates, causing downtime.',
        ),
      ],
    ),

    // ==========================================================
    // LEVEL 2: TERMINAL FUNDAMENTALS
    // ==========================================================
    Lesson(
      id: 'less_02_1_1',
      moduleId: 'mod_02_1',
      title: 'Opening the Terminal & Prompt Deconstruction',
      concepts: ['Terminal Prompt', 'Tilde ~', 'Privilege Levels'],
      xpReward: 15,
      sections: [
        LessonSection(
          heading: '1. The Problem',
          body: 'When you open a terminal, you see a cryptic line like `student@ubuntu:~\$ `. If you don\'t understand this prompt, you won\'t know who you are, what computer you are on, or whether you have admin rights.',
        ),
        LessonSection(
          heading: '2. The Analogy: ID Badges',
          body: 'Think of the prompt as an automated badge ID display above your desk. It shows your name, what department office you are in, and whether your card is a Standard Key Card (`\$`) or a Master Key Card (`#`).',
        ),
        LessonSection(
          heading: '3. Technical Explanation',
          body: 'Let\'s break down the prompt step-by-step:\n\n'
              '• **`student`**: The current user account username.\n'
              '• **`@`**: Indicates location ("at").\n'
              '• **`ubuntu`**: The network host name of this machine.\n'
              '• **`:`**: A separator character.\n'
              '• **`~`**: Represents your current directory. The tilde `~` specifically represents your **Home Directory** (`/home/student`).\n'
              '• **`\$`**: The standard user privilege indicator. If you log in as root (administrator), this changes to `#`.',
        ),
        LessonSection(
          heading: '4. Hands-on Command',
          body: 'To verify exactly who you are logged in as, type the following command and hit Enter:',
          codeSnippet: 'whoami',
        ),
        LessonSection(
          heading: '5. Internal Explanation',
          body: 'The `whoami` program queries the active process uid (User ID) from the kernel and maps it to the username stored in `/etc/passwd`. It prints this name to standard output.',
        ),
        LessonSection(
          heading: '6. Common Mistakes',
          body: 'Running commands as root (indicated by `#` prompt) unnecessarily. Standard actions should be run with `\$` to prevent accidental deletion of system configuration files.',
        ),
      ],
    ),
    Lesson(
      id: 'less_02_1_2',
      moduleId: 'mod_02_1',
      title: 'Command Structure: Verbs, Adverbs, Nouns',
      concepts: ['Command Syntax', 'Flags', 'Arguments'],
      xpReward: 20,
      sections: [
        LessonSection(
          heading: '1. The Problem',
          body: 'Typing commands blindly without understanding flags or arguments leads to syntax errors, command failures, or unintended file changes. We need a general syntax pattern.',
        ),
        LessonSection(
          heading: '2. The Analogy: Grammatical Sentences',
          body: 'Linux commands follow a simple sentence structure:\n\n'
              '`Verb (Command) ➔ Adverb (Flags/Options) ➔ Noun (Arguments)`\n\n'
              '• **Command (Verb)**: The action program you want to run (e.g. `ls`).\n'
              '• **Flags (Adverb)**: Modifies how the command executes. Usually prefixed by a single hyphen `-` or double hyphens `--` (e.g. `-l` for list details, `-a` for all).\n'
              '• **Arguments (Noun)**: The target file or path you want to affect (e.g. `/var/log`).',
        ),
        LessonSection(
          heading: '3. Technical Explanation',
          body: 'Linux commands are parsed by the shell into arrays of strings. The first string is the binary path to execute, and the remaining strings are passed to the program as command arguments. Options (flags) alter code pathways inside the binary.',
        ),
        LessonSection(
          heading: '4. Hands-on Command',
          body: 'List all files (including hidden ones) in detail inside the `/var` directory:',
          codeSnippet: 'ls -la /var',
        ),
        LessonSection(
          heading: '5. Common Mistakes',
          body: 'Missing spaces between the command, flags, and arguments. E.g. `ls-la` will fail. The shell reads spaces as argument separators.',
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
          heading: '1. The Problem',
          body: 'In the CLI, there is no visual window or desktop showing where you are. If you don\'t know how to move between folders or list their contents, you are effectively blind in your own operating system.',
        ),
        LessonSection(
          heading: '2. The Analogy: File Cabinets',
          body: 'Imagine your system as a massive filing cabinet:\n'
              '• `pwd` is looking at the folder label in your hand to see your current drawer location.\n'
              '• `ls` is looking inside the drawer to see the file folders.\n'
              '• `cd` is closing the drawer and stepping over to open a different drawer.',
        ),
        LessonSection(
          heading: '3. Technical Explanation',
          body: 'The shell maintains an environment variable called `PWD` (Present Working Directory). Every file operation is relative to this folder path unless an absolute path starting with `/` is specified.',
        ),
        LessonSection(
          heading: '4. Hands-on Command',
          body: 'To view your current folder path, list its files, and switch to the system log folder, run these commands in sequence:',
          codeSnippet: 'pwd\nls -l\ncd /var/log',
        ),
        LessonSection(
          heading: '5. Internal Explanation',
          body: 'The `cd` command is a shell built-in function, not an external binary. It modifies the current shell process\'s working directory state in memory.',
        ),
      ],
    ),

    // ==========================================================
    // LEVEL 3: LINUX FILESYSTEM
    // ==========================================================
    Lesson(
      id: 'less_03_1_1',
      moduleId: 'mod_03_1',
      title: 'The Unified Filesystem Tree',
      concepts: ['Root /', 'Mounting', 'FHS Standard'],
      xpReward: 15,
      sections: [
        LessonSection(
          heading: '1. The Problem',
          body: 'In Windows, adding a hard drive creates a separate tree (`D:\\`). In Linux, there are no drive letters. How do you find files on a second disk if there is no D: drive?',
        ),
        LessonSection(
          heading: '2. The Analogy: Tree Branches',
          body: 'In Linux, the filesystem is a single tree. The root is the trunk (`/`). If you attach a second hard drive, you don\'t get a second tree. Instead, you mount it, which is like tying a new branch onto the tree trunk. The new hard drive becomes accessible as a folder (e.g. `/mnt/backup`).',
        ),
        LessonSection(
          heading: '3. Technical Explanation',
          body: 'The Filesystem Hierarchy Standard (FHS) specifies that all files and folders are accessible under the root `/`. Additional storage devices are mounted at specific directory mount points using the kernel\'s Virtual File System (VFS) layer.',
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
          heading: '1. The Problem',
          body: 'If you install a web server, where are its executable binaries? Where do its configurations go? Putting files randomly makes a server unmanageable. Linux has a strict standard location for every file.',
        ),
        LessonSection(
          heading: '2. The Analogy: Office Compartments',
          body: '• `/etc` is the control panel. All service configuration switches reside here in plain text.\n'
              '• `/bin` is the communal toolbox. Holds standard tools (`ls`, `cat`) used by all employees.\n'
              '• `/home` represents individual offices. Each standard employee has a private office desk drawer.',
        ),
        LessonSection(
          heading: '3. Technical Explanation',
          body: '• `/etc`: System configuration files (configs for Nginx, SSH, network).\n'
              '• `/bin` & `/sbin`: Command binary executables. `/sbin` holds admin binaries.\n'
              '• `/home`: Standard users\' private home folders.\n'
              '• `/var`: Variable data directories (logs, databases, mail spools).',
          tip: 'Files under /etc, /bin, and /var are protected. To edit them, you must prefix commands with `sudo` to run as administrator.',
        ),
      ],
    ),

    // ==========================================================
    // LEVEL 4: FILES & DIRECTORIES
    // ==========================================================
    Lesson(
      id: 'less_04_1_1',
      moduleId: 'mod_04_1',
      title: 'Creating Files & Folders: touch, mkdir',
      concepts: ['touch', 'mkdir', 'Paths'],
      xpReward: 20,
      sections: [
        LessonSection(
          heading: '1. The Problem',
          body: 'Creating files or folders one-by-one using graphical menus takes too long. We need to create complex folder directory nests instantly.',
        ),
        LessonSection(
          heading: '2. The Analogy: Blueprint Drawing',
          body: '`touch` is tapping a blank sheet of paper to create it. `mkdir` is building empty storage drawers. Adding the parent flag `-p` is building nesting boxes (a box inside a box inside a box) in one action.',
        ),
        LessonSection(
          heading: '3. Technical Explanation',
          body: '• `touch filename`: Creates an empty file or updates access/modified timestamps if it exists.\n'
              '• `mkdir path`: Creates a directory. The `-p` option creates parent directories recursively if they don\'t exist.',
          codeSnippet: 'mkdir -p project/assets/css\ntouch project/assets/css/style.css',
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
          heading: '1. The Problem',
          body: 'Moving, duplicating, or deleting directories requires knowing recursive options. Additionally, there is no Trash bin in CLI, so deletion errors are catastrophic.',
        ),
        LessonSection(
          heading: '2. The Analogy: Xerox vs Move vs Shredder',
          body: '• `cp` is xeroxing a sheet of paper. To copy a whole box, you must copy recursively (`cp -r`).\n'
              '• `mv` is picking up a folder and putting it somewhere else. You can rename files with it too.\n'
              '• `rm` is the industrial shredder. Once pushed, the paper is destroyed forever.',
          warning: 'Never run `rm -rf /` as root. It recursively shreds the entire filesystem.',
        ),
        LessonSection(
          heading: '3. Technical Explanation',
          body: '• `cp -r source dest`: Recursively copies files.\n'
              '• `mv source dest`: Renames or relocates files.\n'
              '• `rm file`: Deletes standard files. `rm -r directory` deletes folders recursively.',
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
          heading: '1. The Problem',
          body: 'Reading a log file that is 100MB using standard console commands can overload your screen and take several minutes. We need to view files selectively.',
        ),
        LessonSection(
          heading: '2. The Analogy: Reading a Book',
          body: '• `cat` is dumping all book pages onto the floor. Good for 1 page, bad for 100.\n'
              '• `less` is opening the book on a desk, paging through it, and closing it when done (`q`).\n'
              '• `head` reads the first page. `tail` reads the last page. `tail -f` is watching the printer print lines in real-time.',
        ),
        LessonSection(
          heading: '3. Technical Explanation',
          body: '• `cat file`: Dumps full text to stdout.\n'
              '• `less file`: Scrollable terminal interface.\n'
              '• `head -n 5 file`: Prints first 5 lines.\n'
              '• `tail -f file`: Keeps file descriptor open, streaming new lines (crucial for debugging web logs).',
          codeSnippet: 'tail -n 15 /var/log/syslog',
        ),
      ],
    ),

    // ==========================================================
    // LEVEL 5: PERMISSIONS
    // ==========================================================
    Lesson(
      id: 'less_05_1_1',
      moduleId: 'mod_05_1',
      title: 'rwx Permission Flags',
      concepts: ['User Group Others', 'rwx Flags', 'ls -l'],
      xpReward: 20,
      sections: [
        LessonSection(
          heading: '1. The Problem',
          body: 'If all users could write to any file, any user could read another user\'s private code or delete system configurations. We need strict access categories.',
        ),
        LessonSection(
          heading: '2. The Analogy: Building Security Badges',
          body: 'Permissions map to three scopes:\n'
              '• **User (u)**: The file creator.\n'
              '• **Group (g)**: The designated team department.\n'
              '• **Others (o)**: Everyone else in the company.\n\n'
              'The badge permissions are:\n'
              '• **Read (r)**: Look inside a file or see folder contents.\n'
              '• **Write (w)**: Edit the file or delete files in the folder.\n'
              '• **Execute (x)**: Run a script file or `cd` into a folder.',
        ),
        LessonSection(
          heading: '3. Technical Explanation',
          body: 'Run `ls -l` to see permissions (e.g. `-rwxr-xr-x`):\n'
              '• Char 1: File type (`-` standard file, `d` directory).\n'
              '• Chars 2-4: Owner permissions (`rwx`).\n'
              '• Chars 5-7: Group permissions (`r-x`).\n'
              '• Chars 8-10: Others permissions (`r-x`).',
        ),
      ],
    ),
    Lesson(
      id: 'less_05_1_2',
      moduleId: 'mod_05_1',
      title: 'Changing Permissions: chmod',
      concepts: ['chmod', 'Symbolic mode'],
      xpReward: 20,
      sections: [
        LessonSection(
          heading: '1. The Problem',
          body: 'When you write a custom shell script file, Linux marks it as non-executable by default for security. You must change permissions to run it.',
        ),
        LessonSection(
          heading: '2. The Analogy: Updating Access Cards',
          body: '`chmod` stands for "Change Mode". Symbolic chmod maps combinations:\n'
              '• `u+x` (Add execute permission to the user owner)\n'
              '• `g-w` (Remove write permission from the group)\n'
              '• `o=r` (Set others\' permission to exactly read-only)',
          codeSnippet: 'chmod u+x run_script.sh',
        ),
      ],
    ),
    Lesson(
      id: 'less_05_1_3',
      moduleId: 'mod_05_1',
      title: 'Numeric Permissions: 755, 644',
      concepts: ['Octal math', 'Chmod values'],
      xpReward: 25,
      sections: [
        LessonSection(
          heading: '1. The Problem',
          body: 'Symbolic permissions are slow to type. We need a rapid shorthand to set permissions for all scopes simultaneously.',
        ),
        LessonSection(
          heading: '2. The Analogy & Math Calculation',
          body: 'Permissions map to binary bits (sums calculated per scope):\n'
              '• **4**: Read (r)\n'
              '• **2**: Write (w)\n'
              '• **1**: Execute (x)\n'
              '• **0**: No permission (-)\n\n'
              'Sums:\n'
              '• `7` = 4+2+1 = `rwx`\n'
              '• `6` = 4+2+0 = `rw-`\n'
              '• `5` = 4+0+1 = `r-x`\n'
              '• `4` = 4+0+0 = `r--`\n\n'
              'Shorthands:\n'
              '• `chmod 755 script.sh` ➔ Owner: `rwx` (7), Group: `r-x` (5), Others: `r-x` (5).\n'
              '• `chmod 644 file.txt` ➔ Owner: `rw-` (6), Group: `r--` (4), Others: `r--` (4).',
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
      concept: 'Boot Process',
      type: QuestionType.multipleChoice,
      questionText: 'Which program loads the Linux kernel from disk into RAM?',
      options: ['UEFI', 'GRUB', 'systemd', 'Bash'],
      correctAnswers: ['GRUB'],
      hint: 'It is the bootloader, Phase 2 in the boot process.',
      explanation: 'GRUB stands for Grand Unified Bootloader; its main task is to locate the kernel and copy it to RAM.',
    ),
    Question(
      id: 'q_02',
      lessonId: 'less_01_1_2',
      concept: 'Kernel Space',
      type: QuestionType.trueFalse,
      questionText: 'A crash in User Space will trigger a system-wide Kernel Panic.',
      options: ['True', 'False'],
      correctAnswers: ['False'],
      hint: 'User Space is restricted; crashes are contained.',
      explanation: 'False! User Space crashes (like a browser crash) do not impact Kernel Space. Kernel Panics only occur if Kernel Space code fails.',
    ),
    Question(
      id: 'q_03',
      lessonId: 'less_01_1_3',
      concept: 'GNU Utilities',
      type: QuestionType.multipleChoice,
      questionText: 'What represents the engine of the GNU/Linux OS?',
      options: ['GNU shell tools', 'GNU compiler', 'The Linux Kernel', 'The window display manager'],
      correctAnswers: ['The Linux Kernel'],
      hint: 'Linus Torvalds wrote the engine; GNU wrote the car chassis.',
      explanation: 'The kernel is the core engine managing memory and CPU; GNU utilities provide the operational interface.',
    ),

    // --- LEVEL 2 QUESTIONS ---
    Question(
      id: 'q_04',
      lessonId: 'less_02_1_1',
      concept: 'Terminal Prompt',
      type: QuestionType.multipleChoice,
      questionText: 'What does a hash (#) at the end of the prompt indicate?',
      options: ['A temporary directory', 'Standard user permissions', 'Root administrator permissions', 'A network connection error'],
      correctAnswers: ['Root administrator permissions'],
      hint: 'Standard user is indicated by \$, administrator is #.',
      explanation: 'A # represents a privileged superuser (root) shell.',
    ),
    Question(
      id: 'q_05',
      lessonId: 'less_02_1_2',
      concept: 'Flags',
      type: QuestionType.multipleChoice,
      questionText: 'In the command `ls -la /var`, which part represents the flag options?',
      options: ['ls', '-la', '/var', 'none'],
      correctAnswers: ['-la'],
      hint: 'Options are prefixed by hyphens.',
      explanation: '`-la` represents the options altering the output format of directory listings.',
    ),
    Question(
      id: 'q_06',
      lessonId: 'less_02_1_3',
      concept: 'pwd',
      type: QuestionType.multipleChoice,
      questionText: 'Which command prints the working directory?',
      options: ['cd', 'ls', 'pwd', 'whoami'],
      correctAnswers: ['pwd'],
      hint: 'Print Working Directory.',
      explanation: '`pwd` outputs the absolute directory path of your shell workspace.',
    ),

    // --- LEVEL 3 QUESTIONS ---
    Question(
      id: 'q_07',
      lessonId: 'less_03_1_1',
      concept: 'Root /',
      type: QuestionType.multipleChoice,
      questionText: 'What represents the absolute root of a Linux filesystem?',
      options: ['\\', '/', '~', 'C:'],
      correctAnswers: ['/'],
      hint: 'Everything starts here.',
      explanation: 'A forward slash (/) is the root directory in the FHS unified filesystem.',
    ),
    Question(
      id: 'q_08',
      lessonId: 'less_03_1_2',
      concept: '/etc',
      type: QuestionType.multipleChoice,
      questionText: 'Where are configuration files for services like Nginx or SSH stored?',
      options: ['/bin', '/home', '/etc', '/var'],
      correctAnswers: ['/etc'],
      hint: 'The configuration control panel.',
      explanation: '`/etc` holds configuration settings for the OS and installed programs.',
    ),

    // --- LEVEL 4 QUESTIONS ---
    Question(
      id: 'q_09',
      lessonId: 'less_04_1_1',
      concept: 'mkdir',
      type: QuestionType.multipleChoice,
      questionText: 'Which flag allows creating nested directories automatically?',
      options: ['-r', '-p', '-f', '-d'],
      correctAnswers: ['-p'],
      hint: 'Think parent directories.',
      explanation: 'The `-p` (parents) flag creates parent directories if they don\'t already exist.',
    ),
    Question(
      id: 'q_10',
      lessonId: 'less_04_1_2',
      concept: 'rm',
      type: QuestionType.trueFalse,
      questionText: 'In the terminal, the `rm` command deletes files permanently without using a Trash bin.',
      options: ['True', 'False'],
      correctAnswers: ['True'],
      hint: 'CLI bypasses any graphic waste bin.',
      explanation: 'True! Deletion via terminal is permanent and cannot be undone using simple OS recovery controls.',
    ),
    Question(
      id: 'q_11',
      lessonId: 'less_04_2_1',
      concept: 'tail',
      type: QuestionType.multipleChoice,
      questionText: 'Which command tracks a log file in real-time as lines are added?',
      options: ['cat', 'less', 'head', 'tail -f'],
      correctAnswers: ['tail -f'],
      hint: 'The option stands for follow.',
      explanation: '`tail -f` streams newly appended logs directly to standard output dynamically.',
    ),

    // --- LEVEL 5 QUESTIONS ---
    Question(
      id: 'q_12',
      lessonId: 'less_05_1_1',
      concept: 'Permissions',
      type: QuestionType.multipleChoice,
      questionText: 'What permissions are represented by the ls -l string: `-rwxr-xr-x`?',
      options: [
        'User: rwx, Group: r-x, Others: r-x',
        'User: rw-, Group: r--, Others: r--',
        'User: r-x, Group: r-x, Others: r-x',
        'none'
      ],
      correctAnswers: ['User: rwx, Group: r-x, Others: r-x'],
      hint: 'First hyphen indicates file. Then triplets map to User, Group, Others.',
      explanation: 'The first character is -, then triplets are rwx (user), r-x (group), and r-x (others).',
    ),
    Question(
      id: 'q_13',
      lessonId: 'less_05_1_2',
      concept: 'chmod',
      type: QuestionType.multipleChoice,
      questionText: 'Which command removes write permissions from the Group?',
      options: ['chmod u+x file', 'chmod g-w file', 'chmod o=r file', 'chown group file'],
      correctAnswers: ['chmod g-w file'],
      hint: 'Group is g, subtract is -, write is w.',
      explanation: '`chmod g-w` instructs the system to subtract group write permissions.',
    ),
    Question(
      id: 'q_14',
      lessonId: 'less_05_1_3',
      concept: 'Numeric permissions',
      type: QuestionType.multipleChoice,
      questionText: 'What permissions set is represented by the numeric sum 755?',
      options: [
        'User: rwx, Group: rwx, Others: r-x',
        'User: rwx, Group: r-x, Others: r-x',
        'User: rw-, Group: r--, Others: r--',
        'none'
      ],
      correctAnswers: ['User: rwx, Group: r-x, Others: r-x'],
      hint: '7 = 4+2+1, 5 = 4+1, 5 = 4+1.',
      explanation: '7 (User: rwx), 5 (Group: r-x), 5 (Others: r-x) translates to 755.',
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
    User? user;
    try {
      user = Supabase.instance.client.auth.currentUser;
    } catch (_) {
      // Supabase is not initialized (e.g. during unit tests)
    }

    if (user != null) {
      try {
        final response = await Supabase.instance.client
            .from('user_progress')
            .select()
            .eq('user_id', user.id)
            .maybeSingle();

        if (response != null) {
          final mappedJson = {
            'id': response['user_id'],
            'name': user.userMetadata?['display_name'] ?? 'Linux Student',
            'xp': response['xp'] ?? 0,
            'streakCount': response['streak_count'] ?? 0,
            'lastActiveDate': response['last_active_date'],
            'completedLessonIds': response['completed_lesson_ids'] ?? [],
            'completedLabIds': response['completed_lab_ids'] ?? [],
            'unlockedLevelIds': response['unlocked_level_ids'] ?? ['level_01'],
            'conceptMastery': response['concept_mastery'] ?? {},
            'reviewQueue': response['review_queue'] ?? [],
          };
          final progress = StudentProgress.fromJson(mappedJson);
          
          // Cache locally
          final localJson = json.encode(progress.toJson());
          await _prefs?.setString(_progressKey, localJson);
          
          return progress;
        }
      } catch (e) {
        // Fallback to local cache if offline
      }
    }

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
    
    // Save to local cache
    final jsonStr = json.encode(progress.toJson());
    await _prefs?.setString(_progressKey, jsonStr);

    User? user;
    try {
      user = Supabase.instance.client.auth.currentUser;
    } catch (_) {
      // Supabase is not initialized (e.g. during unit tests)
    }

    if (user != null) {
      try {
        await Supabase.instance.client.from('user_progress').upsert({
          'user_id': user.id,
          'xp': progress.xp,
          'streak_count': progress.streakCount,
          'last_active_date': progress.lastActiveDate?.toIso8601String(),
          'completed_lesson_ids': progress.completedLessonIds,
          'completed_lab_ids': progress.completedLabIds,
          'unlocked_level_ids': progress.unlockedLevelIds,
          'concept_mastery': progress.conceptMastery,
          'review_queue': progress.reviewQueue.map((item) => item.toJson()).toList(),
          'updated_at': DateTime.now().toIso8601String(),
        });
      } catch (e) {
        // Offline/network failure, proceed silently
      }
    }
  }
}
