import '../../domain/models/learning_models.dart';
import '../../domain/repositories/learning_repository.dart';

class LearningRepositoryImpl implements LearningRepository {
  // In-memory student progress for initial Milestone 1
  StudentProgress _progress = StudentProgress.initial('Linux Student');

  // Hardcoded Curriculum Data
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
      description: 'Get comfortable with the command-line structure and basic navigation tools.',
      order: 2,
      moduleIds: ['mod_02_1'],
    ),
  ];

  final List<LinuxModule> _modules = [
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
    LinuxModule(
      id: 'mod_02_1',
      levelId: 'level_02',
      title: 'First Terminal Commands',
      description: 'Working with your very first command line prompt.',
      lessonIds: ['less_02_1_1'],
    ),
  ];

  final List<Lesson> _lessons = [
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
  ];

  final List<Question> _questions = [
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
    return _progress;
  }

  @override
  Future<void> saveStudentProgress(StudentProgress progress) async {
    _progress = progress;
  }
}
