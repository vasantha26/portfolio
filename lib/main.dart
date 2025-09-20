import 'dart:html'
    as html; // only used for web resume download (no-op on mobile)
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

// Flutter 3+ single-file portfolio app (main.dart)
// Cross-platform: Android, iOS, Web
// Replace all placeholder strings (name, links, avatar url) with your real data.

void main() {
  runApp(PortfolioApp());
}

class PortfolioApp extends StatefulWidget {
  @override
  State<PortfolioApp> createState() => _PortfolioAppState();
}

class _PortfolioAppState extends State<PortfolioApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Vasantha Mani — Mobile App Developer',
      themeMode: _themeMode,
      theme: ThemeData(
        brightness: Brightness.light,
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
      ),
      home: PortfolioHomePage(onToggleTheme: toggleTheme),
    );
  }
}

class PortfolioHomePage extends StatefulWidget {
  final VoidCallback onToggleTheme;
  PortfolioHomePage({required this.onToggleTheme});

  @override
  State<PortfolioHomePage> createState() => _PortfolioHomePageState();
}

class _PortfolioHomePageState extends State<PortfolioHomePage> {
  final ScrollController _scrollController = ScrollController();

  // Keys for sections to scroll to
  final aboutKey = GlobalKey();
  final projectsKey = GlobalKey();
  final contactKey = GlobalKey();

  // Replace these placeholders with your real details
  final String name = 'Vasantha Mani';
  final String role = 'Mobile Application Developer (Native & Flutter)';
  final String avatarUrl = 'https://via.placeholder.com/300';
  final String shortBio =
      'I build mobile apps using native Android and Flutter. Experienced with Kotlin, Jetpack, Retrofit, Room, Socket.IO, MVVM, and Clean Architecture. I also create tutorials for Android developers.';

  final List<Project> projects = [
    Project(
      title: 'Worktual',
      description: 'Task & productivity app built with Jetpack + MVVM + Room.',
      url: 'https://github.com/your-github/worktual',
    ),
    Project(
      title: 'Fake Store Demo',
      description:
          'Paginated product list with Retrofit + Dagger Hilt + Paging3.',
      url: 'https://github.com/your-github/fakestore-demo',
    ),
    Project(
      title: 'Note App (Compose)',
      description: 'Rich text editor + Room + Navigation + Material design.',
      url: 'https://github.com/your-github/note-app',
    ),
  ];

  final Map<String, String> contacts = {
    'Email': 'youremail@example.com',
    'GitHub': 'https://github.com/your-github',
    'LinkedIn': 'https://linkedin.com/in/your-profile',
    'Resume':
        'https://raw.githubusercontent.com/your-github/your-repo/main/resume.pdf',
  };

  bool get isMobile => MediaQuery.of(context).size.width < 700;

  Future<void> _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      _showSnack('Could not open the link');
    }
  }

  Future<void> _launchEmail(String email) async {
    final uri = Uri(scheme: 'mailto', path: email);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      _showSnack('No email client available');
    }
  }

  void _showSnack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void _scrollTo(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx,
          duration: Duration(milliseconds: 500), curve: Curves.easeInOut);
    }
  }

  void _downloadResume() {
    final resumeUrl = contacts['Resume']!;
    if (kIsWeb) {
      // On web, open in new tab which triggers download if headers set
      html.window.open(resumeUrl, '_blank');
    } else {
      // On mobile, open in external browser
      _launchURL(resumeUrl);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: Text(name),
        centerTitle: true,
        actions: [
          if (!isMobile) ...[
            TextButton(
                onPressed: () => _scrollTo(aboutKey), child: Text('About')),
            TextButton(
                onPressed: () => _scrollTo(projectsKey),
                child: Text('Projects')),
            TextButton(
                onPressed: () => _scrollTo(contactKey), child: Text('Contact')),
          ],
          IconButton(
              onPressed: widget.onToggleTheme, icon: Icon(Icons.brightness_6)),
        ],
      ),
      body: LayoutBuilder(builder: (context, constraints) {
        if (constraints.maxWidth < 700) return _mobileLayout();
        return _webLayout(constraints.maxWidth);
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _launchEmail(contacts['Email']!),
        icon: Icon(Icons.mail_outline),
        label: Text('Hire Me'),
      ),
    );
  }

  Widget _mobileLayout() {
    return SingleChildScrollView(
      controller: _scrollController,
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _heroSection(isCompact: true),
          SizedBox(height: 18),
          _aboutCard(),
          SizedBox(height: 18),
          _projectsSection(),
          SizedBox(height: 18),
          _experienceSection(),
          SizedBox(height: 18),
          _contactCard(),
          SizedBox(height: 24),
          Center(child: Text('© ${DateTime.now().year} $name')),
        ],
      ),
    );
  }

  Widget _webLayout(double maxWidth) {
    final leftWidth = maxWidth * 0.32;
    final rightWidth = maxWidth - leftWidth - 48;

    return SingleChildScrollView(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left profile column
            SizedBox(
              width: leftWidth > 360 ? 360 : leftWidth,
              child: Column(
                children: [
                  _heroSection(isCompact: false),
                  const SizedBox(height: 16),
                  _contactCard(),
                ],
              ),
            ),
            SizedBox(width: 24),
            // Right content column
            SizedBox(
              width: rightWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _aboutCard(),
                  SizedBox(height: 18),
                  _projectsSection(),
                  SizedBox(height: 18),
                  _experienceSection(),
                  SizedBox(height: 36),
                  Center(child: Text('© ${DateTime.now().year} $name')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heroSection({required bool isCompact}) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                avatarUrl,
                width: isCompact ? 86 : 120,
                height: isCompact ? 86 : 120,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) => Container(
                  width: isCompact ? 86 : 120,
                  height: isCompact ? 86 : 120,
                  color: Colors.grey.shade300,
                  child: Icon(Icons.person, size: isCompact ? 40 : 64),
                ),
              ),
            ),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  SizedBox(height: 6),
                  Text(role, style: Theme.of(context).textTheme.bodyMedium),
                  SizedBox(height: 10),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    ElevatedButton.icon(
                        onPressed: () => _launchEmail(contacts['Email']!),
                        icon: Icon(Icons.mail_outline),
                        label: Text('Hire Me')),
                    OutlinedButton.icon(
                      onPressed: () => _launchURL(contacts['GitHub']!),
                      icon: Icon(Icons.code),
                      label: Text('GitHub'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _launchURL(contacts['LinkedIn']!),
                      icon: Icon(Icons.person_outline),
                      label: Text('LinkedIn'),
                    ),
                    FilledButton.icon(
                      onPressed: _downloadResume,
                      icon: Icon(Icons.download),
                      label: Text('Download Resume'),
                    ),
                  ]),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _aboutCard() {
    return Container(
      key: aboutKey,
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('About', style: Theme.of(context).textTheme.titleLarge),
            SizedBox(height: 8),
            Text(shortBio, style: Theme.of(context).textTheme.bodyMedium),
            SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                Chip(label: Text('Kotlin')),
                Chip(label: Text('Jetpack')),
                Chip(label: Text('Flutter')),
                Chip(label: Text('MVVM')),
                Chip(label: Text('Room')),
                Chip(label: Text('Retrofit')),
              ],
            ),
          ]),
        ),
      ),
    );
  }

  Widget _projectsSection() {
    return Container(
      key: projectsKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Projects', style: Theme.of(context).textTheme.bodyMedium),
          SizedBox(height: 8),
          ...projects.map((p) => _projectCard(p)).toList(),
        ],
      ),
    );
  }

  Widget _projectCard(Project p) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        title: Text(p.title, style: TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(p.description),
        trailing: Icon(Icons.open_in_new),
        onTap: () => _launchURL(p.url),
      ),
    );
  }

  Widget _experienceSection() {
    final experiences = [
      Experience(
          years: '2019 - Present',
          role: 'Android Developer',
          place: 'Freelance / Projects'),
      Experience(
          years: '2024 - Present',
          role: 'YouTube Creator',
          place: 'Android dev tutorials'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Experience', style: Theme.of(context).textTheme.bodyMedium),
        SizedBox(height: 8),
        ...experiences.map((e) => _experienceTile(e)).toList(),
      ],
    );
  }

  Widget _experienceTile(Experience e) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(Icons.work_outline),
      title: Text(e.role),
      subtitle: Text('${e.place} • ${e.years}'),
    );
  }

  Widget _contactCard() {
    return Container(
      key: contactKey,
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 1,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Contact', style: Theme.of(context).textTheme.bodyMedium),
            SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Email'),
              subtitle: Text(contacts['Email']!),
              trailing: Icon(Icons.email_outlined),
              onTap: () => _launchEmail(contacts['Email']!),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('GitHub'),
              subtitle: Text(contacts['GitHub']!),
              trailing: Icon(Icons.open_in_new),
              onTap: () => _launchURL(contacts['GitHub']!),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('LinkedIn'),
              subtitle: Text(contacts['LinkedIn']!),
              trailing: Icon(Icons.open_in_new),
              onTap: () => _launchURL(contacts['LinkedIn']!),
            ),
            SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: FilledButton(
                  onPressed: () => _launchEmail(contacts['Email']!),
                  child: Text('Hire Me'),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: _downloadResume,
                  child: Text('Download Resume'),
                ),
              ),
            ])
          ]),
        ),
      ),
    );
  }
}

class Project {
  final String title;
  final String description;
  final String url;
  Project({required this.title, required this.description, required this.url});
}

class Experience {
  final String years;
  final String role;
  final String place;
  Experience({required this.years, required this.role, required this.place});
}
